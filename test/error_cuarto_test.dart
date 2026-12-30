import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:norday_flutter_core/l10n/norday_core_localizations.dart';
import 'package:norday_flutter_core/theme/app_theme.dart';
import 'package:norday_flutter_core/widgets/esqueleto_cuarto.dart';

/// El error del cuarto de Nori no se desborda: si no cabe, se desplaza.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  GoogleFonts.config.allowRuntimeFetching = false;

  Future<int Function()> montar(
    WidgetTester tester, {
    required Size tamano,
    required double letra,
  }) async {
    tester.view.physicalSize = tamano;
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = letra;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    var veces = 0;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.deTema(temaEquipadoNotifier.value),
        locale: const Locale('es'),
        localizationsDelegates: NordayCoreLocalizations.localizationsDelegates,
        supportedLocales: NordayCoreLocalizations.supportedLocales,
        home: Scaffold(
          body: ErrorCuarto(
            texto: 'No hay conexión. Comprueba tu internet y prueba otra vez.',
            alReintentar: () => veces++,
          ),
        ),
      ),
    );
    await tester.pump();
    return () => veces;
  }

  final boton = find.byKey(const ValueKey('error_cuarto_reintentar'));

  testWidgets('a 320 con la letra al doble, sin desbordes y con «Reintentar» a '
      'mano', (tester) async {
    final veces = await montar(tester, tamano: const Size(320, 560), letra: 2);
    expect(tester.takeException(), isNull);
    await tester.ensureVisible(boton);
    await tester.pump();
    await tester.tap(boton);
    expect(veces(), 1);
  });

  testWidgets('si cabe, sigue en el centro', (tester) async {
    await montar(tester, tamano: const Size(390, 844), letra: 1);
    final caja = tester.getRect(find.byKey(const ValueKey('error_cuarto')));
    expect(caja.center.dx, closeTo(195, 0.5));
    expect(caja.center.dy, closeTo(422, 0.5));
  });
}
