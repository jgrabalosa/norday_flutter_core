import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:norday_flutter_core/theme/app_theme.dart';
import 'package:norday_flutter_core/theme/identidades_paleta.dart';
import 'package:norday_flutter_core/theme/paleta_cuarto.dart';
import 'package:norday_flutter_core/widgets/barra_progreso.dart';

const _codigos = ['TEMA_PROFUNDIDAD', 'TEMA_NEOTOKYO_PLUS', 'TEMA_DULCE'];

Future<void> _montar(WidgetTester tester, Widget barra) => tester.pumpWidget(
  MaterialApp(
    theme: AppTheme.deTema(temaEquipadoNotifier.value),
    home: Scaffold(
      body: Center(child: SizedBox(width: 300, child: barra)),
    ),
  ),
);

Color? _color(WidgetTester tester, Finder f) {
  final d = tester.widget<DecoratedBox>(f).decoration as BoxDecoration;
  return d.color;
}

final _relleno = find.descendant(
  of: find.byType(BarraProgreso),
  matching: find.byKey(const ValueKey('barra_progreso_relleno')),
);

void main() {
  testWidgets('mide 6 de alto y todo el ancho', (tester) async {
    await _montar(tester, const BarraProgreso(valor: 0.5));
    final s = tester.getSize(find.byType(BarraProgreso));
    expect(s.height, 6);
    expect(s.width, 300);
    expect(BarraProgreso.alto, 6);
    expect(BarraProgreso.radio, 3);
  });

  testWidgets('el relleno es valor × ancho, limitado a 0..1', (tester) async {
    await _montar(tester, const BarraProgreso(valor: 2 / 3));
    expect(tester.getSize(_relleno).width, closeTo(200, 0.5));
    await _montar(tester, const BarraProgreso(valor: 1.4));
    expect(tester.getSize(_relleno).width, closeTo(300, 0.5));
    await _montar(tester, const BarraProgreso(valor: -1));
    expect(tester.getSize(_relleno).width, 0);
  });

  testWidgets('la semántica dice «67 %»', (tester) async {
    final h = tester.ensureSemantics();
    await _montar(
      tester,
      const BarraProgreso(valor: 2 / 3, etiquetaSemantica: 'Progreso'),
    );
    final nodo = tester.getSemantics(find.byType(BarraProgreso));
    expect(nodo.value, '67 %');
    expect(nodo.label, 'Progreso');
    h.dispose();
  });

  for (final codigo in _codigos) {
    group('identidad $codigo', () {
      setUp(() => aplicarIdentidadEquipada(codigo));

      testWidgets('normal: success sobre inactivo', (tester) async {
        await _montar(tester, const BarraProgreso(valor: 0.5));
        final t = tokens(tester.element(find.byType(BarraProgreso)));
        // La clave va en el FractionallySizedBox; el color, en su DecoratedBox.
        expect(
          _color(
            tester,
            find.descendant(of: _relleno, matching: find.byType(DecoratedBox)),
          ),
          t.success,
        );
        final pista = find
            .descendant(
              of: find.byType(BarraProgreso),
              matching: find.byType(DecoratedBox),
            )
            .first;
        expect(_color(tester, pista), t.inactivo);
      });

      testWidgets('cuarto: verde sobre pista del cuarto', (tester) async {
        await _montar(tester, const BarraProgreso.cuarto(valor: 0.5));
        final cajas = find.descendant(
          of: find.byType(BarraProgreso),
          matching: find.byType(DecoratedBox),
        );
        expect(_color(tester, cajas.first), PaletaCuarto.pista);
        expect(_color(tester, cajas.last), PaletaCuarto.verde);
      });
    });
  }
}
