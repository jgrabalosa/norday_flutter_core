import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../models/logros_progreso.dart';
import '../theme/app_theme.dart';
import '../theme/medallas.dart';

/// La medalla de una serie de logros.
///
/// Provisional hasta los PNG de marketing (`medalla_<metal>.png`): solo cambia
/// este widget.
///
/// Con medalla, un icono del color del metal; sin ella (`null`), un círculo de
/// borde discontinuo con el mismo icono apagado. Sin semántica: la fila ya dice
/// el metal.
class MedallaLogro extends StatelessWidget {
  final Medalla? medalla;
  final double lado;

  /// Si se da, sustituye al icono de la medalla (la serie `RITMO` sin medalla).
  final IconData? iconoSinMedalla;

  const MedallaLogro({
    super.key,
    required this.medalla,
    this.lado = 48,
    this.iconoSinMedalla,
  });

  @override
  Widget build(BuildContext context) {
    final m = medalla;
    if (m != null) {
      return ExcludeSemantics(
        child: SizedBox(
          width: lado,
          height: lado,
          child: Center(
            child: Icon(
              LucideIcons.medal,
              size: lado * 0.8,
              color: ColoresMedalla.metal(m),
            ),
          ),
        ),
      );
    }
    final t = tokens(context);
    return ExcludeSemantics(
      child: CustomPaint(
        size: Size.square(lado),
        painter: _CirculoDiscontinuo(t.textMuted.withValues(alpha: 0.6)),
        child: SizedBox(
          width: lado,
          height: lado,
          child: Center(
            child: Icon(
              iconoSinMedalla ?? LucideIcons.medal,
              size: lado * 0.5,
              color: t.textMuted,
            ),
          ),
        ),
      ),
    );
  }
}

class _CirculoDiscontinuo extends CustomPainter {
  final Color color;
  _CirculoDiscontinuo(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    const grosor = 1.5;
    final radio = math.max(0.0, size.width / 2 - grosor / 2);
    final centro = size.center(Offset.zero);
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = grosor;
    const trozos = 20;
    const paso = 2 * math.pi / trozos;
    final rect = Rect.fromCircle(center: centro, radius: radio);
    for (var i = 0; i < trozos; i++) {
      canvas.drawArc(rect, i * paso, paso * 0.55, false, paint);
    }
  }

  @override
  bool shouldRepaint(_CirculoDiscontinuo old) => old.color != color;
}
