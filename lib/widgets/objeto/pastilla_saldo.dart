import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../l10n/norday_core_localizations.dart';
import '../../theme/app_theme.dart';
import '../../theme/identidades_paleta.dart';
import '../superficie_identidad.dart';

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

  const PastillaSaldo({super.key, required this.saldo, this.colores});

  /// Sobre la barra crema del cuarto (D-90): fijos, los mismos en las tres
  /// identidades.
  static const ColoresPastillaSaldo barraCuarto = ColoresPastillaSaldo(
    fondo: Color(0x29BA7517), // el ámbar de la moneda al 16 %
    texto: Color(0xFF633806),
  );

  @override
  Widget build(BuildContext context) {
    final l = NordayCoreLocalizations.of(context)!;
    final t = tokens(context);
    final id = identidad(context);
    final locale = Localizations.localeOf(context).toString();
    final fondo = colores?.fondo ?? t.points.withValues(alpha: 0.14);
    final colorIcono = colores?.texto ?? t.points;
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
              Icon(LucideIcons.coins, size: 16, color: colorIcono),
              const SizedBox(width: AppSpacing.xs),
              Text(
                NumberFormat.decimalPattern(locale).format(saldo),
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
