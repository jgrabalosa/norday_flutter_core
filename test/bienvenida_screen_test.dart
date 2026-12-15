import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:norday_flutter_core/l10n/norday_core_localizations.dart';
import 'package:norday_flutter_core/l10n/textos_app.dart';
import 'package:norday_flutter_core/models/usuario.dart';
import 'package:norday_flutter_core/screens/bienvenida_screen.dart';
import 'package:norday_flutter_core/screens/eleccion_identidad_screen.dart';
import 'package:norday_flutter_core/screens/login_screen.dart';
import 'package:norday_flutter_core/services/analytics_service.dart';
import 'package:norday_flutter_core/services/api_error.dart';
import 'package:norday_flutter_core/services/api_service_core.dart';
import 'package:norday_flutter_core/services/sesion_invitado.dart';
import 'package:norday_flutter_core/theme/equipamiento.dart';
import 'package:norday_flutter_core/widgets/boton_google.dart';
import 'package:norday_flutter_core/widgets/nori_marca.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// La bienvenida (D-99, T-169): Nori y tres salidas.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  GoogleFonts.config.allowRuntimeFetching = false;

  const canalPermisos = MethodChannel(
    'flutter.baseflow.com/permissions/methods',
  );
  final l = lookupNordayCoreLocalizations(const Locale('es'));
  final eventos = <(String, Map<String, Object>)>[];
  final originalEnviar = AnalyticsCore.enviarEvento;
  final originalFijar = AnalyticsCore.fijarUsuario;

  Usuario usuario() => Usuario(
    usuarioId: 7,
    nombre: 'n',
    username: 'u',
    email: 'e@e.es',
    token: 't',
  );

  setUp(() {
    eventos.clear();
    AnalyticsCore.enviarEvento = (n, p) async => eventos.add((n, p));
    AnalyticsCore.fijarUsuario = (id) async {};
    SharedPreferences.setMockInitialValues({'usuarioId': 55});
    FlutterSecureStorage.setMockInitialValues({'token': 'tok'});
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(canalPermisos, (call) async {
          if (call.method == 'checkPermissionStatus') return 0;
          return null;
        });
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
    BienvenidaScreen.entrarComoInvitado =
        SesionInvitado.entrarComoInvitadoEnLaApp;
    Equipamiento.reiniciarParaTest();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(canalPermisos, null);
  });

  Future<void> montar(
    WidgetTester tester, {
    Widget Function(BuildContext, bool, bool?, int)? destinoTrasInvitado,
  }) async {
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('es'),
        localizationsDelegates: NordayCoreLocalizations.localizationsDelegates,
        supportedLocales: NordayCoreLocalizations.supportedLocales,
        home: BienvenidaScreen(
          destinoTrasLogin: (_, _) => const Text('destino'),
          destinoTrasInvitado: destinoTrasInvitado,
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 100));
  }

  Future<void> esperar(WidgetTester tester, Finder fin) async {
    for (var i = 0; i < 50 && fin.evaluate().isEmpty; i++) {
      await tester.runAsync(() => Future<void>.delayed(Duration.zero));
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(fin, findsOneWidget);
  }

  testWidgets('se ven los tres en orden y la nota', (tester) async {
    await montar(tester);
    final google = tester.getTopLeft(find.byType(BotonGoogle)).dy;
    final correo = tester.getTopLeft(find.text(l.bienvenidaEntrarCorreo)).dy;
    final sin = tester.getTopLeft(find.text(l.bienvenidaSinCuenta)).dy;
    expect(find.text(l.loginContinuarGoogle), findsOneWidget);
    expect(google < correo, isTrue);
    expect(correo < sin, isTrue);
    expect(find.text(l.bienvenidaSinCuentaNota), findsOneWidget);
  });

  testWidgets('sin registrar, la bienvenida no lleva pie', (tester) async {
    await montar(tester);
    expect(find.text('Pie de la app'), findsNothing);
  });

  testWidgets('H-02: sin registrar, Nori de marca; con noriBienvenida, el de '
      'la app', (tester) async {
    addTearDown(TextosApp.reiniciar);
    await montar(tester);
    expect(find.byKey(const Key('nori_de_la_app')), findsNothing);
    expect(find.byType(NoriMarca), findsOneWidget);

    TextosApp.registrar(
      noriBienvenida: (_) => const SizedBox(key: Key('nori_de_la_app')),
    );
    await montar(tester);
    expect(find.byKey(const Key('nori_de_la_app')), findsOneWidget);
    expect(find.byType(NoriMarca), findsNothing);
  });

  testWidgets('con pie: sale debajo de las tres opciones y de la nota', (
    tester,
  ) async {
    addTearDown(TextosApp.reiniciar);
    TextosApp.registrar(pieBienvenida: (_) => 'Pie de la app');
    await montar(tester);
    final pie = tester.getTopLeft(find.text('Pie de la app')).dy;
    expect(
      pie > tester.getTopLeft(find.text(l.bienvenidaSinCuenta)).dy,
      isTrue,
    );
    expect(
      pie > tester.getTopLeft(find.text(l.bienvenidaSinCuentaNota)).dy,
      isTrue,
    );
  });

  testWidgets('con pie, a 360×640 y letra ×2: sin desbordes y se alcanza', (
    tester,
  ) async {
    addTearDown(TextosApp.reiniciar);
    TextosApp.registrar(pieBienvenida: (_) => 'Pie de la app');
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('es'),
        localizationsDelegates: NordayCoreLocalizations.localizationsDelegates,
        supportedLocales: NordayCoreLocalizations.supportedLocales,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: const TextScaler.linear(2)),
          child: child!,
        ),
        home: BienvenidaScreen(destinoTrasLogin: (_, _) => const Text('d')),
      ),
    );
    await tester.pump(const Duration(milliseconds: 100));
    expect(tester.takeException(), isNull);
    await tester.ensureVisible(find.text('Pie de la app'));
    await tester.pump();
    expect(tester.takeException(), isNull);
    expect(find.text(l.bienvenidaEntrarCorreo), findsOneWidget);
  });

  testWidgets('Google bueno va al destino', (tester) async {
    LoginScreen.entrarConGoogle = () async => false;
    await montar(tester);
    await tester.tap(find.text(l.loginContinuarGoogle));
    await esperar(tester, find.text('destino'));
  });

  testWidgets('Google cancelado: aviso y sigue en la bienvenida', (
    tester,
  ) async {
    LoginScreen.entrarConGoogle = () async => null;
    await montar(tester);
    await tester.tap(find.text(l.loginContinuarGoogle));
    await esperar(tester, find.text(l.loginCancelado));
    expect(find.text(l.bienvenidaSinCuenta), findsOneWidget);
    expect(find.text('destino'), findsNothing);
  });

  testWidgets('«Entrar con mi correo» abre el login y atrás vuelve', (
    tester,
  ) async {
    await montar(tester);
    await tester.tap(find.text(l.bienvenidaEntrarCorreo));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.byType(LoginScreen), findsOneWidget);
    final nav = tester.state<NavigatorState>(find.byType(Navigator));
    nav.pop();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.byType(LoginScreen), findsNothing);
    expect(find.byType(BienvenidaScreen), findsOneWidget);
  });

  testWidgets('invitado bueno: destinoTrasInvitado con esNuevo y posee', (
    tester,
  ) async {
    BienvenidaScreen.entrarComoInvitado = () async =>
        (usuario: usuario(), esNuevo: true, posee: true);
    await montar(
      tester,
      destinoTrasInvitado: (_, nuevo, posee, id) =>
          Text('inv $nuevo $posee $id'),
    );
    await tester.tap(find.text(l.bienvenidaSinCuenta));
    await esperar(tester, find.text('inv true true 7'));
  });

  testWidgets('invitado sin destinoTrasInvitado y posee false: elección', (
    tester,
  ) async {
    BienvenidaScreen.entrarComoInvitado = () async =>
        (usuario: usuario(), esNuevo: true, posee: false);
    await montar(tester);
    await tester.tap(find.text(l.bienvenidaSinCuenta));
    await esperar(tester, find.byType(EleccionIdentidadScreen));
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('invitado sin red: aviso, sigue y se puede repetir', (
    tester,
  ) async {
    var llamadas = 0;
    BienvenidaScreen.entrarComoInvitado = () async {
      llamadas++;
      throw const ApiException(TipoErrorApi.sinConexion);
    };
    await montar(tester);
    await tester.tap(find.text(l.bienvenidaSinCuenta));
    await tester.pump();
    await tester.pump();
    expect(find.byIcon(LucideIcons.circleAlert), findsOneWidget);
    expect(find.byType(LoginScreen), findsNothing);
    expect(find.text(l.bienvenidaSinCuenta), findsOneWidget);
    expect(llamadas, 1);
    await tester.tap(find.text(l.bienvenidaSinCuenta));
    await tester.pump();
    await tester.pump();
    expect(llamadas, 2);
    expect(find.text('destino'), findsNothing);
  });

  testWidgets('eventos: vista una vez y una opción por toque', (tester) async {
    LoginScreen.entrarConGoogle = () async => null;
    BienvenidaScreen.entrarComoInvitado = () async =>
        throw const ApiException(TipoErrorApi.sinConexion);
    await montar(tester);
    expect(eventos.where((e) => e.$1 == 'bienvenida_vista').length, 1);

    await tester.tap(find.text(l.loginContinuarGoogle));
    await esperar(tester, find.text(l.loginCancelado));
    await tester.tap(find.text(l.bienvenidaSinCuenta));
    await tester.pump();
    await tester.pump();
    await tester.tap(find.text(l.bienvenidaEntrarCorreo));
    await tester.pump(const Duration(milliseconds: 600));

    final opciones = [
      for (final e in eventos)
        if (e.$1 == 'bienvenida_opcion') e.$2['opcion'],
    ];
    expect(opciones, ['google', 'invitado', 'correo']);
    expect(eventos.where((e) => e.$1 == 'bienvenida_vista').length, 1);
  });

  testWidgets('mientras entra, los tres están desactivados', (tester) async {
    final espera = Completer<bool?>();
    LoginScreen.entrarConGoogle = () => espera.future;
    await montar(tester);
    await tester.tap(find.text(l.loginContinuarGoogle));
    await tester.pump();

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    final google = tester.widget<BotonGoogle>(find.byType(BotonGoogle));
    expect(google.alPulsar, isNull);
    expect(
      tester
          .widget<OutlinedButton>(
            find.ancestor(
              of: find.text(l.bienvenidaEntrarCorreo),
              matching: find.byType(OutlinedButton),
            ),
          )
          .onPressed,
      isNull,
    );
    expect(
      tester
          .widget<TextButton>(
            find.ancestor(
              of: find.text(l.bienvenidaSinCuenta),
              matching: find.byType(TextButton),
            ),
          )
          .onPressed,
      isNull,
    );
    espera.complete(null);
    await tester.pump();
    await tester.pump();
  });
}
