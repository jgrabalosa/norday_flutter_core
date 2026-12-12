import 'dart:convert';
import 'dart:io';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:norday_flutter_core/norday_flutter_core.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// `nombreMascotaNotifier` (T-115b): lo llenan `getMascota` y
/// `actualizarNombreMascota`, lo vacía el cierre de sesión, y el campo del
/// nombre admite `nombreMascotaMax` caracteres.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late http.Response Function() responder;
  final falso = MockClient((_) async => responder());
  http.runWithClient(() => ApiServiceCore.cliente, () => falso);

  setUp(() {
    SharedPreferences.setMockInitialValues({'usuarioId': 7});
    FlutterSecureStorage.setMockInitialValues({'token': 'tok'});
    nombreMascotaNotifier.value = null;
    responder = () => http.Response('{}', 200);
  });

  tearDown(() => nombreMascotaNotifier.value = null);

  http.Response mascota(Object? nombre) =>
      http.Response(jsonEncode({'nombre': nombre, 'fase': 'CRIA'}), 200);

  test('getMascota deja el nombre en el aviso', () async {
    responder = () => mascota('Bruma');
    await ApiServiceCore.getMascota(7);
    expect(nombreMascotaNotifier.value, 'Bruma');
  });

  test('getMascota con nombre null, vacío o en blanco deja null', () async {
    for (final sin in [null, '', '   ']) {
      nombreMascotaNotifier.value = 'Antes';
      responder = () => mascota(sin);
      await ApiServiceCore.getMascota(7);
      expect(nombreMascotaNotifier.value, isNull, reason: '$sin');
    }
  });

  test('actualizarNombreMascota con 200 cambia el nombre', () async {
    nombreMascotaNotifier.value = 'Bruma';
    responder = () => http.Response('{}', 200);
    await ApiServiceCore.actualizarNombreMascota(7, 'Nube');
    expect(nombreMascotaNotifier.value, 'Nube');
  });

  test('actualizarNombreMascota con 400 no lo cambia', () async {
    nombreMascotaNotifier.value = 'Bruma';
    responder = () => http.Response('{"error":"largo"}', 400);
    await expectLater(
      ApiServiceCore.actualizarNombreMascota(7, 'Nube'),
      throwsA(anything),
    );
    expect(nombreMascotaNotifier.value, 'Bruma');
  });

  test('al cerrar sesión queda en null', () async {
    nombreMascotaNotifier.value = 'Bruma';
    await ApiServiceCore.logout();
    expect(nombreMascotaNotifier.value, isNull);
  });

  test('el tope es 12 y el campo del diálogo usa la constante', () {
    expect(nombreMascotaMax, 12);
    final fuente = File('lib/screens/mascota_screen.dart').readAsStringSync();
    expect(fuente, contains('maxLength: nombreMascotaMax'));
    expect(fuente, isNot(contains('maxLength: 30')));
  });
}
