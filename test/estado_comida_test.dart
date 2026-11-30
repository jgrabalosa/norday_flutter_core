import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:norday_flutter_core/theme/estado_comida.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// T-080: el estado que deja una comida (hipo o mimoso), guardado 10 minutos
/// por usuario.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final t0 = DateTime(2026, 12, 10, 12);
  late DateTime ahora;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    ahora = t0;
    relojEstadoComida = () => ahora;
  });

  tearDown(() => reiniciarEstadoComidaParaTest());

  test('estadoDeComida: agua con gas, hipo; miel, mimoso; otra, ninguno', () {
    expect(estadoDeComida('COMIDA_AGUA_GAS'), EstadoComida.hipo);
    expect(estadoDeComida('COMIDA_MIEL'), EstadoComida.mimoso);
    expect(estadoDeComida('COMIDA_BASICA'), isNull);
    expect(estadoDeComida(null), isNull);
  });

  test('la duración es de 10 minutos', () {
    expect(duracionEstadoComida, const Duration(minutes: 10));
  });

  test('agua con gas pone el hipo y lo guarda con su fin', () async {
    await registrarComidaEnEstado(1, 'COMIDA_AGUA_GAS');
    expect(estadoComidaNotifier.value, EstadoComida.hipo);
    final prefs = await SharedPreferences.getInstance();
    final guardado = prefs.getString('estado_comida_1')!;
    expect(guardado.startsWith('hipo|'), isTrue);
    expect(
      DateTime.parse(guardado.split('|')[1]).toLocal(),
      t0.add(const Duration(minutes: 10)),
    );
  });

  test('una comida con estado nueva reinicia los 10 minutos', () async {
    await registrarComidaEnEstado(1, 'COMIDA_AGUA_GAS');
    ahora = t0.add(const Duration(minutes: 5));
    await registrarComidaEnEstado(1, 'COMIDA_MIEL');
    expect(estadoComidaNotifier.value, EstadoComida.mimoso);
    final prefs = await SharedPreferences.getInstance();
    final guardado = prefs.getString('estado_comida_1')!;
    expect(
      DateTime.parse(guardado.split('|')[1]).toLocal(),
      t0.add(const Duration(minutes: 15)),
    );
  });

  test('una comida normal no cambia el estado', () async {
    await registrarComidaEnEstado(1, 'COMIDA_AGUA_GAS');
    await registrarComidaEnEstado(1, 'COMIDA_BASICA');
    expect(estadoComidaNotifier.value, EstadoComida.hipo);
  });

  test('cargar dentro del plazo lo recupera; fuera del plazo no, y borra la '
      'clave', () async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      'estado_comida_1',
      'mimoso|${t0.add(const Duration(minutes: 3)).toUtc().toIso8601String()}',
    );
    await cargarEstadoComida(1);
    expect(estadoComidaNotifier.value, EstadoComida.mimoso);

    reiniciarEstadoComidaParaTest();
    await prefs.setString(
      'estado_comida_1',
      'mimoso|${t0.subtract(const Duration(minutes: 1)).toUtc().toIso8601String()}',
    );
    await cargarEstadoComida(1);
    expect(estadoComidaNotifier.value, isNull);
    expect(prefs.getString('estado_comida_1'), isNull);
  });

  test('un valor mal escrito no lanza: sin estado y sin clave', () async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('estado_comida_1', 'basura');
    await cargarEstadoComida(1);
    expect(estadoComidaNotifier.value, isNull);
    expect(prefs.getString('estado_comida_1'), isNull);
  });

  testWidgets('a los 10 minutos vuelve a null y borra la clave', (
    tester,
  ) async {
    // Lo que pone el estado va antes de cualquier await: el timer es del test.
    unawaited(registrarComidaEnEstado(1, 'COMIDA_MIEL'));
    expect(estadoComidaNotifier.value, EstadoComida.mimoso);

    await tester.pump(const Duration(minutes: 9, seconds: 59));
    expect(estadoComidaNotifier.value, EstadoComida.mimoso);

    await tester.pump(const Duration(seconds: 2));
    expect(estadoComidaNotifier.value, isNull);
  });

  test('reiniciar deja sin estado ni timer', () async {
    await registrarComidaEnEstado(1, 'COMIDA_AGUA_GAS');
    reiniciarEstadoComidaParaTest();
    expect(estadoComidaNotifier.value, isNull);
  });
}
