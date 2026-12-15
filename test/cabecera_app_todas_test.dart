import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:norday_flutter_core/services/api_service_core.dart';
import 'package:norday_flutter_core/version_core.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// `X-Norday-App` viaja en todas las peticiones: con sesión (`getHeaders()`)
/// y sin ella (login, recuperación), para que el backend sepa qué app usa
/// cada usuario.
///
/// `ApiServiceCore.cliente` es un `static final`: el cliente falso va en su
/// propio fichero, como en `cabecera_core_test.dart`.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final peticiones = <http.Request>[];
  final falso = MockClient((peticion) async {
    peticiones.add(peticion);
    return http.Response('[]', 200);
  });
  http.runWithClient(() => ApiServiceCore.cliente, () => falso);

  setUp(() {
    peticiones.clear();
    SharedPreferences.setMockInitialValues({});
    FlutterSecureStorage.setMockInitialValues({'token': 'tok'});
  });
  tearDown(() => ApiServiceCore.appId = '');

  // La respuesta falsa no es un usuario: el parseo puede fallar, la petición
  // ya salió.
  Future<void> ignorandoErrores(Future<void> Function() f) async {
    try {
      await f();
    } catch (_) {}
  }

  test('getHeaders lleva la app, Authorization y Content-Type', () async {
    ApiServiceCore.appId = 'enfoque';
    final h = await ApiServiceCore.getHeaders();

    expect(h['X-Norday-App'], 'enfoque');
    expect(h['Authorization'], 'Bearer tok');
    expect(h['Content-Type'], 'application/json');
  });

  test('getHeaders sin appId no lleva la app', () async {
    final h = await ApiServiceCore.getHeaders();

    expect(h.containsKey('X-Norday-App'), isFalse);
    expect(h['Authorization'], 'Bearer tok');
  });

  test('una petición autenticada (el inventario) la manda', () async {
    ApiServiceCore.appId = 'enfoque';
    await ApiServiceCore.getInventarioProductos(7);

    final p = peticiones.single;
    expect(p.url.path, endsWith('/productos/usuario/7'));
    expect(p.headers['X-Norday-App'], 'enfoque');
  });

  test('login la manda, y sin appId no', () async {
    ApiServiceCore.appId = 'enfoque';
    await ignorandoErrores(() => ApiServiceCore.login('a@b.c', 'x'));
    expect(peticiones.single.headers['X-Norday-App'], 'enfoque');

    peticiones.clear();
    ApiServiceCore.appId = '';
    await ignorandoErrores(() => ApiServiceCore.login('a@b.c', 'x'));
    expect(peticiones.single.headers.containsKey('X-Norday-App'), isFalse);
  });

  test('solicitarCodigoRecuperacion la manda, y sin appId no', () async {
    ApiServiceCore.appId = 'enfoque';
    await ignorandoErrores(
      () => ApiServiceCore.solicitarCodigoRecuperacion('a@b.c'),
    );
    expect(peticiones.single.headers['X-Norday-App'], 'enfoque');

    peticiones.clear();
    ApiServiceCore.appId = '';
    await ignorandoErrores(
      () => ApiServiceCore.solicitarCodigoRecuperacion('a@b.c'),
    );
    expect(peticiones.single.headers.containsKey('X-Norday-App'), isFalse);
  });

  test(
    'el catálogo de productos sigue con X-Norday-App y X-Norday-Core',
    () async {
      ApiServiceCore.appId = 'enfoque';
      await ApiServiceCore.getCatalogoProductos();

      final p = peticiones.single;
      expect(p.headers['X-Norday-App'], 'enfoque');
      expect(p.headers['X-Norday-Core'], versionCore);
    },
  );
}
