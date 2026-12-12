import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../l10n/norday_core_localizations.dart';
import '../../theme/app_theme.dart';
import '../../theme/identidad_paleta.dart';
import '../../theme/identidades_paleta.dart';
import 'pestanas_objeto.dart';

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

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.ms),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var i = 0; i < pestanas.length; i++) ...[
              if (i > 0) const SizedBox(width: AppSpacing.sm),
              Expanded(child: _boton(context, t, id, l, pestanas[i], duracion)),
            ],
          ],
        ),
      ),
    );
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
            // Sin tope de líneas: con letra normal caben dos, y con letra
            // grande el botón crece antes que cortar el nombre.
            style: GoogleFonts.getFont(
              id.fontBody,
              fontSize: tamanoLectura(id, 12),
              fontWeight: FontWeight.w700,
              height: 1.1,
              color: color,
            ),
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
