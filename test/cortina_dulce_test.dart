import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:norday_flutter_core/widgets/mundo_casa.dart';

/// Arreglo de T-064: las cortinas del cuarto de Dulce cuelgan a los lados de
/// la ventana y, como mucho, entran un 6 % de su ancho. El centro, libre.
void main() {
  final vent = Rect.fromLTWH(100, 80, 200, 160);

  /// Lo que la cortina ocupa dentro de la ventana, en horizontal.
  Rect? dentro(Path cortina) => cortina.getBounds().intersect(vent).isEmpty
      ? null
      : cortina.getBounds().intersect(vent);

  for (final izquierda in [true, false]) {
    final lado = izquierda ? 'izquierda' : 'derecha';

    test('la cortina de la $lado entra en la ventana como mucho un 6 % de '
        'su ancho', () {
      final cortina = cortinaDulce(vent, izquierda: izquierda);
      final parte = dentro(cortina);
      expect(parte, isNotNull, reason: lado);
      expect(parte!.width, lessThanOrEqualTo(vent.width * 0.06 + 0.001));
    });

    test('la cortina de la $lado deja libre el centro de la ventana', () {
      final cortina = cortinaDulce(vent, izquierda: izquierda);
      final centro = Rect.fromLTRB(
        vent.left + vent.width * 0.15,
        vent.top,
        vent.right - vent.width * 0.15,
        vent.bottom,
      );
      expect(cortina.getBounds().overlaps(centro), isFalse, reason: lado);
    });
  }

  test('las dos cortinas, juntas, dejan ver más del 80 % del ancho de la '
      'ventana', () {
    final tapado =
        dentro(cortinaDulce(vent, izquierda: true))!.width +
        dentro(cortinaDulce(vent, izquierda: false))!.width;
    expect(vent.width - tapado, greaterThan(vent.width * 0.8));
  });
}
