import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:norday_flutter_core/l10n/norday_core_localizations.dart';
import 'package:norday_flutter_core/screens/perfil_screen.dart';
import 'package:norday_flutter_core/services/api_service_core.dart';
import 'package:norday_flutter_core/services/politica_privacidad.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// El enlace a la política de privacidad en el Perfil (Play lo pide dentro de
/// la app, además de en la ficha).
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  GoogleFonts.config.allowRuntimeFetching = false;

  final falso = MockClient((_) async => http.Response('', 500));
  http.runWithClient(() => ApiServiceCore.cliente, () => falso);

  final abiertas = <Uri>[];
  var resultado = true;

  setUp(() {
    abiertas.clear();
    resultado = true;
    abrirEnlacePrivacidad = (uri) async {
      abiertas.add(uri);
      return resultado;
    };
  });
  tearDown(reiniciarPoliticaPrivacidadParaTest);

  Future<void> asentar(WidgetTester tester) async {
    for (var i = 0; i < 6; i++) {
      await tester.runAsync(() => Future<void>.delayed(Duration.zero));
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  Future<void> montar(WidgetTester tester, String proveedor) async {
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
          alCerrarSesion: () {},
        ),
      ),
    );
    await asentar(tester);
  }

  final enlace = find.byKey(const Key('perfil_privacidad'));

  testWidgets('con cuenta: sale al final, debajo de «Eliminar mi cuenta»', (
    tester,
  ) async {
    await montar(tester, 'LOCAL');
    expect(enlace, findsOneWidget);
    expect(find.text('Política de privacidad'), findsOneWidget);
    expect(
      tester.getTopLeft(enlace).dy,
      greaterThan(tester.getTopLeft(find.text('Eliminar mi cuenta')).dy),
    );
  });

  testWidgets('con un invitado también sale', (tester) async {
    await montar(tester, 'INVITADO');
    expect(enlace, findsOneWidget);
  });

  testWidgets('tocarlo abre la política de Play, una vez', (tester) async {
    await montar(tester, 'LOCAL');
    await tester.tap(enlace);
    await asentar(tester);
    expect(abiertas, [Uri.parse('https://api.norday.app/privacidad.html')]);
    expect(find.text('No se ha podido abrir el navegador.'), findsNothing);
  });

  testWidgets('si no se puede abrir, lo avisa', (tester) async {
    resultado = false;
    await montar(tester, 'LOCAL');
    await tester.tap(enlace);
    await asentar(tester);
    expect(find.text('No se ha podido abrir el navegador.'), findsOneWidget);
  });

  test('abrirPoliticaPrivacidad no lanza aunque falle el navegador', () async {
    abrirEnlacePrivacidad = (_) async => throw Exception('sin navegador');
    expect(await abrirPoliticaPrivacidad(), isFalse);
  });
}
