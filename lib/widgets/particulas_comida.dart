import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../theme/comidas.dart';

/// La reacción de Nori a una comida (T-079b): cada vez que [disparo] recibe un
/// tipo, suelta UNA ráfaga de partículas de ese tipo durante 1,5 s, pintadas
/// con los colores de la identidad. Con «reducir movimiento» no pinta nada. No
/// roba toques.
class ParticulasComida extends StatefulWidget {
  /// El tipo y un contador: el contador distingue dos comidas seguidas de la
  /// misma clase (y da la semilla de la ráfaga, así el dibujo es el mismo en
  /// cada test).
  final ValueListenable<({ParticulaComida tipo, int vez})?> disparo;

  const ParticulasComida({super.key, required this.disparo});

  @override
  State<ParticulasComida> createState() => _ParticulasComidaState();
}

class _ParticulasComidaState extends State<ParticulasComida>
    with SingleTickerProviderStateMixin {
  static const Duration _duracion = Duration(milliseconds: 1500);

  late final AnimationController _ctrl;

  ParticulaComida? _tipo;
  List<_Particula> _particulas = const [];
  bool _activa = false;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: _duracion)
      ..addStatusListener(_alTerminar);
    widget.disparo.addListener(_alDisparar);
  }

  @override
  void didUpdateWidget(covariant ParticulasComida anterior) {
    super.didUpdateWidget(anterior);
    if (!identical(anterior.disparo, widget.disparo)) {
      anterior.disparo.removeListener(_alDisparar);
      widget.disparo.addListener(_alDisparar);
    }
  }

  @override
  void dispose() {
    widget.disparo.removeListener(_alDisparar);
    _ctrl.dispose();
    super.dispose();
  }

  void _alTerminar(AnimationStatus estado) {
    if (estado == AnimationStatus.completed && mounted) {
      setState(() => _activa = false);
    }
  }

  void _alDisparar() {
    final disparo = widget.disparo.value;
    if (disparo == null || !mounted) return;
    // Con «reducir movimiento», no hay ráfaga: la frase de Nori sí sale, pero
    // esto no.
    if (MediaQuery.maybeDisableAnimationsOf(context) == true) return;
    setState(() {
      _tipo = disparo.tipo;
      _particulas = _generar(disparo.vez);
      _activa = true;
    });
    _ctrl.forward(from: 0);
  }

  @override
  Widget build(BuildContext context) {
    if (!_activa || _tipo == null) return const SizedBox.shrink();
    final t = tokens(context);
    return IgnorePointer(
      child: AnimatedBuilder(
        animation: _ctrl,
        builder: (context, _) => CustomPaint(
          size: Size.infinite,
          painter: _PintorParticulas(
            tipo: _tipo!,
            particulas: _particulas,
            progreso: _ctrl.value,
            colores: [t.primary, t.successText, t.points],
          ),
        ),
      ),
    );
  }
}

/// Una partícula de la ráfaga, con posiciones relativas (0 a 1 de la caja).
class _Particula {
  final double dx; // hacia dónde se aleja, de -1 a 1
  final double dy; // lo que sube o baja, de -1 a 1
  final double tamano; // en fracción del lado menor
  final double giro; // radianes
  final int color;

  const _Particula({
    required this.dx,
    required this.dy,
    required this.tamano,
    required this.giro,
    required this.color,
  });
}

/// Las partículas de una ráfaga, con la semilla [vez] (el mismo dibujo para la
/// misma semilla).
List<_Particula> _generar(int vez) {
  final azar = Random(vez);
  final n = 10 + azar.nextInt(5);
  return [
    for (var i = 0; i < n; i++)
      _Particula(
        dx: azar.nextDouble() * 2 - 1,
        dy: azar.nextDouble() * 2 - 1,
        tamano: 0.025 + azar.nextDouble() * 0.02,
        giro: azar.nextDouble() * pi,
        color: i,
      ),
  ];
}

class _PintorParticulas extends CustomPainter {
  final ParticulaComida tipo;
  final List<_Particula> particulas;
  final double progreso;
  final List<Color> colores;

  const _PintorParticulas({
    required this.tipo,
    required this.particulas,
    required this.progreso,
    required this.colores,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty || particulas.isEmpty) return;
    // Se desvanecen en el último 40 % de la ráfaga.
    final opacidad = progreso < 0.6
        ? 1.0
        : ((1 - progreso) / 0.4).clamp(0.0, 1.0);
    final lado = size.shortestSide;
    final centro = Offset(size.width / 2, size.height / 2);
    final radio = lado * 0.45;
    for (final p in particulas) {
      final color = colores[p.color % colores.length].withValues(
        alpha: opacidad,
      );
      final pincel = Paint()..color = color;
      final s = lado * p.tamano;
      final alejado =
          centro +
          Offset(p.dx * radio * progreso, p.dy * radio * 0.4 * progreso);
      switch (tipo) {
        case ParticulaComida.gotas:
          // Lágrimas que caen.
          final pos = alejado + Offset(0, radio * 0.8 * progreso);
          canvas.drawOval(
            Rect.fromCenter(center: pos, width: s * 0.8, height: s * 1.4),
            pincel,
          );
        case ParticulaComida.semillas:
          // Óvalos que saltan en parábola.
          final salto = sin(pi * progreso) * radio * 0.6;
          final pos = Offset(alejado.dx, alejado.dy - salto);
          canvas.save();
          canvas.translate(pos.dx, pos.dy);
          canvas.rotate(p.giro);
          canvas.drawOval(
            Rect.fromCenter(center: Offset.zero, width: s * 1.6, height: s),
            pincel,
          );
          canvas.restore();
        case ParticulaComida.vapor:
          // Tres líneas onduladas que suben.
          final pincelVapor = Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = s * 0.35
            ..strokeCap = StrokeCap.round
            ..color = color;
          final base = Offset(
            alejado.dx,
            centro.dy + radio * 0.2 - radio * progreso,
          );
          final camino = Path()..moveTo(base.dx, base.dy);
          for (var k = 1; k <= 4; k++) {
            camino.lineTo(
              base.dx + sin(k * 1.5 + p.giro) * s,
              base.dy - k * s * 1.2,
            );
          }
          canvas.drawPath(camino, pincelVapor);
        case ParticulaComida.migas:
          // Cuadraditos que caen girando.
          final pos = alejado + Offset(0, radio * 0.9 * progreso);
          canvas.save();
          canvas.translate(pos.dx, pos.dy);
          canvas.rotate(p.giro + progreso * pi * 2);
          canvas.drawRect(
            Rect.fromCenter(center: Offset.zero, width: s, height: s),
            pincel,
          );
          canvas.restore();
        case ParticulaComida.burbujas:
          // Círculos de borde que suben.
          final pincelBurbuja = Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = s * 0.25
            ..color = color;
          final pos = Offset(alejado.dx, alejado.dy - radio * progreso);
          canvas.drawCircle(pos, s * 0.7, pincelBurbuja);
        case ParticulaComida.corazones:
          // Corazones pequeños que suben, con un vaivén.
          final pos = Offset(
            alejado.dx + sin(progreso * pi * 4 + p.giro) * s,
            alejado.dy - radio * progreso,
          );
          canvas.drawPath(_corazon(pos, s), pincel);
      }
    }
  }

  /// Un corazón de [s] de lado, centrado en [c].
  Path _corazon(Offset c, double s) {
    final r = s * 0.5;
    return Path()
      ..moveTo(c.dx, c.dy + r)
      ..cubicTo(
        c.dx - r * 2,
        c.dy - r * 0.5,
        c.dx - r * 0.5,
        c.dy - r * 2,
        c.dx,
        c.dy - r * 0.5,
      )
      ..cubicTo(
        c.dx + r * 0.5,
        c.dy - r * 2,
        c.dx + r * 2,
        c.dy - r * 0.5,
        c.dx,
        c.dy + r,
      )
      ..close();
  }

  @override
  bool shouldRepaint(_PintorParticulas old) =>
      old.progreso != progreso ||
      old.tipo != tipo ||
      !identical(old.particulas, particulas);
}
