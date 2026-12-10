import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:norday_flutter_core/l10n/norday_core_localizations.dart';
import 'package:norday_flutter_core/screens/login_screen.dart';
import 'package:norday_flutter_core/services/analytics_service.dart';
import 'package:norday_flutter_core/services/api_service_core.dart';
import 'package:norday_flutter_core/theme/equipamiento.dart';
import 'package:norday_flutter_core/widgets/boton_google.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Entrar o registrarse con Google se mide igual que con correo (T-107j).
///
/// Tras medir, el login sigue: permiso de avisos, preferencias y
/// `Equipamiento`. Aquí no se deja nada de eso al azar (T-143): con el canal
/// de permisos sin responder, el flujo llegaba o no a `Equipamiento` según lo
/// que tardara el motor, y si llegaba, el inventario fallaba y dejaba vivo el
/// reintento de 15 s («A Timer is still pending»). Por eso el permiso
/// contesta al momento, el inventario es fijo y se espera al destino.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  GoogleFonts.config.allowRuntimeFetching = false;

  const canalPermisos = MethodChannel(
    'flutter.baseflow.com/permissions/methods',
  );
  const denegado = 0;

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
    // Sin permiso de avisos: registrarSiHayPermiso vuelve al momento.
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(canalPermisos, (call) async {
          if (call.method == 'checkPermissionStatus') return denegado;
          return null;
        });
    // Inventario fijo, con identidad: sin fallo no hay reintento pendiente y
    // el login va directo al destino.
    Equipamiento.reiniciarParaTest();
    Equipamiento.obtenerInventario = (_) async => [
      {
        'equipado': true,
        'producto': {'codigo': 'TEMA_PROFUNDIDAD'},
      },
    ];
  });

  tearDown(() {
    AnalyticsCore.enviarEvento = originalEnviar;
    AnalyticsCore.fijarUsuario = originalFijar;
    LoginScreen.entrarConGoogle = ApiServiceCore.loginConGoogle;
    Equipamiento.reiniciarParaTest();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(canalPermisos, null);
  });

  /// Pulsa «Continuar con Google» y espera a que el flujo acabe, es decir, a
  /// que aparezca [fin]. Las preferencias van por HTTP (el cliente falso de
  /// `flutter test`, que contesta 400) y necesitan vueltas reales: se dan
  /// hasta que llega [fin], no un número fijo, para que el test acabe sin
  /// ninguna petición ni temporizador a medias.
  Future<void> pulsarGoogle(WidgetTester tester, Finder fin) async {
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
    // T-168: el login usa el botón único de Google.
    expect(
      find.widgetWithText(BotonGoogle, l.loginContinuarGoogle),
      findsOneWidget,
    );
    await tester.ensureVisible(boton);
    await tester.tap(boton);
    for (var i = 0; i < 50 && fin.evaluate().isEmpty; i++) {
      await tester.runAsync(() => Future<void>.delayed(Duration.zero));
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(fin, findsOneWidget);
  }

  testWidgets('Google con cuenta nueva: registro_completado google', (
    tester,
  ) async {
    LoginScreen.entrarConGoogle = () async => true;
    await pulsarGoogle(tester, find.text('destino'));

    expect(ids, ['55']);
    expect(eventos.first.$1, 'registro_completado');
    expect(eventos.first.$2, {'metodo': 'google', 'desde_invitado': 'no'});
  });

  testWidgets('Google con cuenta existente: login google', (tester) async {
    LoginScreen.entrarConGoogle = () async => false;
    await pulsarGoogle(tester, find.text('destino'));

    expect(ids, ['55']);
    expect(eventos.first.$1, 'login');
    expect(eventos.first.$2, {'metodo': 'google'});
  });

  testWidgets('Google cancelado: no manda nada', (tester) async {
    LoginScreen.entrarConGoogle = () async => null;
    await pulsarGoogle(tester, find.text(l.loginCancelado));

    expect(eventos, isEmpty);
    expect(ids, isEmpty);
  });
}
