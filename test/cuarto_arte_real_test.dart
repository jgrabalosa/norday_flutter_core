import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:norday_flutter_core/models/manifiesto_arte.dart';
import 'package:norday_flutter_core/norday_flutter_core.dart';
import 'package:norday_flutter_core/widgets/objeto_casa.dart';

/// T-112d1b: pinta el cuarto con el arte REAL. Solo corre a petición, con la
/// carpeta `arte/` hecha con `publicar_arte.py --casa` (lleva
/// `manifiesto-v1.json` y `objetos/*.webp`):
///
/// `NORDAY_ARTE_CUARTO=<carpeta arte> flutter test test/cuarto_arte_real_test.dart`
///
/// Exporta en `build/` (1080 × 2340, dpr 1):
///
/// - `cuarto_arte_basica.png` y `cuarto_arte_brote.png`: el cuarto con el
///   exterior de tarde de verdad, ajustado a la caja del cristal (T-112g).
/// - `cuarto_exterior_<ventana>_<estado>.png`: las dos ventanas (basica,
///   brote) × los cinco estados (10 PNG), con el cuarto de esa colección.
/// - `hoja_tarjetas_<casilla>.png` (cama, ventana y pared): una CUADRÍCULA de
///   1080 de ancho con las tarjetas de esa casilla (la básica y la Brote,
///   `ObjetoCasa` con `tarjeta: true`, a 70 px, sobre `surface`) y su nombre
///   debajo. No es la hoja de Decorar de `MascotaScreen`, sino una cuadrícula.
///
/// Las imágenes se cargan ANTES de `pumpWidget`, dentro de `runAsync`: durante
/// el tiempo simulado de `pumpWidget` empiezan a cargarse y `precacheImage`
/// espera una carga que nunca avanza (así se colgaba). Nori es la cría
/// sonriente en su caja ([cajaNori]); las sombras, con las formas del
/// manifiesto y `formaNori`; `luzPorHora: false`, como la pantalla de Nori.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final carpeta = Platform.environment['NORDAY_ARTE_CUARTO'];

  // Por código de producto, por casilla.
  const colecciones = <String, Map<String, String>>{
    'basica': {
      'techo': 'OBJETO_TECHO_BASICA',
      'pared': 'OBJETO_PARED_BASICA',
      'suelo': 'OBJETO_SUELO_BASICA',
      'ventana': 'OBJETO_VENTANA_BASICA',
      'cortina': 'OBJETO_CORTINA_BASICA',
      'cama': 'OBJETO_CAMA_BASICA',
      'libreria': 'OBJETO_LIBRERIA_BASICA',
      'lampara_techo': 'OBJETO_LAMPARA_TECHO_BASICA',
      'alfombra': 'OBJETO_ALFOMBRA_REDONDA',
    },
    'brote': {
      'techo': 'OBJETO_TECHO_BROTE',
      'pared': 'OBJETO_PARED_BROTE',
      'suelo': 'OBJETO_SUELO_BROTE',
      'ventana': 'OBJETO_VENTANA_BROTE',
      'cortina': 'OBJETO_CORTINA_BROTE',
      'cama': 'OBJETO_CAMA_BROTE',
      'libreria': 'OBJETO_LIBRERIA_BROTE',
      'lampara_techo': 'OBJETO_LAMPARA_TECHO_BROTE',
      'alfombra': 'OBJETO_ALFOMBRA_BROTE',
      'mesilla': 'OBJETO_MESILLA_BROTE',
      'despertador': 'OBJETO_DESPERTADOR_BROTE',
      'sillon': 'OBJETO_SILLON_BROTE',
      'lampara_leer': 'OBJETO_LAMPARA_LEER_BROTE',
    },
  };

  /// Todo lo necesario para pintar el cuarto de una colección.
  Future<_Cuarto> preparar(
    WidgetTester tester,
    String raiz,
    CasillasCuarto casillas,
    ManifiestoArte manifiesto,
    Map<String, String> coleccion,
  ) async {
    File fichero(String ruta) => File('$raiz/$ruta');
    const noriProvider = AssetImage(
      'assets/mascota/Nori_cria_sonriente.png',
      package: 'norday_flutter_core',
    );
    final g = GeometriaCuarto.calcular(casillas, const Size(1080, 2340));
    final rectNori = g.casillas['nori']!;
    final piezas = <String, Widget>{};
    final formas = <String, FormaPieza>{};
    final proveedores = <ImageProvider>[noriProvider];
    for (final e in coleccion.entries) {
      final objeto = manifiesto.objetos[e.value];
      final ruta = objeto?.imagen;
      if (objeto == null || ruta == null) continue;
      final casilla = casillas.casillas[e.key];
      if (casilla != null) {
        final forma = FormaPieza.deObjeto(objeto, casilla.lienzo);
        if (forma != null) formas[e.key] = forma;
      }
      final proveedor = FileImage(fichero(ruta));
      proveedores.add(proveedor);
      final pieza = Image(
        image: proveedor,
        fit: BoxFit.contain,
        gaplessPlayback: true,
      );
      final fondo = casillas.fondos[e.key];
      if (fondo != null) {
        final px = fondo.px;
        if (px == null) continue;
        piezas[e.key] = SizedBox.fromSize(size: px.size, child: pieza);
      } else {
        piezas[e.key] = SizedBox.expand(child: pieza);
      }
    }

    ImageProvider? cristal;
    Rect? caja;
    final ventana = manifiesto.objetos[coleccion['ventana']];
    final rutaCristal = ventana?.cristal;
    if (rutaCristal != null) {
      cristal = FileImage(fichero(rutaCristal));
      proveedores.add(cristal);
    }
    final lienzo = casillas.casillas['ventana']?.lienzo;
    final px = ventana?.cristalCaja;
    if (px != null && lienzo != null) {
      caja = Rect.fromLTRB(
        px.left / lienzo.width,
        px.top / lienzo.height,
        px.right / lienzo.width,
        px.bottom / lienzo.height,
      );
    }
    // Los cinco exteriores del core.
    for (final e in EstadoExterior.values) {
      proveedores.add(
        AssetImage(
          'assets/cuarto/exterior_${e.name}.webp',
          package: 'norday_flutter_core',
        ),
      );
    }
    await _cargar(tester, proveedores);
    formas['nori'] = formaNori(rectNori, 'CRIA');
    return _Cuarto(piezas, formas, cristal, caja);
  }

  Future<void> exportar(
    WidgetTester tester,
    GlobalKey clave,
    String nombre,
  ) async {
    await tester.runAsync(() async {
      final frontera =
          clave.currentContext!.findRenderObject() as RenderRepaintBoundary;
      final imagen = await frontera.toImage();
      final bytes = await imagen.toByteData(format: ui.ImageByteFormat.png);
      Directory('build').createSync(recursive: true);
      File('build/$nombre').writeAsBytesSync(bytes!.buffer.asUint8List());
    });
  }

  Widget cuartoDe(
    CasillasCuarto casillas,
    _Cuarto c,
    EstadoExterior estado,
    GlobalKey clave,
  ) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        body: RepaintBoundary(
          key: clave,
          child: CuartoNori(
            casillas: casillas,
            exterior: estado,
            piezas: c.piezas,
            formas: c.formas,
            luzPorHora: false,
            mascaraCristal: c.cristal,
            cajaCristal: c.caja,
            // Nori cría sonriente, en su caja (los pies en el borde de abajo
            // de la casilla), sin recortar.
            nori: LayoutBuilder(
              builder: (context, caja) {
                final casilla = Offset.zero & caja.biggest;
                return Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Positioned.fromRect(
                      rect: cajaNori(casilla, 'CRIA'),
                      child: Image.asset(
                        'assets/mascota/Nori_cria_sonriente.png',
                        package: 'norday_flutter_core',
                        fit: BoxFit.fill,
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  testWidgets('pinta el cuarto con el arte real', (tester) async {
    final raiz = carpeta!;
    final casillas = await CasillasCuarto.cargar();
    final manifiesto = _manifiesto(raiz);
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    for (final coleccion in colecciones.entries) {
      final c = await preparar(
        tester,
        raiz,
        casillas,
        manifiesto,
        coleccion.value,
      );
      final clave = GlobalKey();
      await tester.pumpWidget(
        cuartoDe(casillas, c, EstadoExterior.tarde, clave),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      await exportar(tester, clave, 'cuarto_arte_${coleccion.key}.png');
    }
  }, skip: carpeta == null);

  testWidgets('los cinco exteriores en las dos ventanas', (tester) async {
    final raiz = carpeta!;
    final casillas = await CasillasCuarto.cargar();
    final manifiesto = _manifiesto(raiz);
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    for (final coleccion in colecciones.entries) {
      final c = await preparar(
        tester,
        raiz,
        casillas,
        manifiesto,
        coleccion.value,
      );
      for (final estado in EstadoExterior.values) {
        final clave = GlobalKey();
        await tester.pumpWidget(cuartoDe(casillas, c, estado, clave));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 100));
        await exportar(
          tester,
          clave,
          'cuarto_exterior_${coleccion.key}_${estado.name}.png',
        );
      }
    }
  }, skip: carpeta == null);

  testWidgets('las hojas con las tarjetas (cama, ventana y pared)', (
    tester,
  ) async {
    final raiz = carpeta!;
    final manifiesto = _manifiesto(raiz);
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final avisador = ValueNotifier(manifiesto);
    addTearDown(avisador.dispose);

    for (final casilla in const ['cama', 'ventana', 'pared']) {
      final codigos = [
        for (final c in colecciones.values)
          if (c[casilla] != null) c[casilla]!,
      ];
      // La tarjeta del objeto, o su imagen si no trae.
      String? rutaDe(String codigo) {
        final o = manifiesto.objetos[codigo];
        return o?.tarjeta ?? o?.imagen;
      }

      await _cargar(tester, [
        for (final codigo in codigos)
          if (rutaDe(codigo) != null)
            FileImage(File('$raiz/${rutaDe(codigo)}')),
      ]);
      final clave = GlobalKey();
      await tester.pumpWidget(
        MaterialApp(
          debugShowCheckedModeBanner: false,
          // ObjetoCasa pide el nombre de la pieza a los textos del core.
          locale: const Locale('es'),
          localizationsDelegates:
              NordayCoreLocalizations.localizationsDelegates,
          supportedLocales: NordayCoreLocalizations.supportedLocales,
          home: Scaffold(
            body: RepaintBoundary(
              key: clave,
              child: Builder(
                builder: (context) {
                  final t = tokens(context);
                  return ColoredBox(
                    color: t.surface,
                    child: Align(
                      alignment: Alignment.topCenter,
                      child: Wrap(
                        alignment: WrapAlignment.center,
                        spacing: 24,
                        runSpacing: 24,
                        children: [
                          for (final codigo in codigos)
                            SizedBox(
                              width: 160,
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  SizedBox(
                                    width: 70,
                                    height: 70,
                                    child: ObjetoCasa(
                                      codigo: codigo,
                                      sitio: casilla,
                                      tarjeta: true,
                                      manifiesto: avisador,
                                      imagen: (ruta) async =>
                                          File('$raiz/$ruta'),
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    _nombre(codigo),
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      color: t.text,
                                      fontSize: 14,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      );
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 200)),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      await exportar(tester, clave, 'hoja_tarjetas_$casilla.png');
    }
  }, skip: carpeta == null);
}

ManifiestoArte _manifiesto(String raiz) => ManifiestoArte.fromJson(
  jsonDecode(File('$raiz/manifiesto-v1.json').readAsStringSync())
      as Map<String, dynamic>,
);

/// `OBJETO_CAMA_BROTE` → `cama brote`.
String _nombre(String codigo) =>
    codigo.replaceFirst('OBJETO_', '').replaceAll('_', ' ').toLowerCase();

/// Lo que hace falta para pintar el cuarto de una colección.
class _Cuarto {
  final Map<String, Widget> piezas;
  final Map<String, FormaPieza> formas;
  final ImageProvider? cristal;
  final Rect? caja;
  const _Cuarto(this.piezas, this.formas, this.cristal, this.caja);
}

/// Todas las imágenes, cargadas ANTES de montar nada.
Future<void> _cargar(
  WidgetTester tester,
  List<ImageProvider> proveedores,
) async {
  await tester.runAsync(() async {
    for (final p in proveedores) {
      final listo = Completer<void>();
      final flujo = p.resolve(ImageConfiguration.empty);
      late final ImageStreamListener escucha;
      escucha = ImageStreamListener(
        (info, _) {
          if (!listo.isCompleted) listo.complete();
          flujo.removeListener(escucha);
        },
        onError: (e, _) {
          if (!listo.isCompleted) listo.completeError(e);
          flujo.removeListener(escucha);
        },
      );
      flujo.addListener(escucha);
      await listo.future;
    }
  });
}
