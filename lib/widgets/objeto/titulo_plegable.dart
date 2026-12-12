import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../theme/app_theme.dart';
import '../../theme/identidades_paleta.dart';

/// El título de texto de algo plegable de la Tienda (T-156): la franja desde
/// que no lleva cabecera de imagen y las colecciones sin imagen. Un botón de
/// 48 dp como mínimo, con su estado «desplegada/plegada» para TalkBack, el
/// texto y una flecha (▾ plegada, ▴ abierta). El texto parte líneas: con la
/// letra grande crece hacia abajo y no se sale.
///
/// No lee `NordayCoreLocalizations`: las pistas se las pasa quien lo usa.
class TituloPlegable extends StatelessWidget {
  final String texto;
  final bool abierta;
  final VoidCallback alTocar;

  /// La pista de TalkBack estando plegado («desplegar») y abierto («plegar»).
  final String? pistaAbrir;
  final String? pistaPlegar;

  /// El estilo del texto; `null`, el `titleSmall` del tema.
  final TextStyle? estilo;

  /// El color del texto y de la flecha; `null`, el del texto del tema.
  final Color? color;

  const TituloPlegable({
    super.key,
    required this.texto,
    required this.abierta,
    required this.alTocar,
    this.pistaAbrir,
    this.pistaPlegar,
    this.estilo,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final base = estilo ?? Theme.of(context).textTheme.titleSmall;
    final colorTexto = color ?? tokens(context).textMuted;
    final duracion = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : identidad(context).duracionTransicion;
    return Semantics(
      button: true,
      expanded: abierta,
      label: texto,
      onTap: alTocar,
      onTapHint: abierta ? pistaPlegar : pistaAbrir,
      child: ExcludeSemantics(
        child: InkWell(
          onTap: alTocar,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: Row(
              children: [
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: AppSpacing.sm,
                    ),
                    child: Text(
                      texto,
                      style: base?.copyWith(color: colorTexto),
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                AnimatedRotation(
                  turns: abierta ? 0.5 : 0,
                  duration: duracion,
                  curve: Curves.easeOutCubic,
                  child: Icon(
                    LucideIcons.chevronDown,
                    size: 20,
                    color: colorTexto,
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
