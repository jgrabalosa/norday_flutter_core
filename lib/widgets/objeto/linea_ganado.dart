import 'package:flutter/material.dart';

import '../../l10n/norday_core_localizations.dart';
import '../../theme/app_theme.dart';
import 'icono_moneda.dart';

/// Lo ganado (D-126, D-127): «+34», la moneda del core ([IconoMoneda]) y, si
/// hay XP, «· +5 XP». Sin la palabra «monedas» (excepción a la palabra entera
/// de D-92): TalkBack lee `ganadoPremio` o `monedasGanadas`, la frase entera,
/// y lo de dentro no se lee aparte. El color es el del [estilo].
///
/// Con monedas a 0 y XP, solo «+5 XP»; con los dos a 0, nada.
///
/// La usan Focus (el historial y el resultado de una sesión) y Habits (el
/// detalle del hábito). Vino de Focus en la 0.72.0.
class LineaGanado extends StatelessWidget {
  const LineaGanado({
    super.key,
    required this.monedas,
    required this.xp,
    this.estilo,
    this.ladoMoneda = 16,
  });

  final int monedas;
  final int xp;
  final TextStyle? estilo;

  /// El lado de la moneda: el alto de la letra, más o menos.
  final double ladoMoneda;

  @override
  Widget build(BuildContext context) {
    if (monedas <= 0 && xp <= 0) return const SizedBox.shrink();
    final l = NordayCoreLocalizations.of(context)!;
    final conMonedas = monedas > 0;
    final conXp = xp > 0;
    final cifraXp = conXp ? l.ganadoXp(xp) : '';
    final fila = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (conMonedas) ...[
          Text(l.ganadoMonedas(monedas), style: estilo),
          const SizedBox(width: AppSpacing.xs),
          IconoMoneda(lado: ladoMoneda),
        ],
        if (conXp) ...[
          if (conMonedas) const SizedBox(width: AppSpacing.xs),
          // Sin monedas delante, el «· » de separación sobra.
          Text(
            conMonedas ? cifraXp : cifraXp.replaceFirst(RegExp(r'^·\s*'), ''),
            style: estilo,
          ),
        ],
      ],
    );
    return Semantics(
      // Solo XP: no hay frase con la XP sola; se lee lo que se ve.
      label: !conMonedas
          ? null
          : conXp
          ? l.ganadoPremio(monedas, xp)
          : l.monedasGanadas(monedas),
      child: !conMonedas ? fila : ExcludeSemantics(child: fila),
    );
  }
}
