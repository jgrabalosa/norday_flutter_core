import 'dart:ui' show Rect;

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

  group('ObjetoArte: los campos del cuarto (T-112c)', () {
    ObjetoArte? leer(Map<String, dynamic> extra, {String sitio = 'sillon'}) =>
        ObjetoArte.fromJson({
          'sitio': sitio,
          'imagen': 'objetos/x.webp',
          ...extra,
        });

    test('sin campos nuevos: todo null y patas vacías', () {
      final o = leer({})!;
      expect(o.cristal, isNull);
      expect(o.tarjeta, isNull);
      expect(o.luz, isNull);
      expect(o.patas, isEmpty);
    });

    test('lee cristal, tarjeta, luz y patas', () {
      final o = leer({
        'cristal': 'objetos/v_cristal.webp',
        'tarjeta': 'objetos/v_tarjeta.webp',
        'luz': 'objetos/l_luz.webp',
        'patas': [
          [10, 20.5, 30],
          [0, 0, 1],
        ],
      })!;
      expect(o.cristal, 'objetos/v_cristal.webp');
      expect(o.tarjeta, 'objetos/v_tarjeta.webp');
      expect(o.luz, 'objetos/l_luz.webp');
      expect(o.patas.length, 2);
      expect(o.patas[0].x, 10);
      expect(o.patas[0].y, 20.5);
      expect(o.patas[0].ancho, 30);
    });

    test('un cristal, tarjeta o luz vacíos o que no son texto quedan null', () {
      final o = leer({
        'cristal': '',
        'tarjeta': 5,
        'luz': ['a'],
      })!;
      expect(o.cristal, isNull);
      expect(o.tarjeta, isNull);
      expect(o.luz, isNull);
    });

    test('con una pata mala, patas queda vacía y el objeto entra', () {
      for (final malas in [
        [
          [1, 2, 3],
          [1, 2],
        ],
        [
          [1, 2, 3],
          [-1, 2, 3],
        ],
        [
          [1, 2, 3],
          [1, -2, 3],
        ],
        [
          [1, 2, 3],
          [1, 2, 0],
        ],
        [
          [1, 2, 3],
          [1, 'a', 3],
        ],
        [
          [1, 2, 3],
          'x',
        ],
        'no es lista',
      ]) {
        final o = leer({'patas': malas, 'luz': 'objetos/l.webp'});
        expect(o, isNotNull, reason: '$malas');
        expect(o!.patas, isEmpty, reason: '$malas');
        expect(o.luz, 'objetos/l.webp');
      }
    });

    test('cristal_caja: se lee con extremos incluidos; mal formada, null', () {
      ObjetoArte? o(Object? caja) => ManifiestoArte.fromJson({
        'version': 1,
        'objetos': {
          'OBJETO_V': {
            'sitio': 'ventana',
            'imagen': 'objetos/v.webp',
            'cristal_caja': caja,
          },
        },
      }).objetos['OBJETO_V'];
      expect(
        o([16, 20, 99, 119])!.cristalCaja,
        const Rect.fromLTRB(16, 20, 100, 120),
      );
      expect(o(null)!.cristalCaja, isNull);
      expect(o([1, 2, 3])!.cristalCaja, isNull);
      expect(o([5, 2, 3, 9])!.cristalCaja, isNull);
      expect(o([1, 9, 3, 2])!.cristalCaja, isNull);
      expect(o(['a', 0, 1, 1])!.cristalCaja, isNull);
      expect(o('x')!.cristalCaja, isNull);
    });

    test('el sitio «ventana» se acepta', () {
      final m = ManifiestoArte.fromJson({
        'version': 1,
        'objetos': {
          'OBJETO_VENTANA': {
            'sitio': 'ventana',
            'imagen': 'objetos/v.webp',
            'cristal': 'objetos/v_cristal.webp',
          },
        },
      });
      expect(m.objetos['OBJETO_VENTANA']!.sitio, 'ventana');
      expect(m.objetos['OBJETO_VENTANA']!.cristal, 'objetos/v_cristal.webp');
    });
  });
}
