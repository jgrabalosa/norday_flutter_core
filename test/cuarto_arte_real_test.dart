import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:norday_flutter_core/models/manifiesto_arte.dart';
import 'package:norday_flutter_core/norday_flutter_core.dart';

/// T-112d1b: pinta el cuarto con el arte REAL. Solo corre a petición, con la
/// carpeta `arte/` hecha con `publicar_arte.py --casa` (lleva
/// `manifiesto-v1.json` y `objetos/*.webp`):
///
/// `NORDAY_ARTE_CUARTO=<carpeta arte> flutter test test/cuarto_arte_real_test.dart`
///
/// Exporta `build/cuarto_arte_basica.png` y `build/cuarto_arte_brote.png`.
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

  testWidgets('pinta el cuarto con el arte real', (tester) async {
    final raiz = carpeta!;
    final casillas = await CasillasCuarto.cargar();
    final manifiesto = ManifiestoArte.fromJson(
      jsonDecode(File('$raiz/manifiesto-v1.json').readAsStringSync())
          as Map<String, dynamic>,
    );
    File fichero(String ruta) => File('$raiz/$ruta');

    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    const noriProvider = AssetImage(
      'assets/mascota/Nori_cria_sonriente.png',
      package: 'norday_flutter_core',
    );
    final g = GeometriaCuarto.calcular(casillas, const Size(1080, 2340));
    final rectNori = g.casillas['nori']!;

    for (final coleccion in colecciones.entries) {
      final piezas = <String, Widget>{};
      final formas = <String, FormaPieza>{};
      final proveedores = <ImageProvider>[noriProvider];
      for (final e in coleccion.value.entries) {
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
      final rutaCristal =
          manifiesto.objetos[coleccion.value['ventana']]?.cristal;
      if (rutaCristal != null) {
        cristal = FileImage(fichero(rutaCristal));
        proveedores.add(cristal);
      }

      // Todas las imágenes, cargadas antes de montar nada.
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

      formas['nori'] = formaNori(rectNori, 'CRIA');
      final clave = GlobalKey();
      await tester.pumpWidget(
        MaterialApp(
          debugShowCheckedModeBanner: false,
          home: Scaffold(
            body: RepaintBoundary(
              key: clave,
              child: CuartoNori(
                casillas: casillas,
                exterior: EstadoExterior.tarde,
                piezas: piezas,
                formas: formas,
                luzPorHora: false,
                mascaraCristal: cristal,
                // Nori cría sonriente, en su caja (los pies en el borde de
                // abajo de la casilla), sin recortar.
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
        ),
      );

      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      await tester.runAsync(() async {
        final frontera =
            clave.currentContext!.findRenderObject() as RenderRepaintBoundary;
        final imagen = await frontera.toImage();
        final bytes = await imagen.toByteData(format: ui.ImageByteFormat.png);
        Directory('build').createSync(recursive: true);
        File(
          'build/cuarto_arte_${coleccion.key}.png',
        ).writeAsBytesSync(bytes!.buffer.asUint8List());
      });
    }
  }, skip: carpeta == null);
}
