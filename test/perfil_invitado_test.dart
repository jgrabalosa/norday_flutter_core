import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:norday_flutter_core/l10n/norday_core_localizations.dart';
import 'package:norday_flutter_core/l10n/textos_app.dart';
import 'package:norday_flutter_core/screens/perfil_screen.dart';
import 'package:norday_flutter_core/services/api_service_core.dart';
import 'package:norday_flutter_core/widgets/campo_identidad.dart';
import 'package:norday_flutter_core/widgets/fila_cuenta.dart';
import 'package:norday_flutter_core/widgets/skeleton.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// El Perfil de un invitado (T-107f).
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  GoogleFonts.config.allowRuntimeFetching = false;

  final falso = MockClient((_) async => http.Response('', 500));
  http.runWithClient(() => ApiServiceCore.cliente, () => falso);

  Future<void> asentar(WidgetTester tester) async {
    for (var i = 0; i < 6; i++) {
      await tester.runAsync(() => Future<void>.delayed(Duration.zero));
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  Future<void> montar(
    WidgetTester tester,
    String proveedor, {
    bool esperar = true,
  }) async {
    SharedPreferences.setMockInitialValues({
      'usuarioId': 7,
      'nombre': 'Ana',
      'username': 'ana',
      'email': 'ana@example.com',
      'proveedorAuth': proveedor,
    });
    FlutterSecureStorage.setMockInitialValues({'token': 'tok'});
    tester.view.physicalSize = const Size(800, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('es'),
        localizationsDelegates: NordayCoreLocalizations.localizationsDelegates,
        supportedLocales: NordayCoreLocalizations.supportedLocales,
        home: PerfilScreen(
          usuarioId: 7,
          destinoTrasLogin: (_, _) => const Text('destino'),
        ),
      ),
    );
    if (esperar) await asentar(tester);
  }

  testWidgets('mientras carga: esqueleto, sin spinner; al cargar, el perfil', (
    tester,
  ) async {
    await montar(tester, 'LOCAL', esperar: false);
    expect(find.byKey(const Key('esqueleto_perfil')), findsOneWidget);
    expect(find.byType(SkeletonPulso), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(find.text('Eliminar mi cuenta'), findsNothing);

    await asentar(tester);
    expect(find.byKey(const Key('esqueleto_perfil')), findsNothing);
    expect(find.text('Eliminar mi cuenta'), findsOneWidget);
  });

  testWidgets(
    'invitado: sin correo, con Guardar mi cuenta y Borrar mis datos',
    (tester) async {
      await montar(tester, 'INVITADO');
      expect(find.byType(CampoIdentidad), findsNothing);
      expect(find.text('Guardar mi cuenta'), findsOneWidget);
      expect(find.textContaining('solo están en este móvil'), findsOneWidget);
      expect(find.text('Borrar mis datos'), findsOneWidget);
      expect(find.text('Eliminar mi cuenta'), findsNothing);
    },
  );

  testWidgets('invitado: el primer diálogo habla de datos, no de cuenta', (
    tester,
  ) async {
    await montar(tester, 'INVITADO');
    await tester.tap(find.text('Borrar mis datos'));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('¿Borrar tus datos?'), findsOneWidget);
  });

  testWidgets('invitado: sin registrar, los textos de siempre', (tester) async {
    await montar(tester, 'INVITADO');
    final l = lookupNordayCoreLocalizations(const Locale('es'));
    expect(find.text(l.perfilInvitadoTexto), findsOneWidget);
    await tester.tap(find.text('Borrar mis datos'));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text(l.perfilInvitadoBorrarCuerpo), findsOneWidget);
  });

  testWidgets('invitado: registrados, los textos de la app', (tester) async {
    addTearDown(TextosApp.reiniciar);
    TextosApp.registrar(
      invitadoPerfil: (_) => 'Perfil de Focus',
      invitadoBorrar: (_) => 'Borrar de Focus',
    );
    await montar(tester, 'INVITADO');
    final l = lookupNordayCoreLocalizations(const Locale('es'));
    expect(find.text('Perfil de Focus'), findsOneWidget);
    expect(find.text(l.perfilInvitadoTexto), findsNothing);
    await tester.tap(find.text('Borrar mis datos'));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Borrar de Focus'), findsOneWidget);
    expect(find.text(l.perfilInvitadoBorrarCuerpo), findsNothing);
  });

  testWidgets('cuenta LOCAL: como siempre', (tester) async {
    await montar(tester, 'LOCAL');
    expect(find.widgetWithText(FilaCuenta, 'Nombre'), findsOneWidget);
    expect(find.text('ana@example.com'), findsOneWidget);
    expect(find.text('Eliminar mi cuenta'), findsOneWidget);
    expect(find.text('Guardar mi cuenta'), findsNothing);
    expect(find.text('Borrar mis datos'), findsNothing);
  });
}
