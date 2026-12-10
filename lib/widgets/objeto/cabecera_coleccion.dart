import 'dart:math';

import 'package:flutter/material.dart';

import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../theme/app_theme.dart';
import '../../theme/identidades_paleta.dart';
import '../superficie_identidad.dart';

/// La cabecera de una colección de la tienda (T-141): el dibujo de marketing
/// (1080 × 360, 3:1) a todo el ancho, con las esquinas de la forma de la
/// identidad; en el 39 % izquierdo (la zona lisa de la imagen), el nombre y
/// debajo una línea. Los colores son fijos y los mismos en las tres
/// identidades, porque las imágenes son claras.
class CabeceraColeccion extends StatelessWidget {
  /// El fichero de `assets/tienda/` (p. ej. `coleccion_brote.png`).
  final String imagen;
  final String nombre;
  final String linea;

  /// Si no es `null`, tocar la cabecera lo llama («Ver las N» de la básica).
  final VoidCallback? alTocar;

  /// Plegable (T-156). `null`, una cabecera de siempre, sin flecha. Con valor,
  /// lleva una flecha al final de la línea (▾ plegada, ▴ abierta) y la
  /// semántica dice «desplegada/plegada».
  final bool? abierta;

  /// La pista de TalkBack al tocar estando plegada («desplegar») y abierta
  /// («plegar»). La cabecera no lee `NordayCoreLocalizations`: se las pasa quien
  /// la usa.
  final String? pistaAbrir;
  final String? pistaPlegar;

  const CabeceraColeccion({
    super.key,
    required this.imagen,
    required this.nombre,
    required this.linea,
    this.alTocar,
    this.abierta,
    this.pistaAbrir,
    this.pistaPlegar,
  });

  /// El nombre, sobre la zona lisa de la imagen.
  static const Color colorNombre = Color(0xFF3A2A1F);

  /// La línea, bajo el nombre.
  static const Color colorLinea = Color(0xFF6E5A4B);

  /// La parte izquierda del ancho que ocupa el texto.
  static const double anchoTexto = 0.39;

  @override
  Widget build(BuildContext context) {
    final id = identidad(context);
    final texto = Theme.of(context).textTheme;
    final forma = formaIdentidad(id, radio: id.radioSecundario);
    final estaAbierta = abierta;
    final duracion = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : id.duracionTransicion;
    final estiloLinea = texto.bodySmall?.copyWith(color: colorLinea);
    Widget cabecera = ClipPath(
      clipper: ShapeBorderClipper(shape: forma),
      child: AspectRatio(
        aspectRatio: 3,
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.asset(
              'assets/tienda/$imagen',
              package: 'norday_flutter_core',
              fit: BoxFit.cover,
              excludeFromSemantics: true,
            ),
            FractionallySizedBox(
              alignment: AlignmentDirectional.centerStart,
              widthFactor: anchoTexto,
              child: Padding(
                padding: const EdgeInsetsDirectional.only(
                  start: AppSpacing.md,
                  end: AppSpacing.xs,
                ),
                // El texto parte líneas al ancho de la zona y, si aun así no
                // cabe a lo alto (letra grande), se encoge antes de salirse.
                child: LayoutBuilder(
                  builder: (context, caja) => FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: AlignmentDirectional.centerStart,
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        maxWidth: max(0.0, caja.maxWidth),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            nombre,
                            style: texto.titleLarge?.copyWith(
                              color: colorNombre,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          if (estaAbierta == null)
                            Text(linea, style: estiloLinea)
                          else
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Flexible(
                                  child: Text(linea, style: estiloLinea),
                                ),
                                const SizedBox(width: AppSpacing.xs),
                                AnimatedRotation(
                                  turns: estaAbierta ? 0.5 : 0,
                                  duration: duracion,
                                  curve: Curves.easeOutCubic,
                                  child: const Icon(
                                    LucideIcons.chevronDown,
                                    size: 20,
                                    color: colorLinea,
                                  ),
                                ),
                              ],
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
    if (alTocar != null) {
      cabecera = GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: alTocar,
        child: cabecera,
      );
    }
    return Semantics(
      container: true,
      label: '$nombre. $linea',
      button: alTocar != null || estaAbierta != null,
      expanded: estaAbierta,
      onTap: alTocar,
      onTapHint: estaAbierta == null
          ? null
          : (estaAbierta ? pistaPlegar : pistaAbrir),
      child: ExcludeSemantics(child: cabecera),
    );
  }
}
