import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:norday_flutter_core/mundo/galaxia_cuentas.dart';
import 'package:norday_flutter_core/mundo/galaxia_escena.dart';

import 'arte_de_mentira.dart';

void main() {
  final datos = datosGalaxia();
  EscenaGalaxia escena(int piezas) =>
      EscenaGalaxia(datos, piezas: piezas)
        ..mide(const Size(390, 844), arriba: 100, abajo: 200);

  void pasa(EscenaGalaxia e, double segundos) {
    for (var t = 0.0; t < segundos; t += 1 / 60) {
      e.avanza(1 / 60);
    }
  }

  test('una más nace; al completar diez, además hay fiesta', () {
    final e = escena(8)..avanza(1);
    e.pon(9);
    expect(e.naceEn, greaterThan(e.reloj));
    expect(e.fiesta, lessThan(0));
    e.pon(10);
    expect(e.fiesta, greaterThan(e.reloj));
    expect(e.ultimaCompleta, 0);
  });

  test('arrastrando el deslizador no nace nada', () {
    final e = escena(9)..deprisa = true;
    e.pon(10);
    expect(e.naceEn, lessThan(0));
    expect(e.fiesta, lessThan(0));
  });

  test('crece hasta las que hay, y gira', () {
    final e = escena(100)..pon(400);
    expect(e.v, 100);
    pasa(e, 5);
    expect(e.v, 400);
    expect(e.giro, greaterThan(0));
  });

  test('sin movimiento, salta a su sitio y no gira', () {
    final e = escena(100)..quieta = true;
    e
      ..pon(400)
      ..mira(3)
      ..avanza(0);
    expect(e.v, 400);
    expect(e.giro, 0);
    expect(e.mirada.zoom, greaterThan(1));
    expect(e.vaiven, Offset.zero);
  });

  test('las cantidades imposibles se quedan en el límite', () {
    expect(EscenaGalaxia(datos, piezas: 0).piezas, 1);
    final e = escena(10)..pon(5000);
    expect(e.piezas, maximoPiezasGalaxia);
    e.pon(-3);
    expect(e.piezas, 1);
  });

  test(
    'al mirar una constelación cabe entera entre los textos y los mandos',
    () {
      for (final (n, i) in const [(10, 0), (30, 2), (100, 9), (1000, 57)]) {
        final e = escena(n)..mira(i);
        pasa(e, 6);
        final s = e.sitios[i]!;
        final escala = e.escala * e.mirada.zoom;
        for (final p in datos.figura(i).estrellas) {
          final q =
              e.centro + (s.punto(p) - Offset(e.mirada.x, e.mirada.y)) * escala;
          expect(q.dx, inInclusiveRange(0, 390), reason: '$n, $i');
          expect(q.dy, inInclusiveRange(e.techo, e.suelo), reason: '$n, $i');
        }
        // Y en medio del hueco, no de la pantalla.
        final figura = datos.figura(i);
        final ys = [
          for (final p in figura.estrellas.followedBy(
            figura.dibujo.expand((l) => l),
          ))
            e.centro.dy + (s.punto(p).dy - e.mirada.y) * escala,
        ]..sort();
        expect(
          (ys.first + ys.last) / 2,
          closeTo((e.techo + e.suelo) / 2, 6),
          reason: '$n, $i',
        );
      }
    },
  );

  test('un toque encuentra la constelación que tiene debajo', () {
    final e = escena(100);
    for (final (i, s) in e.sitios.indexed) {
      final p = e.centro + Offset(s!.x, s.y) * e.escala;
      expect(e.enPunto(p), i);
    }
    expect(e.enPunto(const Offset(2, 842)), isNull);
  });

  test('si la constelación que se mira deja de existir, se vuelve atrás', () {
    final e = escena(40)..mira(3);
    e.pon(30);
    expect(e.grupo, isNull);
  });

  test('una pantalla sin tamaño no rompe las cuentas', () {
    final e = EscenaGalaxia(datos, piezas: 100)
      ..mide(Size.zero, arriba: 100, abajo: 200)
      ..mira(2);
    pasa(e, 1);
    expect(e.mirada.x.isFinite && e.mirada.zoom.isFinite, isTrue);
  });
}
