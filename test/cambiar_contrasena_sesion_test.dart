import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:norday_flutter_core/services/api_error.dart';
import 'package:norday_flutter_core/services/api_service_core.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Al cambiar la contraseña, el backend cierra todas las sesiones y contesta
/// con una nueva (24-dic-2026): se guarda, y quien la ha cambiado sigue dentro.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late http.Response respuesta;
  final peticiones = <http.Request>[];
  final falso = MockClient((r) async {
    peticiones.add(r);
    return respuesta;
  });
  http.runWithClient(() => ApiServiceCore.cliente, () => falso);

  setUp(() {
    peticiones.clear();
    SharedPreferences.setMockInitialValues({'usuarioId': 7});
    FlutterSecureStorage.setMockInitialValues({'token': 'viejo'});
  });

  test('guarda el token de la respuesta', () async {
    respuesta = http.Response(jsonEncode({'token': 'nuevo'}), 200);
    await ApiServiceCore.cambiarContrasena(7, 'antes', 'despues');
    expect(await ApiServiceCore.getToken(), 'nuevo');
  });

  test(
    'con un backend anterior, que contesta un texto, el de siempre',
    () async {
      respuesta = http.Response('Actualizada correctamente', 200);
      await ApiServiceCore.cambiarContrasena(7, 'antes', 'despues');
      expect(await ApiServiceCore.getToken(), 'viejo');
    },
  );

  test('si falla, el de siempre', () async {
    respuesta = http.Response(jsonEncode({'token': 'x'}), 400);
    await expectLater(
      ApiServiceCore.cambiarContrasena(7, 'mal', 'despues'),
      throwsA(isA<ApiException>()),
    );
    expect(await ApiServiceCore.getToken(), 'viejo');
  });

  test('este móvil vuelve a apuntarse para los avisos', () async {
    final apuntados = <(int, String?)>[];
    ApiServiceCore.volverAApuntarAvisos = (id) async =>
        apuntados.add((id, await ApiServiceCore.getToken()));
    addTearDown(ApiServiceCore.reiniciarAvisosParaTest);

    respuesta = http.Response(jsonEncode({'token': 'nuevo'}), 200);
    await ApiServiceCore.cambiarContrasena(7, 'antes', 'despues');
    await Future<void>.delayed(Duration.zero);
    expect(apuntados, [(7, 'nuevo')]);

    respuesta = http.Response(jsonEncode({'token': 'x'}), 400);
    await expectLater(
      ApiServiceCore.cambiarContrasena(7, 'mal', 'despues'),
      throwsA(isA<ApiException>()),
    );
    await Future<void>.delayed(Duration.zero);
    expect(apuntados, hasLength(1));
  });

  test('la contraseña va en el perfil solo si se da', () async {
    respuesta = http.Response('ok', 200);
    await ApiServiceCore.actualizarUsuario(7, 'Ana', 'ana', 'a@a.es');
    await ApiServiceCore.actualizarUsuario(
      7,
      'Ana',
      'ana',
      'b@b.es',
      contrasena: 'clave',
    );
    expect(jsonDecode(peticiones[0].body), isNot(contains('contrasena')));
    expect(jsonDecode(peticiones[1].body)['contrasena'], 'clave');
  });
}
