import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:norday_flutter_core/l10n/norday_core_localizations.dart';
import 'package:norday_flutter_core/theme/app_theme.dart';
import 'package:norday_flutter_core/widgets/objeto/pestanas_objeto.dart';

/// T-146: las pestañas comunes de la hoja del cuarto y de la Tienda.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  GoogleFonts.config.allowRuntimeFetching = false;

  Future<void> montar(
    WidgetTester tester, {
    String elegida = 'a',
    required ValueChanged<String> alElegir,
    String prefijo = 'hoja_',
  }) => tester.pumpWidget(
    MaterialApp(
      locale: const Locale('es'),
      localizationsDelegates: NordayCoreLocalizations.localizationsDelegates,
      supportedLocales: NordayCoreLocalizations.supportedLocales,
      theme: AppTheme.deTema(temaEquipadoNotifier.value),
      home: Scaffold(
        body: PestanasObjeto(
          prefijoClave: prefijo,
          elegida: elegida,
          alElegir: alElegir,
          pestanas: const [
            PestanaObjeto(id: 'a', nombre: 'Uno'),
            PestanaObjeto(id: 'b', nombre: 'Dos', hayNuevas: true),
            PestanaObjeto(id: 'c', nombre: 'Tres'),
          ],
        ),
      ),
    ),
  );

  testWidgets('tocar otra pestaña llama a alElegir; la elegida, no', (
    tester,
  ) async {
    final elegidas = <String>[];
    await montar(tester, alElegir: elegidas.add);
    await tester.tap(find.byKey(const ValueKey('hoja_pestana_a')));
    expect(elegidas, isEmpty);
    await tester.tap(find.byKey(const ValueKey('hoja_pestana_c')));
    expect(elegidas, ['c']);
  });

  testWidgets('la elegida va en negrita y primary; las demás, atenuadas', (
    tester,
  ) async {
    await montar(tester, elegida: 'c', alElegir: (_) {});
    final t = tokens(tester.element(find.byType(PestanasObjeto)));
    final tres = tester.widget<Text>(find.text('Tres')).style!;
    final uno = tester.widget<Text>(find.text('Uno')).style!;
    expect(tres.color, t.primary);
    expect(tres.fontWeight, FontWeight.w700);
    expect(uno.color, t.textMuted);
    expect(uno.fontWeight, isNot(FontWeight.w700));
  });

  testWidgets('el punto de nuevo sólo sale en la pestaña con novedades', (
    tester,
  ) async {
    await montar(tester, alElegir: (_) {});
    expect(find.byKey(const ValueKey('hoja_punto_b')), findsOneWidget);
    expect(find.byKey(const ValueKey('hoja_punto_a')), findsNothing);
    expect(
      tester.getSize(find.byKey(const ValueKey('hoja_punto_b'))),
      const Size(8, 8),
    );
  });

  testWidgets('el prefijo cambia las claves', (tester) async {
    await montar(tester, prefijo: 'tienda_', alElegir: (_) {});
    expect(find.byKey(const ValueKey('tienda_pestana_a')), findsOneWidget);
    expect(find.byKey(const ValueKey('tienda_punto_b')), findsOneWidget);
    expect(find.byKey(const ValueKey('hoja_pestana_a')), findsNothing);
  });

  testWidgets('TalkBack: botón, elegida y «Nuevo»', (tester) async {
    final semantica = tester.ensureSemantics();
    await montar(tester, alElegir: (_) {});
    expect(
      tester.getSemantics(find.byKey(const ValueKey('hoja_pestana_a'))),
      matchesSemantics(
        label: 'Uno',
        isButton: true,
        isSelected: true,
        hasSelectedState: true,
      ),
    );
    expect(
      tester.getSemantics(find.byKey(const ValueKey('hoja_pestana_b'))),
      matchesSemantics(
        label: 'Dos, Nuevo',
        isButton: true,
        isSelected: false,
        hasSelectedState: true,
      ),
    );
    semantica.dispose();
  });

  testWidgets('cada pestaña mide al menos 48 × 48', (tester) async {
    await montar(tester, alElegir: (_) {});
    for (final id in ['a', 'b', 'c']) {
      final tamano = tester.getSize(find.byKey(ValueKey('hoja_pestana_$id')));
      expect(tamano.width, greaterThanOrEqualTo(48), reason: id);
      expect(tamano.height, greaterThanOrEqualTo(48), reason: id);
    }
  });
}
