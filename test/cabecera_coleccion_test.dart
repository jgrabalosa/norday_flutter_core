import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:norday_flutter_core/widgets/objeto/cabecera_coleccion.dart';

void main() {
  Widget app({double escala = 1, VoidCallback? alTocar, bool? abierta}) =>
      MaterialApp(
        home: MediaQuery(
          data: MediaQueryData(textScaler: TextScaler.linear(escala)),
          child: Scaffold(
            body: Center(
              child: SizedBox(
                width: 360,
                child: CabeceraColeccion(
                  imagen: 'coleccion_brote.png',
                  nombre: 'Brote',
                  linea: '1 de 13 tuyas',
                  alTocar: alTocar,
                  abierta: abierta,
                  pistaAbrir: 'desplegar',
                  pistaPlegar: 'plegar',
                ),
              ),
            ),
          ),
        ),
      );

  testWidgets('3:1 a todo el ancho, con nombre y línea', (tester) async {
    await tester.pumpWidget(app());
    expect(
      tester.getSize(find.byType(CabeceraColeccion)),
      const Size(360, 120),
    );
    expect(find.text('Brote'), findsOneWidget);
    expect(find.text('1 de 13 tuyas'), findsOneWidget);
    expect(find.bySemanticsLabel('Brote. 1 de 13 tuyas'), findsOneWidget);
  });

  testWidgets('con letra grande el texto no se sale de su zona', (
    tester,
  ) async {
    await tester.pumpWidget(app(escala: 3));
    expect(tester.takeException(), isNull);
    final caja = tester.getRect(find.byType(CabeceraColeccion));
    final zona = caja.left + caja.width * CabeceraColeccion.anchoTexto;
    for (final texto in ['Brote', '1 de 13 tuyas']) {
      final r = tester.getRect(find.text(texto));
      expect(r.right, lessThanOrEqualTo(zona + 0.5));
      expect(r.top, greaterThanOrEqualTo(caja.top - 0.5));
      expect(r.bottom, lessThanOrEqualTo(caja.bottom + 0.5));
    }
  });

  testWidgets('con alTocar, tocar la cabecera lo llama', (tester) async {
    var veces = 0;
    await tester.pumpWidget(app(alTocar: () => veces++));
    await tester.tap(find.byType(CabeceraColeccion));
    expect(veces, 1);
  });

  group('plegable (T-156)', () {
    final flecha = find.byIcon(LucideIcons.chevronDown);

    testWidgets('sin abierta, sin flecha y sin estado', (tester) async {
      final semantica = tester.ensureSemantics();
      await tester.pumpWidget(app());
      expect(flecha, findsNothing);
      expect(
        tester.getSemantics(find.byType(CabeceraColeccion)),
        isSemantics(hasExpandedState: false, isButton: false),
      );
      semantica.dispose();
    });

    for (final abierta in [false, true]) {
      testWidgets('con abierta: $abierta sale la flecha, girada si abierta', (
        tester,
      ) async {
        await tester.pumpWidget(app(abierta: abierta));
        expect(flecha, findsOneWidget);
        final giro = tester.widget<AnimatedRotation>(
          find.byType(AnimatedRotation),
        );
        expect(giro.turns, abierta ? 0.5 : 0);
      });

      testWidgets('con abierta: $abierta la semántica lleva el estado y la '
          'pista', (tester) async {
        final semantica = tester.ensureSemantics();
        await tester.pumpWidget(app(abierta: abierta, alTocar: () {}));
        expect(
          tester.getSemantics(find.byType(CabeceraColeccion)),
          isSemantics(
            label: 'Brote. 1 de 13 tuyas',
            isButton: true,
            hasExpandedState: true,
            isExpanded: abierta,
            onTapHint: abierta ? 'plegar' : 'desplegar',
          ),
        );
        semantica.dispose();
      });
    }

    testWidgets('con letra grande la flecha y el texto quedan en su zona', (
      tester,
    ) async {
      await tester.pumpWidget(app(escala: 3, abierta: false));
      expect(tester.takeException(), isNull);
      final caja = tester.getRect(find.byType(CabeceraColeccion));
      final zona = caja.left + caja.width * CabeceraColeccion.anchoTexto;
      for (final f in [
        find.text('Brote'),
        find.text('1 de 13 tuyas'),
        flecha,
      ]) {
        final r = tester.getRect(f);
        expect(r.right, lessThanOrEqualTo(zona + 0.5));
        expect(r.top, greaterThanOrEqualTo(caja.top - 0.5));
        expect(r.bottom, lessThanOrEqualTo(caja.bottom + 0.5));
      }
    });
  });
}
