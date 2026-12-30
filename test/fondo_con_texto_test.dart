import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:norday_flutter_core/norday_flutter_core.dart';

/// El fondo, sin nada que compita con las letras cuando encima hay texto: en
/// Profundidad, sin estrellas grandes (D-158); en Neotokyo+, sin las líneas de
/// neón de las azoteas.
void main() {
  tearDown(() => aplicarIdentidadEquipada(null));

  Future<List<int>> pintar(WidgetTester tester, Widget fondo) async {
    tester.view.physicalSize = const Size(360, 780);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final clave = GlobalKey();
    await tester.pumpWidget(
      MaterialApp(
        home: MediaQuery(
          data: const MediaQueryData(
            size: Size(360, 780),
            disableAnimations: true,
          ),
          child: RepaintBoundary(
            key: clave,
            child: SizedBox.expand(child: fondo),
          ),
        ),
      ),
    );
    final objeto =
        clave.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final bytes = await tester.runAsync(() async {
      final imagen = await objeto.toImage();
      final datos = await imagen.toByteData(format: ui.ImageByteFormat.rawRgba);
      imagen.dispose();
      return datos!.buffer.asUint8List().toList();
    });
    return bytes!;
  }

  /// Los puntos con el dorado del halo: solo lo llevan las grandes.
  int dorados(List<int> rgba) {
    var n = 0;
    for (var i = 0; i < rgba.length; i += 4) {
      if (rgba[i] > rgba[i + 2] + 12) n++;
    }
    return n;
  }

  /// Los puntos de las azoteas de Neotokyo+: la mitad son rosas y la otra
  /// mitad, cian. Nada más de esa ciudad llega a ese color.
  int azoteas(List<int> rgba) {
    var n = 0;
    for (var i = 0; i < rgba.length; i += 4) {
      final (r, g, b) = (rgba[i], rgba[i + 1], rgba[i + 2]);
      if (r > 80 && r > g + 60 || g > 60 && b > r + 40) n++;
    }
    return n;
  }

  testWidgets('las hay en el cielo abierto; con texto y en el nivel 2, no', (
    tester,
  ) async {
    aplicarIdentidadEquipada('TEMA_PROFUNDIDAD');
    expect(dorados(await pintar(tester, const FondoIdentidad())), isPositive);
    final conTexto = await pintar(tester, const FondoIdentidad.conTexto());
    expect(dorados(conTexto), 0);
    // Las pequeñas siguen: hay puntos claros.
    var claros = 0;
    for (var i = 0; i < conTexto.length; i += 4) {
      if (conTexto[i] > 110 && conTexto[i + 1] > 110) claros++;
    }
    expect(claros, greaterThan(15));
    expect(dorados(await pintar(tester, const FondoIdentidad.habitacion())), 0);
  });

  testWidgets('«conTexto» es el mismo nivel y no toca las otras identidades', (
    tester,
  ) async {
    expect(const FondoIdentidad.conTexto().nivel, NivelFondo.mundo);
    aplicarIdentidadEquipada('TEMA_DULCE');
    expect(
      await pintar(tester, const FondoIdentidad.conTexto()),
      await pintar(tester, const FondoIdentidad()),
    );
  });

  testWidgets(
    'Neotokyo+: las azoteas llevan su línea en la ciudad abierta; con '
    'texto y en el nivel 2, no, y los edificios siguen',
    (tester) async {
      aplicarIdentidadEquipada('TEMA_NEOTOKYO_PLUS');
      final abierta = await pintar(tester, const FondoIdentidad());
      expect(azoteas(abierta), greaterThan(200));

      final conTexto = await pintar(tester, const FondoIdentidad.conTexto());
      expect(azoteas(conTexto), 0);
      expect(
        azoteas(await pintar(tester, const FondoIdentidad.habitacion())),
        0,
      );
      // Lo único que cambia son esas líneas: 1,2 px por edificio, a lo ancho.
      var distintos = 0;
      for (var i = 0; i < abierta.length; i += 4) {
        if (abierta[i] != conTexto[i] || abierta[i + 1] != conTexto[i + 1]) {
          distintos++;
        }
      }
      expect(distintos, inInclusiveRange(200, 360 * 3));
    },
  );

  testWidgets('Neotokyo+: al pasar de un fondo al otro sin moverse nada, se '
      'vuelve a pintar', (tester) async {
    aplicarIdentidadEquipada('TEMA_NEOTOKYO_PLUS');
    final clave = GlobalKey();
    Future<List<int>> foto(Widget fondo) async {
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: RepaintBoundary(key: clave, child: fondo),
          ),
        ),
      );
      final objeto =
          clave.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      return (await tester.runAsync(() async {
        final imagen = await objeto.toImage();
        final d = await imagen.toByteData(format: ui.ImageByteFormat.rawRgba);
        imagen.dispose();
        return d!.buffer.asUint8List().toList();
      }))!;
    }

    expect(azoteas(await foto(const FondoIdentidad())), isPositive);
    expect(azoteas(await foto(const FondoIdentidad.conTexto())), 0);
    expect(azoteas(await foto(const FondoIdentidad())), isPositive);
  });
}
