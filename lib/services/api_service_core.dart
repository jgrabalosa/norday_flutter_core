import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'package:flutter/foundation.dart' show visibleForTesting;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/logros_progreso.dart';
import '../models/usuario.dart';
import '../theme/mascota_refresh.dart';
import '../version_core.dart';
import 'api_error.dart';
import 'notificaciones_service.dart';
import 'widget_nori.dart';
import 'package:google_sign_in/google_sign_in.dart';

/// Motor: todo lo que no sabe de dominio — sesión, usuario, preferencias,
/// gamificación, tienda y mascota.
///
/// Las apps del ecosistema ponen encima su propio servicio con los endpoints
/// que sí son suyos (en Norday Habits, `ApiServiceHabitos`). Por eso la
/// tubería de peticiones ([enviar], [verificar], [parsear]), [getHeaders],
/// [getToken], [baseUrl] y [cliente] son públicos: son el punto de apoyo de
/// esos servicios de dominio, que viven fuera del paquete.
class ApiServiceCore {
  /// URL base del backend. Se fija al compilar con
  /// `--dart-define=NORDAY_API_URL=<url>`; sin él, producción.
  /// Es `const` a propósito: las apps la copian en sus propias constantes.
  static const String baseUrl = String.fromEnvironment(
    'NORDAY_API_URL',
    defaultValue: 'https://api.norday.app/api',
  );

  /// Qué app del ecosistema es esta. Viaja en la cabecera `X-Norday-App` de
  /// todas las peticiones, para que el backend sepa qué app usa cada usuario
  /// (`usuario_app`) y, además, filtre los catálogos (lo exclusivo de otra app
  /// no se ve; lo compartido lo ven todas), guarde un token de avisos por app
  /// y elija el correo de bienvenida de la app desde la que se crea la cuenta.
  ///
  /// Cada app lo fija antes de `runApp`:
  /// `ApiServiceCore.appId = 'habitos';`
  ///
  /// El motor no asume ninguna app concreta. Si se deja vacío, no se envía la
  /// cabecera: los catálogos llegan sin filtrar y el backend guarda el token
  /// como de `habitos`, y las altas mandan el correo de bienvenida de Habits,
  /// que es lo que hacía antes de existir la cabecera.
  static String appId = '';

  /// Cabecera de identificación de app. La llevan todas las peticiones
  /// (`getHeaders()` y [_cabecerasSinSesion]), para que el backend sepa qué
  /// app usa cada usuario (`usuario_app`) y, además, filtre los catálogos,
  /// guarde el token de avisos por app y elija el correo de bienvenida.
  static Map<String, String> get _cabeceraApp =>
      appId.isEmpty ? const {} : {'X-Norday-App': appId};

  /// Cabeceras de las peticiones sin sesión (login, altas, recuperación,
  /// invitado): JSON y la app.
  static Map<String, String> get _cabecerasSinSesion => {
    'Content-Type': 'application/json',
    ..._cabeceraApp,
  };

  /// La versión de este core (`versionCore`). La llevan el catálogo de
  /// productos, la compra y la elección de identidad: el backend no da ni
  /// vende un producto que este core no sabe pintar (`version_minima_core`,
  /// Nori vestida N-6), y la alfombra de regalo solo llega a quien elige
  /// identidad con el core 0.65.0 o más. Un backend anterior la ignora.
  static const Map<String, String> _cabeceraCore = {
    'X-Norday-Core': versionCore,
  };

  /// Cliente HTTP compartido: reutiliza la conexión TCP+TLS (keep-alive).
  /// Público para que los servicios de dominio de cada app usen la misma
  /// conexión en vez de abrir la suya.
  static final http.Client cliente = http.Client();

  /// Lecturas y escrituras normales.
  static const Duration timeoutNormal = Duration(seconds: 15);

  /// Autenticación: encadena varias llamadas (login + FCM + preferencias) y
  /// es la peor para cortar a medias, así que se le da más margen.
  static const Duration timeoutAuth = Duration(seconds: 30);

  /// El token es lo único que se guarda cifrado: identifica al usuario ante
  /// el backend durante 30 días. El resto (nombre, email, idioma) sigue en
  /// SharedPreferences: no son secretos y no compensa el coste.
  ///
  /// resetOnError evita el fallo conocido de Android: si el Keystore se
  /// corrompe (restauración de backup, cambio de dispositivo), leer lanza
  /// excepción para siempre. Con esto se descarta y se trata como sesión
  /// caducada, que es lo correcto.
  ///
  /// flutter_secure_storage 11 ya no tiene encryptedSharedPreferences. Se
  /// saltó de la 9 a la 11 sin pasar por la 10, así que el token guardado
  /// antes no se puede leer: getToken devuelve null y el usuario vuelve a
  /// iniciar sesión una vez.
  static const _almacenSeguro = FlutterSecureStorage(
    aOptions: AndroidOptions(resetOnError: true),
  );

  static const _claveToken = 'token';

  // ── Tuberia comun de errores ───────────────────────────
  //
  // Toda peticion pasa por aqui: es el unico sitio donde se decide que es un
  // fallo de red y que es un fallo del servidor. Las pantallas solo ven
  // ApiException ya clasificada.

  /// Aplica el timeout y traduce los fallos de transporte.
  static Future<http.Response> enviar(
    Future<http.Response> Function() peticion, {
    Duration timeout = timeoutNormal,
  }) async {
    try {
      return await peticion().timeout(timeout);
    } on TimeoutException {
      throw const ApiException(TipoErrorApi.timeout);
    } on http.ClientException catch (e) {
      // IOClient envuelve aqui SocketException: sin red, DNS caido o conexion
      // rechazada. Se captura el tipo de http y no el de dart:io para no
      // romper una futura compilacion web.
      throw ApiException(TipoErrorApi.sinConexion, cuerpo: e.message);
    } catch (e) {
      // Por descarte: lo unico que corre dentro de [peticion] es la llamada
      // HTTP, asi que cualquier otro fallo tambien es "no se pudo hablar con
      // el servidor". Cubre HandshakeException (TLS roto por un antivirus o
      // un proxy corporativo), que IOClient no envuelve y que de otro modo
      // llegaria a la pantalla sin clasificar.
      throw ApiException(TipoErrorApi.sinConexion, cuerpo: e.toString());
    }
  }

  /// Lanza si el código no es uno de los esperados.
  ///
  /// Un 401 en una petición que llevaba token significa que la sesión ya no
  /// vale: además de lanzar, avisa a la app ([alCaducarSesion]). Un 401 sin
  /// token es otra cosa —el login con la contraseña mal— y no avisa.
  static void verificar(http.Response r, {List<int> ok = const [200]}) {
    if (ok.contains(r.statusCode)) return;
    final cabecera = r.request?.headers['Authorization'];
    if (r.statusCode == 401 && cabecera != null) {
      unawaited(_sesionCaducada(cabecera));
    }
    final tipo = switch (r.statusCode) {
      401 || 403 => TipoErrorApi.noAutorizado,
      >= 500 => TipoErrorApi.servidor,
      _ => TipoErrorApi.peticionInvalida,
    };
    throw ApiException(tipo, codigoEstado: r.statusCode, cuerpo: r.body);
  }

  /// Envuelve el parseo del cuerpo: un 200 con JSON malformado, un campo que
  /// falta o que llega con otro tipo son "respuesta inesperada", no un error
  /// de red ni un crash.
  static T parsear<T>(T Function() parseo) {
    try {
      return parseo();
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException(
        TipoErrorApi.respuestaInesperada,
        cuerpo: e.toString(),
      );
    }
  }

  // ── Token ──────────────────────────────────────────────
  static Future<String?> getToken() async {
    try {
      return await _almacenSeguro.read(key: _claveToken);
    } catch (_) {
      // Almacén ilegible: se trata como si no hubiera sesión.
      return null;
    }
  }

  static Future<void> saveToken(String token) async {
    await _almacenSeguro.write(key: _claveToken, value: token);
  }

  static Future<void> saveUsuario(Usuario usuario) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('usuarioId', usuario.usuarioId);
    await prefs.setString('nombre', usuario.nombre);
    await prefs.setString('username', usuario.username);
    await prefs.setString('email', usuario.email);
    await prefs.setString('proveedorAuth', usuario.proveedorAuth);
  }

  // ── Preferencias: idioma y zona horaria ────────────────
  static Future<Map<String, dynamic>> getPreferencias(int usuarioId) async {
    final headers = await getHeaders();
    final response = await enviar(
      () => cliente.get(
        Uri.parse('$baseUrl/usuarios/$usuarioId/preferencias'),
        headers: headers,
      ),
    );
    verificar(response);
    return parsear(() => jsonDecode(response.body) as Map<String, dynamic>);
  }

  /// Cada campo es opcional: se manda solo el que se quiere cambiar.
  static Future<void> actualizarPreferencias(
    int usuarioId, {
    String? idioma,
    String? zonaHoraria,
    bool? avisosApp,
  }) async {
    final body = <String, Object>{};
    if (idioma != null) body['idioma'] = idioma;
    if (zonaHoraria != null) body['zonaHoraria'] = zonaHoraria;
    if (avisosApp != null) body['avisosApp'] = avisosApp;
    if (body.isEmpty) return;

    final headers = await getHeaders();
    final response = await enviar(
      () => cliente.put(
        Uri.parse('$baseUrl/usuarios/$usuarioId/preferencias'),
        headers: headers,
        body: jsonEncode(body),
      ),
    );
    verificar(response);
  }

  static Future<Map<String, dynamic>?> getUsuarioLocal() async {
    final prefs = await SharedPreferences.getInstance();
    final token = await getToken();
    if (token == null) return null;
    return {
      'usuarioId': prefs.getInt('usuarioId'),
      'nombre': prefs.getString('nombre'),
      'username': prefs.getString('username'),
      'email': prefs.getString('email'),
      'proveedorAuth': prefs.getString('proveedorAuth') ?? 'LOCAL',
      'token': token,
    };
  }

  /// Cerrar sesión: primero quita del backend el token de avisos de esta
  /// app (aún hace falta el JWT; con tope y sin bloquear la salida, ver
  /// [NotificacionesService.olvidarAlCerrarSesion]) y después borra la sesión
  /// local. La sesión caducada y la cuenta eliminada no llaman al backend.
  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    final usuarioId = prefs.getInt('usuarioId');
    final eraInvitado = await esInvitado();
    if (usuarioId != null) {
      await NotificacionesService.olvidarAlCerrarSesion(usuarioId);
    }
    await _limpiarSesionLocal();
    // Salir de un invitado es perder la cuenta: se olvida el secreto.
    if (eraInvitado) await _olvidarInvitado();
  }

  /// Las claves de la sesión: exactamente las que escribe [saveUsuario].
  ///
  /// Cerrar sesión borra sólo estas. Lo demás que guarda la app en
  /// `SharedPreferences` —el recorrido visto, el idioma, la zona, los avisos
  /// ya enseñados— es del móvil y sobrevive. Antes se hacía `prefs.clear()` y
  /// el recorrido volvía a salir al entrar de nuevo con la misma cuenta.
  static const _clavesSesion = [
    'usuarioId',
    'nombre',
    'username',
    'email',
    'proveedorAuth',
  ];

  /// Lo registra la app: qué hacer cuando la sesión caduca con la app en
  /// marcha (normalmente, llevar al login con el aviso). Cuando se llama, la
  /// sesión local ya está borrada.
  static void Function()? alCaducarSesion;

  static bool _caducando = false;

  /// Mientras se borra la cuenta: el backend ya puede haberla borrado y
  /// contestar 401 a otra petición antes que a la nuestra. No es una sesión
  /// caducada, es la que se está borrando.
  static bool _eliminando = false;

  /// Una sola vez aunque fallen varias peticiones a la vez, y sólo si el
  /// token rechazado es el de la sesión actual: una respuesta atrasada de
  /// antes de volver a entrar no puede echar al usuario.
  ///
  /// No cierra Google: el usuario no ha pedido salir, le ha caducado, y
  /// volver a entrar es un toque con la misma cuenta.
  static Future<void> _sesionCaducada(String cabecera) async {
    if (_caducando || _eliminando) return;
    _caducando = true;
    try {
      final token = await getToken();
      if (token == null || cabecera != 'Bearer $token') return;
      // Un invitado no se echa: se vuelve a entrar con su secreto. La petición
      // que falló ya ha lanzado; la siguiente irá con el token nuevo.
      if (await esInvitado() && await renovarSesionInvitado()) return;
      await _limpiarSesionLocal(cerrarGoogle: false);
      alCaducarSesion?.call();
    } finally {
      _caducando = false;
    }
  }

  /// Para el arranque: si el token guardado ya caducó, borra la sesión local
  /// (sin cerrar Google) y devuelve true. Mira la fecha `exp` del propio
  /// token, sin salir a la red, para no lanzar peticiones que el backend va a
  /// rechazar mientras la app decide a dónde ir. Un token ilegible cuenta
  /// como caducado. Sin token devuelve false: eso no es una sesión caducada.
  ///
  /// Con la sesión de un invitado, un token caducado se renueva con su secreto
  /// (devuelve `true` solo si el backend lo rechaza; sin red no se borra nada).
  /// Y si le quedan menos de 7 días, se renueva sin esperar.
  static Future<bool> descartarSesionCaducada() async {
    final token = await getToken();
    if (token == null) return false;
    DateTime? expira;
    try {
      final carga = token.split('.')[1];
      final datos =
          jsonDecode(utf8.decode(base64Url.decode(base64Url.normalize(carga))))
              as Map<String, dynamic>;
      expira = DateTime.fromMillisecondsSinceEpoch(
        (datos['exp'] as int) * 1000,
      );
    } catch (_) {
      expira = null;
    }
    final ahora = DateTime.now();
    final caducado = expira == null || ahora.isAfter(expira);

    if (await esInvitado()) {
      if (!caducado) {
        if (expira.difference(ahora) < const Duration(days: 7)) {
          unawaited(renovarSesionInvitado());
        }
        return false;
      }
      switch (await _renovarInvitado()) {
        case _ResultadoRenovar.renovada:
        case _ResultadoRenovar.sinRed:
          return false;
        case _ResultadoRenovar.rechazada:
          break;
      }
    }
    if (caducado) await _limpiarSesionLocal(cerrarGoogle: false);
    return caducado;
  }

  /// Borra la sesión local y, si era de Google, cierra también allí.
  ///
  /// Sin eso Google recuerda la cuenta elegida y el siguiente «Continuar con
  /// Google» entra en la misma sin enseñar el selector: quien eligió mal la
  /// cuenta no tenía forma de cambiarla. Al cerrar sesión basta `signOut()`;
  /// al eliminar la cuenta, `disconnect()` retira además el permiso que el
  /// usuario dio a la app en su cuenta de Google.
  ///
  /// Un fallo de Google no puede impedir salir: cuando se le llama, la sesión
  /// local ya está borrada.
  static Future<void> _limpiarSesionLocal({
    bool revocarGoogle = false,
    bool cerrarGoogle = true,
  }) async {
    // La fase de tu Nori es de esta cuenta (T-032). Lo primero, antes del
    // `return` de Google y de cualquier `await` que pueda fallar: la cuenta
    // siguiente del mismo móvil no puede ver esta Nori.
    faseMascotaNotifier.value = null;
    nombreMascotaNotifier.value = null;
    // Lo del widget de Nori también es de esta cuenta. No lanza, y sin
    // `WidgetNori.iniciar` no hace nada.
    await WidgetNori.alCerrarSesion();
    final prefs = await SharedPreferences.getInstance();
    final eraGoogle = prefs.getString('proveedorAuth') == 'GOOGLE';
    for (final clave in _clavesSesion) {
      await prefs.remove(clave);
    }
    // El token va cifrado, fuera de SharedPreferences.
    await _almacenSeguro.delete(key: _claveToken);

    if (!eraGoogle || !cerrarGoogle) return;
    try {
      await _asegurarGoogleIniciado();
      if (revocarGoogle) {
        await GoogleSignIn.instance.disconnect();
      } else {
        await GoogleSignIn.instance.signOut();
      }
    } catch (_) {
      // Ver arriba: la sesión local ya no existe.
    }
  }

  // ── Headers ────────────────────────────────────────────
  static Future<Map<String, String>> getHeaders() async {
    final token = await getToken();
    return {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $token',
      ..._cabeceraApp,
    };
  }

  // ── Usuarios ───────────────────────────────────────────
  static Future<Usuario> login(String email, String contrasena) async {
    final response = await enviar(
      () => cliente.post(
        Uri.parse('$baseUrl/usuarios/login'),
        headers: _cabecerasSinSesion,
        body: jsonEncode({'email': email, 'contrasena': contrasena}),
      ),
      timeout: timeoutAuth,
    );
    verificar(response);
    return parsear(() => Usuario.fromJson(jsonDecode(response.body)));
  }

  static Future<void> registro(
    String nombre,
    String username,
    String email,
    String contrasena,
  ) async {
    final response = await enviar(
      () => cliente.post(
        Uri.parse('$baseUrl/usuarios/registro'),
        headers: _cabecerasSinSesion,
        body: jsonEncode({
          'nombre': nombre,
          'username': username,
          'email': email,
          'contrasena': contrasena,
        }),
      ),
      timeout: timeoutAuth,
    );
    verificar(response, ok: const [201]);
  }

  /// [contrasena] es la actual, y solo hace falta al cambiar el correo: con él
  /// se recupera la cuenta (`seguridad-cuenta.md` del backend). Sin ella, el
  /// campo no va.
  static Future<void> actualizarUsuario(
    int usuarioId,
    String nombre,
    String username,
    String email, {
    String? contrasena,
  }) async {
    final headers = await getHeaders();
    final response = await enviar(
      () => cliente.put(
        Uri.parse('$baseUrl/usuarios/$usuarioId'),
        headers: headers,
        body: jsonEncode({
          'nombre': nombre,
          'username': username,
          'email': email,
          'contrasena': ?contrasena,
        }),
      ),
    );
    verificar(response);

    // Actualizar también los datos guardados en local
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('nombre', nombre);
    await prefs.setString('username', username);
    await prefs.setString('email', email);
  }

  /// El backend cierra todas las sesiones de la cuenta, también esta, y
  /// contesta con una nueva: se guarda para no echar a quien la ha cambiado. Uno
  /// anterior contesta un texto y no cierra nada.
  static Future<void> cambiarContrasena(
    int usuarioId,
    String contrasenaActual,
    String contrasenaNueva,
  ) async {
    final headers = await getHeaders();
    final response = await enviar(
      () => cliente.put(
        Uri.parse('$baseUrl/usuarios/$usuarioId/contrasena'),
        headers: headers,
        body: jsonEncode({
          'contrasenaActual': contrasenaActual,
          'contrasenaNueva': contrasenaNueva,
        }),
      ),
    );
    verificar(response);
    final token = _tokenDelCuerpo(response.body);
    if (token == null) return;
    await saveToken(token);
    // Con las sesiones, el backend quita los avisos de los móviles que se
    // quedan fuera: este sigue dentro y dice que es él.
    unawaited(volverAApuntarAvisos(usuarioId));
  }

  @visibleForTesting
  static Future<void> Function(int usuarioId) volverAApuntarAvisos =
      _apuntarAvisos;

  @visibleForTesting
  static void reiniciarAvisosParaTest() =>
      volverAApuntarAvisos = _apuntarAvisos;

  static Future<void> _apuntarAvisos(int usuarioId) =>
      NotificacionesService.registrarSiHayPermiso(usuarioId, forzar: true);

  /// El `token` de una respuesta, o null si el cuerpo no es un JSON que lo traiga.
  static String? _tokenDelCuerpo(String cuerpo) {
    try {
      final data = jsonDecode(cuerpo);
      return data is Map ? data['token'] as String? : null;
    } catch (_) {
      return null;
    }
  }

  // ── Recuperación de contraseña ─────────────────────────
  static Future<void> solicitarCodigoRecuperacion(String email) async {
    final response = await enviar(
      () => cliente.post(
        Uri.parse('$baseUrl/usuarios/recuperar'),
        headers: _cabecerasSinSesion,
        body: jsonEncode({'email': email}),
      ),
    );
    verificar(response);
  }

  static Future<void> restablecerContrasena(
    String email,
    String codigo,
    String contrasenaNueva,
  ) async {
    final response = await enviar(
      () => cliente.post(
        Uri.parse('$baseUrl/usuarios/restablecer'),
        headers: _cabecerasSinSesion,
        body: jsonEncode({
          'email': email,
          'codigo': codigo,
          'contrasenaNueva': contrasenaNueva,
        }),
      ),
    );
    verificar(response);
  }

  /// Borra la cuenta y limpia la sesión de este móvil. Las otras apps y los
  /// otros móviles la cierran solos: el backend les contesta 401. Si ya se
  /// había borrado desde uno de ellos, aquí llega ese 401 y la sesión se cierra
  /// como caducada.
  static Future<void> eliminarUsuario(int usuarioId) async {
    final headers = await getHeaders();
    _eliminando = true;
    try {
      final response = await enviar(
        () => cliente.delete(
          Uri.parse('$baseUrl/usuarios/$usuarioId'),
          headers: headers,
        ),
      );
      if (response.statusCode == 401) _eliminando = false;
      verificar(response);

      // Cuenta eliminada: se limpia la sesión local como en logout(), y en
      // Google se revoca el permiso en vez de sólo cerrar sesión.
      final eraInvitado = await esInvitado();
      await _limpiarSesionLocal(revocarGoogle: true);
      if (eraInvitado) await _olvidarInvitado();
    } finally {
      _eliminando = false;
    }
  }

  // ── Gamificación ───────────────────────────────────────
  static Future<int> getSaldoPuntos(int usuarioId) async {
    final headers = await getHeaders();
    final response = await enviar(
      () => cliente.get(
        Uri.parse('$baseUrl/gamificacion/saldo/$usuarioId'),
        headers: headers,
      ),
    );
    verificar(response);
    return parsear(() => jsonDecode(response.body)['saldo'] as int);
  }

  /// El catálogo entero de logros, de todas las apps (`?todos=true`, T-087):
  /// cada logro lleva su `origenApp`. Un backend anterior ignora el parámetro
  /// y devuelve lo de siempre.
  static Future<List<dynamic>> getCatalogoLogros() async {
    final headers = await getHeaders();
    final response = await enviar(
      () => cliente.get(
        Uri.parse('$baseUrl/gamificacion/logros/catalogo?todos=true'),
        headers: headers,
      ),
    );
    verificar(response);
    return parsear(() => jsonDecode(response.body) as List<dynamic>);
  }

  static Future<List<dynamic>> getLogrosUsuario(int usuarioId) async {
    final headers = await getHeaders();
    final response = await enviar(
      () => cliente.get(
        Uri.parse('$baseUrl/gamificacion/logros/usuario/$usuarioId'),
        headers: headers,
      ),
    );
    verificar(response);
    return parsear(() => jsonDecode(response.body) as List<dynamic>);
  }

  /// El catálogo de logros de un usuario: compartidos y de las apps que usa,
  /// cada logro con `serie`, `escalon` y `medalla`. Un backend viejo da 404.
  static Future<List<dynamic>> getCatalogoLogrosUsuario(int usuarioId) async {
    final headers = await getHeaders();
    final response = await enviar(
      () => cliente.get(
        Uri.parse('$baseUrl/gamificacion/logros/catalogo/usuario/$usuarioId'),
        headers: headers,
      ),
    );
    verificar(response);
    return parsear(() => jsonDecode(response.body) as List<dynamic>);
  }

  /// El progreso del usuario, una entrada por serie. Un backend viejo da 404.
  static Future<List<ProgresoSerie>> getProgresoLogros(int usuarioId) async {
    final headers = await getHeaders();
    final response = await enviar(
      () => cliente.get(
        Uri.parse('$baseUrl/gamificacion/logros/progreso/$usuarioId'),
        headers: headers,
      ),
    );
    verificar(response);
    return parsear(
      () => (jsonDecode(response.body) as List<dynamic>)
          .map((e) => ProgresoSerie.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  // ── Tienda ─────────────────────────────────────────────
  static Future<List<dynamic>> getCatalogoProductos() async {
    final headers = {...await getHeaders(), ..._cabeceraCore};
    final response = await enviar(
      () => cliente.get(
        Uri.parse('$baseUrl/gamificacion/productos/catalogo'),
        headers: headers,
      ),
    );
    verificar(response);
    return parsear(() => jsonDecode(response.body) as List<dynamic>);
  }

  static Future<List<dynamic>> getInventarioProductos(int usuarioId) async {
    final headers = await getHeaders();
    final response = await enviar(
      () => cliente.get(
        Uri.parse('$baseUrl/gamificacion/productos/usuario/$usuarioId'),
        headers: headers,
      ),
    );
    verificar(response);
    return parsear(() => jsonDecode(response.body) as List<dynamic>);
  }

  /// Los códigos de logro de una respuesta que los trae en `logrosOtorgados`.
  ///
  /// A propósito NO usa `parsear`: un 200 ya significa que la operación se
  /// hizo, y la lista es decorativa. Si el cuerpo no se puede leer —porque el
  /// backend nuevo aún no está desplegado y devuelve una cadena suelta— se
  /// devuelve lista vacía, nunca un error sobre una compra que sí ocurrió.
  static List<String> _logrosDelCuerpo(String cuerpo) {
    try {
      final data = jsonDecode(cuerpo);
      if (data is Map && data['logrosOtorgados'] is List) {
        return List<String>.from(data['logrosOtorgados'] as List);
      }
    } catch (_) {
      // Cuerpo no JSON o con otra forma: sin logros que celebrar.
    }
    return const [];
  }

  /// Devuelve los códigos de logro desbloqueados por la compra — hoy sólo los
  /// `IDENTIDAD_*` de los temas.
  static Future<List<String>> comprarProducto(
    int usuarioId,
    int productoId,
  ) async {
    final headers = {...await getHeaders(), ..._cabeceraCore};
    final response = await enviar(
      () => cliente.post(
        Uri.parse(
          '$baseUrl/gamificacion/productos/comprar/$usuarioId/$productoId',
        ),
        headers: headers,
      ),
    );
    verificar(response);
    return _logrosDelCuerpo(response.body);
  }

  /// Identidad gratuita del onboarding. El backend solo permite una por cuenta y solo de categoría Tema.
  static Future<List<String>> elegirIdentidad(
    int usuarioId,
    int productoId,
  ) async {
    final headers = {...await getHeaders(), ..._cabeceraCore};
    final response = await enviar(
      () => cliente.post(
        Uri.parse(
          '$baseUrl/gamificacion/identidad/elegir/$usuarioId/$productoId',
        ),
        headers: headers,
      ),
    );
    verificar(response);
    return _logrosDelCuerpo(response.body);
  }

  /// Devuelve los códigos de logro desbloqueados al equipar — hoy sólo los
  /// `IDENTIDAD_*` de los temas.
  static Future<List<String>> equiparProducto(
    int usuarioId,
    int productoId,
  ) async {
    final headers = await getHeaders();
    final response = await enviar(
      () => cliente.post(
        Uri.parse(
          '$baseUrl/gamificacion/productos/equipar/$usuarioId/$productoId',
        ),
        headers: headers,
      ),
    );
    verificar(response);
    return _logrosDelCuerpo(response.body);
  }

  static Future<void> desequiparProducto(int usuarioId, int productoId) async {
    final headers = await getHeaders();
    final response = await enviar(
      () => cliente.post(
        Uri.parse(
          '$baseUrl/gamificacion/productos/desequipar/$usuarioId/$productoId',
        ),
        headers: headers,
      ),
    );
    verificar(response);
  }

  static Future<Map<String, dynamic>> usarProducto(
    int usuarioId,
    int productoId,
  ) async {
    final headers = await getHeaders();
    final response = await enviar(
      () => cliente.post(
        Uri.parse(
          '$baseUrl/gamificacion/productos/usar/$usuarioId/$productoId',
        ),
        headers: headers,
      ),
    );
    verificar(response);
    return parsear(() {
      final data = jsonDecode(response.body);
      return {
        'codigoConsumido': data['codigoConsumido'],
        'subioNivel': data['subioNivel'] ?? false,
        'nivelNuevo': data['nivelNuevo'] ?? 0,
        // El `?? 0` cubre a un servidor anterior al commit que lo expone: sin
        // el campo no se anima XP, que es preferible a anunciar una cifra
        // inventada.
        'xpGanada': data['xpGanada'] ?? 0,
        // La primera vez que el usuario come esa comida (T-108b). Un servidor
        // anterior no lo manda: entonces es `false`.
        'primeraVez': data['primeraVez'] == true,
      };
    });
  }

  /// El recetario de Nori (T-108b): una entrada por comida, en el orden del
  /// catálogo. Con sesión y la cabecera `X-Norday-Core`, como el catálogo.
  static Future<List<Map<String, dynamic>>> getRecetario(int usuarioId) async {
    final headers = {...await getHeaders(), ..._cabeceraCore};
    final response = await enviar(
      () => cliente.get(
        Uri.parse('$baseUrl/gamificacion/recetario/$usuarioId'),
        headers: headers,
      ),
    );
    verificar(response);
    return parsear(
      () => [
        for (final e in jsonDecode(response.body) as List<dynamic>)
          Map<String, dynamic>.from(e as Map),
      ],
    );
  }

  // ── Mascota ────────────────────────────────────────────
  static Future<Map<String, dynamic>> getMascota(int usuarioId) async {
    final headers = await getHeaders();
    final response = await enviar(
      () => cliente.get(
        Uri.parse('$baseUrl/mascota/$usuarioId'),
        headers: headers,
      ),
    );
    verificar(response);
    final data = parsear(
      () => jsonDecode(response.body) as Map<String, dynamic>,
    );
    // Único sitio por donde pasan todas las lecturas de la mascota: el widget
    // de Nori se entera aquí. No lanza ni espera.
    WidgetNori.alLeerMascota(data);
    nombreMascotaNotifier.value = _nombreONulo(data['nombre']);
    return data;
  }

  static Future<void> actualizarNombreMascota(
    int usuarioId,
    String nombre,
  ) async {
    final headers = await getHeaders();
    final response = await enviar(
      () => cliente.put(
        Uri.parse('$baseUrl/mascota/$usuarioId/nombre'),
        headers: headers,
        body: jsonEncode({'nombre': nombre}),
      ),
    );
    verificar(response);
    nombreMascotaNotifier.value = _nombreONulo(nombre);
  }

  /// Vacío, en blanco o que no es texto cuenta como «sin nombre».
  static String? _nombreONulo(Object? nombre) {
    if (nombre is! String || nombre.trim().isEmpty) return null;
    return nombre;
  }

  /// Qué fase de la mascota quiere ver el usuario. Sólo cambia la imagen: el
  /// servidor valida que esté desbloqueada y responde 400 si no lo está.
  static Future<void> elegirFaseMascota(int usuarioId, String fase) async {
    final headers = await getHeaders();
    final response = await enviar(
      () => cliente.put(
        Uri.parse('$baseUrl/mascota/$usuarioId/fase'),
        headers: headers,
        body: jsonEncode({'fase': fase}),
      ),
    );
    verificar(response);
  }

  static const String _googleServerClientId =
      '1086143132391-vprrrjr7s3u12q544flm2tclllj61ami.apps.googleusercontent.com';

  // google_sign_in 7 exige llamar a initialize una sola vez antes que a nada.
  // Se hace aqui, la primera vez que hace falta, para que ninguna app tenga
  // que acordarse de llamarlo al arrancar. Si falla, se olvida el intento y el
  // siguiente login lo repite.
  static Future<void>? _inicioGoogle;

  static Future<void> _asegurarGoogleIniciado() {
    return _inicioGoogle ??= GoogleSignIn.instance
        .initialize(serverClientId: _googleServerClientId)
        .catchError((Object e, StackTrace s) {
          _inicioGoogle = null;
          Error.throwWithStackTrace(e, s);
        });
  }

  /// Devuelve true si la cuenta se acaba de crear en este login (para
  /// disparar el mini-onboarding) y false si ya existía. Devuelve `null` si
  /// el flujo no se completa: quien llama no debe navegar, pero sí avisar
  /// —un fallo de configuración de Google llega con el mismo código que una
  /// cancelación del usuario, así que el silencio esconde errores reales.
  static Future<bool?> loginConGoogle() async {
    final idToken = await _idTokenDeGoogle();
    if (idToken == null) return null;

    final response = await enviar(
      () => cliente.post(
        Uri.parse('$baseUrl/usuarios/login-google'),
        headers: _cabecerasSinSesion,
        body: jsonEncode({'idToken': idToken}),
      ),
      timeout: timeoutAuth,
    );
    verificar(response);

    final data = parsear(
      () => jsonDecode(response.body) as Map<String, dynamic>,
    );
    await saveToken(data['token']);
    await saveUsuario(Usuario.fromJson(data));
    return data['esNuevo'] ?? false;
  }

  /// El `idToken` de Google, o `null` si el usuario cancela. Lo comparten
  /// [loginConGoogle] y [convertirInvitadoConGoogle].
  static Future<String?> _idTokenDeGoogle() async {
    await _asegurarGoogleIniciado();

    final GoogleSignInAccount account;
    try {
      account = await GoogleSignIn.instance.authenticate();
    } on GoogleSignInException catch (e) {
      if (e.code == GoogleSignInExceptionCode.canceled) return null;
      rethrow;
    }

    final String? idToken = account.authentication.idToken;
    // Google respondio, pero sin token utilizable: no es un fallo de red.
    if (idToken == null) {
      throw const ApiException(TipoErrorApi.respuestaInesperada);
    }
    return idToken;
  }

  /// Origen de la instalación (install referrer de Google Play). El backend
  /// se queda con el primero de cada usuario; repetirlo no cambia nada.
  /// Responde 204. Un texto vacío es válido: significa "sin campaña".
  static Future<void> registrarOrigen(int usuarioId, String referrer) async {
    final headers = await getHeaders();
    final response = await enviar(
      () => cliente.put(
        Uri.parse('$baseUrl/usuarios/$usuarioId/origen'),
        headers: headers,
        body: jsonEncode({'referrer': referrer}),
      ),
    );
    verificar(response, ok: const [204]);
  }

  /// «¿Cómo nos conociste?» (D-132): la opción, suelta. El backend guarda
  /// la opción, la app (cabecera `X-Norday-App`) y la fecha, sin el usuario;
  /// pide token solo para que no escriba cualquiera. Responde 204; un código
  /// fuera de la lista, 400.
  static Future<void> registrarComoNosConociste(String opcion) async {
    final headers = await getHeaders();
    final response = await enviar(
      () => cliente.post(
        Uri.parse('$baseUrl/como-nos-conociste'),
        headers: headers,
        body: jsonEncode({'opcion': opcion}),
      ),
    );
    verificar(response, ok: const [204]);
  }

  // ── Notificaciones ─────────────────────────────────────
  /// Registra el token de avisos de este dispositivo para esta app
  /// (`X-Norday-App`, ver [appId]). El backend guarda uno por usuario y app.
  static Future<void> actualizarFcmToken(int usuarioId, String fcmToken) async {
    final headers = await getHeaders();
    final response = await enviar(
      () => cliente.put(
        Uri.parse('$baseUrl/usuarios/$usuarioId/fcm-token'),
        headers: headers,
        body: jsonEncode({'fcmToken': fcmToken}),
      ),
    );
    verificar(response);
  }

  /// Quita el token de avisos de esta app (misma cabecera `X-Norday-App` que
  /// [actualizarFcmToken]) si sigue siendo [fcmToken]: si la cuenta ya tiene
  /// el de otro móvil, el backend no lo toca. Lo usa el cierre de sesión. El
  /// token va en el cuerpo, nunca en la URL.
  ///
  /// No pasa por [verificar]: un 401 aquí (el JWT ya había caducado) avisaría
  /// de sesión caducada justo cuando el usuario ha pedido salir.
  static Future<void> quitarFcmToken(int usuarioId, String fcmToken) async {
    final headers = await getHeaders();
    final response = await enviar(
      () => cliente.post(
        Uri.parse('$baseUrl/usuarios/$usuarioId/fcm-token/quitar'),
        headers: headers,
        body: jsonEncode({'fcmToken': fcmToken}),
      ),
    );
    if (response.statusCode == 204) return;
    throw ApiException(
      response.statusCode >= 500
          ? TipoErrorApi.servidor
          : TipoErrorApi.peticionInvalida,
      codigoEstado: response.statusCode,
      cuerpo: response.body,
    );
  }

  // ── Cuenta de invitado ─────────────────────────────────
  //
  // Ver docs/funcionamiento/cuenta-invitado.md.

  /// El `proveedorAuth` de una cuenta de invitado.
  static const String proveedorInvitado = 'INVITADO';

  static const _claveInvitadoSecreto = 'invitado_secreto';
  static const _claveInvitadoId = 'invitado_usuario_id';

  /// Si la sesión guardada es la de un invitado.
  static Future<bool> esInvitado() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('proveedorAuth') == proveedorInvitado;
  }

  /// El invitado de este móvil (secreto e id), o `null` si no hay.
  static Future<({String secreto, int usuarioId})?> _invitadoGuardado() async {
    try {
      final secreto = await _almacenSeguro.read(key: _claveInvitadoSecreto);
      final id = int.tryParse(
        await _almacenSeguro.read(key: _claveInvitadoId) ?? '',
      );
      if (secreto == null || secreto.isEmpty || id == null) return null;
      return (secreto: secreto, usuarioId: id);
    } catch (_) {
      return null;
    }
  }

  /// Si este móvil tiene guardado un invitado (secreto e id).
  static Future<bool> hayInvitadoGuardado() async =>
      await _invitadoGuardado() != null;

  static Future<void> _olvidarInvitado() async {
    try {
      await _almacenSeguro.delete(key: _claveInvitadoSecreto);
      await _almacenSeguro.delete(key: _claveInvitadoId);
    } catch (_) {
      // Almacén ilegible: no hay nada que olvidar.
    }
  }

  /// 32 bytes aleatorios en base64url sin `=`: 43 caracteres.
  static String _generarSecreto() {
    final azar = Random.secure();
    final bytes = List<int>.generate(32, (_) => azar.nextInt(256));
    return base64Url.encode(bytes).replaceAll('=', '');
  }

  static Future<http.Response> _postEntrarInvitado(
    ({String secreto, int usuarioId}) invitado,
  ) {
    return enviar(
      () => cliente.post(
        Uri.parse('$baseUrl/usuarios/invitado/entrar'),
        headers: _cabecerasSinSesion,
        body: jsonEncode({
          'usuarioId': invitado.usuarioId,
          'secreto': invitado.secreto,
        }),
      ),
      timeout: timeoutAuth,
    );
  }

  static Future<Usuario> _guardarSesionDeRespuesta(http.Response r) async {
    final usuario = parsear(
      () => Usuario.fromJson(jsonDecode(r.body) as Map<String, dynamic>),
    );
    await saveToken(usuario.token);
    await saveUsuario(usuario);
    return usuario;
  }

  /// Entra como invitado: vuelve a la cuenta de este móvil si la hay y, si
  /// no (o si el backend ya no la reconoce), crea una nueva. Sin red o con un
  /// 5xx lanza y no borra lo guardado.
  static Future<Usuario> entrarComoInvitado() async {
    final guardado = await _invitadoGuardado();
    if (guardado != null) {
      final r = await _postEntrarInvitado(guardado);
      if (r.statusCode == 200) return _guardarSesionDeRespuesta(r);
      if (r.statusCode != 401) verificar(r);
    }
    await _olvidarInvitado();

    final secreto = _generarSecreto();
    // Antes de llamar: si la respuesta se pierde, el secreto no se pierde.
    await _almacenSeguro.write(key: _claveInvitadoSecreto, value: secreto);
    final response = await enviar(
      () => cliente.post(
        Uri.parse('$baseUrl/usuarios/invitado'),
        headers: _cabecerasSinSesion,
        body: jsonEncode({'secreto': secreto}),
      ),
      timeout: timeoutAuth,
    );
    verificar(response, ok: const [201]);
    final usuario = await _guardarSesionDeRespuesta(response);
    await _almacenSeguro.write(
      key: _claveInvitadoId,
      value: usuario.usuarioId.toString(),
    );
    return usuario;
  }

  static Future<_ResultadoRenovar> _renovarInvitado() async {
    try {
      if (!await esInvitado()) return _ResultadoRenovar.rechazada;
      final guardado = await _invitadoGuardado();
      if (guardado == null) return _ResultadoRenovar.rechazada;
      final r = await _postEntrarInvitado(guardado);
      if (r.statusCode == 200) {
        await _guardarSesionDeRespuesta(r);
        return _ResultadoRenovar.renovada;
      }
      if (r.statusCode == 401) {
        await _olvidarInvitado();
        return _ResultadoRenovar.rechazada;
      }
      return _ResultadoRenovar.sinRed;
    } catch (_) {
      return _ResultadoRenovar.sinRed;
    }
  }

  /// Renueva el token de la sesión de un invitado con su secreto. `true` si
  /// salió bien; `false` si no (un 401 además olvida al invitado; sin red no
  /// se borra nada). Nunca lanza.
  static Future<bool> renovarSesionInvitado() async {
    try {
      return await _renovarInvitado() == _ResultadoRenovar.renovada;
    } catch (_) {
      return false;
    }
  }

  /// Convierte la cuenta de invitado en una de correo. Un 409 (correo ya con
  /// cuenta) o un 400 salen como [ApiException] sin tocar nada guardado.
  static Future<Usuario> convertirInvitado({
    String? nombre,
    required String email,
    required String contrasena,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final id = prefs.getInt('usuarioId');
    if (id == null) throw const ApiException(TipoErrorApi.noAutorizado);
    final headers = await getHeaders();
    final response = await enviar(
      () => cliente.post(
        Uri.parse('$baseUrl/usuarios/$id/convertir'),
        headers: headers,
        body: jsonEncode({
          'nombre': ?nombre,
          'email': email,
          'contrasena': contrasena,
        }),
      ),
      timeout: timeoutAuth,
    );
    return _terminarConversion(response);
  }

  /// Igual que [convertirInvitado], con Google. `null` si el usuario cancela.
  static Future<Usuario?> convertirInvitadoConGoogle() async {
    final idToken = await _idTokenDeGoogle();
    if (idToken == null) return null;
    final prefs = await SharedPreferences.getInstance();
    final id = prefs.getInt('usuarioId');
    if (id == null) throw const ApiException(TipoErrorApi.noAutorizado);
    final headers = await getHeaders();
    final response = await enviar(
      () => cliente.post(
        Uri.parse('$baseUrl/usuarios/$id/convertir-google'),
        headers: headers,
        body: jsonEncode({'idToken': idToken}),
      ),
      timeout: timeoutAuth,
    );
    return _terminarConversion(response);
  }

  /// Junta al invitado con una cuenta de correo que ya existe: lo hecho sin
  /// cuenta pasa a ella. `POST /usuarios/{id}/juntar`. Un 400 (credenciales
  /// que no valen) o un 409 (ya no es invitado) salen como [ApiException].
  static Future<Usuario> juntarInvitado({
    required String email,
    required String contrasena,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final id = prefs.getInt('usuarioId');
    if (id == null) throw const ApiException(TipoErrorApi.noAutorizado);
    final headers = await getHeaders();
    final response = await enviar(
      () => cliente.post(
        Uri.parse('$baseUrl/usuarios/$id/juntar'),
        headers: headers,
        body: jsonEncode({'email': email, 'contrasena': contrasena}),
      ),
      timeout: timeoutAuth,
    );
    return _terminarConversion(response);
  }

  /// Igual que [juntarInvitado], con Google. `null` si el usuario cancela.
  static Future<Usuario?> juntarInvitadoConGoogle() async {
    final idToken = await _idTokenDeGoogle();
    if (idToken == null) return null;
    final prefs = await SharedPreferences.getInstance();
    final id = prefs.getInt('usuarioId');
    if (id == null) throw const ApiException(TipoErrorApi.noAutorizado);
    final headers = await getHeaders();
    final response = await enviar(
      () => cliente.post(
        Uri.parse('$baseUrl/usuarios/$id/juntar-google'),
        headers: headers,
        body: jsonEncode({'idToken': idToken}),
      ),
      timeout: timeoutAuth,
    );
    return _terminarConversion(response);
  }

  static Future<Usuario> _terminarConversion(http.Response response) async {
    verificar(response);
    final usuario = await _guardarSesionDeRespuesta(response);
    await _olvidarInvitado();
    return usuario;
  }
}

enum _ResultadoRenovar { renovada, rechazada, sinRed }
