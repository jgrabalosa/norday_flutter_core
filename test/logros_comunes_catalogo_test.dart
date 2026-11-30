import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:norday_flutter_core/services/api_service_core.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// T-088: el catálogo de logros se pide con `?todos=true` (T-087 en el
/// backend), para que el usuario vea también los logros de las demás apps.
/// Con el cliente falso, como `cabecera_core_test.dart`: `cliente` es un
/// `static final`, así que va en su propio fichero.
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

  test('el catálogo de logros se pide con ?todos=true', () async {
    await ApiServiceCore.getCatalogoLogros();

    final p = peticiones.single;
    expect(p.url.path, endsWith('/gamificacion/logros/catalogo'));
    expect(p.url.queryParameters['todos'], 'true');
  });

  test('con ?todos=true sigue yendo la cabecera de la app', () async {
    ApiServiceCore.appId = 'enfoque';
    await ApiServiceCore.getCatalogoLogros();

    expect(peticiones.single.headers['X-Norday-App'], 'enfoque');
  });
}
