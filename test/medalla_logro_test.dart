import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:norday_flutter_core/models/logros_progreso.dart';
import 'package:norday_flutter_core/widgets/medalla_logro.dart';

/// La medalla de una serie de Logros con el arte de marketing (10-dic).
void main() {
  Future<void> montar(WidgetTester tester, Widget hijo) => tester.pumpWidget(
    MaterialApp(
      home: Scaffold(body: Center(child: hijo)),
    ),
  );

  String? rutaDe(WidgetTester tester) {
    final imagen = tester.widget<Image>(find.byType(Image));
    final proveedor = imagen.image as AssetImage;
    return proveedor.assetName;
  }

  test('las cuatro medallas están en el paquete', () {
    for (final m in Medalla.values) {
      expect(File(assetMedalla(m)).existsSync(), isTrue, reason: m.name);
    }
  });

  for (final m in Medalla.values) {
    testWidgets('con ${m.name}, su dibujo y del lado pedido', (tester) async {
      await montar(tester, MedallaLogro(medalla: m, lado: 16));
      expect(rutaDe(tester), 'assets/logros/medalla_${m.name}.png');
      expect(tester.getSize(find.byType(Image)), const Size(16, 16));
    });
  }

  testWidgets('sin medalla, la silueta teñida dentro del círculo', (
    tester,
  ) async {
    await montar(tester, const MedallaLogro(medalla: null));
    final imagen = tester.widget<Image>(find.byType(Image));
    expect(rutaDe(tester), 'assets/logros/medalla_bronce.png');
    expect(imagen.colorBlendMode, BlendMode.srcIn);
    expect(imagen.color, isNotNull);
  });

  testWidgets('sin medalla y con icono propio (el ritmo), el icono', (
    tester,
  ) async {
    await montar(
      tester,
      const MedallaLogro(medalla: null, iconoSinMedalla: Icons.timeline),
    );
    expect(find.byType(Image), findsNothing);
    expect(find.byIcon(Icons.timeline), findsOneWidget);
  });
}
