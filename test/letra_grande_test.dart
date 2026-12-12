import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:norday_flutter_core/l10n/norday_core_localizations.dart';
import 'package:norday_flutter_core/screens/apariencia_screen.dart';
import 'package:norday_flutter_core/screens/bienvenida_screen.dart';
import 'package:norday_flutter_core/screens/coleccion_screen.dart';
import 'package:norday_flutter_core/screens/eleccion_identidad_screen.dart';
import 'package:norday_flutter_core/screens/login_screen.dart';
import 'package:norday_flutter_core/screens/mascota_screen.dart';
import 'package:norday_flutter_core/screens/perfil_screen.dart';
import 'package:norday_flutter_core/screens/recetario_screen.dart';
import 'package:norday_flutter_core/screens/tienda_screen.dart';
import 'package:norday_flutter_core/models/escaparate_tienda.dart';
import 'package:norday_flutter_core/services/api_service_core.dart';
import 'package:norday_flutter_core/services/manifiesto_compartido.dart';
import 'package:norday_flutter_core/theme/app_theme.dart';
import 'package:norday_flutter_core/theme/casa_nori.dart';
import 'package:norday_flutter_core/theme/equipamiento.dart';
import 'package:norday_flutter_core/theme/identidades_paleta.dart';
import 'package:norday_flutter_core/theme/prendas.dart';
import 'package:norday_flutter_core/theme/progreso_dia.dart';
import 'package:norday_flutter_core/theme/estado_comida.dart';
import 'package:norday_flutter_core/theme/mascota_refresh.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// T-186a (regla de oro 10, «estados completos: letra grande»): cada pantalla
/// del core, a 360 × 640 y con la letra del sistema al doble, en las tres
/// identidades, sin desbordes ni excepciones. `LogrosScreen` ya lo tiene en
/// `logros_pantalla_test.dart` («sin desbordes con letra ×2»).
const _identidades = ['TEMA_PROFUNDIDAD', 'TEMA_NEOTOKYO_PLUS', 'TEMA_DULCE'];

const _usuarioId = 7;

Map<String, dynamic> _tema(int id, String codigo) => {
  'productoId': id,
  'codigo': codigo,
  'nombre': codigo,
  'descripcion': '',
  'tipo': 'EQUIPABLE',
  'categoria': 'Tema',
  'precio': 1000,
};

Map<String, dynamic> _producto(
  int id,
  String codigo,
  String nombre,
  String categoria, {
  String tipo = 'EQUIPABLE',
  int precio = 300,
  String? coleccion,
}) => {
  'productoId': id,
  'codigo': codigo,
  'nombre': nombre,
  'descripcion': '',
  'tipo': tipo,
  'categoria': categoria,
  'precio': precio,
  'coleccion': ?coleccion,
};

Map<String, dynamic> _inv(int productoId) => {
  'producto': {'productoId': productoId},
  'cantidad': 1,
  'equipado': false,
};

http.Response _json(Object cuerpo) => http.Response(
  jsonEncode(cuerpo),
  200,
  headers: {'content-type': 'application/json; charset=utf-8'},
);

/// El backend falso de las pantallas que llaman a `ApiServiceCore` (elección
/// de identidad, recetario, Nori).
Future<http.Response> _responder(http.Request r) async {
  final ruta = r.url.toString().replaceFirst(ApiServiceCore.baseUrl, '');
  if (ruta == '/mascota/$_usuarioId') {
    return _json({
      'nombre': 'Pepa',
      'nivel': 2,
      'xpEnNivelActual': 5,
      'xpParaSiguienteNivel': 20,
      'fase': 'CRIA',
      'faseReal': 'CRIA',
      'animo': 'feliz',
      'comidasHoy': 0,
      'comidasMaxDia': null,
    });
  }
  if (ruta == '/gamificacion/productos/usuario/$_usuarioId') {
    return _json([
      {
        'cantidad': 3,
        'producto': {
          'productoId': 1,
          'codigo': 'COMIDA_BASICA',
          'nombre': 'Comida',
          'categoria': 'Consumible',
        },
      },
    ]);
  }
  if (ruta == '/gamificacion/saldo/$_usuarioId') return _json({'saldo': 42});
  if (ruta == '/gamificacion/recetario/$_usuarioId') {
    return _json([
      for (var i = 0; i < 6; i++)
        {
          'codigo': 'COMIDA_$i',
          'nombre': 'Comida número $i con un nombre largo',
          'probada': i < 2,
          'primeraVez': i < 2 ? '2026-12-03T12:00:00Z' : null,
          'veces': i < 2 ? 3 : 0,
          'aLaVenta': true,
        },
    ]);
  }
  if (ruta == '/gamificacion/productos/catalogo') {
    return _json([
      _tema(20, 'TEMA_PROFUNDIDAD'),
      _tema(21, 'TEMA_DULCE'),
      _tema(22, 'TEMA_NEOTOKYO_PLUS'),
    ]);
  }
  return http.Response('', 404);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  GoogleFonts.config.allowRuntimeFetching = false;

  final falso = MockClient(_responder);
  http.runWithClient(() => ApiServiceCore.cliente, () => falso);

  const canalPermisos = MethodChannel(
    'flutter.baseflow.com/permissions/methods',
  );
  final identidadInicial = identidadEquipadaNotifier.value;

  setUp(() {
    SharedPreferences.setMockInitialValues({
      'usuarioId': _usuarioId,
      'nombre': 'Ana',
      'username': 'ana',
      'email': 'ana@example.com',
      'proveedorAuth': 'LOCAL',
      'pista_vista_tienda': true,
    });
    FlutterSecureStorage.setMockInitialValues({'token': 'tok'});
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(canalPermisos, (call) async {
          if (call.method == 'checkPermissionStatus') return 0;
          return null;
        });
    aplicarPrendasEquipadas(const {});
    aplicarCasaEquipada(const {});
    limpiarProgresoDia();
    Equipamiento.reiniciarParaTest();
    Equipamiento.obtenerInventario = (_) async => const [];
    Equipamiento.equiparEnBackend = (u, p) async => const [];
    Equipamiento.desequiparEnBackend = (u, p) async {};
    reiniciarManifiestoParaTest();
    // Tienda, Apariencia y Colección.
    final catalogo = [
      _producto(1, 'PRENDA_RARA', 'Prenda rara', 'Cabeza', coleccion: 'COL_A'),
      _producto(2, 'FONDO_RARO', 'Fondo raro', 'cortina', precio: 100),
      _producto(3, 'OBJETO_RARO', 'Objeto raro', 'alfombra', precio: 200),
      _tema(20, 'TEMA_PROFUNDIDAD'),
      _tema(21, 'TEMA_DULCE'),
      _tema(22, 'TEMA_NEOTOKYO_PLUS'),
      _producto(
        6,
        'COMIDA_RARA',
        'Comida rara',
        'Consumible',
        tipo: 'CONSUMIBLE',
        precio: 20,
      ),
    ];
    final inventario = [_inv(1), _inv(20), _inv(21)];
    TiendaScreen.ahora = () => DateTime(2026, 12, 10, 23, 30);
    TiendaScreen.obtenerSaldo = (_) async => 500;
    TiendaScreen.obtenerCatalogo = () async => catalogo;
    TiendaScreen.obtenerInventario = (_) async => inventario;
    AparienciaScreen.obtenerCatalogo = () async => catalogo;
    AparienciaScreen.obtenerInventario = (_) async => inventario;
    ColeccionScreen.obtenerCatalogo = () async => catalogo;
    ColeccionScreen.obtenerInventario = (_) async => inventario;
    PerfilScreen.actualizarUsuario = (id, nombre, username, email) async {};
    LoginScreen.entrarConGoogle = () async => null;
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(canalPermisos, null);
    TiendaScreen.reiniciarParaTest();
    AparienciaScreen.reiniciarParaTest();
    ColeccionScreen.reiniciarParaTest();
    Equipamiento.reiniciarParaTest();
    reiniciarManifiestoParaTest();
    reiniciarEstadoComidaParaTest();
    aplicarPrendasEquipadas(const {});
    aplicarCasaEquipada(const {});
    limpiarProgresoDia();
    faseMascotaNotifier.value = null;
    aplicarIdentidadEquipada(identidadInicial.codigo);
  });

  /// Monta [pantalla] a 360 × 640, con la letra al doble, sin animaciones y
  /// con la identidad [codigo].
  Future<void> montar(
    WidgetTester tester,
    String codigo,
    Widget pantalla,
  ) async {
    aplicarIdentidadEquipada(codigo);
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('es'),
        localizationsDelegates: NordayCoreLocalizations.localizationsDelegates,
        supportedLocales: NordayCoreLocalizations.supportedLocales,
        theme: AppTheme.deTema(temaEquipadoNotifier.value),
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: const TextScaler.linear(2.0),
            disableAnimations: true,
          ),
          child: child!,
        ),
        home: pantalla,
      ),
    );
    await asentar(tester);
  }

  void sinDesbordes(WidgetTester tester) {
    expect(tester.takeException(), isNull);
  }

  for (final codigo in _identidades) {
    group('a ×2, 360 × 640, $codigo', () {
      testWidgets('BienvenidaScreen', (tester) async {
        await montar(
          tester,
          codigo,
          BienvenidaScreen(destinoTrasLogin: (_, _) => const Text('destino')),
        );
        sinDesbordes(tester);
      });

      testWidgets('LoginScreen', (tester) async {
        await montar(
          tester,
          codigo,
          LoginScreen(destinoTrasLogin: (_, _) => const Text('destino')),
        );
        sinDesbordes(tester);
      });

      testWidgets('EleccionIdentidadScreen', (tester) async {
        await montar(
          tester,
          codigo,
          EleccionIdentidadScreen(usuarioId: _usuarioId, alElegir: () {}),
        );
        sinDesbordes(tester);
      });

      for (final proveedor in ['LOCAL', 'GOOGLE']) {
        testWidgets('PerfilScreen (cuenta $proveedor)', (tester) async {
          SharedPreferences.setMockInitialValues({
            'usuarioId': _usuarioId,
            'nombre': 'Ana',
            'username': 'ana',
            'email': 'ana@example.com',
            'proveedorAuth': proveedor,
          });
          await montar(
            tester,
            codigo,
            PerfilScreen(
              usuarioId: _usuarioId,
              destinoTrasLogin: (_, _) => const Text('destino'),
            ),
          );
          sinDesbordes(tester);
        });
      }

      for (final pestana in [PestanaTienda.nori, PestanaTienda.casa]) {
        testWidgets('TiendaScreen(escaparate: true), ${pestana.name}', (
          tester,
        ) async {
          await montar(
            tester,
            codigo,
            TiendaScreen(
              usuarioId: _usuarioId,
              escaparate: true,
              pestanaInicial: pestana,
            ),
          );
          sinDesbordes(tester);
        });
      }

      testWidgets('RecetarioScreen', (tester) async {
        await montar(
          tester,
          codigo,
          const RecetarioScreen(usuarioId: _usuarioId),
        );
        sinDesbordes(tester);
      });

      testWidgets('AparienciaScreen', (tester) async {
        await montar(
          tester,
          codigo,
          const AparienciaScreen(usuarioId: _usuarioId),
        );
        sinDesbordes(tester);
      });

      testWidgets('ColeccionScreen', (tester) async {
        await montar(
          tester,
          codigo,
          const ColeccionScreen(usuarioId: _usuarioId),
        );
        sinDesbordes(tester);
      });

      testWidgets('MascotaScreen(disenoZona: true), sin hoja y con Comer', (
        tester,
      ) async {
        await montar(
          tester,
          codigo,
          const Scaffold(
            body: MascotaScreen(
              usuarioId: _usuarioId,
              embebida: true,
              disenoZona: true,
            ),
          ),
        );
        sinDesbordes(tester);

        await tester.tap(find.text('Comer'));
        await asentar(tester);
        sinDesbordes(tester);
      });
    });
  }
}

/// Deja acabar las cargas. No `pumpAndSettle`: hay fondos que animan sin parar.
Future<void> asentar(WidgetTester tester) async {
  for (var i = 0; i < 6; i++) {
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    await tester.pump(const Duration(milliseconds: 100));
  }
}
