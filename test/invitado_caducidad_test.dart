import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:norday_flutter_core/services/api_service_core.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Un invitado no se echa cuando caduca el token: vuelve a entrar con su
/// secreto (T-107d). Las sesiones de siempre, igual que antes.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final peticiones = <http.Request>[];
  late Future<http.Response> Function(http.Request) manejador;
  final falso = MockClient((p) async {
    peticiones.add(p);
    final r = await manejador(p);
    // Como el cliente real: la respuesta lleva su petición, y `verificar`
    // lee de ahí la cabecera Authorization.
    return http.Response(r.body, r.statusCode, request: p, headers: r.headers);
  });
  http.runWithClient(() => ApiServiceCore.cliente, () => falso);

  String jwt(Duration vida) {
    final exp = DateTime.now().add(vida).millisecondsSinceEpoch ~/ 1000;
    final carga = base64Url.encode(utf8.encode(jsonEncode({'exp': exp})));
    return 'cab.${carga.replaceAll('=', '')}.firma';
  }

  final sesionNueva = jsonEncode({
    'token': 'tok-nuevo',
    'usuarioId': 123,
    'nombre': 'Invitado',
    'username': 'inv123',
    'email': 'inv123@norday.invalid',
    'proveedorAuth': 'INVITADO',
  });

  const almacen = FlutterSecureStorage();
  var avisos = 0;

  void preparar({required String proveedor, required String token}) {
    SharedPreferences.setMockInitialValues({
      'usuarioId': 123,
      'proveedorAuth': proveedor,
    });
    FlutterSecureStorage.setMockInitialValues({
      'token': token,
      'invitado_secreto': 'secreto-guardado',
      'invitado_usuario_id': '123',
    });
  }

  setUp(() {
    peticiones.clear();
    avisos = 0;
    ApiServiceCore.alCaducarSesion = () => avisos++;
  });
  tearDown(() => ApiServiceCore.alCaducarSesion = null);

  Future<void> peticionConToken() async {
    try {
      await ApiServiceCore.getSaldoPuntos(123);
    } catch (_) {}
    // `verificar` lanza antes de que acabe `_sesionCaducada`.
    await Future<void>.delayed(const Duration(milliseconds: 50));
  }

  test('un 401 con la sesión de un invitado renueva y no avisa', () async {
    preparar(proveedor: 'INVITADO', token: 'tok-viejo');
    manejador = (p) async => p.url.path.endsWith('/invitado/entrar')
        ? http.Response(sesionNueva, 200)
        : http.Response('', 401);

    await peticionConToken();

    expect(await ApiServiceCore.getToken(), 'tok-nuevo');
    expect(avisos, 0);
    expect(await ApiServiceCore.esInvitado(), isTrue);
  });

  test('si la renovación da 401: borra la sesión, olvida y avisa', () async {
    preparar(proveedor: 'INVITADO', token: 'tok-viejo');
    manejador = (p) async => http.Response('', 401);

    await peticionConToken();

    expect(await ApiServiceCore.getToken(), isNull);
    expect(await almacen.read(key: 'invitado_secreto'), isNull);
    expect(await almacen.read(key: 'invitado_usuario_id'), isNull);
    expect(avisos, 1);
  });

  test('un 401 con una sesión LOCAL: como siempre', () async {
    preparar(proveedor: 'LOCAL', token: 'tok-viejo');
    manejador = (p) async => http.Response('', 401);

    await peticionConToken();

    expect(peticiones.single.url.path, isNot(contains('invitado')));
    expect(await ApiServiceCore.getToken(), isNull);
    expect(avisos, 1);
    // El secreto de otro invitado no es de esta sesión: no se toca.
    expect(await almacen.read(key: 'invitado_secreto'), 'secreto-guardado');
  });

  test('al arrancar con el token caducado: renueva y devuelve false', () async {
    preparar(proveedor: 'INVITADO', token: jwt(const Duration(days: -1)));
    manejador = (p) async => http.Response(sesionNueva, 200);

    expect(await ApiServiceCore.descartarSesionCaducada(), isFalse);
    expect(await ApiServiceCore.getToken(), 'tok-nuevo');
  });

  test(
    'al arrancar caducado sin red: no borra nada y devuelve false',
    () async {
      final viejo = jwt(const Duration(days: -1));
      preparar(proveedor: 'INVITADO', token: viejo);
      manejador = (p) async => throw http.ClientException('sin red');

      expect(await ApiServiceCore.descartarSesionCaducada(), isFalse);
      expect(await ApiServiceCore.getToken(), viejo);
      expect(await almacen.read(key: 'invitado_secreto'), 'secreto-guardado');
    },
  );

  test('al arrancar caducado con un 401: borra y devuelve true', () async {
    preparar(proveedor: 'INVITADO', token: jwt(const Duration(days: -1)));
    manejador = (p) async => http.Response('', 401);

    expect(await ApiServiceCore.descartarSesionCaducada(), isTrue);
    expect(await ApiServiceCore.getToken(), isNull);
    expect(await almacen.read(key: 'invitado_secreto'), isNull);
  });

  test('con menos de 7 días la renueva sin esperar', () async {
    preparar(proveedor: 'INVITADO', token: jwt(const Duration(days: 3)));
    manejador = (p) async => http.Response(sesionNueva, 200);

    expect(await ApiServiceCore.descartarSesionCaducada(), isFalse);
    await Future<void>.delayed(const Duration(milliseconds: 50));

    expect(peticiones.single.url.path, endsWith('/invitado/entrar'));
    expect(await ApiServiceCore.getToken(), 'tok-nuevo');
  });

  test('con más de 7 días no llama a nadie', () async {
    preparar(proveedor: 'INVITADO', token: jwt(const Duration(days: 20)));
    manejador = (p) async => http.Response(sesionNueva, 200);

    expect(await ApiServiceCore.descartarSesionCaducada(), isFalse);
    expect(peticiones, isEmpty);
  });

  test(
    'renovarSesionInvitado nunca lanza: sin red, false y no borra',
    () async {
      preparar(proveedor: 'INVITADO', token: 'tok-viejo');
      manejador = (p) async => throw http.ClientException('sin red');

      expect(await ApiServiceCore.renovarSesionInvitado(), isFalse);
      expect(await almacen.read(key: 'invitado_secreto'), 'secreto-guardado');
    },
  );

  test('logout de un invitado olvida el secreto', () async {
    preparar(proveedor: 'INVITADO', token: 'tok');
    manejador = (p) async => http.Response('', 204);

    await ApiServiceCore.logout();

    expect(await almacen.read(key: 'invitado_secreto'), isNull);
    expect(await almacen.read(key: 'invitado_usuario_id'), isNull);
  });

  test('logout de una cuenta LOCAL no toca el secreto', () async {
    preparar(proveedor: 'LOCAL', token: 'tok');
    manejador = (p) async => http.Response('', 204);

    await ApiServiceCore.logout();

    expect(await almacen.read(key: 'invitado_secreto'), 'secreto-guardado');
  });
}
