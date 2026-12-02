import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:norday_flutter_core/l10n/norday_core_localizations.dart';
import 'package:norday_flutter_core/screens/login_screen.dart';
import 'package:norday_flutter_core/services/analytics_service.dart';
import 'package:norday_flutter_core/services/api_service_core.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Entrar o registrarse con Google se mide igual que con correo (T-107j).
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  GoogleFonts.config.allowRuntimeFetching = false;

  final eventos = <(String, Map<String, Object>)>[];
  final ids = <String>[];
  final l = lookupNordayCoreLocalizations(const Locale('es'));
  final originalEnviar = AnalyticsCore.enviarEvento;
  final originalFijar = AnalyticsCore.fijarUsuario;

  setUp(() {
    eventos.clear();
    ids.clear();
    AnalyticsCore.enviarEvento = (n, p) async => eventos.add((n, p));
    AnalyticsCore.fijarUsuario = (id) async => ids.add(id);
    SharedPreferences.setMockInitialValues({'usuarioId': 55});
    FlutterSecureStorage.setMockInitialValues({'token': 'tok'});
  });

  tearDown(() {
    AnalyticsCore.enviarEvento = originalEnviar;
    AnalyticsCore.fijarUsuario = originalFijar;
    LoginScreen.entrarConGoogle = ApiServiceCore.loginConGoogle;
  });

  Future<void> pulsarGoogle(WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('es'),
        localizationsDelegates: NordayCoreLocalizations.localizationsDelegates,
        supportedLocales: NordayCoreLocalizations.supportedLocales,
        home: LoginScreen(destinoTrasLogin: (_, _) => const Text('destino')),
      ),
    );
    await tester.pump(const Duration(milliseconds: 100));
    final boton = find.text(l.loginContinuarGoogle);
    await tester.ensureVisible(boton);
    await tester.tap(boton);
    for (var i = 0; i < 6; i++) {
      await tester.runAsync(() => Future<void>.delayed(Duration.zero));
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  testWidgets('Google con cuenta nueva: registro_completado google', (
    tester,
  ) async {
    LoginScreen.entrarConGoogle = () async => true;
    await pulsarGoogle(tester);

    expect(ids, ['55']);
    expect(eventos.first.$1, 'registro_completado');
    expect(eventos.first.$2, {'metodo': 'google', 'desde_invitado': 'no'});
  });

  testWidgets('Google con cuenta existente: login google', (tester) async {
    LoginScreen.entrarConGoogle = () async => false;
    await pulsarGoogle(tester);

    expect(ids, ['55']);
    expect(eventos.first.$1, 'login');
    expect(eventos.first.$2, {'metodo': 'google'});
  });

  testWidgets('Google cancelado: no manda nada', (tester) async {
    LoginScreen.entrarConGoogle = () async => null;
    await pulsarGoogle(tester);

    expect(eventos, isEmpty);
    expect(ids, isEmpty);
  });
}
