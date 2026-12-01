import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:norday_flutter_core/services/analytics_service.dart';
import 'package:norday_flutter_core/services/api_error.dart';
import 'package:norday_flutter_core/services/api_service_core.dart';
import 'package:norday_flutter_core/services/sesion_invitado.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// `hayInvitadoGuardado` y `SesionInvitado.entrarComoInvitadoEnLaApp` (T-107f).
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Future<http.Response> Function(http.Request) manejador;
  final falso = MockClient((p) => manejador(p));
  http.runWithClient(() => ApiServiceCore.cliente, () => falso);

  String sesion() => jsonEncode({
    'token': 'tok-nuevo',
    'usuarioId': 123,
    'nombre': 'Invitado',
    'username': 'inv123',
    'email': 'inv123@norday.invalid',
    'proveedorAuth': 'INVITADO',
    'esNuevo': true,
  });

  // Todo lo que no es entrar responde 500: las llamadas de después de entrar
  // (preferencias, inventario) fallan en silencio, como sin red.
  Future<http.Response> servidor(http.Request p) async {
    if (p.url.path.endsWith('/usuarios/invitado')) {
      return http.Response(sesion(), 201);
    }
    if (p.url.path.endsWith('/usuarios/invitado/entrar')) {
      return http.Response(sesion(), 200);
    }
    return http.Response('', 500);
  }

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    FlutterSecureStorage.setMockInitialValues({});
    manejador = servidor;
  });

  group('hayInvitadoGuardado', () {
    test('false sin nada', () async {
      expect(await ApiServiceCore.hayInvitadoGuardado(), isFalse);
    });

    test('false con solo el secreto', () async {
      FlutterSecureStorage.setMockInitialValues({'invitado_secreto': 'abc'});
      expect(await ApiServiceCore.hayInvitadoGuardado(), isFalse);
    });

    test('true con secreto e id', () async {
      FlutterSecureStorage.setMockInitialValues({
        'invitado_secreto': 'abc',
        'invitado_usuario_id': '123',
      });
      expect(await ApiServiceCore.hayInvitadoGuardado(), isTrue);
    });
  });

  group('entrarComoInvitadoEnLaApp', () {
    test('sin invitado guardado: esNuevo true', () async {
      final r = await SesionInvitado.entrarComoInvitadoEnLaApp();
      expect(r.esNuevo, isTrue);
      expect(r.usuario.usuarioId, 123);
      expect(await ApiServiceCore.esInvitado(), isTrue);
    });

    test('con invitado guardado: esNuevo false', () async {
      FlutterSecureStorage.setMockInitialValues({
        'invitado_secreto': 'abc',
        'invitado_usuario_id': '123',
      });
      final r = await SesionInvitado.entrarComoInvitadoEnLaApp();
      expect(r.esNuevo, isFalse);
    });

    test(
      'mide: invitado_creado si es nuevo, login invitado si vuelve',
      () async {
        final eventos = <(String, Map<String, Object>)>[];
        final ids = <String>[];
        final originalEnviar = AnalyticsCore.enviarEvento;
        final originalFijar = AnalyticsCore.fijarUsuario;
        addTearDown(() {
          AnalyticsCore.enviarEvento = originalEnviar;
          AnalyticsCore.fijarUsuario = originalFijar;
        });
        AnalyticsCore.enviarEvento = (n, p) async => eventos.add((n, p));
        AnalyticsCore.fijarUsuario = (id) async => ids.add(id);

        await SesionInvitado.entrarComoInvitadoEnLaApp();
        expect(eventos.map((e) => e.$1), ['invitado_creado']);
        expect(ids, ['123']);

        eventos.clear();
        FlutterSecureStorage.setMockInitialValues({
          'invitado_secreto': 'abc',
          'invitado_usuario_id': '123',
        });
        await SesionInvitado.entrarComoInvitadoEnLaApp();
        expect(eventos, hasLength(1));
        expect(eventos.single.$1, 'login');
        expect(eventos.single.$2, {'metodo': 'invitado'});
      },
    );

    test('sin red lanza ApiException', () async {
      manejador = (p) async => throw http.ClientException('sin red');
      await expectLater(
        SesionInvitado.entrarComoInvitadoEnLaApp(),
        throwsA(isA<ApiException>()),
      );
    });
  });
}
