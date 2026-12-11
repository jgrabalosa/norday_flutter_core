import 'package:flutter/material.dart';

import '../../l10n/norday_core_localizations.dart';
import '../../theme/app_theme.dart';

/// Una pestaña de [PestanasObjeto].
@immutable
class PestanaObjeto {
  final String id;
  final String nombre;

  /// Si lleva novedades: un punto junto al nombre y «Nuevo» para TalkBack.
  final bool hayNuevas;

  const PestanaObjeto({
    required this.id,
    required this.nombre,
    this.hayNuevas = false,
  });
}

/// Las pestañas de las hojas del cuarto y del escaparate de la Tienda: la
/// elegida en `primary` y negrita, las demás en `textMuted`, y un punto si hay
/// algo nuevo. Desplazables en horizontal; cada una, de 48 × 48 como mínimo.
///
/// No guarda estado: quien la monta lleva la [elegida] y atiende [alElegir].
class PestanasObjeto extends StatelessWidget {
  final List<PestanaObjeto> pestanas;
  final String elegida;
  final ValueChanged<String> alElegir;

  /// Prefijo de las claves: `<prefijo>pestana_<id>` y `<prefijo>punto_<id>`.
  /// El de la hoja del cuarto es `hoja_`.
  final String prefijoClave;

  const PestanasObjeto({
    super.key,
    required this.pestanas,
    required this.elegida,
    required this.alElegir,
    this.prefijoClave = 'hoja_',
  });

  @override
  Widget build(BuildContext context) {
    final t = tokens(context);
    final l = NordayCoreLocalizations.of(context)!;
    return SizedBox(
      height: 48,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        children: [
          for (final p in pestanas)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Semantics(
                button: true,
                selected: p.id == elegida,
                label: p.hayNuevas ? '${p.nombre}, ${l.hojaNuevo}' : p.nombre,
                child: ExcludeSemantics(
                  child: InkWell(
                    key: ValueKey('${prefijoClave}pestana_${p.id}'),
                    borderRadius: BorderRadius.circular(16),
                    onTap: () {
                      if (p.id == elegida) return;
                      alElegir(p.id);
                    },
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(
                        minWidth: 48,
                        minHeight: 48,
                      ),
                      child: Center(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                p.nombre,
                                style: Theme.of(context).textTheme.labelLarge
                                    ?.copyWith(
                                      color: p.id == elegida
                                          ? t.successText
                                          : t.textMuted,
                                      fontWeight: p.id == elegida
                                          ? FontWeight.w700
                                          : null,
                                    ),
                              ),
                              if (p.hayNuevas) ...[
                                const SizedBox(width: 6),
                                Container(
                                  key: ValueKey('${prefijoClave}punto_${p.id}'),
                                  width: 8,
                                  height: 8,
                                  decoration: BoxDecoration(
                                    color: t.primaryTrazo,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
