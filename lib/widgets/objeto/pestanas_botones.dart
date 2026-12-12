import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../l10n/norday_core_localizations.dart';
import '../../theme/app_theme.dart';
import '../../theme/identidad_paleta.dart';
import '../../theme/identidades_paleta.dart';
import 'pestanas_objeto.dart';

/// Factor (entre 0,6 y 1,0) por el que hay que multiplicar el tamaño de
/// [estilo] para que la palabra más larga de [texto] quepa en [ancho], con
/// [escala] aplicada. 1,0 si ya cabe, o si ni con el suelo del 60 % cabría.
double escalaParaPalabras(
  String texto,
  TextStyle estilo,
  TextScaler escala,
  double ancho,
) {
  if (!(ancho > 0)) return 1.0;
  var maximo = 0.0;
  for (final palabra in texto.split(RegExp(r'\s+'))) {
    if (palabra.isEmpty) continue;
    final tp = TextPainter(
      text: TextSpan(text: palabra, style: estilo),
      textDirection: TextDirection.ltr,
      textScaler: escala,
      maxLines: 1,
    )..layout();
    if (tp.width > maximo) maximo = tp.width;
    tp.dispose();
  }
  if (maximo <= ancho) return 1.0;
  // Un 1 % de holgura: el redondeo de la medida no debe volver a partirla.
  final factor = ancho * 0.99 / maximo;
  if (factor < 0.6) return 1.0;
  return factor;
}

/// Las pestañas de la Tienda como cuatro botones del mismo ancho, con icono y
/// nombre (H43): el elegido, relleno en `primary`; los demás, en `surface2`
/// con un borde fino. La forma es la de la identidad.
///
/// No guarda estado: quien la monta lleva la [elegida] y atiende [alElegir].
/// Las hojas del cuarto siguen con [PestanasObjeto].
class PestanasBotones extends StatelessWidget {
  final List<PestanaObjeto> pestanas;
  final String elegida;
  final ValueChanged<String> alElegir;

  /// Prefijo de las claves: `<prefijo>pestana_<id>` y `<prefijo>punto_<id>`.
  final String prefijoClave;

  const PestanasBotones({
    super.key,
    required this.pestanas,
    required this.elegida,
    required this.alElegir,
    this.prefijoClave = 'tienda_',
  });

  @override
  Widget build(BuildContext context) {
    final t = tokens(context);
    final id = identidad(context);
    final l = NordayCoreLocalizations.of(context)!;
    final sinAnimar = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final duracion = sinAnimar ? Duration.zero : AppMovimiento.corto;

    // El LayoutBuilder va fuera del IntrinsicHeight (que no admite uno dentro):
    // el ancho de cada botón sale de la cuenta, no de medirlo.
    return LayoutBuilder(
      builder: (context, c) {
        final n = pestanas.length;
        final anchoBoton =
            (c.maxWidth - 2 * AppSpacing.ms - (n - 1) * AppSpacing.sm) / n;
        // Menos el relleno del contenido y el borde de 1 dp de cada lado.
        final anchoTexto = anchoBoton - 2 * AppSpacing.xs - 2;
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.ms),
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var i = 0; i < n; i++) ...[
                  if (i > 0) const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: _boton(
                      context,
                      t,
                      id,
                      l,
                      pestanas[i],
                      duracion,
                      anchoTexto,
                    ),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  TextStyle _estiloNombre(
    BuildContext context,
    IdentidadPaleta id,
    Color color,
    String nombre,
    double anchoTexto,
  ) {
    final base = GoogleFonts.getFont(
      id.fontBody,
      fontSize: tamanoLectura(id, 12),
      fontWeight: FontWeight.w700,
      height: 1.1,
      color: color,
    );
    // El Text hereda del tema (interletraje…): se mide con lo que va a pintar.
    final factor = escalaParaPalabras(
      nombre,
      DefaultTextStyle.of(context).style.merge(base),
      MediaQuery.textScalerOf(context),
      anchoTexto,
    );
    if (factor >= 1.0) return base;
    return base.copyWith(fontSize: base.fontSize! * factor);
  }

  ShapeBorder _forma(IdentidadPaleta id, BorderSide lado) => switch (id.forma) {
    FormaIdentidad.chamfer => BeveledRectangleBorder(
      side: lado,
      borderRadius: BorderRadius.circular(id.chaflan),
    ),
    FormaIdentidad.glass || FormaIdentidad.pill => RoundedRectangleBorder(
      side: lado,
      borderRadius: BorderRadius.circular(id.radioSecundario),
    ),
  };

  Widget _boton(
    BuildContext context,
    TokensContextuales t,
    IdentidadPaleta id,
    NordayCoreLocalizations l,
    PestanaObjeto p,
    Duration duracion,
    double anchoTexto,
  ) {
    final elegido = p.id == elegida;
    final color = elegido ? t.tinta : t.text;
    final forma = _forma(
      id,
      elegido
          // Borde transparente: el contenido no se mueve al cambiar de elegido.
          ? const BorderSide(color: Colors.transparent)
          : BorderSide(color: t.textMuted.withValues(alpha: 0.25)),
    );

    final contenido = Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.xs,
        vertical: AppSpacing.sm,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (p.icono != null) ...[
            Icon(p.icono, size: 22, color: color),
            const SizedBox(height: AppSpacing.xs),
          ],
          Text(
            p.nombre,
            textAlign: TextAlign.center,
            // Sin tope de líneas: parte entre palabras, nunca por dentro (la
            // letra se encoge si una palabra no cabe).
            style: _estiloNombre(context, id, color, p.nombre, anchoTexto),
          ),
        ],
      ),
    );

    return Semantics(
      button: true,
      selected: elegido,
      label: p.hayNuevas ? '${p.nombre}, ${l.hojaNuevo}' : p.nombre,
      child: ExcludeSemantics(
        child: AnimatedContainer(
          duration: duracion,
          curve: AppMovimiento.curva,
          constraints: const BoxConstraints(minHeight: 68, minWidth: 48),
          decoration: ShapeDecoration(
            color: elegido ? t.primary : t.surface2,
            shape: forma,
            shadows: elegido
                ? [
                    BoxShadow(
                      color: t.primary.withValues(alpha: 0.35),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ]
                : null,
          ),
          child: Material(
            type: MaterialType.transparency,
            child: Stack(
              children: [
                InkWell(
                  key: ValueKey('${prefijoClave}pestana_${p.id}'),
                  customBorder: forma,
                  onTap: () {
                    if (elegido) return;
                    alElegir(p.id);
                  },
                  child: Center(child: contenido),
                ),
                if (p.hayNuevas)
                  Positioned(
                    top: AppSpacing.sm,
                    right: AppSpacing.sm,
                    child: IgnorePointer(
                      child: Container(
                        key: ValueKey('${prefijoClave}punto_${p.id}'),
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: elegido ? t.tinta : t.primaryTrazo,
                          shape: BoxShape.circle,
                        ),
                      ),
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
