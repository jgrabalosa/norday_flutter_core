import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:norday_flutter_core/services/api_error.dart';
import 'package:norday_flutter_core/services/api_service_core.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Entrar como invitado (T-107d). `cliente` es `static final`: el cliente
/// falso va en su propio fichero, con un manejador que cada test cambia.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final peticiones = <http.Request>[];
  late Future<http.Response> Function(http.Request) manejador;
  final falso = MockClient((p) async {
    peticiones.add(p);
    return manejador(p);
  });
  http.runWithClient(() => ApiServiceCore.cliente, () => falso);

  String sesion({bool nuevo = false}) => jsonEncode({
    'token': 'tok-nuevo',
    'usuarioId': 123,
    'nombre': 'Invitado',
    'username': 'inv123',
    'email': 'inv123@norday.invalid',
    'proveedorAuth': 'INVITADO',
    'idioma': 'es',
    'zonaHoraria': 'Europe/Madrid',
    if (nuevo) 'esNuevo': true,
  });

  setUp(() {
    peticiones.clear();
    SharedPreferences.setMockInitialValues({});
    FlutterSecureStorage.setMockInitialValues({});
  });

  test('primera vez: crea la cuenta con un secreto de 43 caracteres', () async {
    manejador = (p) async => http.Response(sesion(nuevo: true), 201);

    final u = await ApiServiceCore.entrarComoInvitado();

    final p = peticiones.single;
    expect(p.url.path, endsWith('/usuarios/invitado'));
    expect(p.headers.containsKey('Authorization'), isFalse);
    final secreto = (jsonDecode(p.body) as Map)['secreto'] as String;
    expect(secreto, matches(RegExp(r'^[A-Za-z0-9_-]{43}$')));

    expect(u.usuarioId, 123);
    const almacen = FlutterSecureStorage();
    expect(await almacen.read(key: 'invitado_secreto'), secreto);
    expect(await almacen.read(key: 'invitado_usuario_id'), '123');
    expect(await ApiServiceCore.getToken(), 'tok-nuevo');
    expect(await ApiServiceCore.esInvitado(), isTrue);
    final local = await ApiServiceCore.getUsuarioLocal();
    expect(local!['usuarioId'], 123);
  });

  test('con un invitado guardado vuelve a entrar y no crea otro', () async {
    FlutterSecureStorage.setMockInitialValues({
      'invitado_secreto': 'secreto-guardado',
      'invitado_usuario_id': '123',
    });
    manejador = (p) async => http.Response(sesion(), 200);

    await ApiServiceCore.entrarComoInvitado();

    final p = peticiones.single;
    expect(p.url.path, endsWith('/usuarios/invitado/entrar'));
    expect(p.headers.containsKey('Authorization'), isFalse);
    expect(jsonDecode(p.body), {
      'usuarioId': 123,
      'secreto': 'secreto-guardado',
    });
    expect(await ApiServiceCore.getToken(), 'tok-nuevo');
  });

  test('si entrar da 401 crea uno nuevo con otro secreto', () async {
    FlutterSecureStorage.setMockInitialValues({
      'invitado_secreto': 'secreto-guardado',
      'invitado_usuario_id': '55',
    });
    manejador = (p) async => p.url.path.endsWith('/invitado/entrar')
        ? http.Response('', 401)
        : http.Response(sesion(nuevo: true), 201);

    await ApiServiceCore.entrarComoInvitado();

    expect(peticiones, hasLength(2));
    final nuevo = (jsonDecode(peticiones.last.body) as Map)['secreto'];
    expect(nuevo, isNot('secreto-guardado'));
    const almacen = FlutterSecureStorage();
    expect(await almacen.read(key: 'invitado_secreto'), nuevo);
    expect(await almacen.read(key: 'invitado_usuario_id'), '123');
  });

  test('sin red al crear: lanza y el secreto guardado sigue', () async {
    manejador = (p) async => throw http.ClientException('sin red');

    await expectLater(
      ApiServiceCore.entrarComoInvitado(),
      throwsA(
        isA<ApiException>().having(
          (e) => e.tipo,
          'tipo',
          TipoErrorApi.sinConexion,
        ),
      ),
    );
    const almacen = FlutterSecureStorage();
    expect(await almacen.read(key: 'invitado_secreto'), hasLength(43));
  });

  test('con un 5xx al volver a entrar, lanza y no borra lo guardado', () async {
    FlutterSecureStorage.setMockInitialValues({
      'invitado_secreto': 'secreto-guardado',
      'invitado_usuario_id': '123',
    });
    manejador = (p) async => http.Response('', 503);

    await expectLater(
      ApiServiceCore.entrarComoInvitado(),
      throwsA(isA<ApiException>()),
    );
    const almacen = FlutterSecureStorage();
    expect(await almacen.read(key: 'invitado_secreto'), 'secreto-guardado');
    expect(await almacen.read(key: 'invitado_usuario_id'), '123');
  });
}
