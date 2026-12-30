import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:norday_flutter_core/services/api_error.dart';
import 'package:norday_flutter_core/services/api_service_core.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Con la cuenta borrada, el backend contesta 401 a su sesión (28-dic-2026).
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Future<http.Response> Function(http.Request) backend;
  http.runWithClient(
    () => ApiServiceCore.cliente,
    () => MockClient((r) => backend(r)),
  );
  late int avisos;

  setUp(() {
    avisos = 0;
    ApiServiceCore.alCaducarSesion = () => avisos++;
    SharedPreferences.setMockInitialValues({
      'usuarioId': 7,
      'proveedorAuth': 'LOCAL',
    });
    FlutterSecureStorage.setMockInitialValues({'token': 'el-suyo'});
  });
  tearDown(() => ApiServiceCore.alCaducarSesion = null);

  Future<void> asentar() =>
      Future<void>.delayed(const Duration(milliseconds: 50));

  test('borrarla aquí no avisa de sesión caducada, aunque otra petición '
      'reciba el 401 a la vez', () async {
    backend = (r) async {
      if (r.method == 'DELETE') {
        // El backend ya la ha borrado y otra petición contesta antes.
        await expectLater(
          ApiServiceCore.getSaldoPuntos(7),
          throwsA(isA<ApiException>()),
        );
        await asentar();
        return http.Response('ok', 200, request: r);
      }
      return http.Response('', 401, request: r);
    };
    await ApiServiceCore.eliminarUsuario(7);
    await asentar();
    expect(avisos, 0);
    expect(await ApiServiceCore.getToken(), isNull);
  });

  test('si ya se había borrado desde otra app, la sesión se cierra', () async {
    backend = (r) async => http.Response('', 401, request: r);
    await expectLater(
      ApiServiceCore.eliminarUsuario(7),
      throwsA(isA<ApiException>()),
    );
    await asentar();
    expect(avisos, 1);
    expect(await ApiServiceCore.getToken(), isNull);
  });

  test('si borrarla falla, un 401 posterior sí avisa', () async {
    backend = (r) async =>
        http.Response('', r.method == 'DELETE' ? 500 : 401, request: r);
    await expectLater(
      ApiServiceCore.eliminarUsuario(7),
      throwsA(isA<ApiException>()),
    );
    await expectLater(
      ApiServiceCore.getSaldoPuntos(7),
      throwsA(isA<ApiException>()),
    );
    await asentar();
    expect(avisos, 1);
  });
}
