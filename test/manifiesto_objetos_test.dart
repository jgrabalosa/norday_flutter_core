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
            'sitio': 'alfombra',
            'imagen': 'objetos/cojin_grande.webp',
          },
        },
      });
      final o = m.objetos['OBJETO_COJIN_GRANDE']!;
      expect(o.sitio, 'alfombra');
      expect(o.imagen, 'objetos/cojin_grande.webp');
    });

    test(
      'se ignora un objeto sin imagen o con un sitio que no es de la casa',
      () {
        final m = ManifiestoArte.fromJson({
          'version': 1,
          'objetos': {
            'OBJETO_RARO': {'sitio': 'nevera', 'imagen': 'objetos/raro.webp'},
            'OBJETO_SIN_IMAGEN': {'sitio': 'alfombra'},
            'OBJETO_FONDO': {'sitio': 'Fondo', 'imagen': 'objetos/f.webp'},
            'OBJETO_VIEJO': {'sitio': 'Suelo', 'imagen': 'objetos/v.webp'},
            'OBJETO_BUENO': {'sitio': 'planta', 'imagen': 'objetos/b.webp'},
          },
        });
        expect(m.objetos.keys, ['OBJETO_BUENO']);
      },
    );

    test('el sitio se guarda en minúscula aunque llegue en '
        'mayúsculas', () {
      final m = ManifiestoArte.fromJson({
        'version': 1,
        'objetos': {
          'OBJETO_BONSAI': {'sitio': 'Planta', 'imagen': 'objetos/b.webp'},
          'OBJETO_BANDERINES': {
            'sitio': 'LAMPARA_TECHO',
            'imagen': 'objetos/x.webp',
          },
        },
      });
      expect(m.objetos['OBJETO_BONSAI']!.sitio, 'planta');
      expect(m.objetos['OBJETO_BANDERINES']!.sitio, 'lampara_techo');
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
          'OBJETO_BUENO': {'sitio': 'alfombra', 'imagen': 'objetos/s.webp'},
        },
      });
      expect(m.objetos.keys, ['OBJETO_BUENO']);
    });
  });
}
