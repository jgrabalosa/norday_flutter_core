import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:norday_flutter_core/l10n/norday_core_localizations.dart';
import 'package:norday_flutter_core/l10n/textos_app.dart';
import 'package:norday_flutter_core/models/usuario.dart';
import 'package:norday_flutter_core/services/analytics_service.dart';
import 'package:norday_flutter_core/services/api_error.dart';
import 'package:norday_flutter_core/services/api_service_core.dart';
import 'package:norday_flutter_core/services/arte_prendas_service.dart';
import 'package:norday_flutter_core/services/manifiesto_compartido.dart';
import 'package:norday_flutter_core/theme/equipamiento.dart';
import 'package:norday_flutter_core/widgets/boton_google.dart';
import 'package:norday_flutter_core/widgets/campo_identidad.dart';
import 'package:norday_flutter_core/widgets/guarda_a_nori.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// La hoja «Guarda a Nori» (T-107e).
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  GoogleFonts.config.allowRuntimeFetching = false;

  final peticiones = <http.Request>[];
  late http.Response Function() respuesta;
  final falso = MockClient((p) async {
    peticiones.add(p);
    return respuesta();
  });
  http.runWithClient(() => ApiServiceCore.cliente, () => falso);

  const almacen = FlutterSecureStorage();
  final eventos = <(String, Map<String, Object>)>[];
  ResultadoGuardaANori? resultado;
  var terminado = false;

  final l = lookupNordayCoreLocalizations(const Locale('es'));

  http.Response cuentaLocal() => http.Response(
    jsonEncode({
      'token': 'tok-local',
      'usuarioId': 123,
      'nombre': 'Ana',
      'username': 'ana',
      'email': 'ana@example.com',
      'proveedorAuth': 'LOCAL',
    }),
    200,
  );

  // Al juntar se carga el equipamiento de la cuenta (T-311): sin red de verdad.
  final inventarios = <int>[];

  setUp(() {
    inventarios.clear();
    Equipamiento.obtenerInventario = (id) async {
      inventarios.add(id);
      // La cuenta ya tiene identidad: sin ella iría antes la elección.
      return <dynamic>[
        {
          'usuarioProductoId': 1,
          'equipado': true,
          'producto': {'codigo': 'TEMA_PROFUNDIDAD'},
        },
      ];
    };
    peticiones.clear();
    eventos.clear();
    resultado = null;
    terminado = false;
    reiniciarManifiestoParaTest();
    servicioManifiesto = () => ArtePrendasService(
      cliente: MockClient((_) async => throw const SocketException('x')),
    );
    AnalyticsCore.enviarEvento = (n, p) async => eventos.add((n, p));
    GuardaANori.convertirConGoogle = () async => null;
    GuardaANori.juntarConCorreo = ApiServiceCore.juntarInvitado;
    GuardaANori.juntarConGoogle = ApiServiceCore.juntarInvitadoConGoogle;
    SharedPreferences.setMockInitialValues({
      'usuarioId': 123,
      'proveedorAuth': 'INVITADO',
    });
    FlutterSecureStorage.setMockInitialValues({
      'token': 'tok-invitado',
      'invitado_secreto': 'secreto-guardado',
      'invitado_usuario_id': '123',
    });
  });

  tearDown(() {
    Equipamiento.obtenerInventario = ApiServiceCore.getInventarioProductos;
    reiniciarManifiestoParaTest();
    GuardaANori.convertirConGoogle = ApiServiceCore.convertirInvitadoConGoogle;
  });

  Future<void> bombear(WidgetTester tester) async {
    for (var i = 0; i < 6; i++) {
      await tester.runAsync(() => Future<void>.delayed(Duration.zero));
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  /// Deja correr el tiempo real (los `Future` de la carga de la cuenta) y pinta.
  Future<void> esperarRealYPintar(WidgetTester tester) async {
    for (var i = 0; i < 10; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  Future<void> abrir(WidgetTester tester) async {
    // Un móvil de verdad: la superficie por defecto de los tests es baja.
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('es'),
        localizationsDelegates: NordayCoreLocalizations.localizationsDelegates,
        supportedLocales: NordayCoreLocalizations.supportedLocales,
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () async {
                resultado = await GuardaANori.mostrar(
                  context,
                  origen: 'menu',
                  destinoTrasLogin: (_, _) =>
                      const Scaffold(body: Text('destino')),
                );
                terminado = true;
              },
              child: const Text('abrir'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('abrir'));
    await bombear(tester);
  }

  Future<void> rellenarCorreo(WidgetTester tester) async {
    await tester.tap(find.text(l.guardaConCorreo));
    await bombear(tester);
    final campos = find.byType(CampoIdentidad);
    await tester.enterText(
      find.descendant(of: campos.at(1), matching: find.byType(TextFormField)),
      'ana@example.com',
    );
    await tester.enterText(
      find.descendant(of: campos.at(2), matching: find.byType(TextFormField)),
      'clave-larga-1',
    );
    await tester.tap(find.widgetWithText(FilledButton, l.guardaGuardar));
    await bombear(tester);
  }

  testWidgets('con una sesión LOCAL no abre nada y devuelve null', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({
      'usuarioId': 123,
      'proveedorAuth': 'LOCAL',
    });
    await abrir(tester);

    expect(terminado, isTrue);
    expect(resultado, isNull);
    expect(find.text(l.guardaTitulo), findsNothing);
    expect(eventos, isEmpty);
  });

  testWidgets('con un invitado: título, botón relleno y muro_visto', (
    tester,
  ) async {
    await abrir(tester);

    expect(find.text(l.guardaTitulo), findsOneWidget);
    expect(find.text(l.guardaTexto), findsOneWidget);
    expect(find.widgetWithText(BotonGoogle, l.guardaConGoogle), findsOneWidget);
    expect(eventos, hasLength(1));
    expect(eventos.single.$1, 'muro_visto');
    expect(eventos.single.$2, {'origen': 'menu'});
  });

  testWidgets('el texto de la hoja lo pone la app si registra el suyo', (
    tester,
  ) async {
    addTearDown(TextosApp.reiniciar);
    TextosApp.registrar(invitadoGuardar: (_) => 'Texto de Focus');
    await abrir(tester);
    expect(find.text('Texto de Focus'), findsOneWidget);
    expect(find.text(l.guardaTexto), findsNothing);
  });

  testWidgets('correo con 200: guardada, SnackBar y muro_aceptado correo', (
    tester,
  ) async {
    respuesta = cuentaLocal;
    await abrir(tester);
    await rellenarCorreo(tester);

    expect(terminado, isTrue);
    expect(resultado, ResultadoGuardaANori.guardada);
    expect(peticiones.single.url.path, endsWith('/usuarios/123/convertir'));
    expect(find.text(l.guardaAvisoGuardada), findsOneWidget);
    expect(eventos.last.$1, 'muro_aceptado');
    expect(eventos.last.$2, {'origen': 'menu', 'metodo': 'correo'});
    final alta = eventos.firstWhere((e) => e.$1 == 'registro_completado');
    expect(alta.$2, {'metodo': 'correo', 'desde_invitado': 'si'});
  });

  testWidgets('con una contraseña de menos de 8 lo dice y no llama al servidor '
      '(P9, D-157)', (tester) async {
    await abrir(tester);
    await tester.tap(find.text(l.guardaConCorreo));
    await bombear(tester);
    peticiones.clear();
    expect(find.text(l.perfilMinimo8), findsOneWidget); // la ayuda del campo
    await tester.enterText(
      find.widgetWithText(CampoIdentidad, l.perfilLabelEmail),
      'ana@example.com',
    );
    await tester.enterText(
      find.widgetWithText(CampoIdentidad, l.loginLabelContrasena),
      '1234567',
    );
    await tester.tap(find.widgetWithText(FilledButton, l.guardaGuardar));
    await bombear(tester);

    expect(find.text(l.perfilMinimo8), findsNWidgets(2));
    expect(peticiones, isEmpty);
    expect(resultado, isNull);
  });

  testWidgets('Google con un usuario: guardada y metodo google', (
    tester,
  ) async {
    GuardaANori.convertirConGoogle = () async => Usuario(
      usuarioId: 123,
      nombre: 'Ana',
      username: 'ana',
      email: 'ana@example.com',
      token: 'tok-local',
    );
    await abrir(tester);
    await tester.tap(find.widgetWithText(BotonGoogle, l.guardaConGoogle));
    await bombear(tester);

    expect(resultado, ResultadoGuardaANori.guardada);
    expect(find.text(l.guardaAvisoGuardada), findsOneWidget);
    expect(eventos.last.$1, 'muro_aceptado');
    expect(eventos.last.$2, {'origen': 'menu', 'metodo': 'google'});
    final alta = eventos.firstWhere((e) => e.$1 == 'registro_completado');
    expect(alta.$2, {'metodo': 'google', 'desde_invitado': 'si'});
  });

  testWidgets('Google cancelado: la hoja sigue abierta con el aviso', (
    tester,
  ) async {
    await abrir(tester);
    await tester.tap(find.widgetWithText(BotonGoogle, l.guardaConGoogle));
    await bombear(tester);

    expect(terminado, isFalse);
    expect(find.text(l.guardaTitulo), findsOneWidget);
    expect(find.text(l.loginCancelado), findsOneWidget);
  });

  testWidgets('correo con 409: diálogo, «Usar otro» vuelve a la hoja', (
    tester,
  ) async {
    respuesta = () => http.Response('', 409);
    await abrir(tester);
    await rellenarCorreo(tester);

    expect(find.text(l.guardaCorreoOcupadoTitulo), findsOneWidget);
    expect(find.text(l.guardaCorreoOcupadoTexto), findsOneWidget);

    await tester.tap(find.text(l.guardaUsarOtro));
    await bombear(tester);

    expect(find.text(l.guardaCorreoOcupadoTitulo), findsNothing);
    expect(find.text(l.guardaTitulo), findsOneWidget);
    expect(terminado, isFalse);
    expect(await almacen.read(key: 'invitado_secreto'), 'secreto-guardado');
  });

  Usuario ana() => Usuario(
    usuarioId: 123,
    nombre: 'Ana',
    username: 'ana',
    email: 'ana@example.com',
    token: 'tok-local',
  );

  Future<void> escribirContrasenaYEntrar(
    WidgetTester tester,
    String clave,
  ) async {
    final campo = find.descendant(
      of: find.byType(AlertDialog),
      matching: find.byType(TextFormField),
    );
    await tester.enterText(campo, clave);
    await tester.tap(find.widgetWithText(FilledButton, l.guardaEntrarYTraer));
    await bombear(tester);
  }

  testWidgets('correo con 409: el diálogo nuevo pide la contraseña', (
    tester,
  ) async {
    respuesta = () => http.Response('', 409);
    await abrir(tester);
    await rellenarCorreo(tester);

    expect(find.text(l.guardaCorreoOcupadoTitulo), findsOneWidget);
    expect(find.text(l.guardaCorreoOcupadoTexto), findsOneWidget);
    expect(find.text(l.guardaEntrarYTraer), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.byType(TextFormField),
      ),
      findsOneWidget,
    );
  });

  testWidgets('«Entrar y traer…» llama a juntarInvitado y guarda', (
    tester,
  ) async {
    respuesta = () => http.Response('', 409);
    String? correoJuntado;
    String? claveJuntada;
    GuardaANori.juntarConCorreo =
        ({required String email, required String contrasena}) async {
          correoJuntado = email;
          claveJuntada = contrasena;
          return ana();
        };
    await abrir(tester);
    await rellenarCorreo(tester);
    await escribirContrasenaYEntrar(tester, 'la-de-esa-cuenta');

    expect(correoJuntado, 'ana@example.com');
    expect(claveJuntada, 'la-de-esa-cuenta');
    expect(resultado, ResultadoGuardaANori.guardada);
    expect(find.text(l.guardaAvisoGuardada), findsOneWidget);
    expect(eventos.last.$1, 'muro_aceptado');
    expect(eventos.last.$2, {'origen': 'menu', 'metodo': 'correo'});
  });

  testWidgets('juntar con contraseña mala (400): error y todo sigue abierto', (
    tester,
  ) async {
    respuesta = () => http.Response('', 409);
    GuardaANori.juntarConCorreo =
        ({required String email, required String contrasena}) async =>
            throw const ApiException(
              TipoErrorApi.peticionInvalida,
              codigoEstado: 400,
            );
    await abrir(tester);
    await rellenarCorreo(tester);
    await escribirContrasenaYEntrar(tester, 'mala');

    expect(terminado, isFalse);
    expect(find.text(l.guardaCorreoOcupadoTitulo), findsOneWidget);
    expect(find.byType(AlertDialog), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.text(l.loginError),
      ),
      findsOneWidget,
    );
  });

  testWidgets('409 con Google: sin campo, llama a juntarInvitadoConGoogle', (
    tester,
  ) async {
    var llamadas = 0;
    GuardaANori.convertirConGoogle = () async => throw const ApiException(
      TipoErrorApi.peticionInvalida,
      codigoEstado: 409,
    );
    GuardaANori.juntarConGoogle = () async {
      llamadas++;
      return ana();
    };
    await abrir(tester);
    await tester.tap(find.widgetWithText(BotonGoogle, l.guardaConGoogle));
    await bombear(tester);

    expect(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.byType(TextFormField),
      ),
      findsNothing,
    );
    await tester.tap(find.widgetWithText(FilledButton, l.guardaEntrarYTraer));
    await bombear(tester);

    expect(llamadas, 1);
    expect(resultado, ResultadoGuardaANori.guardada);
    expect(eventos.last.$2, {'origen': 'menu', 'metodo': 'google'});
  });

  Finder botonGoogleDelDialogo() => find.descendant(
    of: find.byType(AlertDialog),
    matching: find.widgetWithText(BotonGoogle, l.guardaJuntarConGoogle),
  );

  testWidgets('409 con correo: «Continuar con Google» junta con Google', (
    tester,
  ) async {
    respuesta = () => http.Response('', 409);
    var conGoogle = 0;
    var conCorreo = 0;
    GuardaANori.juntarConGoogle = () async {
      conGoogle++;
      return ana();
    };
    GuardaANori.juntarConCorreo =
        ({required String email, required String contrasena}) async {
          conCorreo++;
          return ana();
        };
    await abrir(tester);
    await rellenarCorreo(tester);

    expect(find.text(l.guardaJuntarGoogleNota), findsOneWidget);
    expect(botonGoogleDelDialogo(), findsOneWidget);

    await tester.tap(botonGoogleDelDialogo());
    await bombear(tester);

    expect(conGoogle, 1);
    expect(conCorreo, 0);
    expect(resultado, ResultadoGuardaANori.guardada);
    expect(eventos.last.$2, {'origen': 'menu', 'metodo': 'google'});
  });

  testWidgets(
    '409 con correo y Google cancelado: loginCancelado, sigue abierto',
    (tester) async {
      respuesta = () => http.Response('', 409);
      GuardaANori.juntarConGoogle = () async => null;
      await abrir(tester);
      await rellenarCorreo(tester);
      await tester.tap(botonGoogleDelDialogo());
      await bombear(tester);

      expect(terminado, isFalse);
      expect(find.byType(AlertDialog), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.text(l.loginCancelado),
        ),
        findsOneWidget,
      );
    },
  );

  testWidgets('409 con Google: el diálogo no lleva el botón nuevo', (
    tester,
  ) async {
    GuardaANori.convertirConGoogle = () async => throw const ApiException(
      TipoErrorApi.peticionInvalida,
      codigoEstado: 409,
    );
    await abrir(tester);
    await tester.tap(find.widgetWithText(BotonGoogle, l.guardaConGoogle));
    await bombear(tester);

    expect(find.byType(AlertDialog), findsOneWidget);
    expect(find.text(l.guardaJuntarGoogleNota), findsNothing);
    expect(botonGoogleDelDialogo(), findsNothing);
  });

  // T-311: al juntar, el usuario es otro y la app vuelve a empezar.
  group('juntar: la app pasa a la cuenta', () {
    Usuario cuenta42() => Usuario(
      usuarioId: 42,
      nombre: 'Ana',
      username: 'ana',
      email: 'ana@example.com',
      token: 'tok-cuenta',
    );

    Future<void> abrirConPantallaDeAntes(WidgetTester tester) async {
      // Un móvil de verdad: la superficie por defecto de los tests es baja.
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('es'),
          localizationsDelegates:
              NordayCoreLocalizations.localizationsDelegates,
          supportedLocales: NordayCoreLocalizations.supportedLocales,
          home: Scaffold(
            key: const Key('antes'),
            body: Builder(
              builder: (context) => TextButton(
                onPressed: () async {
                  resultado = await GuardaANori.mostrar(
                    context,
                    origen: 'menu',
                    destinoTrasLogin: (_, _) => const Scaffold(
                      body: Text('destino', key: Key('destino')),
                    ),
                  );
                  terminado = true;
                },
                child: const Text('abrir'),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('abrir'));
      await bombear(tester);
    }

    testWidgets('por correo: carga la cuenta 42, destino y SnackBar', (
      tester,
    ) async {
      respuesta = () => http.Response('', 409);
      GuardaANori.juntarConCorreo =
          ({required String email, required String contrasena}) async =>
              cuenta42();
      await abrirConPantallaDeAntes(tester);
      await rellenarCorreo(tester);
      await escribirContrasenaYEntrar(tester, 'la-de-esa-cuenta');
      await esperarRealYPintar(tester);

      expect(resultado, ResultadoGuardaANori.guardada);
      expect(inventarios, [42]);
      expect(find.byKey(const Key('destino')), findsOneWidget);
      expect(find.byKey(const Key('antes')), findsNothing);
      expect(find.text(l.guardaAvisoGuardada), findsOneWidget);
    });

    testWidgets('por Google: carga la cuenta 42, destino y SnackBar', (
      tester,
    ) async {
      GuardaANori.convertirConGoogle = () async => throw const ApiException(
        TipoErrorApi.peticionInvalida,
        codigoEstado: 409,
      );
      GuardaANori.juntarConGoogle = () async => cuenta42();
      await abrirConPantallaDeAntes(tester);
      await tester.tap(find.widgetWithText(BotonGoogle, l.guardaConGoogle));
      await bombear(tester);
      await tester.tap(find.widgetWithText(FilledButton, l.guardaEntrarYTraer));
      await esperarRealYPintar(tester);

      expect(resultado, ResultadoGuardaANori.guardada);
      expect(inventarios, [42]);
      expect(find.byKey(const Key('destino')), findsOneWidget);
      expect(find.byKey(const Key('antes')), findsNothing);
      expect(find.text(l.guardaAvisoGuardada), findsOneWidget);
    });

    testWidgets('convertir: no se vuelve a empezar ni se pide inventario', (
      tester,
    ) async {
      respuesta = cuentaLocal;
      await abrirConPantallaDeAntes(tester);
      await rellenarCorreo(tester);
      await bombear(tester);

      expect(resultado, ResultadoGuardaANori.guardada);
      expect(inventarios, isEmpty);
      expect(find.byKey(const Key('antes')), findsOneWidget);
      expect(find.byKey(const Key('destino')), findsNothing);
      expect(find.text(l.guardaAvisoGuardada), findsOneWidget);
    });

    testWidgets('si las preferencias fallan, vuelve a empezar igual', (
      tester,
    ) async {
      // 409 al convertir; todo lo demás (preferencias) falla con 500.
      respuesta = () => peticiones.last.url.path.endsWith('/convertir')
          ? http.Response('', 409)
          : http.Response('', 500);
      GuardaANori.juntarConCorreo =
          ({required String email, required String contrasena}) async =>
              cuenta42();
      await abrirConPantallaDeAntes(tester);
      await rellenarCorreo(tester);
      await escribirContrasenaYEntrar(tester, 'la-de-esa-cuenta');
      await esperarRealYPintar(tester);

      expect(find.byKey(const Key('destino')), findsOneWidget);
      expect(find.byKey(const Key('antes')), findsNothing);
    });
  });

  testWidgets('«Más tarde»: masTarde y muro_mas_tarde', (tester) async {
    await abrir(tester);
    await tester.tap(find.text(l.guardaMasTarde));
    await bombear(tester);

    expect(resultado, ResultadoGuardaANori.masTarde);
    expect(find.text(l.guardaTitulo), findsNothing);
    expect(eventos.last.$1, 'muro_mas_tarde');
    expect(eventos.last.$2, {'origen': 'menu'});
  });
}
