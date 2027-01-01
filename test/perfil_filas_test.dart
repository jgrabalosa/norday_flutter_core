import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:norday_flutter_core/l10n/norday_core_localizations.dart';
import 'package:norday_flutter_core/screens/perfil_screen.dart';
import 'package:norday_flutter_core/services/api_service_core.dart';
import 'package:norday_flutter_core/widgets/avatar_usuario.dart';
import 'package:norday_flutter_core/widgets/aviso_error.dart';
import 'package:norday_flutter_core/widgets/campo_identidad.dart';
import 'package:norday_flutter_core/widgets/fila_cuenta.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Nombre, email y contraseña del Perfil como filas (T-185b).
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  GoogleFonts.config.allowRuntimeFetching = false;

  final falso = MockClient((_) async => http.Response('', 500));
  http.runWithClient(() => ApiServiceCore.cliente, () => falso);

  final llamadas = <List<Object>>[];

  setUp(() {
    llamadas.clear();
    PerfilScreen.actualizarUsuario =
        (id, nombre, username, email, {contrasena}) async {
          llamadas.add([id, nombre, username, email, ?contrasena]);
        };
  });

  Future<void> asentar(WidgetTester tester) async {
    for (var i = 0; i < 6; i++) {
      await tester.runAsync(() => Future<void>.delayed(Duration.zero));
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  Future<void> montar(
    WidgetTester tester,
    String proveedor, {
    String email = 'ana@example.com',
    Size tam = const Size(800, 2400),
  }) async {
    SharedPreferences.setMockInitialValues({
      'usuarioId': 7,
      'nombre': 'Ana',
      'username': 'ana',
      'email': email,
      'proveedorAuth': proveedor,
    });
    FlutterSecureStorage.setMockInitialValues({'token': 'tok'});
    tester.view.physicalSize = tam;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('es'),
        localizationsDelegates: NordayCoreLocalizations.localizationsDelegates,
        supportedLocales: NordayCoreLocalizations.supportedLocales,
        // H38: el cielo de fondo anima en bucle y `pumpAndSettle` no
        // terminaría; con «reducir movimiento» queda quieto.
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(disableAnimations: true),
          child: child!,
        ),
        home: PerfilScreen(
          usuarioId: 7,
          destinoTrasLogin: (_, _) => const Text('destino'),
        ),
      ),
    );
    await asentar(tester);
  }

  testWidgets('cuenta de correo: tres filas y ningún campo; editar el nombre', (
    tester,
  ) async {
    await montar(tester, 'LOCAL');
    expect(find.widgetWithText(FilaCuenta, 'Nombre'), findsOneWidget);
    expect(find.widgetWithText(FilaCuenta, 'Correo'), findsOneWidget);
    expect(
      find.widgetWithText(FilaCuenta, 'Cambiar contraseña'),
      findsOneWidget,
    );
    expect(find.byType(CampoIdentidad), findsNothing);
    expect(find.text('Guardar cambios'), findsNothing);

    await tester.tap(find.text('Nombre'));
    await tester.pumpAndSettle();
    expect(find.byType(CampoIdentidad), findsOneWidget);
    await tester.enterText(find.byType(TextFormField), 'Ana María');
    await tester.enterText(find.byType(TextFormField), 'Ana');
    await tester.tap(find.text('Guardar cambios'));
    await tester.pumpAndSettle();

    expect(llamadas, [
      [7, 'Ana', 'ana', 'ana@example.com'],
    ]);
    expect(find.byType(CampoIdentidad), findsNothing);
    expect(find.text('Ana'), findsOneWidget);
  });

  testWidgets('cambiar el correo pide la contraseña actual y la manda', (
    tester,
  ) async {
    await montar(tester, 'LOCAL');
    await tester.tap(find.text('Correo'));
    await tester.pumpAndSettle();
    final campos = find.byType(TextFormField);
    expect(campos, findsNWidgets(2));
    await tester.enterText(campos.first, 'otra@example.com');
    await tester.tap(find.text('Guardar cambios'));
    await tester.pumpAndSettle();
    expect(find.text(_l(tester).perfilPassActualVacia), findsOneWidget);
    expect(llamadas, isEmpty);

    await tester.enterText(campos.last, 'mi-clave');
    expect(find.byTooltip('Ver la contraseña'), findsOneWidget);
    await tester.tap(find.text('Guardar cambios'));
    await tester.pumpAndSettle();
    expect(llamadas, [
      [7, 'Ana', 'ana', 'otra@example.com', 'mi-clave'],
    ]);
    expect(find.text('otra@example.com'), findsOneWidget);
  });

  group('si el servidor lo rechaza, el error sale en la hoja (T-396)', () {
    /// A la vista de verdad: no detrás de la hoja.
    void seVe(WidgetTester tester) {
      expect(find.byType(AvisoError).hitTestable(), findsOneWidget);
      expect(find.byType(SnackBar), findsNothing);
    }

    testWidgets('el nombre: se dice, la hoja sigue y al reintentar se va', (
      tester,
    ) async {
      final bien = PerfilScreen.actualizarUsuario;
      PerfilScreen.actualizarUsuario =
          (id, nombre, username, email, {contrasena}) async =>
              throw Exception('sin red');
      await montar(tester, 'LOCAL');
      await tester.tap(find.text('Nombre'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextFormField), 'Ana María');
      await tester.tap(find.text('Guardar cambios'));
      await tester.pumpAndSettle();
      seVe(tester);
      expect(find.byType(CampoIdentidad), findsOneWidget);

      PerfilScreen.actualizarUsuario = bien;
      await tester.tap(find.text('Guardar cambios'));
      await tester.pumpAndSettle();
      expect(find.byType(AvisoError), findsNothing);
      expect(find.byType(CampoIdentidad), findsNothing);
      expect(find.text('Ana María'), findsOneWidget);
    });

    testWidgets('la contraseña de ahora, mal', (tester) async {
      final antes = PerfilScreen.cambiarContrasena;
      addTearDown(() => PerfilScreen.cambiarContrasena = antes);
      PerfilScreen.cambiarContrasena = (id, actual, nueva) async =>
          throw Exception('no');
      await montar(tester, 'LOCAL');
      await tester.tap(find.widgetWithText(FilaCuenta, 'Cambiar contraseña'));
      await tester.pumpAndSettle();
      final campos = find.byType(TextFormField);
      await tester.enterText(campos.first, 'la-que-no-es');
      await tester.enterText(campos.last, 'una-nueva-8');
      await tester.tap(find.byType(FilledButton));
      await tester.pumpAndSettle();
      seVe(tester);
      expect(campos, findsNWidgets(2));
    });
  });

  testWidgets('nombre vacío: error y no se llama', (tester) async {
    await montar(tester, 'LOCAL');
    await tester.tap(find.text('Nombre'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField), '');
    await tester.tap(find.text('Guardar cambios'));
    await tester.pumpAndSettle();
    expect(find.text(_l(tester).perfilNombreVacio), findsOneWidget);
    expect(llamadas, isEmpty);
    expect(find.byType(CampoIdentidad), findsOneWidget);
  });

  testWidgets('Google: email sin flecha, con ayuda dentro de la fila', (
    tester,
  ) async {
    await montar(tester, 'GOOGLE');
    expect(find.widgetWithText(FilaCuenta, 'Nombre'), findsOneWidget);
    final fila = find.widgetWithText(FilaCuenta, 'Correo');
    expect(fila, findsOneWidget);
    expect(
      find.descendant(of: fila, matching: find.byType(Icon)).evaluate().length,
      1, // sólo el del icono de la fila; sin flecha
    );
    await tester.tap(fila);
    await tester.pumpAndSettle();
    expect(find.byType(CampoIdentidad), findsNothing);

    final ayuda = find.text('Gestionado por tu cuenta de Google');
    expect(ayuda, findsOneWidget);
    final r = tester.getRect(fila);
    final a = tester.getRect(ayuda);
    expect(r.contains(a.topLeft) && r.contains(a.bottomRight), isTrue);
    expect(find.text('Cambiar contraseña'), findsNothing);
  });

  testWidgets('un email largo sale con elipsis y sin excepciones', (
    tester,
  ) async {
    final largo = '${'a' * 40}@example.com';
    await montar(tester, 'LOCAL', email: largo, tam: const Size(360, 2400));
    final valor = find.text(largo);
    expect(valor, findsOneWidget);
    final p = tester.renderObject<RenderParagraph>(valor);
    expect(p.didExceedMaxLines, isTrue);
    expect(p.overflow, TextOverflow.ellipsis);
    expect(tester.takeException(), isNull);
  });

  testWidgets('el avatar mide 96 × 96', (tester) async {
    await montar(tester, 'LOCAL');
    expect(tester.getSize(find.byType(AvatarUsuario)), const Size(96, 96));
  });

  testWidgets('el invitado no ve las filas', (tester) async {
    await montar(tester, 'INVITADO');
    expect(find.widgetWithText(FilaCuenta, 'Nombre'), findsNothing);
    expect(find.widgetWithText(FilaCuenta, 'Correo'), findsNothing);
    expect(find.text('Guardar mi cuenta'), findsOneWidget);
  });
}

NordayCoreLocalizations _l(WidgetTester tester) =>
    NordayCoreLocalizations.of(tester.element(find.byType(PerfilScreen)))!;
