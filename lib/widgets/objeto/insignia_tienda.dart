import 'package:flutter/material.dart';

import '../../l10n/norday_core_localizations.dart';
import '../../theme/identidades_paleta.dart';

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
      decoration: BoxDecoration(
        color: fondo,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
        child: Text(
          esNuevo ? l.tiendaNuevo : l.tiendaInsigniaTemporada,
          style: Theme.of(context).textTheme.labelMedium?.copyWith(
            color: color,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}
