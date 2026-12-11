import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:norday_flutter_core/l10n/norday_core_localizations.dart';
import 'package:norday_flutter_core/theme/app_theme.dart';
import 'package:norday_flutter_core/theme/identidades_paleta.dart';
import 'package:norday_flutter_core/widgets/animacion_puntos.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  GoogleFonts.config.allowRuntimeFetching = false;

  final identidadInicial = identidadEquipadaNotifier.value;
  tearDown(() => aplicarIdentidadEquipada(identidadInicial.codigo));

  Future<void> montar(WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.deTema(temaEquipadoNotifier.value),
        locale: const Locale('es'),
        localizationsDelegates: NordayCoreLocalizations.localizationsDelegates,
        supportedLocales: NordayCoreLocalizations.supportedLocales,
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () => AnimacionPuntos.mostrar(context, 25),
              child: const Text('dar'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('dar'));
    await tester.pump();
  }

  Rect rect(WidgetTester tester) => tester.getRect(find.text('+25 monedas'));

  testWidgets('con «reducir movimiento» el «+X» ni sube ni crece', (
    tester,
  ) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await montar(tester);
    final inicial = rect(tester);
    await tester.pump(const Duration(milliseconds: 300));
    expect(rect(tester), inicial);
    await tester.pump(const Duration(milliseconds: 400));
    expect(rect(tester), inicial);
    await tester.pump(const Duration(seconds: 2));
  });

  testWidgets('sin «reducir movimiento» el «+X» sube', (tester) async {
    await montar(tester);
    final inicial = rect(tester);
    await tester.pump(const Duration(milliseconds: 700));
    expect(rect(tester).top, lessThan(inicial.top));
    await tester.pump(const Duration(seconds: 2));
  });
}
