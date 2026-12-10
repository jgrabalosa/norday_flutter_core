import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models/logros_progreso.dart';
import '../theme/app_theme.dart';

/// El PNG de la medalla de [m] (marketing, 10-dic: `assets/logros/`, 256 ×
/// 256, la misma silueta en las cuatro).
String assetMedalla(Medalla m) => 'assets/logros/medalla_${m.name}.png';

/// La medalla de una serie de logros.
///
/// Con medalla, el dibujo de marketing de su metal; sin ella (`null`), un
/// círculo de borde discontinuo con la silueta de la medalla apagada (la de
/// bronce teñida, porque la forma es la misma en las cuatro). Sin semántica: la
/// fila ya dice el metal.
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
        child: Image.asset(
          assetMedalla(m),
          package: 'norday_flutter_core',
          width: lado,
          height: lado,
          excludeFromSemantics: true,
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
            child: iconoSinMedalla != null
                ? Icon(iconoSinMedalla, size: lado * 0.5, color: t.textMuted)
                : Image.asset(
                    assetMedalla(Medalla.bronce),
                    package: 'norday_flutter_core',
                    width: lado * 0.6,
                    height: lado * 0.6,
                    color: t.textMuted,
                    colorBlendMode: BlendMode.srcIn,
                    excludeFromSemantics: true,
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
