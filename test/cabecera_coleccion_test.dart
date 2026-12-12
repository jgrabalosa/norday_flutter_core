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

  testWidgets('con letra grande el texto sale debajo de la imagen, entero', (
    tester,
  ) async {
    await tester.pumpWidget(app(escala: 2));
    expect(tester.takeException(), isNull);
    final caja = tester.getRect(find.byType(CabeceraColeccion));
    final imagen = tester.getRect(find.byType(Image));
    expect(imagen.size, const Size(360, 120));
    for (final texto in ['Brote', '1 de 13 tuyas']) {
      final r = tester.getRect(find.text(texto));
      expect(r.top, greaterThanOrEqualTo(imagen.bottom - 0.5));
      expect(r.left, greaterThanOrEqualTo(caja.left - 0.5));
      expect(r.right, lessThanOrEqualTo(caja.right + 0.5));
      expect(r.bottom, lessThanOrEqualTo(caja.bottom + 0.5));
    }
    // El nombre no se parte: una sola línea de la altura de su estilo.
    expect(tester.getSize(find.text('Brote')).height, lessThan(80));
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

    testWidgets('con letra grande la flecha y el texto salen bajo la imagen', (
      tester,
    ) async {
      await tester.pumpWidget(app(escala: 2, abierta: false));
      expect(tester.takeException(), isNull);
      final caja = tester.getRect(find.byType(CabeceraColeccion));
      final imagen = tester.getRect(find.byType(Image));
      for (final f in [
        find.text('Brote'),
        find.text('1 de 13 tuyas'),
        flecha,
      ]) {
        final r = tester.getRect(f);
        expect(r.top, greaterThanOrEqualTo(imagen.bottom - 0.5));
        expect(r.right, lessThanOrEqualTo(caja.right + 0.5));
        expect(r.bottom, lessThanOrEqualTo(caja.bottom + 0.5));
      }
    });
  });
}
