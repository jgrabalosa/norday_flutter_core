import 'dart:math';

import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../theme/app_theme.dart';
import '../theme/identidad_paleta.dart';
import '../theme/identidades_paleta.dart';
import 'lapiz.dart';

// Propuesta H38 para probar en el móvil: todo lo ajustable, aquí arriba.

/// Tamaño de la estrellita de Profundidad.
const double tituloFirmaTamanoMarca = 14;

/// Separación entre la marca, el título y la línea.
const double tituloFirmaSeparacion = 8;

/// Grosor de la línea que se desvanece.
const double tituloFirmaGrosorLinea = 1;

/// Opacidad inicial de la línea de Profundidad (acaba en 0).
const double tituloFirmaAlfaProfundidad = 0.5;

/// Opacidad inicial de la línea de Neotokyo+ (acaba en 0).
const double tituloFirmaAlfaNeotokyo = 0.7;

/// Opacidad del resplandor de la línea de Neotokyo+.
const double tituloFirmaAlfaResplandorLinea = 0.5;

/// Difuminado del resplandor de la línea de Neotokyo+.
const double tituloFirmaDifuminadoLinea = 6;

/// Opacidad y difuminado de la sombra de neón del texto de Neotokyo+.
const double tituloFirmaAlfaNeonTexto = 0.6;
const double tituloFirmaDifuminadoNeonTexto = 8;

/// Separación entre letras del título en Profundidad.
const double tituloFirmaEspaciadoLetras = 2.2;

/// Opacidad, grosor, altura y ondulación del subrayado a lápiz de Dulce.
const double tituloFirmaAlfaSubrayado = 0.6;
const double tituloFirmaGrosorSubrayado = 1.4;
const double tituloFirmaAlturaSubrayado = 6;
const double tituloFirmaOndaSubrayado = 1.2;

/// El estilo del título de sección según la identidad: en Profundidad, letras
/// espaciadas y más gruesas (las mayúsculas las decide quien llama); en
/// Neotokyo+, el resplandor del neón; en Dulce, sin cambios.
TextStyle? estiloTituloFirma(BuildContext context, TextStyle? base) {
  final t = tokens(context);
  return switch (identidad(context).fondo) {
    FondoIdentidadTipo.cielo => (base ?? const TextStyle()).copyWith(
      letterSpacing: tituloFirmaEspaciadoLetras,
      fontWeight: FontWeight.w700,
    ),
    FondoIdentidadTipo.ciudad => (base ?? const TextStyle()).copyWith(
      shadows: [
        Shadow(
          color: t.primary.withValues(alpha: tituloFirmaAlfaNeonTexto),
          blurRadius: tituloFirmaDifuminadoNeonTexto,
        ),
      ],
    ),
    FondoIdentidadTipo.acumulacion => base,
  };
}

/// Un título de sección con la firma de la identidad equipada:
/// `[marca] título [línea que se desvanece] [final_]`.
///
/// - Profundidad: una estrellita en el color de las monedas y una línea dorada.
/// - Neotokyo+: sin icono; una línea de neón con resplandor.
/// - Dulce: sin icono ni línea recta; un subrayado a lápiz bajo el título.
///
/// El texto lo pone quien llama (véase [estiloTituloFirma]). [linea] en `false`
/// quita la línea, para cuando [final_] ya ocupa el sitio.
class TituloConFirma extends StatelessWidget {
  final Widget titulo;
  final Widget? final_;
  final bool linea;

  const TituloConFirma({
    super.key,
    required this.titulo,
    this.final_,
    this.linea = true,
  });

  @override
  Widget build(BuildContext context) {
    final t = tokens(context);
    final tipo = identidad(context).fondo;

    if (tipo == FondoIdentidadTipo.acumulacion) {
      return Row(
        children: [
          Flexible(
            child: IntrinsicWidth(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                children: [
                  titulo,
                  ExcludeSemantics(
                    child: CustomPaint(
                      size: const Size.fromHeight(tituloFirmaAlturaSubrayado),
                      painter: _SubrayadoLapiz(
                        t.primaryTrazo.withValues(
                          alpha: tituloFirmaAlfaSubrayado,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (final_ != null) ...[
            const SizedBox(width: tituloFirmaSeparacion),
            final_!,
          ],
        ],
      );
    }

    final cielo = tipo == FondoIdentidadTipo.cielo;
    return Row(
      children: [
        if (cielo) ...[
          ExcludeSemantics(
            child: Icon(
              LucideIcons.sparkle,
              size: tituloFirmaTamanoMarca,
              color: t.points,
            ),
          ),
          const SizedBox(width: tituloFirmaSeparacion),
        ],
        Flexible(child: titulo),
        if (linea)
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(left: tituloFirmaSeparacion),
              child: ExcludeSemantics(
                child: cielo
                    ? _linea(t.points, tituloFirmaAlfaProfundidad, false)
                    : _linea(t.primary, tituloFirmaAlfaNeotokyo, true),
              ),
            ),
          )
        else
          const Spacer(),
        if (final_ != null) ...[
          const SizedBox(width: tituloFirmaSeparacion),
          final_!,
        ],
      ],
    );
  }

  Widget _linea(Color color, double alfa, bool resplandor) {
    return Container(
      key: const ValueKey('tituloFirmaLinea'),
      height: tituloFirmaGrosorLinea,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            color.withValues(alpha: alfa),
            color.withValues(alpha: 0),
          ],
        ),
        boxShadow: resplandor
            ? [
                BoxShadow(
                  color: color.withValues(
                    alpha: tituloFirmaAlfaResplandorLinea,
                  ),
                  blurRadius: tituloFirmaDifuminadoLinea,
                ),
              ]
            : null,
      ),
    );
  }
}

/// El subrayado ondulado de Dulce, a lápiz y del ancho del título.
class _SubrayadoLapiz extends CustomPainter {
  final Color color;

  const _SubrayadoLapiz(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width <= 0) return;
    final y = size.height / 2;
    final camino = Path()..moveTo(0, y);
    for (var x = 4.0; x <= size.width; x += 4) {
      camino.lineTo(x, y + tituloFirmaOndaSubrayado * sin(x / 6));
    }
    pintarTrazoLapiz(
      canvas,
      camino,
      color: color,
      grosor: tituloFirmaGrosorSubrayado,
      semilla: semillaDe(size),
    );
  }

  @override
  bool shouldRepaint(_SubrayadoLapiz old) => old.color != color;
}
