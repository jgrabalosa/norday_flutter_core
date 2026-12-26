import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../theme/app_theme.dart';

/// Fila de lista común: icono, etiqueta y, a la derecha, un valor (con flecha
/// si se toca) o un control (un interruptor).
///
/// Motor: no conoce ningún concepto de dominio.
class FilaCuenta extends StatelessWidget {
  final IconData icono;
  final String etiqueta;

  /// Texto a la derecha, en una línea y con «…» si no cabe.
  final String? valor;

  /// Un interruptor. Si viene, no hay `valor` ni flecha.
  final Widget? control;

  /// Texto pequeño bajo la fila, alineado con la etiqueta.
  final String? ayuda;

  /// Con él, la fila se toca y lleva flecha (si hay `valor`).
  final VoidCallback? alTocar;

  const FilaCuenta({
    super.key,
    required this.icono,
    required this.etiqueta,
    this.valor,
    this.control,
    this.ayuda,
    this.alTocar,
  });

  @override
  Widget build(BuildContext context) {
    final t = tokens(context);
    final texto = Theme.of(context).textTheme;
    final tocable = alTocar != null;
    final titulo = Text(
      etiqueta,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: texto.bodyLarge?.copyWith(color: t.text),
    );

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
                    builder: (context, c) {
                      final mitad = c.maxWidth.isFinite
                          ? c.maxWidth / 2
                          : double.infinity;
                      return Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Icon(icono, size: 20, color: t.textMuted),
                          const SizedBox(width: AppSpacing.ms),
                          // Con un control, todo el sitio que quede; con un
                          // valor, como mucho la mitad.
                          if (control != null)
                            Expanded(child: titulo)
                          else
                            ConstrainedBox(
                              constraints: BoxConstraints(maxWidth: mitad),
                              child: titulo,
                            ),
                          const SizedBox(width: AppSpacing.md),
                          if (control != null)
                            control!
                          else ...[
                            Expanded(
                              child: Text(
                                valor ?? '',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                textAlign: TextAlign.end,
                                style: texto.bodyMedium?.copyWith(
                                  color: t.textMuted,
                                ),
                              ),
                            ),
                            if (tocable) ...[
                              const SizedBox(width: AppSpacing.xs),
                              Icon(
                                LucideIcons.chevronRight,
                                size: 16,
                                color: t.textMuted,
                              ),
                            ],
                          ],
                        ],
                      );
                    },
                  ),
                ),
                if (ayuda != null)
                  Padding(
                    padding: const EdgeInsets.only(
                      left: 20 + AppSpacing.ms,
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
