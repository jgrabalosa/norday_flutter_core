import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../l10n/norday_core_localizations.dart';
import '../../theme/app_theme.dart';
import '../../theme/identidades_paleta.dart';
import '../../theme/paleta_cuarto.dart';
import '../superficie_identidad.dart';
import 'icono_moneda.dart';

/// Los colores fijos de una [PastillaSaldo] que no sigue a la identidad.
@immutable
class ColoresPastillaSaldo {
  final Color fondo;
  final Color texto;
  const ColoresPastillaSaldo({required this.fondo, required this.texto});
}

/// El saldo de monedas: icono y cifra dentro de una pastilla con la forma de la
/// identidad. Siempre la misma forma y el mismo icono; el color cambia según
/// dónde esté (fijo sobre la barra crema del cuarto, el de la identidad en lo
/// demás).
class PastillaSaldo extends StatelessWidget {
  final int saldo;

  /// null = los colores de la identidad; si no, estos (la barra del cuarto).
  final ColoresPastillaSaldo? colores;

  /// `true` dentro de la barra del cuarto (D-107): sin fondo ni forma propios
  /// (ya está dentro de la cápsula de la barra), solo icono y cifra, esta en
  /// [PaletaCuarto.tinta] y con la letra del cuarto.
  final bool enCuarto;

  const PastillaSaldo({
    super.key,
    required this.saldo,
    this.colores,
    this.enCuarto = false,
  });

  @override
  Widget build(BuildContext context) {
    final l = NordayCoreLocalizations.of(context)!;
    final locale = Localizations.localeOf(context).toString();
    final cifra = NumberFormat.decimalPattern(locale).format(saldo);
    if (enCuarto) {
      return Semantics(
        label: l.objetoPrecio(saldo),
        child: ExcludeSemantics(
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const IconoMoneda(),
              const SizedBox(width: AppSpacing.xs),
              Text(
                cifra,
                style: PaletaCuarto.textoCuarto().labelLarge?.copyWith(
                  color: PaletaCuarto.tinta,
                ),
              ),
            ],
          ),
        ),
      );
    }
    final t = tokens(context);
    final id = identidad(context);
    final fondo = colores?.fondo ?? t.points.withValues(alpha: 0.14);
    final colorCifra = colores?.texto ?? t.pointsText;
    return Semantics(
      label: l.objetoPrecio(saldo),
      child: ExcludeSemantics(
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.sm,
            vertical: AppSpacing.xs,
          ),
          decoration: ShapeDecoration(
            color: fondo,
            shape: formaIdentidad(id, radio: id.radioSecundario),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const IconoMoneda(),
              const SizedBox(width: AppSpacing.xs),
              Text(
                cifra,
                style: Theme.of(
                  context,
                ).textTheme.labelLarge?.copyWith(color: colorCifra),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
