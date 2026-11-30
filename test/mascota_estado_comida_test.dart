import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:norday_flutter_core/theme/estado_comida.dart';
import 'package:norday_flutter_core/widgets/mascota_animada_viva.dart';

/// T-080: Nori con hipo y mimoso en `MascotaAnimadaViva`. Sin estado, nada
/// cambia; con hipo, saltitos y burbujas; con mimoso, balanceo y corazones; con
/// «reducir movimiento», nada.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Widget montar({EstadoComida? estado, bool sinAnimaciones = false}) =>
      MaterialApp(
        home: MediaQuery(
          data: MediaQueryData(disableAnimations: sinAnimaciones),
          child: Center(
            child: MascotaAnimadaViva(
              fase: 'CRIA',
              estado: 'feliz',
              tamano: 100,
              estadoComida: estado,
            ),
          ),
        ),
      );

  /// El primer `Transform` dentro de Nori: el saltito (hipo) o el balanceo.
  Matrix4 saltoOBalanceo(WidgetTester tester) => tester
      .widgetList<Transform>(
        find.descendant(
          of: find.byType(MascotaAnimadaViva),
          matching: find.byType(Transform),
        ),
      )
      .first
      .transform;

  /// El segundo `Transform`: el giro del balanceo.
  Matrix4 giro(WidgetTester tester) => tester
      .widgetList<Transform>(
        find.descendant(
          of: find.byType(MascotaAnimadaViva),
          matching: find.byType(Transform),
        ),
      )
      .elementAt(1)
      .transform;

  Finder pintura() => find.byKey(const ValueKey('estado_comida'));

  /// ¿Se dibuja [m] en la pintura de Nori ahora mismo?
  bool pintaCirculo(WidgetTester tester) {
    try {
      expect(tester.renderObject(pintura()), paints..circle());
      return true;
    } on TestFailure {
      return false;
    }
  }

  bool pintaCamino(WidgetTester tester) {
    try {
      expect(tester.renderObject(pintura()), paints..path());
      return true;
    } on TestFailure {
      return false;
    }
  }

  testWidgets('sin estado, no hay pintura de estado y Nori está quieta de '
      'estado', (tester) async {
    await tester.pumpWidget(montar());
    await tester.pump(const Duration(milliseconds: 100));
    expect(pintura(), findsNothing);
  });

  testWidgets('hipo: en 6 s hay algún saltito y alguna burbuja', (
    tester,
  ) async {
    await tester.pumpWidget(montar(estado: EstadoComida.hipo));
    var salto = 0.0;
    var burbuja = false;
    for (var i = 0; i < 60; i++) {
      await tester.pump(const Duration(milliseconds: 100));
      final y = saltoOBalanceo(tester).getTranslation().y;
      if (y < salto) salto = y;
      if (pintaCirculo(tester)) burbuja = true;
    }
    expect(salto, lessThan(-1));
    expect(burbuja, isTrue);
    // Desmontar: los timers se cancelan (si no, el test falla).
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 10));
  });

  testWidgets('mimoso: en 8 s hay balanceo y algún corazón', (tester) async {
    await tester.pumpWidget(montar(estado: EstadoComida.mimoso));
    var min = 1.0;
    var max = -1.0;
    var corazon = false;
    for (var i = 0; i < 80; i++) {
      await tester.pump(const Duration(milliseconds: 100));
      final seno = giro(tester).entry(0, 1);
      if (seno < min) min = seno;
      if (seno > max) max = seno;
      if (pintaCamino(tester)) corazon = true;
    }
    expect(max - min, greaterThan(0.02));
    expect(corazon, isTrue);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 10));
  });

  testWidgets('con «reducir movimiento», ni saltitos, ni balanceo, ni '
      'burbujas, ni corazones', (tester) async {
    await tester.pumpWidget(
      montar(estado: EstadoComida.hipo, sinAnimaciones: true),
    );
    var salto = 0.0;
    var burbuja = false;
    for (var i = 0; i < 60; i++) {
      await tester.pump(const Duration(milliseconds: 100));
      final y = saltoOBalanceo(tester).getTranslation().y;
      if (y.abs() > salto) salto = y.abs();
      if (pintaCirculo(tester)) burbuja = true;
    }
    expect(salto, lessThan(0.01));
    expect(burbuja, isFalse);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 10));
  });

  testWidgets('al quitar el estado, la pintura desaparece', (tester) async {
    await tester.pumpWidget(montar(estado: EstadoComida.mimoso));
    await tester.pump(const Duration(milliseconds: 100));
    expect(pintura(), findsOneWidget);

    await tester.pumpWidget(montar());
    await tester.pump(const Duration(milliseconds: 100));
    expect(pintura(), findsNothing);
    await tester.pump(const Duration(seconds: 10));
  });
}
