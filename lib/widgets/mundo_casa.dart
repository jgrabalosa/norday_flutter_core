import 'dart:math';

import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../theme/casa_nori.dart';
import '../theme/identidad_paleta.dart';
import '../theme/identidades_paleta.dart';
import '../theme/progreso_dia.dart';
import 'capa_constelacion.dart';
import 'fondo_estelar.dart';
import 'lapiz.dart';
import 'ramo_del_dia.dart';

/// El mundo de la casa de Nori: lo que pinta CADA identidad detrás de Nori, a
/// pantalla completa. Formas pintadas, sin imágenes.
///
/// NO se exporta en el barrel. La puerta es `EscenaNori`, que es quien llama
/// aquí: igual que `FondoIdentidad` con el fondo de las pantallas, ninguna
/// pantalla monta a mano el dibujo de una identidad.
///
/// [sueloY] es la línea del suelo en píxeles de la pantalla entera: el mundo
/// llena todo, pero el suelo sube con la hoja abierta y se sigue viendo.
@Deprecated('Sin montar desde T-111c; se borra en la limpieza del cuarto')
class MundoCasa extends StatelessWidget {
  final MomentoCielo momento;
  final double sueloY;

  const MundoCasa({super.key, required this.momento, required this.sueloY});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<IdentidadPaleta>(
      valueListenable: identidadEquipadaNotifier,
      builder: (context, id, _) {
        switch (id.fondo) {
          case FondoIdentidadTipo.cielo:
            return _MundoProfundidad(
              key: const ValueKey('mundo_profundidad'),
              tokens: id.tokens,
              momento: momento,
              sueloY: sueloY,
            );
          case FondoIdentidadTipo.ciudad:
            return _MundoNeotokyo(
              key: const ValueKey('mundo_neotokyo'),
              tokens: id.tokens,
              momento: momento,
              sueloY: sueloY,
            );
          case FondoIdentidadTipo.acumulacion:
            return _MundoDulce(
              key: const ValueKey('mundo_dulce'),
              tokens: id.tokens,
              momento: momento,
              sueloY: sueloY,
            );
        }
      },
    );
  }
}

// ---------------------------------------------------------------------------
// Profundidad: cielo de estrellas con la constelación del día dentro, y una
// isla de cristal donde pisa Nori.
// ---------------------------------------------------------------------------

class _MundoProfundidad extends StatelessWidget {
  final TokensContextuales tokens;
  final MomentoCielo momento;
  final double sueloY;

  const _MundoProfundidad({
    super.key,
    required this.tokens,
    required this.momento,
    required this.sueloY,
  });

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ProgresoDia>(
      valueListenable: progresoDiaNotifier,
      builder: (context, progreso, _) => Stack(
        fit: StackFit.expand,
        children: [
          ColoredBox(color: tokens.bg),
          CustomPaint(
            painter: _CieloProfundidad(tokens, momento, sueloY),
            size: Size.infinite,
          ),
          Opacity(
            opacity: momento == MomentoCielo.atardecer ? 0.35 : 1.0,
            child: FondoEstelar(tokens: tokens, nivel: NivelFondo.mundo),
          ),
          IgnorePointer(
            child: CustomPaint(
              key: const ValueKey('mundo_constelacion'),
              painter: PintorConstelacion(
                tokens,
                progreso,
                vuelos: const {},
                apagados: const {},
                realce: 0,
                velo: false,
                cuadro: _cuadroCielo(sueloY),
              ),
              size: Size.infinite,
            ),
          ),
          CustomPaint(
            painter: _IslaCristal(tokens, sueloY),
            size: Size.infinite,
          ),
        ],
      ),
    );
  }
}

/// El cuadro cuadrado del cielo donde va la constelación: por encima de Nori,
/// dentro del área que deja el suelo.
Rect Function(Size) _cuadroCielo(double sueloY) => (size) {
  final lado = max(0.0, min(size.width * 0.6, sueloY * 0.34));
  return Rect.fromCenter(
    center: Offset(size.width / 2, sueloY * 0.30),
    width: lado,
    height: lado,
  );
};

class _CieloProfundidad extends CustomPainter {
  final TokensContextuales tokens;
  final MomentoCielo momento;
  final double sueloY;

  const _CieloProfundidad(this.tokens, this.momento, this.sueloY);

  @override
  void paint(Canvas canvas, Size size) {
    switch (momento) {
      case MomentoCielo.noche:
        break;
      case MomentoCielo.atardecer:
        _bandas(canvas, size);
      case MomentoCielo.lluvia:
        _estrellasFugaces(canvas, size);
    }
    // Por debajo del suelo, el cielo se apaga: la isla flota en el vacío.
    final rect = Rect.fromLTRB(0, sueloY, size.width, size.height);
    if (rect.height > 0) {
      canvas.drawRect(
        rect,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              tokens.bg.withValues(alpha: 0.0),
              tokens.bg.withValues(alpha: 0.75),
            ],
          ).createShader(rect),
      );
    }
  }

  /// Bandas de violeta a naranja, de arriba abajo, con el borde suave.
  void _bandas(Canvas canvas, Size size) {
    const colores = [
      Color(0xFF241447),
      Color(0xFF45206F),
      Color(0xFF7B3A93),
      Color(0xFFB8527F),
      Color(0xFFE8803A),
    ];
    final alto = max(1.0, sueloY);
    final banda = alto / colores.length;
    for (var i = 0; i < colores.length; i++) {
      final r = Rect.fromLTWH(0, i * banda, size.width, banda + 1);
      final siguiente = i + 1 < colores.length ? colores[i + 1] : colores[i];
      canvas.drawRect(
        r,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [colores[i], Color.lerp(colores[i], siguiente, 0.5)!],
          ).createShader(r),
      );
    }
  }

  /// Cinco estrellas fugaces en diagonal, con la cola que se apaga.
  void _estrellasFugaces(Canvas canvas, Size size) {
    const trazos = [
      (0.15, 0.08, 0.30),
      (0.55, 0.14, 0.34),
      (0.82, 0.05, 0.26),
      (0.35, 0.30, 0.28),
      (0.72, 0.36, 0.32),
    ];
    for (final (x, y, largo) in trazos) {
      final cabeza = Offset(x * size.width, y * sueloY);
      // La cola sube hacia la izquierda: la estrella cae hacia la derecha.
      final origen =
          cabeza - Offset(largo * size.width, largo * size.width * 0.5);
      canvas.drawLine(
        origen,
        cabeza,
        Paint()
          ..strokeWidth = 1.6
          ..strokeCap = StrokeCap.round
          ..shader = LinearGradient(
            colors: [
              tokens.text.withValues(alpha: 0.0),
              tokens.text.withValues(alpha: 0.9),
            ],
          ).createShader(Rect.fromPoints(origen, cabeza)),
      );
      canvas.drawCircle(cabeza, 2.2, Paint()..color = tokens.text);
    }
  }

  @override
  bool shouldRepaint(_CieloProfundidad old) =>
      old.momento != momento ||
      old.sueloY != sueloY ||
      old.tokens.bg != tokens.bg ||
      old.tokens.text != tokens.text;
}

class _IslaCristal extends CustomPainter {
  final TokensContextuales tokens;
  final double sueloY;

  const _IslaCristal(this.tokens, this.sueloY);

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final rx = size.width * 0.31;
    final ry = max(2.0, sueloY * 0.035);
    final grosor = max(2.0, sueloY * 0.04);

    final arriba = Rect.fromCenter(
      center: Offset(cx, sueloY),
      width: rx * 2,
      height: ry * 2,
    );
    final abajo = arriba.shift(Offset(0, grosor));

    final cuerpo = Path()
      ..addOval(abajo)
      ..addRect(
        Rect.fromLTRB(
          arriba.left,
          arriba.center.dy,
          arriba.right,
          abajo.center.dy,
        ),
      );
    canvas.drawPath(
      cuerpo,
      Paint()
        ..shader =
            LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                tokens.primary.withValues(alpha: 0.40),
                tokens.primary.withValues(alpha: 0.12),
              ],
            ).createShader(
              Rect.fromLTRB(
                arriba.left,
                arriba.top,
                arriba.right,
                abajo.bottom,
              ),
            ),
    );
    // La cara de arriba: cristal claro con un brillo.
    canvas.drawOval(
      arriba,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(-0.3, -0.4),
          colors: [
            Colors.white.withValues(alpha: 0.55),
            tokens.primary.withValues(alpha: 0.30),
          ],
        ).createShader(arriba),
    );
    canvas.drawOval(
      arriba,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2
        ..color = Colors.white.withValues(alpha: 0.6),
    );
    canvas.drawArc(
      abajo,
      0,
      pi,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = tokens.primary.withValues(alpha: 0.5),
    );
  }

  @override
  bool shouldRepaint(_IslaCristal old) =>
      old.sueloY != sueloY || old.tokens.primary != tokens.primary;
}

// ---------------------------------------------------------------------------
// Neotokyo+: un ventanal a la ciudad y suelo oscuro con rejilla.
// ---------------------------------------------------------------------------

class _MundoNeotokyo extends StatelessWidget {
  final TokensContextuales tokens;
  final MomentoCielo momento;
  final double sueloY;

  const _MundoNeotokyo({
    super.key,
    required this.tokens,
    required this.momento,
    required this.sueloY,
  });

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ProgresoDia>(
      valueListenable: progresoDiaNotifier,
      builder: (context, progreso, _) => CustomPaint(
        painter: _PintorNeotokyo(tokens, momento, sueloY, progreso),
        size: Size.infinite,
      ),
    );
  }
}

/// Los edificios del ventanal: x y ancho son fracciones del ancho del
/// ventanal; el alto, de su alto. Escritos a mano, como los de `FondoCiudad`.
const List<(double, double, double)> _edificiosVentanal = [
  (-0.02, 0.14, 0.55),
  (0.11, 0.10, 0.78),
  (0.23, 0.12, 0.42),
  (0.36, 0.09, 0.92),
  (0.47, 0.15, 0.50),
  (0.64, 0.10, 0.70),
  (0.76, 0.12, 0.58),
  (0.90, 0.14, 0.82),
];

/// Un valor estable en 0..1 para cada ventana: se enciende si cae por debajo
/// de la fracción. Mismo planteamiento que `FondoCiudad`, sin estado.
double _ruidoCasa(int bloque, int columna, int fila) {
  var h = (bloque * 73856093) ^ (columna * 19349663) ^ (fila * 83492791);
  h = h & 0x7FFFFFFF;
  h = (h ^ (h >> 13)) * 1274126177;
  h = h & 0x7FFFFFFF;
  return (h % 100000) / 100000.0;
}

const Color _amarilloVentana = Color(0xFFFFE347);

class _PintorNeotokyo extends CustomPainter {
  final TokensContextuales tokens;
  final MomentoCielo momento;
  final double sueloY;
  final ProgresoDia progreso;

  const _PintorNeotokyo(this.tokens, this.momento, this.sueloY, this.progreso);

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    canvas.drawRect(Offset.zero & size, Paint()..color = tokens.bg);

    final vent = Rect.fromLTRB(w * 0.06, sueloY * 0.10, w * 0.94, sueloY);
    if (vent.height > 0) _ventanal(canvas, vent);
    _suelo(canvas, size);
  }

  void _ventanal(Canvas canvas, Rect vent) {
    canvas.save();
    canvas.clipRect(vent);
    // El cielo tras la ciudad.
    final colores = switch (momento) {
      MomentoCielo.noche => [tokens.surface, tokens.surface2],
      MomentoCielo.atardecer => [
        const Color(0xFFB3207A),
        const Color(0xFFFF5FA0),
        const Color(0xFFFF8A3D),
      ],
      MomentoCielo.lluvia => [const Color(0xFF0B1A2E), const Color(0xFF123248)],
    };
    canvas.drawRect(
      vent,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: colores,
        ).createShader(vent),
    );

    final fraccion = progreso.total > 0 ? progreso.avance * 0.55 : 0.0;
    final bloque = Paint()
      ..color = tokens.surface2.withValues(
        alpha: momento == MomentoCielo.atardecer ? 0.92 : 1.0,
      );
    final apagada = Paint()..color = _amarilloVentana.withValues(alpha: 0.05);
    final encendida = Paint()..color = _amarilloVentana.withValues(alpha: 0.85);
    final canto = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;

    for (var i = 0; i < _edificiosVentanal.length; i++) {
      final (bx, ba, bh) = _edificiosVentanal[i];
      final izq = vent.left + bx * vent.width;
      final ancho = ba * vent.width;
      final alto = bh * vent.height * 0.85;
      final arriba = vent.bottom - alto;
      canvas.drawRect(Rect.fromLTWH(izq, arriba, ancho, alto), bloque);
      canto.color = (i.isEven ? tokens.primary : tokens.streak).withValues(
        alpha: 0.5,
      );
      canvas.drawLine(Offset(izq, arriba), Offset(izq + ancho, arriba), canto);

      var columna = 0;
      for (var vx = izq + 5; vx + 4 <= izq + ancho - 5; vx += 10) {
        var fila = 0;
        for (var vy = arriba + 8; vy + 6 <= vent.bottom; vy += 14) {
          final r = Rect.fromLTWH(vx, vy, 4, 6);
          canvas.drawRect(
            r,
            _ruidoCasa(i, columna, fila) < fraccion ? encendida : apagada,
          );
          fila++;
        }
        columna++;
      }
    }

    if (momento == MomentoCielo.lluvia) {
      final gota = Paint()
        ..strokeWidth = 1
        ..color = tokens.streak.withValues(alpha: 0.5);
      for (var i = 0; i < 46; i++) {
        final x = vent.left + _ruidoCasa(i, 1, 7) * vent.width;
        final y = vent.top + _ruidoCasa(i, 2, 9) * vent.height;
        canvas.drawLine(Offset(x, y), Offset(x - 4, y + 14), gota);
      }
    }
    canvas.restore();

    // El marco y los parteluces.
    canvas.drawRect(
      vent,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..color = tokens.primary.withValues(alpha: 0.85),
    );
    final parteluz = Paint()
      ..strokeWidth = 1.5
      ..color = tokens.streak.withValues(alpha: 0.45);
    for (final f in [1 / 3, 2 / 3]) {
      final x = vent.left + vent.width * f;
      canvas.drawLine(Offset(x, vent.top), Offset(x, vent.bottom), parteluz);
    }
  }

  void _suelo(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final suelo = Rect.fromLTRB(0, sueloY, w, h);
    if (suelo.height <= 0) return;
    canvas.drawRect(
      suelo,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [tokens.surface, tokens.bg],
        ).createShader(suelo),
    );
    canvas.save();
    canvas.clipRect(suelo);
    final rejilla = Paint()
      ..strokeWidth = 1
      ..color = tokens.streak.withValues(alpha: 0.22);
    final cx = w / 2;
    for (var i = -10; i <= 10; i++) {
      canvas.drawLine(
        Offset(cx + i * w * 0.05, sueloY),
        Offset(cx + i * w * 0.22, h),
        rejilla,
      );
    }
    const filas = 7;
    for (var i = 1; i <= filas; i++) {
      final y = sueloY + suelo.height * pow(i / filas, 2).toDouble();
      canvas.drawLine(Offset(0, y), Offset(w, y), rejilla);
    }
    if (momento == MomentoCielo.lluvia) {
      // Reflejos de la lluvia: rayas cian verticales y un charco.
      final reflejo = Paint()
        ..strokeWidth = 2
        ..color = tokens.streak.withValues(alpha: 0.28)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2);
      for (var i = 0; i < 9; i++) {
        final x = w * (0.08 + 0.105 * i);
        final y = sueloY + suelo.height * (0.1 + 0.6 * _ruidoCasa(i, 3, 5));
        canvas.drawLine(Offset(x, y), Offset(x, y + 14), reflejo);
      }
    }
    canvas.restore();
    canvas.drawLine(
      Offset(0, sueloY),
      Offset(w, sueloY),
      Paint()
        ..strokeWidth = 1.5
        ..color = tokens.primary.withValues(alpha: 0.6),
    );
  }

  @override
  bool shouldRepaint(_PintorNeotokyo old) =>
      old.momento != momento ||
      old.sueloY != sueloY ||
      old.progreso != progreso ||
      old.tokens.bg != tokens.bg ||
      old.tokens.primary != tokens.primary ||
      old.tokens.streak != tokens.streak ||
      old.tokens.surface != tokens.surface ||
      old.tokens.surface2 != tokens.surface2;
}

// ---------------------------------------------------------------------------
// Dulce: un cuarto a lápiz, con el ramo del día en la ventana.
// ---------------------------------------------------------------------------

class _MundoDulce extends StatelessWidget {
  final TokensContextuales tokens;
  final MomentoCielo momento;
  final double sueloY;

  const _MundoDulce({
    super.key,
    required this.tokens,
    required this.momento,
    required this.sueloY,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, c) {
        final ventana = _ventanaDulce(Size(c.maxWidth, c.maxHeight), sueloY);
        return Stack(
          fit: StackFit.expand,
          children: [
            CustomPaint(
              painter: _PintorDulce(tokens, momento, sueloY),
              size: Size.infinite,
            ),
            if (ventana.height > 0)
              Positioned(
                left: ventana.left,
                width: ventana.width,
                top: ventana.top,
                height: ventana.height,
                child: Align(
                  alignment: Alignment.bottomCenter,
                  child: Padding(
                    padding: EdgeInsets.only(bottom: ventana.height * 0.04),
                    child: RamoDelDia(alto: ventana.height * 0.62),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

/// La ventana del cuarto de Dulce, centrada y por encima del suelo.
Rect _ventanaDulce(Size size, double sueloY) {
  final ancho = size.width * 0.50;
  return Rect.fromLTWH(
    (size.width - ancho) / 2,
    sueloY * 0.12,
    ancho,
    max(0.0, sueloY * 0.52),
  );
}

/// El camino de una cortina del cuarto de Dulce, recogida a un lado de la
/// ventana [vent] (la izquierda o la derecha). Cuelga fuera de la ventana y solo
/// entra en ella, como mucho, un 6 % de su ancho: el borde de dentro es una
/// línea vertical dentro de la ventana, y la curva de la cortina queda fuera.
@visibleForTesting
Path cortinaDulce(Rect vent, {required bool izquierda}) {
  final borde = izquierda ? vent.left : vent.right;
  final signo = izquierda ? -1.0 : 1.0;
  final ancho = vent.width * 0.26;
  final dentro = borde - signo * vent.width * 0.06;
  return Path()
    ..moveTo(dentro, vent.top - 8)
    ..lineTo(borde + signo * ancho, vent.top - 8)
    ..quadraticBezierTo(
      borde + signo * ancho * 0.2,
      vent.top + vent.height * 0.55,
      borde + signo * ancho * 0.5,
      vent.bottom + 4,
    )
    ..lineTo(dentro, vent.bottom + 4)
    ..close();
}

class _PintorDulce extends CustomPainter {
  final TokensContextuales tokens;
  final MomentoCielo momento;
  final double sueloY;

  const _PintorDulce(this.tokens, this.momento, this.sueloY);

  void _trazo(
    Canvas canvas,
    Path p,
    double grosor,
    int semilla, {
    double alfa = 0.9,
  }) {
    pintarTrazoLapiz(
      canvas,
      caminoTembloroso(p, semilla: semilla),
      color: tokens.text.withValues(alpha: alfa),
      grosor: grosor,
      semilla: semilla + 1,
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final semilla = semillaDe(size);
    canvas.drawRect(Offset.zero & size, Paint()..color = tokens.bg);

    final vent = _ventanaDulce(size, sueloY);
    if (vent.height > 0) {
      _ventana(canvas, vent, semilla);
      _cortinas(canvas, vent, semilla);
    }
    _suelo(canvas, Size(w, h), semilla);
  }

  void _ventana(Canvas canvas, Rect vent, int semilla) {
    final marco = Path()..addRect(vent);
    canvas.save();
    canvas.clipPath(marco);
    final cielo = switch (momento) {
      MomentoCielo.noche => const Color(0xFF8E8CC0),
      MomentoCielo.atardecer => const Color(0xFFFFC9A0),
      MomentoCielo.lluvia => const Color(0xFFB9C7DC),
    };
    canvas.drawRect(vent, Paint()..color = cielo);
    switch (momento) {
      case MomentoCielo.noche:
        for (var i = 0; i < 9; i++) {
          final c = Offset(
            vent.left + vent.width * (0.1 + 0.8 * _ruidoCasa(i, 4, 4)),
            vent.top + vent.height * (0.08 + 0.5 * _ruidoCasa(i, 5, 6)),
          );
          canvas.drawCircle(
            c,
            1.6,
            Paint()..color = Colors.white.withValues(alpha: 0.85),
          );
        }
      case MomentoCielo.atardecer:
        final sol = Offset(vent.center.dx, vent.top + vent.height * 0.42);
        final r = vent.width * 0.16;
        canvas.drawCircle(sol, r, Paint()..color = const Color(0xFFFFE08A));
        _trazo(
          canvas,
          Path()..addOval(Rect.fromCircle(center: sol, radius: r)),
          1.2,
          semilla + 11,
        );
        for (var i = 0; i < 4; i++) {
          final c = Offset(
            vent.left + vent.width * (0.2 + 0.2 * i),
            vent.top + vent.height * (i.isEven ? 0.18 : 0.62),
          );
          canvas.drawOval(
            Rect.fromCenter(
              center: c,
              width: vent.width * 0.3,
              height: vent.height * 0.14,
            ),
            Paint()
              ..color =
                  (i.isEven ? const Color(0xFFFF8FB5) : const Color(0xFFFF9B54))
                      .withValues(alpha: 0.55),
          );
        }
      case MomentoCielo.lluvia:
        for (var i = 0; i < 3; i++) {
          final c = Offset(
            vent.left + vent.width * (0.2 + 0.3 * i),
            vent.top + vent.height * (0.16 + 0.06 * (i % 2)),
          );
          final nube = Path()
            ..addOval(
              Rect.fromCenter(
                center: c,
                width: vent.width * 0.34,
                height: vent.height * 0.12,
              ),
            )
            ..addOval(
              Rect.fromCenter(
                center: c.translate(vent.width * 0.07, -vent.height * 0.04),
                width: vent.width * 0.2,
                height: vent.height * 0.12,
              ),
            );
          canvas.drawPath(
            nube,
            Paint()..color = Colors.white.withValues(alpha: 0.7),
          );
          _trazo(canvas, nube, 1.0, semilla + 20 + i, alfa: 0.7);
        }
        final gota = Paint()
          ..strokeWidth = 1.2
          ..strokeCap = StrokeCap.round
          ..color = tokens.text.withValues(alpha: 0.5);
        for (var i = 0; i < 22; i++) {
          final x = vent.left + vent.width * _ruidoCasa(i, 6, 1);
          final y = vent.top + vent.height * (0.3 + 0.6 * _ruidoCasa(i, 7, 2));
          canvas.drawLine(Offset(x, y), Offset(x - 2, y + 9), gota);
        }
    }
    canvas.restore();

    _trazo(canvas, marco, 2.0, semilla + 2);
    _trazo(
      canvas,
      Path()
        ..moveTo(vent.center.dx, vent.top)
        ..lineTo(vent.center.dx, vent.bottom),
      1.4,
      semilla + 3,
    );
    // El alféizar.
    final alfeizar = Path()
      ..addRect(
        Rect.fromLTRB(
          vent.left - 8,
          vent.bottom,
          vent.right + 8,
          vent.bottom + 7,
        ),
      );
    canvas.drawPath(alfeizar, Paint()..color = tokens.surface2);
    _trazo(canvas, alfeizar, 1.4, semilla + 4);
  }

  void _cortinas(Canvas canvas, Rect vent, int semilla) {
    for (final izquierda in [true, false]) {
      final cortina = cortinaDulce(vent, izquierda: izquierda);
      canvas.drawPath(
        cortina,
        Paint()..color = tokens.primary.withValues(alpha: 0.28),
      );
      pintarSombreado(
        canvas,
        cortina,
        color: tokens.primary,
        alfa: 0.25,
        separacion: 4,
        semilla: semilla + (izquierda ? 30 : 31),
      );
      _trazo(canvas, cortina, 1.4, semilla + (izquierda ? 32 : 33));
    }
  }

  void _suelo(Canvas canvas, Size size, int semilla) {
    final suelo = Rect.fromLTRB(0, sueloY, size.width, size.height);
    if (suelo.height <= 0) return;
    canvas.drawRect(
      suelo,
      Paint()..color = tokens.primary.withValues(alpha: 0.12),
    );
    pintarSombreado(
      canvas,
      Path()..addRect(suelo),
      color: tokens.primary,
      alfa: 0.18,
      separacion: 6,
      semilla: semilla + 40,
    );
    _trazo(
      canvas,
      Path()
        ..moveTo(0, sueloY)
        ..lineTo(size.width, sueloY),
      1.6,
      semilla + 41,
    );
    // Las tablas: líneas que se abren hacia abajo.
    final cx = size.width / 2;
    for (var i = -4; i <= 4; i++) {
      _trazo(
        canvas,
        Path()
          ..moveTo(cx + i * size.width * 0.08, sueloY)
          ..lineTo(cx + i * size.width * 0.22, size.height),
        0.9,
        semilla + 50 + i,
        alfa: 0.35,
      );
    }
  }

  @override
  bool shouldRepaint(_PintorDulce old) =>
      old.momento != momento ||
      old.sueloY != sueloY ||
      old.tokens.bg != tokens.bg ||
      old.tokens.primary != tokens.primary ||
      old.tokens.text != tokens.text;
}
