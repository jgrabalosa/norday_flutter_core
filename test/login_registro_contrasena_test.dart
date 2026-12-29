import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:norday_flutter_core/l10n/norday_core_localizations.dart';
import 'package:norday_flutter_core/screens/login_screen.dart';
import 'package:norday_flutter_core/services/api_service_core.dart';
import 'package:norday_flutter_core/services/contrasena.dart';
import 'package:norday_flutter_core/widgets/campo_identidad.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Una contraseña nueva lleva 8 caracteres o más (P9, D-157); entrar con una
/// más corta de antes sigue valiendo.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  GoogleFonts.config.allowRuntimeFetching = false;

  final rutas = <String>[];
  final falso = MockClient((p) async {
    // El manifiesto del arte (Nori vestida) no cuenta.
    if (!p.url.path.startsWith('/arte/')) rutas.add(p.url.path);
    return http.Response('', 401);
  });
  http.runWithClient(() => ApiServiceCore.cliente, () => falso);
  final l = lookupNordayCoreLocalizations(const Locale('es'));

  setUp(() {
    rutas.clear();
    SharedPreferences.setMockInitialValues({});
  });

  Future<void> montar(WidgetTester tester) async {
    tester.view.physicalSize = const Size(800, 1800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('es'),
        localizationsDelegates: NordayCoreLocalizations.localizationsDelegates,
        supportedLocales: NordayCoreLocalizations.supportedLocales,
        home: LoginScreen(destinoTrasLogin: (_, _) => const Text('destino')),
      ),
    );
    await tester.pump(const Duration(milliseconds: 100));
  }

  Future<void> escribir(WidgetTester tester, String clave) async {
    await tester.enterText(
      find.widgetWithText(CampoIdentidad, l.perfilLabelEmail),
      'ana@example.com',
    );
    await tester.enterText(
      find.widgetWithText(CampoIdentidad, l.loginLabelContrasena),
      clave,
    );
  }

  Future<void> pulsarPrincipal(WidgetTester tester, String texto) async {
    await tester.tap(find.text(texto).last);
    for (var i = 0; i < 6; i++) {
      await tester.runAsync(() => Future<void>.delayed(Duration.zero));
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  test('ocho es el mínimo', () {
    expect(contrasenaValida('1234567'), isFalse);
    expect(contrasenaValida('12345678'), isTrue);
  });

  testWidgets('registro con 7: lo dice y no llama al servidor', (tester) async {
    await montar(tester);
    await tester.tap(find.text(l.loginRegistrarse).first);
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text(l.perfilMinimo8), findsOneWidget);

    await escribir(tester, '1234567');
    await pulsarPrincipal(tester, l.loginCrearCuenta);
    expect(find.text(l.perfilMinimo8), findsNWidgets(2));
    expect(rutas, isEmpty);
  });

  testWidgets('entrar con 6 sigue llamando al servidor', (tester) async {
    await montar(tester);
    expect(find.text(l.perfilMinimo8), findsNothing);
    await escribir(tester, '123456');
    await pulsarPrincipal(tester, l.loginIniciarSesion);
    expect(rutas, isNotEmpty);
  });
}
