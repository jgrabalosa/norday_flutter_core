import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:norday_flutter_core/l10n/norday_core_localizations.dart';
import 'package:norday_flutter_core/screens/perfil_screen.dart';
import 'package:norday_flutter_core/services/api_service_core.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// T-264: «Cerrar sesión» en el Perfil (salió del Menú).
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
    VoidCallback? alCerrarSesion,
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
          alCerrarSesion: alCerrarSesion,
        ),
      ),
    );
    await asentar(tester);
  }

  testWidgets(
    'con cuenta y alCerrarSesion: sale, por encima de Zona de peligro',
    (tester) async {
      await montar(tester, 'LOCAL', alCerrarSesion: () {});
      final boton = find.byKey(const Key('perfil_cerrar_sesion'));
      expect(boton, findsOneWidget);
      expect(
        tester.getTopLeft(boton).dy,
        lessThan(tester.getTopLeft(find.text('Eliminar mi cuenta')).dy),
      );
    },
  );

  testWidgets('confirmar lo llama una vez', (tester) async {
    var llamadas = 0;
    await montar(tester, 'LOCAL', alCerrarSesion: () => llamadas++);
    await tester.tap(find.byKey(const Key('perfil_cerrar_sesion')));
    await tester.pump(const Duration(milliseconds: 400));
    expect(llamadas, 0);
    await tester.tap(find.byKey(const Key('cerrar_sesion_confirmar')));
    await tester.pump(const Duration(milliseconds: 400));
    expect(llamadas, 1);
  });

  testWidgets('cancelar no lo llama', (tester) async {
    var llamadas = 0;
    await montar(tester, 'LOCAL', alCerrarSesion: () => llamadas++);
    await tester.tap(find.byKey(const Key('perfil_cerrar_sesion')));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.tap(find.byKey(const Key('cerrar_sesion_cancelar')));
    await tester.pump(const Duration(milliseconds: 400));
    expect(llamadas, 0);
  });

  testWidgets('sin alCerrarSesion no sale', (tester) async {
    await montar(tester, 'LOCAL');
    expect(find.byKey(const Key('perfil_cerrar_sesion')), findsNothing);
  });

  testWidgets('con un invitado no sale', (tester) async {
    await montar(tester, 'INVITADO', alCerrarSesion: () {});
    expect(find.byKey(const Key('perfil_cerrar_sesion')), findsNothing);
  });
}
