import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:norday_flutter_core/services/api_error.dart';
import 'package:norday_flutter_core/services/api_service_core.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Convertir la cuenta de invitado en una de correo (T-107d).
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final peticiones = <http.Request>[];
  late http.Response Function() respuesta;
  final falso = MockClient((p) async {
    peticiones.add(p);
    return respuesta();
  });
  http.runWithClient(() => ApiServiceCore.cliente, () => falso);

  const almacen = FlutterSecureStorage();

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

  test('con 200: token nuevo, LOCAL y el invitado olvidado', () async {
    respuesta = () => http.Response(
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

    final u = await ApiServiceCore.convertirInvitado(
      nombre: 'Ana',
      email: 'ana@example.com',
      contrasena: 'clave-larga-1',
    );

    final p = peticiones.single;
    expect(p.url.path, endsWith('/usuarios/123/convertir'));
    expect(p.headers['Authorization'], 'Bearer tok-invitado');
    expect(jsonDecode(p.body), {
      'nombre': 'Ana',
      'email': 'ana@example.com',
      'contrasena': 'clave-larga-1',
    });
    expect(u.proveedorAuth, 'LOCAL');
    expect(await ApiServiceCore.getToken(), 'tok-local');
    expect(await ApiServiceCore.esInvitado(), isFalse);
    expect(await almacen.read(key: 'invitado_secreto'), isNull);
    expect(await almacen.read(key: 'invitado_usuario_id'), isNull);
  });

  test('con 409: lanza con codigoEstado 409 y no cambia nada', () async {
    respuesta = () => http.Response('{"error":"correo"}', 409);

    await expectLater(
      ApiServiceCore.convertirInvitado(
        email: 'ana@example.com',
        contrasena: 'clave-larga-1',
      ),
      throwsA(isA<ApiException>().having((e) => e.codigoEstado, 'codigo', 409)),
    );

    expect(jsonDecode(peticiones.single.body), isNot(contains('nombre')));
    expect(await ApiServiceCore.getToken(), 'tok-invitado');
    expect(await ApiServiceCore.esInvitado(), isTrue);
    expect(await almacen.read(key: 'invitado_secreto'), 'secreto-guardado');
    expect(await almacen.read(key: 'invitado_usuario_id'), '123');
  });
}
