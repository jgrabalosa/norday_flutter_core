import 'package:flutter_test/flutter_test.dart';
import 'package:norday_flutter_core/models/manifiesto_arte.dart';

/// T-068b1: el apartado `objetos` del manifiesto (el arte de los objetos de la
/// casa). Tolerante como `prendas`: lo que no entiende se ignora.
void main() {
  group('ManifiestoArte.objetos', () {
    test('un manifiesto sin objetos sigue igual, con el mapa vacío', () {
      final m = ManifiestoArte.fromJson({'version': 1});
      expect(m.objetos, isEmpty);
    });

    test('lee un objeto con su sitio e imagen', () {
      final m = ManifiestoArte.fromJson({
        'version': 1,
        'objetos': {
          'OBJETO_COJIN_GRANDE': {
            'sitio': 'Suelo',
            'imagen': 'objetos/cojin_grande.webp',
          },
        },
      });
      final o = m.objetos['OBJETO_COJIN_GRANDE']!;
      expect(o.sitio, 'Suelo');
      expect(o.imagen, 'objetos/cojin_grande.webp');
    });

    test(
      'se ignora un objeto sin imagen o con un sitio que no es de la casa',
      () {
        final m = ManifiestoArte.fromJson({
          'version': 1,
          'objetos': {
            'OBJETO_RARO': {'sitio': 'Techo', 'imagen': 'objetos/raro.webp'},
            'OBJETO_SIN_IMAGEN': {'sitio': 'Suelo'},
            'OBJETO_FONDO': {'sitio': 'Fondo', 'imagen': 'objetos/f.webp'},
            'OBJETO_BUENO': {'sitio': 'Derecha', 'imagen': 'objetos/b.webp'},
          },
        });
        expect(m.objetos.keys, ['OBJETO_BUENO']);
      },
    );

    test('el sitio se guarda con la forma de sitiosCasa aunque llegue en '
        'minúsculas', () {
      final m = ManifiestoArte.fromJson({
        'version': 1,
        'objetos': {
          'OBJETO_BONSAI': {'sitio': 'izquierda', 'imagen': 'objetos/b.webp'},
          'OBJETO_BANDERINES': {'sitio': 'ARRIBA', 'imagen': 'objetos/x.webp'},
        },
      });
      expect(m.objetos['OBJETO_BONSAI']!.sitio, 'Izquierda');
      expect(m.objetos['OBJETO_BANDERINES']!.sitio, 'Arriba');
    });

    test('lo que no es un mapa se ignora y nunca lanza', () {
      expect(
        () => ManifiestoArte.fromJson({'version': 1, 'objetos': 'roto'}),
        returnsNormally,
      );
      expect(
        ManifiestoArte.fromJson({
          'version': 1,
          'objetos': ['x'],
        }).objetos,
        isEmpty,
      );
      final m = ManifiestoArte.fromJson({
        'version': 1,
        'objetos': {
          'OBJETO_TONTO': 42,
          'OBJETO_BUENO': {'sitio': 'Suelo', 'imagen': 'objetos/s.webp'},
        },
      });
      expect(m.objetos.keys, ['OBJETO_BUENO']);
    });
  });
}
