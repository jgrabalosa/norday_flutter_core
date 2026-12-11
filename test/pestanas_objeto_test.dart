import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:norday_flutter_core/l10n/norday_core_localizations.dart';
import 'package:norday_flutter_core/theme/app_theme.dart';
import 'package:norday_flutter_core/theme/identidades_paleta.dart';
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

  double contraste(Color a, Color b) {
    final la = a.computeLuminance();
    final lb = b.computeLuminance();
    final claro = la > lb ? la : lb;
    final oscuro = la > lb ? lb : la;
    return (claro + 0.05) / (oscuro + 0.05);
  }

  testWidgets('en las tres identidades: texto en successText (4,5) y punto '
      'en primaryTrazo (3)', (tester) async {
    final inicial = identidadEquipadaNotifier.value.codigo;
    addTearDown(() => aplicarIdentidadEquipada(inicial));
    for (final identidad in catalogoIdentidades.values) {
      // Los widgets leen los tokens de la identidad equipada.
      aplicarIdentidadEquipada(identidad.codigo);
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('es'),
          localizationsDelegates:
              NordayCoreLocalizations.localizationsDelegates,
          supportedLocales: NordayCoreLocalizations.supportedLocales,
          theme: AppTheme.deTema(identidad.tokens),
          home: Scaffold(
            body: PestanasObjeto(
              prefijoClave: 'hoja_',
              elegida: 'b',
              alElegir: (_) {},
              pestanas: const [
                PestanaObjeto(id: 'a', nombre: 'Uno'),
                PestanaObjeto(id: 'b', nombre: 'Dos', hayNuevas: true),
              ],
            ),
          ),
        ),
      );
      // El cambio de tema se interpola: se espera a que termine.
      await tester.pumpAndSettle();
      final t = identidad.tokens;
      final dos = tester.widget<Text>(find.text('Dos')).style!;
      expect(dos.color, t.successText, reason: identidad.codigo);
      expect(contraste(dos.color!, t.surface), greaterThanOrEqualTo(4.5));
      expect(contraste(dos.color!, t.bg), greaterThanOrEqualTo(4.5));
      final punto = tester.widget<Container>(
        find.byKey(const ValueKey('hoja_punto_b')),
      );
      final color = (punto.decoration! as BoxDecoration).color;
      expect(color, t.primaryTrazo, reason: identidad.codigo);
      expect(contraste(color!, t.surface), greaterThanOrEqualTo(3));
    }
  });

  testWidgets('la elegida va en negrita y successText; las demás, atenuadas', (
    tester,
  ) async {
    await montar(tester, elegida: 'c', alElegir: (_) {});
    final t = tokens(tester.element(find.byType(PestanasObjeto)));
    final tres = tester.widget<Text>(find.text('Tres')).style!;
    final uno = tester.widget<Text>(find.text('Uno')).style!;
    expect(tres.color, t.successText);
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

  Future<void> montarAncho(
    WidgetTester tester, {
    required bool repartidas,
    double ancho = 360,
  }) => tester.pumpWidget(
    MaterialApp(
      locale: const Locale('es'),
      localizationsDelegates: NordayCoreLocalizations.localizationsDelegates,
      supportedLocales: NordayCoreLocalizations.supportedLocales,
      theme: AppTheme.deTema(temaEquipadoNotifier.value),
      home: Scaffold(
        body: Align(
          alignment: Alignment.topLeft,
          child: SizedBox(
            width: ancho,
            child: PestanasObjeto(
              repartidas: repartidas,
              elegida: 'a',
              alElegir: (_) {},
              pestanas: const [
                PestanaObjeto(id: 'a', nombre: 'Uno'),
                PestanaObjeto(id: 'b', nombre: 'Dos', hayNuevas: true),
                PestanaObjeto(id: 'c', nombre: 'Tres'),
              ],
            ),
          ),
        ),
      ),
    ),
  );

  testWidgets('sin repartidas, las posiciones de siempre: la primera a 12 + 4 '
      'del borde y juntas', (tester) async {
    await montarAncho(tester, repartidas: false);
    final a = tester.getRect(find.byKey(const ValueKey('hoja_pestana_a')));
    final b = tester.getRect(find.byKey(const ValueKey('hoja_pestana_b')));
    expect(a.left, 16);
    // 4 de relleno de fuera a cada lado: 8 entre una y otra.
    expect(b.left - a.right, 8);
    final c = tester.getRect(find.byKey(const ValueKey('hoja_pestana_c')));
    expect(c.right, lessThan(300));
  });

  testWidgets('repartidas: la primera empieza a 8 y la última acaba a 8 del '
      'borde derecho', (tester) async {
    await montarAncho(tester, repartidas: true);
    final a = tester.getRect(find.byKey(const ValueKey('hoja_pestana_a')));
    final c = tester.getRect(find.byKey(const ValueKey('hoja_pestana_c')));
    expect(a.left, AppSpacing.sm);
    expect(c.right, 360 - AppSpacing.sm);
    // El texto de la primera, a 16 del borde.
    expect(tester.getTopLeft(find.text('Uno')).dx, closeTo(16, 1));
  });

  testWidgets('repartidas sin sitio: se desplazan, sin error', (tester) async {
    await montarAncho(tester, repartidas: true, ancho: 120);
    expect(tester.takeException(), isNull);
    await tester.drag(
      find.byType(SingleChildScrollView),
      const Offset(-200, 0),
    );
    await tester.pump();
    expect(tester.takeException(), isNull);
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
