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
///
/// Con letra del sistema mayor de ×1,3 (T-186a) el texto no se encoge ni se
/// parte en el 39 %: la imagen va arriba a 3:1 y el nombre y la línea debajo.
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

  /// Integrada en el fondo (T-183b). En una identidad oscura, la imagen va sin
  /// caja ni forma, con los bordes fundidos en el fondo, y el texto en los
  /// colores de la identidad. En una clara, igual que sin ella. Es para una
  /// imagen que es un objeto sobre nieve clara, no un cuarto entero.
  final bool integrada;

  const CabeceraColeccion({
    super.key,
    required this.imagen,
    required this.nombre,
    required this.linea,
    this.integrada = false,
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

  /// Hasta esta escala de letra el texto va sobre la imagen; con más, debajo.
  static const double escalaMaximaSobreImagen = 1.3;

  @override
  Widget build(BuildContext context) {
    final id = identidad(context);
    final texto = Theme.of(context).textTheme;
    final forma = formaIdentidad(id, radio: id.radioSecundario);
    final estaAbierta = abierta;
    final duracion = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : id.duracionTransicion;
    final t = tokens(context);
    final fundida =
        integrada &&
        ThemeData.estimateBrightnessForColor(t.bg) == Brightness.dark;
    final letraGrande =
        MediaQuery.textScalerOf(context).scale(1) > escalaMaximaSobreImagen;
    // Con la letra grande el texto va debajo, sobre el fondo de la pantalla:
    // si la identidad lo oscurece, los colores de la identidad.
    final enColoresDeIdentidad = fundida || letraGrande;
    final colorDeNombre = enColoresDeIdentidad ? t.text : colorNombre;
    final colorDeLinea = enColoresDeIdentidad ? t.textMuted : colorLinea;
    final estiloLinea = texto.bodySmall?.copyWith(color: colorDeLinea);
    final dibujo = Image.asset(
      'assets/tienda/$imagen',
      package: 'norday_flutter_core',
      fit: BoxFit.cover,
      alignment: AlignmentDirectional.centerEnd,
      excludeFromSemantics: true,
    );
    final Widget imagenFinal = fundida
        // La máscara (negro y transparente) solo recorta la opacidad: el
        // árbol y los regalos quedan enteros y lo claro de alrededor se
        // funde con el fondo.
        ? ShaderMask(
            blendMode: BlendMode.dstIn,
            shaderCallback: (r) => const RadialGradient(
              center: Alignment(0.45, 0.1),
              radius: 1.2,
              colors: [Colors.black, Colors.transparent],
              stops: [0.45, 1.0],
            ).createShader(r),
            child: dibujo,
          )
        : dibujo;
    final textos = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          nombre,
          style: texto.titleLarge?.copyWith(
            color: colorDeNombre,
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
              Flexible(child: Text(linea, style: estiloLinea)),
              const SizedBox(width: AppSpacing.xs),
              AnimatedRotation(
                turns: estaAbierta ? 0.5 : 0,
                duration: duracion,
                curve: Curves.easeOutCubic,
                child: Icon(
                  LucideIcons.chevronDown,
                  size: 20,
                  color: colorDeLinea,
                ),
              ),
            ],
          ),
      ],
    );

    final Widget cuerpoImagen;
    final Widget contenido;
    if (letraGrande) {
      cuerpoImagen = AspectRatio(aspectRatio: 3, child: imagenFinal);
      contenido = Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          fundida
              ? cuerpoImagen
              : ClipPath(
                  clipper: ShapeBorderClipper(shape: forma),
                  child: cuerpoImagen,
                ),
          const SizedBox(height: AppSpacing.sm),
          Padding(
            padding: const EdgeInsetsDirectional.only(
              start: AppSpacing.md,
              end: AppSpacing.xs,
            ),
            child: textos,
          ),
        ],
      );
    } else {
      final sobre = LayoutBuilder(
        builder: (context, caja) => ConstrainedBox(
          constraints: BoxConstraints(
            minHeight: caja.hasBoundedWidth ? caja.maxWidth / 3 : 0,
          ),
          child: SizedBox(
            width: double.infinity,
            child: Stack(
              alignment: AlignmentDirectional.centerStart,
              children: [
                Positioned.fill(child: imagenFinal),
                FractionallySizedBox(
                  widthFactor: anchoTexto,
                  child: Padding(
                    padding: const EdgeInsetsDirectional.only(
                      start: AppSpacing.md,
                      end: AppSpacing.xs,
                      top: AppSpacing.sm,
                      bottom: AppSpacing.sm,
                    ),
                    child: textos,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
      contenido = fundida
          ? sobre
          : ClipPath(
              clipper: ShapeBorderClipper(shape: forma),
              child: sobre,
            );
    }
    Widget cabecera = contenido;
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
