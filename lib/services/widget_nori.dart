import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:home_widget/home_widget.dart';
import 'package:path_provider/path_provider.dart';

import '../l10n/norday_core_localizations.dart';
import '../models/manifiesto_arte.dart';
import '../theme/capas_nori.dart';
import '../theme/casa_nori.dart';
import '../theme/exterior_cuarto.dart';
import '../theme/identidades_paleta.dart';
import '../theme/mascota_assets.dart';
import '../theme/prendas.dart';
import '../theme/progreso_dia.dart';
import 'idioma_service.dart';
import 'manifiesto_compartido.dart';
import 'cuarto_widget_nori.dart';
import 'retrato_widget_nori.dart';

/// Los tres tamaños del widget de Nori en la pantalla de inicio.
enum TamanoWidgetNori {
  /// 2×1: Nori y cuántos lleva hoy.
  pequeno,

  /// 2×2: Nori grande y el anillo del día.
  mediano,

  /// 4×2: la lista de hoy, tocable desde fuera de la app.
  grande,
}

/// Los datos que el widget nativo de Nori lee sin abrir la app (T-008).
///
/// El widget no calcula nada —ni el ánimo, ni la frase, ni el color—: lee lo
/// que este servicio deja con `home_widget`, y por eso su Nori es siempre la
/// de la app. El contrato de claves está en
/// `docs/funcionamiento/widget-nori.md`.
///
/// No hace nada hasta que la app llama a [iniciar] (con el nombre del
/// proveedor del widget): `conocimiento_app_mobile` no lo llama nunca y no se
/// entera de que existe. Es estático, como `NotificacionesService`.
///
/// **Nunca lanza.** Cualquier fallo —en `flutter test` no hay plataforma
/// nativa— se traga y se escribe con `debugPrint`: el widget es un extra y no
/// puede tumbar la app ni el cierre de sesión.
class WidgetNori {
  WidgetNori._();

  // ── Claves del contrato ─────────────────────────────────

  static const String claveSesion = 'nori_sesion';
  static const String claveFecha = 'nori_fecha';
  static const String claveFase = 'nori_fase';
  static const String claveNombre = 'nori_nombre';
  static const String claveAnimo = 'nori_animo';
  static const String claveAnimosSiguientes = 'nori_animos_siguientes';
  static const String claveHechos = 'nori_hechos';
  static const String claveTotal = 'nori_total';
  static const String claveAvance = 'nori_avance';
  static const String claveProgresoFecha = 'nori_progreso_fecha';
  static const String claveIdentidad = 'nori_identidad';

  /// La fase con la que se dibujaron los `nori_imagen_<ánimo>`.
  static const String claveImagenFase = 'nori_imagen_fase';

  /// Ruta absoluta del PNG del cuarto (sin techo y sin Nori).
  static const String claveImagenCuarto = 'nori_imagen_cuarto';

  /// JSON con los hábitos de hoy (como mucho [maxHabitosHoy]).
  static const String claveHabitosHoy = 'nori_habitos_hoy';

  /// Cuántos hábitos se dejan en [claveHabitosHoy]: el widget 4×2 se
  /// desplaza, así que caben hasta 20.
  static const int maxHabitosHoy = 20;

  /// Los cuatro ánimos del backend: de cada uno hay un dibujo y una frase.
  static const List<String> _animos = [
    'dormida',
    'feliz',
    'exultante',
    'triste',
  ];

  static const List<String> _clavesColor = [
    'nori_color_fondo',
    'nori_color_superficie',
    'nori_color_acento',
    'nori_color_texto',
    'nori_color_texto_suave',
    'nori_color_exito',
    'nori_color_tinta_exito',
  ];

  static const List<String> _clavesTexto = [
    'nori_frase_dormida',
    'nori_frase_feliz',
    'nori_frase_exultante',
    'nori_frase_triste',
    'nori_frase_huevo',
    'nori_texto_empieza',
    'nori_texto_sin_sesion',
    'nori_texto_todo_hecho',
    'nori_texto_progreso',
    'nori_texto_progreso_corto',
    'nori_texto_accesible',
  ];

  /// Todas las claves del contrato: lo que se borra al cerrar sesión.
  static final List<String> todasLasClaves = [
    claveSesion,
    claveFecha,
    claveFase,
    claveNombre,
    claveAnimo,
    claveAnimosSiguientes,
    for (final a in _animos) 'nori_asset_$a',
    for (final a in _animos) 'nori_imagen_$a',
    claveImagenFase,
    claveImagenCuarto,
    claveHabitosHoy,
    claveHechos,
    claveTotal,
    claveAvance,
    claveProgresoFecha,
    claveIdentidad,
    ..._clavesColor,
    ..._clavesTexto,
  ];

  // ── Seams de test ───────────────────────────────────────

  /// Guarda una clave en el almacén del widget. Con `null` la borra.
  @visibleForTesting
  static Future<void> Function(String clave, Object? valor) guardarClave =
      _guardarReal;

  /// Pide al sistema que repinte el widget con ese nombre de proveedor.
  @visibleForTesting
  static Future<void> Function(String nombreAndroid) repintar = _repintarReal;

  /// El día de hoy, para decidir qué progreso cuenta.
  @visibleForTesting
  static DateTime Function() ahora = DateTime.now;

  /// Si el sistema deja anclar un widget desde la app (solo Android).
  @visibleForTesting
  static Future<bool> Function() sistemaPermiteAnclar = _permiteAnclarReal;

  /// Pide al sistema anclar el widget del receptor [nombreAndroid].
  @visibleForTesting
  static Future<void> Function(String nombreAndroid) pedirAnclar =
      _pedirAnclarReal;

  /// Los nombres de clase de los receptores puestos en la pantalla de inicio.
  @visibleForTesting
  static Future<List<String>> Function() clasesInstaladas = _clasesReales;

  /// Si la plataforma es Android; sustituible en tests.
  @visibleForTesting
  static bool Function() esAndroid = _esAndroidReal;

  /// Compone los cuatro PNG del retrato (ver [RetratoWidgetNori.componer]).
  /// Lanza si falla.
  @visibleForTesting
  static Future<RetratosComponidos> Function({
    required String fase,
    required Map<String, String> puestas,
    required ManifiestoArte manifiesto,
  })
  componerRetratos = _componerReal;

  /// Compone el PNG del cuarto (ver [CuartoWidgetNori.componer]). Lanza si
  /// falla.
  @visibleForTesting
  static Future<CuartoComponido> Function({
    required Map<String, String> casa,
    required ManifiestoArte manifiesto,
    required EstadoExterior exterior,
  })
  componerCuarto = _componerCuartoReal;

  /// La carpeta donde se guardan los PNG (`widget_nori`).
  @visibleForTesting
  static Future<Directory> Function() carpetaRetratos = _carpetaReal;

  @visibleForTesting
  static void reiniciarParaTest() {
    _detener();
    guardarClave = _guardarReal;
    repintar = _repintarReal;
    sistemaPermiteAnclar = _permiteAnclarReal;
    pedirAnclar = _pedirAnclarReal;
    clasesInstaladas = _clasesReales;
    esAndroid = _esAndroidReal;
    ahora = DateTime.now;
    componerRetratos = _componerReal;
    componerCuarto = _componerCuartoReal;
    carpetaRetratos = _carpetaReal;
    _fase = null;
    _firma = null;
    _firmaCuarto = null;
    _rutaCuarto = null;
    _cola = Future<void>.value();
  }

  /// Lo que queda por escribir. Los tests lo esperan.
  @visibleForTesting
  static Future<void> get pendiente => _cola;

  // ── Estado ──────────────────────────────────────────────

  /// Los receptores del widget (uno por tamaño); el primero es el principal.
  static List<String> _nombres = const [];

  /// El receptor de cada tamaño, si la app lo pasó a [iniciar].
  static Map<TamanoWidgetNori, String> _porTamano = const {};

  /// Los tamaños que la app ofrece (vacío si no pasó `receptoresPorTamano`).
  static List<TamanoWidgetNori> get tamanosDisponibles => [
    for (final t in TamanoWidgetNori.values)
      if (_porTamano.containsKey(t)) t,
  ];

  /// La ruta del PNG del cuarto compuesto que se guardó para el widget, o
  /// `null` si no hay (sin sesión, sin componer o falló).
  static String? get rutaCuartoCompuesto => _rutaCuarto;
  static String? _rutaCuarto;

  /// La fase de la última lectura de la mascota, para dibujar el retrato.
  static String? _fase;

  /// La firma de lo último dibujado (fase, prendas puestas y rutas pintadas).
  static String? _firma;

  /// La firma de lo último dibujado del cuarto (lo puesto, exterior y rutas).
  static String? _firmaCuarto;
  static Future<void> _cola = Future<void>.value();

  /// Si la app ya ha llamado a [iniciar].
  static bool get iniciado => _nombres.isNotEmpty;

  /// El receptor principal (con el que se ancla y se busca el widget).
  static String? get _nombreAndroid => _nombres.isEmpty ? null : _nombres.first;

  /// Arranca el servicio: desde aquí escucha el progreso, la identidad y el
  /// idioma, y recibe las lecturas de la mascota. [nombreAndroid] es el nombre
  /// del receptor del widget, el que se pasa a `updateWidget`: puede ser el
  /// nombre de la clase (`home_widget` le antepone el `applicationId`) o su
  /// nombre completo con el paquete (si lleva algún punto, se usa tal cual).
  /// **Las apps con flavors que cambian el `applicationId` tienen que pasar el
  /// nombre completo**: si no, buscaría la clase en el paquete del flavor.
  ///
  /// Escribe ya la identidad y los textos del idioma actual, que no dependen
  /// de la sesión: así el widget puede pintarse, con su «Inicia sesión», antes
  /// del primer login. Llamarlo otra vez no duplica las escuchas.
  ///
  /// Con [nombresAndroid] (varios receptores: un widget por tamaño) manda sobre
  /// [nombreAndroid] y cada repintado avisa a todos; anclar y [tieneWidget]
  /// usan el primero. Hace falta uno de los dos.
  ///
  /// Con [receptoresPorTamano] (qué receptor es el 2×1, el 2×2 y el 4×2) los
  /// receptores que se repintan son sus valores (en el orden de
  /// [nombresAndroid] si también llega, y si no mediano, pequeño, grande) y la
  /// hoja puede ofrecer cada tamaño: ver [tamanosDisponibles], [anclar] y
  /// [tamanosPuestos]. Sin él, todo como siempre.
  static void iniciar({
    String? nombreAndroid,
    List<String>? nombresAndroid,
    Map<TamanoWidgetNori, String>? receptoresPorTamano,
  }) {
    try {
      _detener();
      final porTamano =
          (receptoresPorTamano == null || receptoresPorTamano.isEmpty)
          ? const <TamanoWidgetNori, String>{}
          : Map<TamanoWidgetNori, String>.of(receptoresPorTamano);
      final List<String> nombres;
      if (porTamano.isNotEmpty) {
        final valores = <String>[
          for (final t in const [
            TamanoWidgetNori.mediano,
            TamanoWidgetNori.pequeno,
            TamanoWidgetNori.grande,
          ])
            ?porTamano[t],
        ];
        final dadosEnOrden = <String>[
          for (final n in nombresAndroid ?? const <String>[])
            if (valores.contains(n)) n,
        ];
        nombres = <String>{...dadosEnOrden, ...valores}.toList();
      } else {
        nombres = (nombresAndroid != null && nombresAndroid.isNotEmpty)
            ? List<String>.of(nombresAndroid)
            : <String>[?nombreAndroid];
      }
      if (nombres.isEmpty) return;
      _nombres = nombres;
      _porTamano = porTamano;
      casaEquipadaNotifier.addListener(_alCambiarCuarto);
      manifiestoArteNotifier.addListener(_alCambiarCuarto);
      progresoDiaNotifier.addListener(_alCambiarProgreso);
      identidadEquipadaNotifier.addListener(_alCambiarIdentidad);
      IdiomaService.localeNotifier.addListener(_alCambiarIdioma);
      prendasEquipadasNotifier.addListener(_alCambiarRetrato);
      manifiestoArteNotifier.addListener(_alCambiarRetrato);
      _encolar(() => _guardar({..._datosIdentidad(), ..._datosTextos()}));
    } catch (e) {
      debugPrint('WidgetNori.iniciar: $e');
    }
  }

  static void _detener() {
    progresoDiaNotifier.removeListener(_alCambiarProgreso);
    identidadEquipadaNotifier.removeListener(_alCambiarIdentidad);
    IdiomaService.localeNotifier.removeListener(_alCambiarIdioma);
    prendasEquipadasNotifier.removeListener(_alCambiarRetrato);
    manifiestoArteNotifier.removeListener(_alCambiarRetrato);
    casaEquipadaNotifier.removeListener(_alCambiarCuarto);
    manifiestoArteNotifier.removeListener(_alCambiarCuarto);
    _nombres = const [];
    _porTamano = const {};
  }

  /// Lo llama `ApiServiceCore.getMascota` con cada lectura correcta.
  static void alLeerMascota(Map<String, dynamic> data) {
    if (!iniciado) return;
    try {
      final datos = _datosMascota(data);
      _fase = datos[claveFase] as String;
      _encolar(() async {
        // Una sola escritura y un solo repintado: los datos y, si toca, el
        // retrato.
        final retrato = await _datosRetrato();
        final cuarto = await _datosCuarto();
        await _guardar({...datos, ...?retrato, ...?cuarto});
      });
    } catch (e) {
      debugPrint('WidgetNori.alLeerMascota: $e');
    }
  }

  /// Lo llama `ApiServiceCore._limpiarSesionLocal`: borra todo lo del widget y
  /// deja [claveSesion] en `false`.
  static Future<void> alCerrarSesion() async {
    if (!iniciado) return;
    _fase = null;
    _firma = null;
    _firmaCuarto = null;
    _rutaCuarto = null;
    try {
      await _encolar(
        () => _guardar({
          for (final c in todasLasClaves) c: null,
          claveSesion: false,
        }),
      );
    } catch (e) {
      debugPrint('WidgetNori.alCerrarSesion: $e');
    }
    try {
      final carpeta = await carpetaRetratos();
      if (await carpeta.exists()) await carpeta.delete(recursive: true);
    } catch (e) {
      debugPrint('WidgetNori.alCerrarSesion (retratos): $e');
    }
  }

  // ── El retrato de Nori ──────────────────────────────────

  /// Cambian las prendas puestas o el manifiesto: vuelve a dibujar si hace
  /// falta (ya hay fase, es decir, sesión).
  static void _alCambiarRetrato() {
    try {
      if (_fase == null) return;
      _encolar(() async {
        final retrato = await _datosRetrato();
        if (retrato != null) await _guardar(retrato);
      });
    } catch (e) {
      debugPrint('WidgetNori retrato: $e');
    }
  }

  // ── El cuarto del widget ────────────────────────────────

  /// Cambia lo puesto en la casa o el manifiesto: vuelve a dibujar el cuarto
  /// si hace falta (ya hay fase, es decir, sesión).
  static void _alCambiarCuarto() {
    try {
      if (_fase == null) return;
      _encolar(() async {
        final cuarto = await _datosCuarto();
        if (cuarto != null) await _guardar(cuarto);
      });
    } catch (e) {
      debugPrint('WidgetNori cuarto: $e');
    }
  }

  /// La clave del cuarto, o `null` si no hay nada que hacer (sin sesión o misma
  /// firma). Si componer falla, la clave con `null`: el widget usa su fondo.
  /// Nunca lanza.
  static Future<Map<String, Object?>?> _datosCuarto() async {
    if (_fase == null) return null;
    try {
      final casa = Map<String, String>.of(casaEquipadaNotifier.value);
      final manifiesto = manifiestoArteNotifier.value;
      final exterior = estadoExterior(ahora());
      final tocan = CuartoWidgetNori.rutasDe(casa, manifiesto);
      if (_firmaCuartoDe(casa, exterior, tocan) == _firmaCuarto) return null;
      final r = await componerCuarto(
        casa: casa,
        manifiesto: manifiesto,
        exterior: exterior,
      );
      _firmaCuarto = _firmaCuartoDe(casa, exterior, r.pintadas);
      _rutaCuarto = r.ruta;
      return {claveImagenCuarto: r.ruta};
    } catch (e) {
      debugPrint('WidgetNori cuarto: $e');
      _firmaCuarto = null;
      _rutaCuarto = null;
      return {claveImagenCuarto: null};
    }
  }

  static String _firmaCuartoDe(
    Map<String, String> casa,
    EstadoExterior exterior,
    Iterable<String> rutas,
  ) => '${exterior.name}|${_firmaDe('', casa, rutas)}';

  static Future<CuartoComponido> _componerCuartoReal({
    required Map<String, String> casa,
    required ManifiestoArte manifiesto,
    required EstadoExterior exterior,
  }) async {
    return CuartoWidgetNori.componer(
      casa: casa,
      manifiesto: manifiesto,
      exterior: exterior,
      carpeta: await carpetaRetratos(),
    );
  }

  /// Las claves del retrato, o `null` si no hay nada que hacer (sin fase o
  /// misma firma que lo último dibujado). Si componer falla, las cinco claves
  /// con `null`: el widget vuelve a `nori_asset_*`. Nunca lanza.
  static Future<Map<String, Object?>?> _datosRetrato() async {
    final fase = _fase;
    if (fase == null) return null;
    try {
      final puestas = Map<String, String>.of(prendasEquipadasNotifier.value);
      final manifiesto = manifiestoArteNotifier.value;
      // Lo que tocaría pintar: si la última vez todo se pintó y no cambió
      // nada, no hay nada que hacer. Una prenda que faltó cambia la firma.
      final tocan = <String>{
        for (final a in _animos)
          for (final c in capasNori(
            fase: fase,
            estado: a,
            puestas: puestas,
            manifiesto: manifiesto,
          ).prendas)
            c.ruta,
      };
      if (_firmaDe(fase, puestas, tocan) == _firma) return null;
      final r = await componerRetratos(
        fase: fase,
        puestas: puestas,
        manifiesto: manifiesto,
      );
      if (_animos.any((a) => r.rutas[a] == null)) {
        throw StateError('faltan caras');
      }
      _firma = _firmaDe(fase, puestas, r.pintadas);
      return {
        for (final a in _animos) 'nori_imagen_$a': r.rutas[a],
        claveImagenFase: fase,
      };
    } catch (e) {
      debugPrint('WidgetNori retrato: $e');
      _firma = null;
      return _clavesRetrato();
    }
  }

  static Map<String, Object?> _clavesRetrato() => {
    for (final a in _animos) 'nori_imagen_$a': null,
    claveImagenFase: null,
  };

  static String _firmaDe(
    String fase,
    Map<String, String> puestas,
    Iterable<String> rutas,
  ) {
    final p = puestas.entries.map((e) => '${e.key}=${e.value}').toList()
      ..sort();
    final r = rutas.toList()..sort();
    return '$fase|${p.join(',')}|${r.join(',')}';
  }

  static Future<RetratosComponidos> _componerReal({
    required String fase,
    required Map<String, String> puestas,
    required ManifiestoArte manifiesto,
  }) async {
    return RetratoWidgetNori.componer(
      fase: fase,
      puestas: puestas,
      manifiesto: manifiesto,
      carpeta: await carpetaRetratos(),
    );
  }

  static Future<Directory> _carpetaReal() async {
    final base = await getApplicationSupportDirectory();
    return Directory('${base.path}/widget_nori');
  }

  // ── Escuchas ────────────────────────────────────────────

  static void _alCambiarProgreso() {
    try {
      final datos = _datosProgreso(progresoDiaNotifier.value);
      if (datos == null) return; // otro día de la tira: no cuenta
      _encolar(() => _guardar(datos));
    } catch (e) {
      debugPrint('WidgetNori progreso: $e');
    }
  }

  static void _alCambiarIdentidad() {
    try {
      _encolar(() => _guardar(_datosIdentidad()));
    } catch (e) {
      debugPrint('WidgetNori identidad: $e');
    }
  }

  static void _alCambiarIdioma() {
    try {
      _encolar(() => _guardar(_datosTextos()));
    } catch (e) {
      debugPrint('WidgetNori idioma: $e');
    }
  }

  // ── Qué se guarda ───────────────────────────────────────

  static Map<String, Object?> _datosMascota(Map<String, dynamic> data) {
    final fase = data['fase'] is String ? data['fase'] as String : 'HUEVO';
    // Sin ánimo, el mismo respaldo que `assetMascota`: nunca dar por hecho que
    // Nori está contenta.
    final animo = animoDeMascota(data) ?? 'triste';
    final nombre = data['nombre'];
    final siguientes = data['animosSiguientes'];
    return {
      claveSesion: true,
      claveFecha: _fecha(ahora()),
      claveFase: fase,
      claveNombre: nombre is String ? nombre : '',
      claveAnimo: animo,
      claveAnimosSiguientes: siguientes == null ? '[]' : jsonEncode(siguientes),
      for (final a in _animos)
        'nori_asset_$a': assetMascota(fase: fase, estado: a),
    };
  }

  /// El progreso de hoy, o `null` si [p] es de otro día o no hay día.
  static Map<String, Object?>? _datosProgreso(ProgresoDia p) {
    final f = p.fecha;
    if (f == null || _fecha(f) != _fecha(ahora())) return null;
    return {
      claveHechos: p.hechos,
      claveTotal: p.total,
      claveAvance: p.avance,
      claveProgresoFecha: _fecha(f),
      claveHabitosHoy: jsonEncode([
        for (final h in p.habitos.take(maxHabitosHoy))
          {
            'n': h.nombre,
            'h': h.hecho,
            if (h.id != null) 'i': h.id,
            't': h.tocable,
            if (h.completados != null) 'c': h.completados,
            if (h.meta != null) 'm': h.meta,
          },
      ]),
    };
  }

  /// Los colores que la app usa para esos papeles: `bg` el fondo de pantalla,
  /// `surface` las tarjetas, `primary` el acento, `text` y `textMuted` la
  /// letra principal y la secundaria; `success` es lo hecho y `tintaExito` lo
  /// que va encima de ello.
  static Map<String, Object?> _datosIdentidad() {
    final id = identidadEquipadaNotifier.value;
    final t = id.tokens;
    return {
      claveIdentidad: id.codigo,
      _clavesColor[0]: t.bg.toARGB32(),
      _clavesColor[1]: t.surface.toARGB32(),
      _clavesColor[2]: t.primary.toARGB32(),
      _clavesColor[3]: t.text.toARGB32(),
      _clavesColor[4]: t.textMuted.toARGB32(),
      _clavesColor[5]: t.success.toARGB32(),
      _clavesColor[6]: t.tintaExito.toARGB32(),
    };
  }

  /// Frases y textos en el idioma de la app. Sin `BuildContext`: se resuelve
  /// la clase generada directamente por el `Locale` del servicio de idioma.
  ///
  /// Los textos con cifras o frase se guardan con los marcadores `{hechos}`,
  /// `{total}` y `{frase}` sin sustituir: lo que cambia cada día lo rellena el
  /// widget nativo.
  static Map<String, Object?> _datosTextos() {
    final l = lookupNordayCoreLocalizations(IdiomaService.localeNotifier.value);
    return {
      'nori_frase_dormida': l.mascotaAnimoAtencion,
      'nori_frase_feliz': l.mascotaAnimoFeliz,
      'nori_frase_exultante': l.mascotaAnimoExultante,
      'nori_frase_triste': l.mascotaAnimoTriste,
      'nori_frase_huevo': l.mascotaAnimoHuevo,
      'nori_texto_empieza': l.widgetNoriEmpieza,
      'nori_texto_sin_sesion': l.widgetNoriSinSesion,
      'nori_texto_todo_hecho': l.widgetNoriTodoHecho,
      'nori_texto_progreso': l.widgetNoriProgreso('{hechos}', '{total}'),
      'nori_texto_progreso_corto': l.widgetNoriProgresoCorto(
        '{hechos}',
        '{total}',
      ),
      'nori_texto_accesible': l.widgetNoriAccesible(
        '{frase}',
        '{hechos}',
        '{total}',
      ),
    };
  }

  static String _fecha(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-'
      '${d.month.toString().padLeft(2, '0')}-'
      '${d.day.toString().padLeft(2, '0')}';

  // ── Escritura ───────────────────────────────────────────

  /// Encadena el trabajo para que las escrituras salgan en el orden en que
  /// ocurrieron los cambios. [trabajo] no lanza: se protege igualmente.
  static Future<void> _encolar(Future<void> Function() trabajo) {
    return _cola = _cola.then((_) async {
      try {
        await trabajo();
      } catch (e) {
        debugPrint('WidgetNori: $e');
      }
    });
  }

  /// Guarda cada clave por separado —un fallo no impide las demás— y después
  /// pide un repintado. Con [datos] vacío solo repinta.
  static Future<void> _guardar(Map<String, Object?> datos) async {
    for (final e in datos.entries) {
      try {
        await guardarClave(e.key, e.value);
      } catch (err) {
        debugPrint('WidgetNori: no se pudo guardar ${e.key}: $err');
      }
    }
    for (final nombre in List<String>.of(_nombres)) {
      try {
        await repintar(nombre);
      } catch (err) {
        debugPrint('WidgetNori: no se pudo repintar $nombre: $err');
      }
    }
  }

  static Future<void> _guardarReal(String clave, Object? valor) async {
    await HomeWidget.saveWidgetData<Object>(clave, valor);
  }

  /// Qué parámetro de `HomeWidget.updateWidget` lleva [nombreAndroid]: con
  /// algún punto es el nombre completo (`qualifiedAndroidName`, se usa tal
  /// cual); sin punto, el de la clase (`androidName`, `home_widget` le antepone
  /// el `applicationId`). Solo uno de los dos viene relleno.
  @visibleForTesting
  static ({String? androidName, String? qualifiedAndroidName})
  parametroDeRepintado(String nombreAndroid) {
    if (nombreAndroid.contains('.')) {
      return (androidName: null, qualifiedAndroidName: nombreAndroid);
    }
    return (androidName: nombreAndroid, qualifiedAndroidName: null);
  }

  // ── Ofrecer el widget ───────────────────────────────────

  /// Si se puede pedir al sistema que ancle el widget. `false` sin [iniciar],
  /// fuera de Android o si el móvil no lo permite. Nunca lanza.
  static Future<bool> puedeAnclar() async {
    try {
      if (!iniciado || !esAndroid()) return false;
      return await sistemaPermiteAnclar();
    } catch (e) {
      debugPrint('WidgetNori.puedeAnclar: $e');
      return false;
    }
  }

  /// Pide al sistema que ancle el widget. `true` si se ha podido pedir (el
  /// sistema enseña su diálogo; aquí no se sabe qué responde la persona).
  /// Nunca lanza.
  ///
  /// Con [tamano] y `receptoresPorTamano` ancla el receptor de ese tamaño; si
  /// no, el primero.
  static Future<bool> anclar({TamanoWidgetNori? tamano}) async {
    try {
      final nombre =
          (tamano == null ? null : _porTamano[tamano]) ?? _nombreAndroid;
      if (nombre == null || !esAndroid()) return false;
      await pedirAnclar(nombre);
      return true;
    } catch (e) {
      debugPrint('WidgetNori.anclar: $e');
      return false;
    }
  }

  static bool _coincide(String clase, String nombre) =>
      nombre.contains('.') ? clase == nombre : clase.endsWith('.$nombre');

  /// Si hay puesto un widget de cualquiera de los receptores en la pantalla de
  /// inicio. `false` si no se puede saber. Nunca lanza.
  static Future<bool> tieneWidget() async {
    try {
      if (_nombres.isEmpty || !esAndroid()) return false;
      final clases = await clasesInstaladas();
      return clases.any((c) => _nombres.any((n) => _coincide(c, n)));
    } catch (e) {
      debugPrint('WidgetNori.tieneWidget: $e');
      return false;
    }
  }

  /// Los tamaños de los que hay puesto un widget. Vacío sin
  /// `receptoresPorTamano` o si no se puede saber. Nunca lanza.
  static Future<Set<TamanoWidgetNori>> tamanosPuestos() async {
    try {
      if (_porTamano.isEmpty || !esAndroid()) return {};
      final clases = await clasesInstaladas();
      return {
        for (final e in _porTamano.entries)
          if (clases.any((c) => _coincide(c, e.value))) e.key,
      };
    } catch (e) {
      debugPrint('WidgetNori.tamanosPuestos: $e');
      return {};
    }
  }

  static bool _esAndroidReal() =>
      defaultTargetPlatform == TargetPlatform.android;

  static Future<bool> _permiteAnclarReal() async =>
      (await HomeWidget.isRequestPinWidgetSupported()) ?? false;

  static Future<void> _pedirAnclarReal(String nombreAndroid) async {
    final p = parametroDeRepintado(nombreAndroid);
    await HomeWidget.requestPinWidget(
      androidName: p.androidName,
      qualifiedAndroidName: p.qualifiedAndroidName,
    );
  }

  static Future<List<String>> _clasesReales() async {
    final lista = await HomeWidget.getInstalledWidgets();
    return [
      for (final w in lista)
        if (w.androidClassName != null) w.androidClassName!,
    ];
  }

  static Future<void> _repintarReal(String nombreAndroid) async {
    final p = parametroDeRepintado(nombreAndroid);
    await HomeWidget.updateWidget(
      androidName: p.androidName,
      qualifiedAndroidName: p.qualifiedAndroidName,
    );
  }
}
