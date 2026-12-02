import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:norday_flutter_core/services/api_service_core.dart';
import 'package:norday_flutter_core/version_core.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// T-108b: `primeraVez` en `usarProducto` y `getRecetario`. El cliente falso va
/// en su propio fichero: `ApiServiceCore.cliente` es un `static final`.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final peticiones = <http.Request>[];
  var cuerpo = '{}';
  final falso = MockClient((peticion) async {
    peticiones.add(peticion);
    return http.Response(
      cuerpo,
      200,
      headers: {'content-type': 'application/json; charset=utf-8'},
    );
  });
  http.runWithClient(() => ApiServiceCore.cliente, () => falso);

  setUp(() {
    peticiones.clear();
    SharedPreferences.setMockInitialValues({});
    FlutterSecureStorage.setMockInitialValues({'token': 'tok'});
  });

  test(
    'usarProducto devuelve primeraVez: true cuando el servidor lo manda',
    () async {
      cuerpo = jsonEncode({
        'codigoConsumido': 'COMIDA_MIEL',
        'primeraVez': true,
      });
      final r = await ApiServiceCore.usarProducto(7, 41);
      expect(r['primeraVez'], isTrue);
      expect(r['codigoConsumido'], 'COMIDA_MIEL');
    },
  );

  test('usarProducto sin primeraVez (servidor anterior) da false', () async {
    cuerpo = jsonEncode({'codigoConsumido': 'COMIDA_MIEL'});
    final r = await ApiServiceCore.usarProducto(7, 41);
    expect(r['primeraVez'], isFalse);
  });

  test('getRecetario manda X-Norday-Core y devuelve la lista', () async {
    cuerpo = jsonEncode([
      {
        'codigo': 'COMIDA_BASICA',
        'nombre': 'Bayas del bosque',
        'probada': true,
        'primeraVez': '2026-12-03T10:15:00Z',
        'veces': 12,
        'aLaVenta': true,
      },
      {
        'codigo': 'COMIDA_TURRON',
        'nombre': 'Turrón',
        'probada': false,
        'primeraVez': null,
        'veces': 0,
        'aLaVenta': false,
      },
    ]);
    final lista = await ApiServiceCore.getRecetario(7);

    final p = peticiones.single;
    expect(p.method, 'GET');
    expect(p.url.path, endsWith('/gamificacion/recetario/7'));
    expect(p.headers['X-Norday-Core'], versionCore);
    expect(p.headers['Authorization'], isNotNull);
    expect(lista.map((e) => e['codigo']), ['COMIDA_BASICA', 'COMIDA_TURRON']);
    expect(lista.first['veces'], 12);
    expect(lista.last['probada'], isFalse);
  });
}
