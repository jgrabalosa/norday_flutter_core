import 'package:flutter_test/flutter_test.dart';
import 'package:norday_flutter_core/widgets/cuarto_en_pequeno.dart';

/// T-176: el despertador solo se pinta si hay mesilla.
void main() {
  test('despertador sin mesilla: no entra en las piezas', () {
    final piezas = piezasDelCuarto(const {
      'despertador': 'OBJETO_DESPERTADOR_A',
      'planta': 'OBJETO_PLANTA_A',
    }, null);
    expect(piezas.keys, ['planta']);
  });

  test('despertador con mesilla: entra', () {
    final piezas = piezasDelCuarto(const {
      'despertador': 'OBJETO_DESPERTADOR_A',
      'mesilla': 'OBJETO_MESILLA_A',
    }, null);
    expect(piezas.keys, containsAll(['mesilla', 'despertador']));
  });
}
