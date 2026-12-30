import 'dart:math';

import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../theme/app_theme.dart';

/// Fila de lista común: icono, etiqueta y, a la derecha, un valor (con flecha
/// si se toca) o un control (un interruptor).
///
/// La etiqueta sale siempre entera: si no cabe, pasa de línea. Con la letra
/// grande, un valor que no cabe a su lado va debajo; y un interruptor, si a su
/// lado se partiría una palabra.
///
/// Motor: no conoce ningún concepto de dominio.
class FilaCuenta extends StatelessWidget {
  final IconData icono;
  final String etiqueta;

  /// Texto a la derecha o debajo, en una línea y con «…» si no cabe.
  final String? valor;

  /// Un interruptor. Si viene, no hay `valor` ni flecha.
  final Widget? control;

  /// Texto pequeño bajo la fila, alineado con la etiqueta.
  final String? ayuda;

  /// Con él, la fila se toca y lleva flecha (si hay `valor`).
  final VoidCallback? alTocar;

  static const double _ladoIcono = 20;
  static const double _ladoFlecha = 16;

  /// Lo que ocupa un interruptor de Material.
  static const double _anchoControl = 60;

  /// Desde qué tamaño de letra del sistema baja un valor que no cabe.
  static const double _letraGrande = 1.3;

  const FilaCuenta({
    super.key,
    required this.icono,
    required this.etiqueta,
    this.valor,
    this.control,
    this.ayuda,
    this.alTocar,
  });

  /// Lo que mide [frase] en una línea y lo que mide su palabra más larga.
  ({double linea, double palabra}) _medir(
    BuildContext context,
    String frase,
    TextStyle? estilo,
  ) {
    final pintor = TextPainter(
      text: TextSpan(
        text: frase,
        style: DefaultTextStyle.of(context).style.merge(estilo),
      ),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
    )..layout();
    final medida = (
      linea: pintor.maxIntrinsicWidth,
      palabra: pintor.minIntrinsicWidth,
    );
    pintor.dispose();
    return medida;
  }

  @override
  Widget build(BuildContext context) {
    final t = tokens(context);
    final texto = Theme.of(context).textTheme;
    final tocable = alTocar != null;
    final estilo = texto.bodyLarge?.copyWith(color: t.text);
    final estiloValor = texto.bodyMedium?.copyWith(color: t.textMuted);
    final titulo = Text(etiqueta, style: estilo);
    Widget textoValor(TextAlign alineado) => Text(
      valor!,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      textAlign: alineado,
      style: estiloValor,
    );
    final flecha = Padding(
      padding: const EdgeInsets.only(left: AppSpacing.xs),
      child: Icon(
        LucideIcons.chevronRight,
        size: _ladoFlecha,
        color: t.textMuted,
      ),
    );

    /// El icono, lo que diga la etiqueta y, al final, lo de la derecha.
    Widget fila(Widget centro, List<Widget> derecha) => Row(
      children: [
        Icon(icono, size: _ladoIcono, color: t.textMuted),
        const SizedBox(width: AppSpacing.ms),
        centro,
        const SizedBox(width: AppSpacing.md),
        ...derecha,
      ],
    );

    Widget conControl(double ancho) {
      final hueco =
          ancho - _ladoIcono - AppSpacing.ms - AppSpacing.md - _anchoControl;
      if (_medir(context, etiqueta, estilo).palabra <= hueco) {
        return fila(Expanded(child: titulo), [control!]);
      }
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          fila(Expanded(child: titulo), const []),
          control!,
        ],
      );
    }

    Widget conValor(double ancho) {
      // Lo que queda para la etiqueta con el valor entero a su lado.
      final hueco =
          ancho -
          _ladoIcono -
          AppSpacing.ms -
          AppSpacing.md -
          (tocable ? AppSpacing.xs + _ladoFlecha : 0) -
          _medir(context, valor!, estiloValor).linea.ceilToDouble();
      final grande = MediaQuery.textScalerOf(context).scale(1) > _letraGrande;
      if (grande && _medir(context, etiqueta, estilo).linea > hueco) {
        return fila(
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [titulo, textoValor(TextAlign.start)],
            ),
          ),
          [if (tocable) flecha],
        );
      }
      return fila(
        ConstrainedBox(
          constraints: BoxConstraints(maxWidth: max(ancho / 2, hueco)),
          child: titulo,
        ),
        [Expanded(child: textoValor(TextAlign.end)), if (tocable) flecha],
      );
    }

    return MergeSemantics(
      child: Semantics(
        button: tocable,
        label: tocable && valor != null ? '$etiqueta, $valor' : null,
        excludeSemantics: tocable && valor != null,
        child: InkWell(
          onTap: alTocar,
          borderRadius: BorderRadius.circular(AppRadius.sm),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 48),
                  child: LayoutBuilder(
                    builder: (context, c) => control != null
                        ? conControl(c.maxWidth)
                        : valor != null
                        ? conValor(c.maxWidth)
                        : fila(Expanded(child: titulo), [if (tocable) flecha]),
                  ),
                ),
                if (ayuda != null)
                  Padding(
                    padding: const EdgeInsets.only(
                      left: _ladoIcono + AppSpacing.ms,
                      bottom: AppSpacing.xs,
                    ),
                    child: Text(
                      ayuda!,
                      style: texto.bodySmall?.copyWith(color: t.textMuted),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
