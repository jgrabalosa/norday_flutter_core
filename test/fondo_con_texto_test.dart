import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:norday_flutter_core/norday_flutter_core.dart';

/// El cielo de Profundidad, sin estrellas grandes debajo de un texto (D-158).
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
}
