import 'package:flutter_test/flutter_test.dart';
import 'package:norday_flutter_core/services/valoracion_play.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// La valoración de Play (D-132): una sola vez por móvil y app, la tarjeta de
/// Google tal cual. Cuándo se llama lo decide cada app.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late int pedidas;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    pedidas = 0;
    ValoracionPlay.solicitar = () async => pedidas++;
  });

  tearDown(ValoracionPlay.reiniciarParaTest);

  test('la primera vez la pide y dice que la pidió', () async {
    expect(await ValoracionPlay.pedirSiToca(), isTrue);
    expect(pedidas, 1);
    expect(await ValoracionPlay.yaPedida(), isTrue);
  });

  test('no la vuelve a pedir nunca más en este móvil', () async {
    await ValoracionPlay.pedirSiToca();
    expect(await ValoracionPlay.pedirSiToca(), isFalse);
    expect(await ValoracionPlay.pedirSiToca(), isFalse);
    expect(pedidas, 1);
  });

  test('si Play falla no lanza y cuenta como pedida (no se insiste)', () async {
    ValoracionPlay.solicitar = () async => throw Exception('sin Play');
    expect(await ValoracionPlay.pedirSiToca(), isTrue);
    expect(await ValoracionPlay.yaPedida(), isTrue);

    ValoracionPlay.solicitar = () async => pedidas++;
    expect(await ValoracionPlay.pedirSiToca(), isFalse);
    expect(pedidas, 0);
  });

  test('una marca de un móvil que ya la pidió se respeta', () async {
    SharedPreferences.setMockInitialValues({ValoracionPlay.claveHecha: true});
    expect(await ValoracionPlay.pedirSiToca(), isFalse);
    expect(pedidas, 0);
  });
}
