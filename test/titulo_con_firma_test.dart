import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:norday_flutter_core/norday_flutter_core.dart';

Widget _app(Widget hijo, {double escala = 1.0, double ancho = 400}) {
  return MaterialApp(
    home: MediaQuery(
      data: MediaQueryData(textScaler: TextScaler.linear(escala)),
      child: Scaffold(
        body: Center(
          child: SizedBox(width: ancho, child: hijo),
        ),
      ),
    ),
  );
}

Widget _titulo({bool linea = true, Widget? final_}) => Builder(
  builder: (context) => TituloConFirma(
    linea: linea,
    final_: final_,
    titulo: Text(
      'TUS SERIES',
      style: estiloTituloFirma(context, const TextStyle(fontSize: 14)),
    ),
  ),
);

Finder get _linea => find.byKey(const ValueKey('tituloFirmaLinea'));

Finder get _subrayado => find.descendant(
  of: find.byType(TituloConFirma),
  matching: find.byType(CustomPaint),
);

void main() {
  tearDown(() => aplicarIdentidadEquipada(null));

  testWidgets('Profundidad: estrellita en points y línea con degradado', (
    tester,
  ) async {
    aplicarIdentidadEquipada('TEMA_PROFUNDIDAD');
    await tester.pumpWidget(_app(_titulo()));

    final icono = tester.widget<Icon>(find.byIcon(LucideIcons.sparkle));
    expect(
      icono.color,
      tokens(tester.element(find.byType(TituloConFirma))).points,
    );
    expect(icono.size, 14);

    final deco = tester.widget<Container>(_linea).decoration as BoxDecoration;
    expect(deco.gradient, isA<LinearGradient>());
    expect(deco.boxShadow, isNull);

    final texto = tester.widget<Text>(find.text('TUS SERIES'));
    expect(texto.style!.letterSpacing, 2.2);
    expect(texto.style!.fontWeight, FontWeight.w700);
  });

  testWidgets('Neotokyo+: sin icono, línea con resplandor y neón en el texto', (
    tester,
  ) async {
    aplicarIdentidadEquipada('TEMA_NEOTOKYO_PLUS');
    await tester.pumpWidget(_app(_titulo()));

    expect(find.byIcon(LucideIcons.sparkle), findsNothing);
    final deco = tester.widget<Container>(_linea).decoration as BoxDecoration;
    expect(deco.gradient, isA<LinearGradient>());
    expect(deco.boxShadow, isNotEmpty);

    final texto = tester.widget<Text>(find.text('TUS SERIES'));
    expect(texto.style!.shadows, isNotEmpty);
    expect(texto.style!.letterSpacing, isNull);
  });

  testWidgets('Dulce: sin icono ni línea recta, con subrayado a lápiz', (
    tester,
  ) async {
    aplicarIdentidadEquipada('TEMA_DULCE');
    await tester.pumpWidget(_app(_titulo()));

    expect(find.byIcon(LucideIcons.sparkle), findsNothing);
    expect(_linea, findsNothing);
    expect(_subrayado, findsOneWidget);
    final texto = tester.widget<Text>(find.text('TUS SERIES'));
    expect(texto.style!.shadows, isNull);
    expect(texto.style!.letterSpacing, isNull);
  });

  testWidgets('linea: false quita la línea', (tester) async {
    aplicarIdentidadEquipada('TEMA_PROFUNDIDAD');
    await tester.pumpWidget(_app(_titulo(linea: false)));
    expect(_linea, findsNothing);
    expect(find.text('TUS SERIES'), findsOneWidget);
  });

  for (final codigo in [
    'TEMA_PROFUNDIDAD',
    'TEMA_NEOTOKYO_PLUS',
    'TEMA_DULCE',
  ]) {
    testWidgets('$codigo: a letra 2,0 no se desborda en 320 px', (
      tester,
    ) async {
      aplicarIdentidadEquipada(codigo);
      await tester.pumpWidget(
        _app(_titulo(final_: const Text('Ver todo')), escala: 2.0, ancho: 320),
      );
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('la semántica es solo el texto', (tester) async {
    aplicarIdentidadEquipada('TEMA_PROFUNDIDAD');
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(_app(_titulo()));

    final nodo = tester.getSemantics(find.text('TUS SERIES'));
    expect(nodo.label, 'TUS SERIES');
    expect(
      find.descendant(
        of: find.byType(TituloConFirma),
        matching: find.byType(ExcludeSemantics),
      ),
      findsWidgets,
    );
    // Ningún otro nodo con etiqueta dentro del título.
    final raiz = tester.getSemantics(find.byType(TituloConFirma));
    var etiquetas = <String>[];
    void visita(SemanticsNode n) {
      if (n.label.isNotEmpty) etiquetas.add(n.label);
      n.visitChildren((h) {
        visita(h);
        return true;
      });
    }

    visita(raiz);
    expect(etiquetas, ['TUS SERIES']);
    handle.dispose();
  });
}
