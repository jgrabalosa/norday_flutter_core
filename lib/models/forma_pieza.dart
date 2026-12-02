import 'dart:ui' show Rect, Size;

import 'package:flutter/foundation.dart';

import 'manifiesto_arte.dart';

/// Lo que mide un lienzo de Nori (`assets/mascota/Nori_<fase>_sonriente.png`).
const double _lienzoNori = 1024;

/// Las medidas de Nori en su lienzo de 1024, por fase (medidas el 2-dic-2026).
/// `visible` es arriba y abajo con alfa > 0; `base` y `silueta`, con alfa > 40
/// (como `escena.py` de marketing).
class _MedidasNori {
  final double arriba, abajo; // visible
  final double xa, xb, yb; // base
  final double x0, y0, x1, y1; // silueta
  const _MedidasNori({
    required this.arriba,
    required this.abajo,
    required this.xa,
    required this.xb,
    required this.yb,
    required this.x0,
    required this.y0,
    required this.x1,
    required this.y1,
  });
}

const _MedidasNori _cria = _MedidasNori(
  arriba: 132,
  abajo: 787,
  xa: 376,
  xb: 648,
  yb: 784,
  x0: 297,
  y0: 134,
  x1: 725,
  y1: 784,
);
const _MedidasNori _huevo = _MedidasNori(
  arriba: 132,
  abajo: 853,
  xa: 382,
  xb: 637,
  yb: 851,
  x0: 270,
  y0: 139,
  x1: 751,
  y1: 851,
);
const _MedidasNori _adulto = _MedidasNori(
  arriba: 91,
  abajo: 894,
  xa: 366,
  xb: 658,
  yb: 891,
  x0: 259,
  y0: 91,
  x1: 764,
  y1: 891,
);

/// Fase desconocida: la de cría.
_MedidasNori _medidasDe(String fase) {
  switch (fase.toUpperCase()) {
    case 'HUEVO':
      return _huevo;
    case 'ADULTO':
      return _adulto;
  }
  return _cria;
}

/// La forma de una pieza, en FRACCIONES del rectángulo de su casilla (0 = borde
/// izquierdo o de arriba, 1 = borde derecho o de abajo; pueden salirse de 0-1).
/// Con ella el cuarto pinta las sombras a cualquier tamaño.
@immutable
class FormaPieza {
  /// La caja de lo dibujado (alfa > 40).
  final Rect silueta;

  /// De dónde a dónde llega en sus filas de abajo (`xa`, `xb`) y la fila de
  /// abajo (`yb`).
  final double baseXa, baseXb, baseYb;

  /// Las patas: `x` y `ancho`, como fracción del ANCHO de la casilla; `y`,
  /// del ALTO.
  final List<PataObjeto> patas;

  const FormaPieza({
    required this.silueta,
    required this.baseXa,
    required this.baseXb,
    required this.baseYb,
    this.patas = const [],
  });

  /// Desde las medidas en px del lienzo de la casilla (dividiendo por
  /// [lienzo]). Sin lienzo válido, `null`.
  static FormaPieza? desdeLienzo({
    required Rect silueta,
    required BaseObjeto base,
    List<PataObjeto> patas = const [],
    required Size lienzo,
  }) {
    final w = lienzo.width;
    final h = lienzo.height;
    if (!(w > 0) || !(h > 0)) return null;
    return FormaPieza(
      silueta: Rect.fromLTRB(
        silueta.left / w,
        silueta.top / h,
        silueta.right / w,
        silueta.bottom / h,
      ),
      baseXa: base.xa / w,
      baseXb: base.xb / w,
      baseYb: base.yb / h,
      patas: List.unmodifiable([
        for (final p in patas)
          PataObjeto(x: p.x / w, y: p.y / h, ancho: p.ancho / w),
      ]),
    );
  }

  /// La de un objeto del manifiesto en una casilla de lienzo [lienzo], o
  /// `null` si le falta la silueta o la base.
  static FormaPieza? deObjeto(ObjetoArte objeto, Size lienzo) {
    final s = objeto.silueta;
    final b = objeto.base;
    if (s == null || b == null) return null;
    return desdeLienzo(
      silueta: s,
      base: b,
      patas: objeto.patas,
      lienzo: lienzo,
    );
  }
}

/// Dónde empieza el CUERPO de Nori cría, sin el brote, en su lienzo de 1024
/// (`assets/mascota/canonica/Nori_cria_sonriente_cuerpo.png`, alfa > 0).
const double _arribaCuerpoCria = 230;

/// El cuadrado donde se pinta el lienzo de Nori dentro de su casilla
/// [casillaNori]: el CUERPO de Nori cría (sin el brote) llena el alto de su
/// casilla, como en la maqueta de marketing (lado
/// `alto / ((787 - 230) / 1024)`); el brote asoma por encima (Quim, 2-dic-2026,
/// la opción A). Huevo y adulto, a la misma escala. Centrado en x, con los pies
/// (el «abajo» visible de su fase) en el borde de abajo de la casilla. Fase
/// desconocida: la de cría.
Rect cajaNori(Rect casillaNori, String fase) {
  final lado =
      casillaNori.height / ((_cria.abajo - _arribaCuerpoCria) / _lienzoNori);
  final m = _medidasDe(fase);
  final izquierda = casillaNori.center.dx - lado / 2;
  final arriba = casillaNori.bottom - m.abajo / _lienzoNori * lado;
  return Rect.fromLTWH(izquierda, arriba, lado, lado);
}

/// La forma de Nori en [fase], en fracciones de [casillaNori] (pasadas por
/// [cajaNori]). Fase desconocida: la de cría.
FormaPieza formaNori(Rect casillaNori, String fase) {
  final caja = cajaNori(casillaNori, fase);
  final m = _medidasDe(fase);
  final lado = caja.width;
  double fx(double px) =>
      (caja.left + px / _lienzoNori * lado - casillaNori.left) /
      casillaNori.width;
  double fy(double px) =>
      (caja.top + px / _lienzoNori * lado - casillaNori.top) /
      casillaNori.height;
  return FormaPieza(
    silueta: Rect.fromLTRB(fx(m.x0), fy(m.y0), fx(m.x1), fy(m.y1)),
    baseXa: fx(m.xa),
    baseXb: fx(m.xb),
    baseYb: fy(m.yb),
  );
}
