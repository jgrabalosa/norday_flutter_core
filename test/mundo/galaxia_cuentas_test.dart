import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:norday_flutter_core/mundo/galaxia_arte.dart';
import 'package:norday_flutter_core/mundo/galaxia_cuentas.dart';

import 'arte_de_mentira.dart';

void main() {
  final datos = datosGalaxia();

  group('FaseGalaxia', () {
    test('en cada marco se está entero en uno', () {
      for (final (i, n) in marcosGalaxia.indexed) {
        final f = FaseGalaxia.con(n.toDouble());
        final entero = f.t == 0
            ? f.de
            : f.t == 1
            ? f.a
            : -1;
        expect(entero, i, reason: 'con $n piezas: ${f.de}→${f.a}, ${f.t}');
      }
    });

    test('nunca va hacia atrás ni se sale', () {
      var antes = 0.0;
      for (var v = 1.0; v <= maximoPiezasGalaxia; v += .25) {
        final f = FaseGalaxia.con(v);
        final donde = f.de + (f.a - f.de) * f.t;
        expect(f.t, inInclusiveRange(0, 1));
        expect(donde, greaterThanOrEqualTo(antes - 1e-9), reason: '$v');
        antes = donde;
      }
      expect(antes, 7);
    });
  });

  test(
    'las diez estrellas nacen una vez cada una, y la primera, la grande',
    () {
      expect({...ordenNacimiento}.length, 10);
      for (var k = 0; k < 10; k++) {
        expect(turnoEstrella[ordenNacimiento[k]], k);
      }
      expect(
        tallaEstrella[ordenNacimiento.first],
        tallaEstrella.reduce(math.max),
      );
    },
  );

  group('DatosGalaxia', () {
    test('trae diez figuras de diez estrellas, bien unidas', () {
      expect(datos.figuras, hasLength(10));
      for (final f in datos.figuras) {
        expect(f.estrellas, hasLength(10), reason: f.nombre);
        for (final (p, q) in f.hilos) {
          expect(p, inInclusiveRange(0, 9));
          expect(q, inInclusiveRange(0, 9));
        }
      }
    });

    test('las diez primeras constelaciones son distintas, y no se repite la '
        'misma dos veces seguidas', () {
      final cuales = [
        for (var i = 0; i < 100; i++) DatosGalaxia.numeroFigura(i),
      ];
      expect({...cuales.take(10)}, hasLength(10));
      for (var i = 1; i < 100; i++) {
        expect(cuales[i], isNot(cuales[i - 1]), reason: '$i');
      }
    });

    test('todas las constelaciones tienen sitio, con cualquier cantidad', () {
      for (var n = 1; n <= maximoPiezasGalaxia; n++) {
        final f = FaseGalaxia.con(n.toDouble());
        for (var i = 0; i < (n / 10).ceil(); i++) {
          final s = datos.sitioEn(f, i, .7);
          expect(s, isNotNull, reason: '$n piezas, constelación $i');
          expect(s!.x.isFinite && s.y.isFinite && s.unidad > 0, isTrue);
        }
      }
    });

    test('al pasar de un marco a otro nada da un salto', () {
      for (final n in marcosGalaxia.skip(1).take(6)) {
        final antes = FaseGalaxia.con(n - .001);
        final despues = FaseGalaxia.con(n + .001);
        for (var i = 0; i < n ~/ 10; i++) {
          final a = datos.sitioEn(antes, i, .3)!;
          final b = datos.sitioEn(despues, i, .3)!;
          expect((a.x - b.x).abs(), lessThan(1), reason: '$n, $i');
          expect((a.y - b.y).abs(), lessThan(1), reason: '$n, $i');
          expect(a.unidad / b.unidad, closeTo(1, .01), reason: '$n, $i');
        }
      }
    });
  });

  test('las nuevas son azules y las viejas, naranjas', () {
    final nueva = luzPorEdad(0);
    final vieja = luzPorEdad(1);
    expect(nueva[2], greaterThan(nueva[0]));
    expect(vieja[0], greaterThan(vieja[2]));
    expect(luzPorEdad(-3), nueva);
    expect(luzPorEdad(7), vieja);
  });

  group('fondosPara', () {
    test('parada en un marco, solo los de ese marco', () {
      Set<String> con(double v) => ArteGalaxia.fondosPara(FaseGalaxia.con(v));
      expect(con(1), {'n1'});
      expect(con(10), {'n10'});
      expect(con(15), {'n20'});
      expect(con(25), {'n30'});
      expect(con(95), {'cielo', 'g100', 'x100'});
      expect(con(400), {'cielo', 'g400', 'x400'});
      expect(con(1000), {'cielo', 'g1000', 'x1000'});
    });

    test('nunca pasan de los que caben abiertos', () {
      for (var v = 1.0; v <= maximoPiezasGalaxia; v += .5) {
        final f = FaseGalaxia.con(v);
        final n = ArteGalaxia.fondosPara(f, nube: f.lejos ? 'n20' : null);
        expect(n.length, lessThanOrEqualTo(ArteGalaxia.maximoAbiertos));
        expect(ArteGalaxia.nombresFondos, containsAll(n));
      }
    });
  });
}
