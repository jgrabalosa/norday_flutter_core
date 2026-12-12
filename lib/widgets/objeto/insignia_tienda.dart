import 'package:flutter/material.dart';

import '../../l10n/norday_core_localizations.dart';
import '../../theme/app_theme.dart';
import '../../theme/identidades_paleta.dart';
import '../superficie_identidad.dart';

/// Qué insignia lleva una tarjeta de la tienda.
enum TipoInsigniaTienda { nuevo, temporada }

/// La insignia de la tienda («Nuevo» o «Temporada»): una píldora en negrita,
/// sin borde, con los colores de la identidad equipada.
class InsigniaTienda extends StatelessWidget {
  final TipoInsigniaTienda tipo;

  const InsigniaTienda({super.key, required this.tipo});

  @override
  Widget build(BuildContext context) {
    final l = NordayCoreLocalizations.of(context)!;
    final id = identidad(context);
    final esNuevo = tipo == TipoInsigniaTienda.nuevo;
    final fondo = esNuevo ? id.insigniaNuevoFondo : id.insigniaTemporadaFondo;
    final color = esNuevo ? id.insigniaNuevoTexto : id.insigniaTemporadaTexto;
    return DecoratedBox(
      decoration: ShapeDecoration(
        color: fondo,
        shape: formaIdentidad(id, radio: id.radioSecundario),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.sm,
          vertical: AppSpacing.xs,
        ),
        child: Text(
          esNuevo ? l.tiendaNuevo : l.tiendaInsigniaTemporada,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(color: color),
        ),
      ),
    );
  }
}
