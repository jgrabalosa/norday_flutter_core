import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart' show listEquals;
import 'package:flutter/widgets.dart';

/// Una elipse de sombra: su rectángulo (px de pantalla), su intensidad (0 a 255)
/// y el sigma de su desenfoque.
@immutable
class ElipseSombra {
  final Rect rect;
  final int intensidad;
  final double sigma;
  const ElipseSombra(this.rect, this.intensidad, this.sigma);
}

/// Pinta [elipses] juntándolas con el MÁXIMO (como `ImageChops.lighter` de
/// `escena.py`), no una encima de otra: en una capa aparte, un fondo negro
/// opaco y cada elipse en gris con su desenfoque y `BlendMode.lighten`; al
/// cerrar la capa, un filtro de color deja el color en [color] y pone como
/// alfa el canal rojo.
void pintarSombraMaximo(
  Canvas canvas,
  Color color,
  List<ElipseSombra> elipses,
) {
  Rect? caja;
  for (final e in elipses) {
    final r = e.rect.inflate(3 * e.sigma + 1);
    caja = caja == null ? r : caja.expandToInclude(r);
  }
  if (caja == null) return;
  final r = (color.r * 255).round().toDouble();
  final g = (color.g * 255).round().toDouble();
  final b = (color.b * 255).round().toDouble();
  canvas.saveLayer(
    caja,
    Paint()
      ..colorFilter = ColorFilter.matrix(<double>[
        0, 0, 0, 0, r, //
        0, 0, 0, 0, g, //
        0, 0, 0, 0, b, //
        1, 0, 0, 0, 0, //
      ]),
  );
  canvas.drawRect(caja, Paint()..color = const Color(0xFF000000));
  for (final e in elipses) {
    final v = e.intensidad.clamp(0, 255);
    canvas.drawOval(
      e.rect,
      Paint()
        ..color = Color.fromARGB(255, v, v, v)
        ..blendMode = BlendMode.lighten
        ..maskFilter = ui.MaskFilter.blur(BlurStyle.normal, e.sigma),
    );
  }
  canvas.restore();
}

/// `sombra_contacto` de `escena.py`: un núcleo oscuro y apretado bajo el apoyo
/// y otra sombra ancha y suave, desplazada a la derecha. Todo en px de pantalla;
/// las medidas fijas de la referencia (desenfoques mínimos) se multiplican por
/// [k].
class PintorSombraContacto extends CustomPainter {
  /// De dónde a dónde llega la base y su fila de abajo, en px de pantalla.
  final double xa, xb, yb;

  /// Escala de la pantalla respecto a la de referencia.
  final double k;

  /// La línea del horizonte, en px de la pantalla de REFERENCIA.
  final double horizontePx;
  final double fuerza;
  final Color color;

  const PintorSombraContacto({
    required this.xa,
    required this.xb,
    required this.yb,
    required this.k,
    required this.horizontePx,
    required this.color,
    this.fuerza = 1.0,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final w = xb - xa;
    if (!(w > 0) || !(k > 0)) return;
    final cx = (xa + xb) / 2;
    // El suelo se ve más aplastado cuanto más cerca del horizonte.
    final aplast = ((yb / k - horizontePx) / 1600).clamp(0.10, 0.35).toDouble();
    final dx = w * 0.18;
    pintarSombraMaximo(canvas, color, [
      ElipseSombra(
        Rect.fromLTRB(
          cx - w * 0.55,
          yb - w * aplast * 0.35,
          cx + w * 0.55,
          yb + w * aplast * 0.35,
        ),
        (110 * fuerza).floor(),
        math.max(3 * k, w * 0.03),
      ),
      ElipseSombra(
        Rect.fromLTRB(
          cx - w * 0.6 + dx,
          yb - w * aplast * 0.5,
          cx + w * 0.75 + dx,
          yb + w * aplast * 0.9,
        ),
        (70 * fuerza).floor(),
        math.max(8 * k, w * 0.09),
      ),
    ]);
  }

  @override
  bool shouldRepaint(PintorSombraContacto old) =>
      old.xa != xa ||
      old.xb != xb ||
      old.yb != yb ||
      old.k != k ||
      old.horizontePx != horizontePx ||
      old.fuerza != fuerza ||
      old.color != color;
}

/// Una pata en px de pantalla.
@immutable
class PataPantalla {
  final double x, y, ancho;
  const PataPantalla(this.x, this.y, this.ancho);

  @override
  bool operator ==(Object other) =>
      other is PataPantalla &&
      other.x == x &&
      other.y == y &&
      other.ancho == ancho;

  @override
  int get hashCode => Object.hash(x, y, ancho);
}

/// `sombra_huella` de `escena.py` (el sillón): una sombra en la huella, entre
/// las patas y algo hacia atrás, y un núcleo bajo cada pata. [h] es el alto de
/// la silueta y [pw] el ancho de la casilla, en px de pantalla.
class PintorSombraPatas extends CustomPainter {
  final List<PataPantalla> patas;
  final double h, pw, k;
  final Color color;

  const PintorSombraPatas({
    required this.patas,
    required this.h,
    required this.pw,
    required this.k,
    required this.color,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (patas.isEmpty) return;
    final xs = [for (final p in patas) p.x];
    final minX = xs.reduce(math.min);
    final maxX = xs.reduce(math.max);
    final mediaY = patas.map((p) => p.y).reduce((a, b) => a + b) / patas.length;
    final cx = (minX + maxX) / 2;
    final cy = mediaY - 0.04 * h;
    final sx = math.max(maxX - minX, 0.3 * pw) * 0.62;
    pintarSombraMaximo(canvas, color, [
      ElipseSombra(
        Rect.fromLTRB(
          cx - sx * 0.9,
          cy - 0.1 * h,
          cx + sx * 1.15,
          cy + 0.04 * h,
        ),
        150,
        math.max(8 * k, sx * 0.1),
      ),
      for (final p in patas)
        ElipseSombra(
          () {
            final r = math.max(p.ancho * 0.9, 0.055 * pw);
            return Rect.fromLTRB(
              p.x - r,
              p.y - r * 0.32,
              p.x + r * 1.3,
              p.y + r * 0.3,
            );
          }(),
          170,
          3 * k,
        ),
    ]);
  }

  @override
  bool shouldRepaint(PintorSombraPatas old) =>
      !listEquals(old.patas, patas) ||
      old.h != h ||
      old.pw != pw ||
      old.k != k ||
      old.color != color;
}
