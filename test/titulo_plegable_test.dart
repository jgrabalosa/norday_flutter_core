import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:norday_flutter_core/widgets/objeto/titulo_plegable.dart';

void main() {
  Widget app({
    bool abierta = false,
    double escala = 1,
    String texto = 'Navidad · 1 de 3 tuyas',
    VoidCallback? alTocar,
  }) => MaterialApp(
    home: MediaQuery(
      data: MediaQueryData(textScaler: TextScaler.linear(escala)),
      child: Scaffold(
        body: Center(
          child: SizedBox(
            width: 360,
            child: TituloPlegable(
              texto: texto,
              abierta: abierta,
              alTocar: alTocar ?? () {},
              pistaAbrir: 'desplegar',
              pistaPlegar: 'plegar',
            ),
          ),
        ),
      ),
    ),
  );

  testWidgets('es un botón con estado y su pista', (tester) async {
    final semantica = tester.ensureSemantics();
    for (final abierta in [false, true]) {
      await tester.pumpWidget(app(abierta: abierta));
      expect(
        tester.getSemantics(find.byType(TituloPlegable)),
        isSemantics(
          label: 'Navidad · 1 de 3 tuyas',
          isButton: true,
          hasExpandedState: true,
          isExpanded: abierta,
          onTapHint: abierta ? 'plegar' : 'desplegar',
        ),
      );
    }
    semantica.dispose();
  });

  testWidgets('mide 48 dp como mínimo, lleva la flecha y se puede tocar', (
    tester,
  ) async {
    var veces = 0;
    await tester.pumpWidget(app(alTocar: () => veces++));
    expect(
      tester.getSize(find.byType(TituloPlegable)).height,
      greaterThanOrEqualTo(48),
    );
    expect(find.byIcon(LucideIcons.chevronDown), findsOneWidget);
    await tester.tap(find.byType(TituloPlegable));
    expect(veces, 1);
  });

  testWidgets('con letra ×3 en 360 de ancho el texto parte líneas y no se '
      'sale', (tester) async {
    await tester.pumpWidget(app(escala: 3));
    expect(tester.takeException(), isNull);
    final caja = tester.getRect(find.byType(TituloPlegable));
    final texto = tester.getRect(find.text('Navidad · 1 de 3 tuyas'));
    final flecha = tester.getRect(find.byIcon(LucideIcons.chevronDown));
    expect(texto.left, greaterThanOrEqualTo(caja.left));
    expect(texto.right, lessThanOrEqualTo(flecha.left));
    expect(flecha.right, lessThanOrEqualTo(caja.right));
    // Más de una línea: más alto que un renglón.
    expect(texto.height, greaterThan(48));
  });
}
