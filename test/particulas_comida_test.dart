import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:norday_flutter_core/theme/comidas.dart';
import 'package:norday_flutter_core/widgets/particulas_comida.dart';

/// T-079b: la ráfaga de partículas de una comida: 1,5 s, sin tocar, y nada con
/// «reducir movimiento».
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<void> montar(
    WidgetTester tester,
    ValueNotifier<({ParticulaComida tipo, int vez})?> disparo, {
    bool reducir = false,
  }) async {
    await tester.pumpWidget(
      MaterialApp(
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(disableAnimations: reducir),
          child: child!,
        ),
        home: Scaffold(
          body: SizedBox(
            width: 200,
            height: 200,
            child: ParticulasComida(disparo: disparo),
          ),
        ),
      ),
    );
  }

  Finder pintura() => find.descendant(
    of: find.byType(ParticulasComida),
    matching: find.byType(CustomPaint),
  );

  testWidgets('sin disparo, no pinta nada', (tester) async {
    await montar(tester, ValueNotifier(null));
    expect(pintura(), findsNothing);
  });

  testWidgets('un disparo pinta la ráfaga, y a los 1,5 s ya no queda nada', (
    tester,
  ) async {
    final disparo = ValueNotifier<({ParticulaComida tipo, int vez})?>(null);
    await montar(tester, disparo);

    disparo.value = (tipo: ParticulaComida.corazones, vez: 1);
    await tester.pump();
    expect(pintura(), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 800));
    expect(pintura(), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 900));
    expect(pintura(), findsNothing);
  });

  testWidgets('cada tipo se pinta sin excepciones', (tester) async {
    final disparo = ValueNotifier<({ParticulaComida tipo, int vez})?>(null);
    await montar(tester, disparo);
    var vez = 0;
    for (final tipo in ParticulaComida.values) {
      disparo.value = (tipo: tipo, vez: ++vez);
      await tester.pump(const Duration(milliseconds: 400));
      expect(tester.takeException(), isNull, reason: tipo.name);
      await tester.pump(const Duration(seconds: 2));
    }
  });

  testWidgets('con «reducir movimiento», no pinta nada', (tester) async {
    final disparo = ValueNotifier<({ParticulaComida tipo, int vez})?>(null);
    await montar(tester, disparo, reducir: true);

    disparo.value = (tipo: ParticulaComida.burbujas, vez: 1);
    await tester.pump();
    expect(pintura(), findsNothing);
  });

  testWidgets('no roba toques', (tester) async {
    final disparo = ValueNotifier<({ParticulaComida tipo, int vez})?>(null);
    await montar(tester, disparo);
    disparo.value = (tipo: ParticulaComida.gotas, vez: 1);
    await tester.pump();
    expect(
      find.descendant(
        of: find.byType(ParticulasComida),
        matching: find.byType(IgnorePointer),
      ),
      findsWidgets,
    );
  });
}
