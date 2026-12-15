import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:norday_flutter_core/services/api_service_core.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Las altas (registro y conversión de invitado) llevan `X-Norday-App`, para
/// que el correo de bienvenida sea el de la app desde la que se crea la cuenta
/// (T-233). Las dos de Google no se prueban: `_idTokenDeGoogle` llama directo
/// a `GoogleSignIn.instance` y no hay punto de sustitución.
///
/// Como en `cabecera_core_test.dart`: `ApiServiceCore.cliente` es un
/// `static final`, así que el cliente falso va en su propio fichero.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final peticiones = <http.Request>[];
  final falso = MockClient((peticion) async {
    peticiones.add(peticion);
    return http.Response(
      jsonEncode({
        'token': 'tok-local',
        'usuarioId': 123,
        'nombre': 'Ana',
        'username': 'ana',
        'email': 'ana@example.com',
        'proveedorAuth': 'LOCAL',
      }),
      peticion.url.path.endsWith('/registro') ? 201 : 200,
    );
  });
  http.runWithClient(() => ApiServiceCore.cliente, () => falso);

  setUp(() {
    peticiones.clear();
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
  tearDown(() => ApiServiceCore.appId = '');

  test('registro con appId manda X-Norday-App', () async {
    ApiServiceCore.appId = 'enfoque';
    await ApiServiceCore.registro('Ana', 'ana', 'ana@example.com', 'clave-1');

    final p = peticiones.single;
    expect(p.url.path, endsWith('/usuarios/registro'));
    expect(p.headers['X-Norday-App'], 'enfoque');
    expect(p.headers['Content-Type'], contains('application/json'));
  });

  test('registro sin appId no la manda', () async {
    await ApiServiceCore.registro('Ana', 'ana', 'ana@example.com', 'clave-1');

    expect(peticiones.single.headers.containsKey('X-Norday-App'), isFalse);
  });

  test(
    'convertirInvitado con appId manda X-Norday-App y Authorization',
    () async {
      ApiServiceCore.appId = 'enfoque';
      await ApiServiceCore.convertirInvitado(
        email: 'ana@example.com',
        contrasena: 'clave-larga-1',
      );

      final p = peticiones.single;
      expect(p.url.path, endsWith('/usuarios/123/convertir'));
      expect(p.headers['X-Norday-App'], 'enfoque');
      expect(p.headers['Authorization'], 'Bearer tok-invitado');
    },
  );

  test('convertirInvitado sin appId no la manda', () async {
    await ApiServiceCore.convertirInvitado(
      email: 'ana@example.com',
      contrasena: 'clave-larga-1',
    );

    final p = peticiones.single;
    expect(p.headers.containsKey('X-Norday-App'), isFalse);
    expect(p.headers['Authorization'], 'Bearer tok-invitado');
  });

  test('el login con correo también la lleva (T-258)', () async {
    ApiServiceCore.appId = 'enfoque';
    await ApiServiceCore.login('ana@example.com', 'clave-1');

    expect(peticiones.single.headers['X-Norday-App'], 'enfoque');
  });
}
