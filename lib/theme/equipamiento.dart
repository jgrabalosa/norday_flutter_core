import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../services/api_service_core.dart';
import 'casa_nori.dart';
import 'identidades_paleta.dart';
import 'prendas.dart';

/// Qué lleva puesto el usuario — tema, las prendas de Nori y lo de la
/// casa (fondos) — contra el backend.
///
/// La fuente de verdad es el inventario del servidor, no el dispositivo: el
/// usuario puede equipar desde otro móvil y al volver a este tiene que verlo.
/// Las únicas copias locales son la última identidad, las últimas prendas y la
/// última casa que el backend confirmó, por usuario, para no quedarse en
/// Profundidad ni con Nori sin vestir si la red falla al arrancar. Las prendas
/// y la casa tienen cada una su copia: nunca se mezclan.
///
/// El puente entre el catálogo local (`catalogoIdentidades`, que va por
/// código: 'TEMA_PROFUNDIDAD') y el backend (que va por `productoId`) es el
/// campo `codigo` del producto. Ningún identificador de la BD está cableado en
/// el cliente.
class Equipamiento {
  const Equipamiento._();

  /// Seam de test: de dónde sale el inventario. En producción, el backend.
  @visibleForTesting
  static Future<List<dynamic>> Function(int) obtenerInventario =
      ApiServiceCore.getInventarioProductos;

  /// Seam de test: espera antes de cada reintento tras un fallo de red.
  @visibleForTesting
  static Duration esperaReintento = const Duration(seconds: 15);

  /// Seam de test: equipar en el backend (temas y prendas). En
  /// producción, `equiparProducto`.
  @visibleForTesting
  static Future<List<String>> Function(int, int) equiparEnBackend =
      ApiServiceCore.equiparProducto;

  /// Seam de test: desequipar en el backend. En producción, `desequiparProducto`.
  @visibleForTesting
  static Future<void> Function(int, int) desequiparEnBackend =
      ApiServiceCore.desequiparProducto;

  @visibleForTesting
  static void reiniciarParaTest() {
    _reintento?.cancel();
    _reintento = null;
    obtenerInventario = ApiServiceCore.getInventarioProductos;
    esperaReintento = const Duration(seconds: 15);
    esperaAlArrancar = const Duration(seconds: 5);
    equiparEnBackend = ApiServiceCore.equiparProducto;
    desequiparEnBackend = ApiServiceCore.desequiparProducto;
  }

  /// Seam de test: lo que espera el splash al inventario cuando no hay copia.
  @visibleForTesting
  static Duration esperaAlArrancar = const Duration(seconds: 5);

  static const int _maxReintentos = 3;

  /// Sube con cada cambio hecho en este móvil y con cada carga. Una carga que
  /// salió antes de un cambio, o de que entrara otra cuenta, no pisa lo nuevo
  /// con lo que había.
  static int _cambios = 0;
  static Timer? _reintento;
  static String _clave(int usuarioId) => 'identidad_equipada_$usuarioId';
  static String _clavePrendas(int usuarioId) => 'prendas_equipadas_$usuarioId';
  static String _claveCasa(int usuarioId) => 'casa_equipada_$usuarioId';

  /// Llamar cuando hay sesión: tras el login y tras el splash con sesión ya
  /// guardada. No se puede llamar antes —en `main()` no hay ni usuarioId ni
  /// token—, así que hasta que responda se ve el tema por defecto.
  ///
  /// Una sola petición para los dos: son el mismo inventario.
  static Future<void> cargarDeUsuario(int usuarioId) async {
    _cambios++;
    final inventario = await obtenerInventario(usuarioId);
    await _aplicarYGuardar(usuarioId, inventario);
  }

  /// Igual que [cargarDeUsuario] pero sin propagar el fallo: al arrancar, no
  /// poder leer el inventario no es motivo para dejar al usuario fuera. Ante
  /// un fallo se aplica la última identidad que el backend confirmó en este
  /// dispositivo y se reintenta en segundo plano hasta 3 veces. El backend
  /// sigue mandando: cualquier respuesta suya sustituye a esa copia.
  ///
  /// Devuelve si el usuario POSEE alguna identidad, que es lo que decide si
  /// hay que enseñarle el onboarding de elección: `true` posee, `false` no
  /// posee, `null` no se pudo averiguar (falló el inventario). Quien llame
  /// debe tratar `null` como "no bloquear": un corte de red al arrancar no
  /// puede encerrar a nadie en el onboarding, y la red de seguridad del
  /// backend ya cubre el caso persistente.
  ///
  /// Se mira la POSESIÓN y no lo equipado a propósito: son lo mismo hoy
  /// (otorgar equipa), pero la pregunta real es si tiene identidad.
  static Future<bool?> cargarDeUsuarioSiSePuede(int usuarioId) async {
    _reintento?.cancel();
    _reintento = null;
    final antes = ++_cambios;
    try {
      final inventario = await obtenerInventario(usuarioId);
      if (antes == _cambios) await _aplicarYGuardar(usuarioId, inventario);
      return _poseeIdentidad(inventario);
    } catch (_) {
      // El aspecto nunca debe romper el arranque.
      await _aplicarCopiaLocal(usuarioId);
      _programarReintento(usuarioId, 1);
      return null;
    }
  }

  /// La de [cargarDeUsuarioSiSePuede] para el splash, sin esperar a la red
  /// (P8, D-157): con mala red eran 15 s de pantalla de arranque.
  ///
  /// Si este móvil ya sabe la identidad del usuario, la pone (con las prendas y
  /// la casa) y contesta `true` enseguida; el inventario se pide por detrás y,
  /// si en otro móvil se cambió algo, se repinta al llegar. Si no la sabe, hay
  /// que preguntar (de eso depende el onboarding), pero como mucho
  /// [esperaAlArrancar]; después, `null`: «no bloquear», y lo que llegue tarde
  /// se aplica igual.
  static Future<bool?> cargarAlArrancar(int usuarioId) async {
    if (await _hayCopiaDeIdentidad(usuarioId)) {
      await _aplicarCopiaLocal(usuarioId);
      unawaited(_cargarPorDetras(usuarioId));
      return true;
    }
    return cargarDeUsuarioSiSePuede(
      usuarioId,
    ).timeout(esperaAlArrancar, onTimeout: () => null);
  }

  static Future<bool> _hayCopiaDeIdentidad(int usuarioId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return catalogoIdentidades.containsKey(
        prefs.getString(_clave(usuarioId)),
      );
    } catch (_) {
      return false;
    }
  }

  static Future<void> _cargarPorDetras(int usuarioId) async {
    _reintento?.cancel();
    _reintento = null;
    final antes = ++_cambios;
    try {
      final inventario = await obtenerInventario(usuarioId);
      if (antes == _cambios) await _aplicarYGuardar(usuarioId, inventario);
    } catch (_) {
      if (antes == _cambios) _programarReintento(usuarioId, 1);
    }
  }

  /// Equipa un tema: lo dice el backend y, si acepta, se pinta y se guarda
  /// como copia local.
  ///
  /// Devuelve los logros que el backend haya otorgado por equiparlo.
  static Future<List<String>> equiparTema(
    int usuarioId,
    int productoId,
    String? codigo,
  ) async {
    final logros = await equiparEnBackend(usuarioId, productoId);
    _cambios++;
    aplicarIdentidadEquipada(codigo);
    await _guardarCopia(usuarioId, codigo);
    return logros;
  }

  /// La primera identidad, recién elegida: el backend ya la equipó al darla,
  /// así que aquí solo se pinta y se guarda la copia local, para que el
  /// siguiente arranque no tenga que preguntar por ella.
  static Future<void> recordarElegida(int usuarioId, String codigo) async {
    _cambios++;
    aplicarIdentidadEquipada(codigo);
    await _guardarCopia(usuarioId, codigo);
  }

  /// Pone una prenda en su sitio (Nori vestida, N-7): lo dice el backend y,
  /// si acepta, se pinta y se guarda como copia local. Otra prenda en el mismo
  /// sitio la sustituye, como hace el backend (una equipada por categoría).
  ///
  /// Si el backend falla, el error sube y no cambia nada. Un [sitio] que no
  /// está en [sitiosPrenda] se rechaza sin llamar al backend.
  ///
  /// Devuelve los logros que el backend haya otorgado por equiparla.
  static Future<List<String>> equiparPrenda(
    int usuarioId,
    int productoId,
    String codigo,
    String sitio,
  ) async {
    _comprobarSitio(sitio, sitiosPrenda);
    final logros = await equiparEnBackend(usuarioId, productoId);
    _cambios++;
    final prendas = {...prendasEquipadasNotifier.value, sitio: codigo};
    aplicarPrendasEquipadas(prendas);
    await _guardarPrendas(usuarioId, prendas);
    return logros;
  }

  /// Quita la prenda de un sitio (Nori vestida, N-7): lo dice el backend y,
  /// si acepta, se deja de pintar y se guarda la copia local.
  static Future<void> desequiparPrenda(
    int usuarioId,
    int productoId,
    String sitio,
  ) async {
    _comprobarSitio(sitio, sitiosPrenda);
    await desequiparEnBackend(usuarioId, productoId);
    _cambios++;
    final prendas = {...prendasEquipadasNotifier.value}..remove(sitio);
    aplicarPrendasEquipadas(prendas);
    await _guardarPrendas(usuarioId, prendas);
  }

  /// Pone un fondo (u otro sitio de la casa) de Nori: lo dice el backend y, si
  /// acepta, se pinta y se guarda como copia local. Otro en el mismo sitio lo
  /// sustituye. Igual que [equiparPrenda], pero con los sitios de la casa: una
  /// prenda nunca va a la casa ni al revés.
  ///
  /// Un [sitio] que no está en [casillasCasa] se rechaza sin llamar al backend.
  ///
  /// Devuelve los logros que el backend haya otorgado por equiparlo.
  static Future<List<String>> equiparCasa(
    int usuarioId,
    int productoId,
    String codigo,
    String sitio,
  ) async {
    _comprobarSitio(sitio, casillasCasa);
    final logros = await equiparEnBackend(usuarioId, productoId);
    _cambios++;
    final casa = {...casaEquipadaNotifier.value, sitio: codigo};
    aplicarCasaEquipada(casa);
    await _guardarCasa(usuarioId, casa);
    return logros;
  }

  /// Quita lo puesto en un sitio de la casa: lo dice el backend y, si acepta,
  /// se deja de pintar y se guarda la copia local.
  static Future<void> desequiparCasa(
    int usuarioId,
    int productoId,
    String sitio,
  ) async {
    _comprobarSitio(sitio, casillasCasa);
    await desequiparEnBackend(usuarioId, productoId);
    _cambios++;
    final casa = {...casaEquipadaNotifier.value}..remove(sitio);
    aplicarCasaEquipada(casa);
    await _guardarCasa(usuarioId, casa);
  }

  /// Quita varias piezas de la casa de una vez (T-176: la mesilla y el
  /// despertador que iba encima): cada una se lo dice al backend por orden y,
  /// al final, la casa se actualiza y se guarda UNA vez. [piezas] es sitio →
  /// productoId. Si el backend rechaza una, lo ya quitado se aplica igual y el
  /// error se relanza.
  static Future<void> desequiparCasaVarios(
    int usuarioId,
    Map<String, int> piezas,
  ) async {
    for (final sitio in piezas.keys) {
      _comprobarSitio(sitio, casillasCasa);
    }
    final quitadas = <String>[];
    try {
      for (final e in piezas.entries) {
        await desequiparEnBackend(usuarioId, e.value);
        _cambios++;
        quitadas.add(e.key);
      }
    } finally {
      if (quitadas.isNotEmpty) {
        final casa = {...casaEquipadaNotifier.value}
          ..removeWhere((sitio, _) => quitadas.contains(sitio));
        aplicarCasaEquipada(casa);
        await _guardarCasa(usuarioId, casa);
      }
    }
  }

  static void _comprobarSitio(String sitio, List<String> validos) {
    if (!validos.contains(sitio)) {
      throw ArgumentError.value(sitio, 'sitio', 'no es un sitio válido aquí');
    }
  }

  /// Aplica lo que el backend dice del inventario y guarda la identidad como
  /// copia local. Aplicar va primero: el guardado no puede retrasar el pintado.
  static Future<void> _aplicarYGuardar(
    int usuarioId,
    List<dynamic> inventario,
  ) async {
    final equipados = _codigosEquipados(inventario);
    aplicarIdentidadEquipada(
      equipados.where(catalogoIdentidades.containsKey).firstOrNull,
    );
    final prendas = _prendasEquipadas(inventario);
    aplicarPrendasEquipadas(prendas);
    final casa = _casaEquipada(inventario);
    aplicarCasaEquipada(casa);
    await _guardarCopia(
      usuarioId,
      equipados.where(catalogoIdentidades.containsKey).firstOrNull,
    );
    await _guardarPrendas(usuarioId, prendas);
    await _guardarCasa(usuarioId, casa);
  }

  /// Guarda las prendas puestas como copia local, o la quita si no hay. Igual
  /// que con la identidad, un fallo de prefs nunca rompe nada.
  static Future<void> _guardarPrendas(
    int usuarioId,
    Map<String, String> prendas,
  ) => _guardarMapa(_clavePrendas(usuarioId), prendas);

  static Future<void> _guardarCasa(int usuarioId, Map<String, String> casa) =>
      _guardarMapa(_claveCasa(usuarioId), casa);

  /// Guarda un mapa sitio → código como copia local, o la quita si está
  /// vacío. Sin copia local, lo que se pierde es el aspecto sin red.
  static Future<void> _guardarMapa(
    String clave,
    Map<String, String> mapa,
  ) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      if (mapa.isEmpty) {
        await prefs.remove(clave);
      } else {
        await prefs.setString(clave, jsonEncode(mapa));
      }
    } catch (_) {
      // Sin copia local, sin red Nori sale sin lo puesto hasta que vuelva.
    }
  }

  /// Lee la copia local de un mapa sitio → código, solo con los [sitios] que
  /// se le pasan. Sin copia (o corrupta) devuelve vacío.
  static Future<Map<String, String>> _leerMapa(
    String clave,
    List<String> sitios,
  ) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final texto = prefs.getString(clave);
      final copia = texto == null ? null : jsonDecode(texto);
      if (copia is Map) {
        return {
          for (final sitio in sitios)
            if (copia[sitio] is String) sitio: copia[sitio] as String,
        };
      }
    } catch (_) {
      // Copia ilegible: se trata como si no hubiera.
    }
    return const {};
  }

  /// Aplica la copia local de las prendas del usuario. A diferencia de la
  /// identidad, sin copia (o con una corrupta) Nori se queda sin prendas: lo
  /// que hubiera puesto podría ser de otra cuenta del mismo móvil.
  static Future<void> _aplicarCopiaPrendas(int usuarioId) async {
    aplicarPrendasEquipadas(
      await _leerMapa(_clavePrendas(usuarioId), sitiosPrenda),
    );
  }

  /// Igual que las prendas: sin copia de la casa, la casa queda vacía (la
  /// noche de serie), que es lo que se ve sin red.
  static Future<void> _aplicarCopiaCasa(int usuarioId) async {
    aplicarCasaEquipada(await _leerMapa(_claveCasa(usuarioId), casillasCasa));
  }

  /// Guarda el código de identidad equipada o quita la copia si no hay. Un
  /// fallo de prefs nunca rompe la carga: sólo se pierde la copia.
  static Future<void> _guardarCopia(int usuarioId, String? codigo) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      if (codigo != null && catalogoIdentidades.containsKey(codigo)) {
        await prefs.setString(_clave(usuarioId), codigo);
      } else {
        await prefs.remove(_clave(usuarioId));
      }
    } catch (_) {
      // Sin copia local, el peor caso es quedarse en Profundidad al caer la red.
    }
  }

  /// Aplica la copia local del usuario si su código sigue en el catálogo. Una
  /// copia de otro usuario o un código retirado no se aplica.
  static Future<void> _aplicarCopiaLocal(int usuarioId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final codigo = prefs.getString(_clave(usuarioId));
      if (codigo != null && catalogoIdentidades.containsKey(codigo)) {
        aplicarIdentidadEquipada(codigo);
      }
    } catch (_) {
      // Sin copia no hay nada que aplicar: se queda como estaba.
    }
    await _aplicarCopiaPrendas(usuarioId);
    await _aplicarCopiaCasa(usuarioId);
  }

  /// Reintenta la carga en segundo plano hasta [_maxReintentos] veces. Cada
  /// fallo programa el siguiente; un éxito no deja nada pendiente.
  static void _programarReintento(int usuarioId, int intento) {
    if (intento > _maxReintentos) return;
    _reintento = Timer(esperaReintento, () async {
      final antes = _cambios;
      try {
        final inventario = await obtenerInventario(usuarioId);
        if (antes == _cambios) await _aplicarYGuardar(usuarioId, inventario);
        _reintento = null;
      } catch (_) {
        _programarReintento(usuarioId, intento + 1);
      }
    });
  }

  /// Códigos de todo lo que el usuario lleva puesto.
  ///
  /// El inventario llega como lista de `{producto: {...}, equipado: bool}`;
  /// se lee defensivamente porque un campo que falte es "no equipado", no un
  /// crash.
  static List<String> _codigosEquipados(List<dynamic> inventario) {
    final codigos = <String>[];
    for (final up in inventario) {
      if (up['equipado'] != true) continue;
      final codigo = up['producto']?['codigo'];
      if (codigo is String) codigos.add(codigo);
    }
    return codigos;
  }

  /// Prendas puestas según el inventario: sitio → código. Solo cuentan los
  /// sitios de [sitiosPrenda].
  static Map<String, String> _prendasEquipadas(List<dynamic> inventario) =>
      _equipadosPorSitio(inventario, sitiosPrenda);

  /// Lo puesto en la casa según el inventario: sitio → código. Solo cuentan
  /// los sitios de [casillasCasa]; una prenda nunca entra aquí.
  static Map<String, String> _casaEquipada(List<dynamic> inventario) =>
      _equipadosPorSitio(inventario, casillasCasa);

  /// Lo equipado por sitio, de entre [sitios]. El sitio es la `categoria` del
  /// producto; lo que no es de [sitios] (temas, un backend antiguo
  /// sin `categoria`) no cuenta. Si un sitio tiene dos equipadas, que no
  /// debería (N-5), gana la de `usuarioProductoId` más alto, la misma que deja
  /// la limpieza de N-5.
  static Map<String, String> _equipadosPorSitio(
    List<dynamic> inventario,
    List<String> sitios,
  ) {
    final puestos = <String, String>{};
    final ids = <String, int>{};
    for (final up in inventario) {
      if (up is! Map || up['equipado'] != true) continue;
      final producto = up['producto'];
      if (producto is! Map) continue;
      final sitio = producto['categoria'];
      final codigo = producto['codigo'];
      if (sitio is! String || codigo is! String) continue;
      if (!sitios.contains(sitio)) continue;
      final id = up['usuarioProductoId'];
      final idNum = id is int ? id : -1;
      if ((ids[sitio] ?? -2) >= idNum) continue;
      puestos[sitio] = codigo;
      ids[sitio] = idNum;
    }
    return puestos;
  }

  /// Posee identidad si alguno de los productos del inventario tiene un
  /// código que esté en el catálogo local de identidades, esté equipado o no.
  static bool _poseeIdentidad(List<dynamic> inventario) {
    for (final up in inventario) {
      final codigo = up['producto']?['codigo'];
      if (codigo is String && catalogoIdentidades.containsKey(codigo)) {
        return true;
      }
    }
    return false;
  }
}
