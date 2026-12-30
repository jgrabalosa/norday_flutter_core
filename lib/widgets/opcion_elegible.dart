import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../theme/app_theme.dart';
import '../theme/identidad_paleta.dart';
import '../theme/identidades_paleta.dart';
import 'lapiz.dart';
import 'superficie_identidad.dart';

/// Una opción que se toca para elegirla (T-227a, H-03 y H-10): el destino, el
/// sonido, la técnica. Una sola pieza para que «elegido» se vea igual en todas
/// las apps: relleno, filo y texto.
///
/// - **Elegida:** relleno `primary` a [AppOpacidad.seleccion], filo
///   `primaryTrazo` y el título en `successText` y negrita. En Dulce, el filo a
///   lápiz más grueso y **sin rayas** (F6, 16-dic-2026: en una fila ancha con
///   dos líneas, las rayas del indicador de la barra tapaban el texto).
/// - **No elegida:** [SuperficieIdentidad] en modo `elegible`.
/// - **Centrada** (`centrada: true`): título y subtítulo centrados en columna,
///   sin `inicio` ni `fin` (el chip de técnica de Focus, T-269).
///
/// 48 dp como mínimo y `Semantics.selected`. No guarda estado: quien la monta
/// lleva [elegida] y atiende [alPulsar].
class OpcionElegible extends StatelessWidget {
  final String titulo;
  final String? subtitulo;

  /// Lo que va a la izquierda: un icono o un punto de color.
  final Widget? inicio;

  /// El estado a la derecha: un check, un precio, «Activo».
  final Widget? fin;

  final bool elegida;
  final VoidCallback? alPulsar;

  /// Con `false` no responde al toque y se atenúa ([AppOpacidad.deshabilitado]).
  final bool habilitada;

  /// Con `true`, el título y el subtítulo van centrados, uno encima del
  /// otro, y la opción no lleva [inicio] ni [fin]: el chip de técnica de
  /// Focus (nombre y «25 min»; A7, T-269). La elegida se ve igual que en
  /// fila.
  final bool centrada;

  const OpcionElegible({
    super.key,
    required this.titulo,
    this.subtitulo,
    this.inicio,
    this.fin,
    required this.elegida,
    required this.alPulsar,
    this.habilitada = true,
    this.centrada = false,
  }) : assert(
         !centrada || (inicio == null && fin == null),
         'Una opción centrada no lleva inicio ni fin',
       );

  static const double altoMinimo = 48;

  /// La letra del título. En Dulce, a mano, como los demás nombres (D-158).
  /// Público para quien tenga que medirlo antes de pintarlo.
  static TextStyle? estiloTitulo(
    IdentidadPaleta id,
    TextTheme texto, {
    required bool elegida,
  }) {
    final estilo = texto.bodyMedium?.copyWith(
      fontWeight: elegida ? FontWeight.w700 : FontWeight.w600,
    );
    final nombres = id.fontNombres;
    if (estilo == null || nombres == null) return estilo;
    return GoogleFonts.getFont(
      nombres,
      textStyle: estilo,
      fontSize: tamanoNombres(id, estilo.fontSize!),
    );
  }

  @override
  Widget build(BuildContext context) {
    final id = identidad(context);
    final t = tokens(context);
    final texto = Theme.of(context).textTheme;
    final alPulsarEfectivo = habilitada ? alPulsar : null;

    final textos = Column(
      crossAxisAlignment: centrada
          ? CrossAxisAlignment.center
          : CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          titulo,
          textAlign: centrada ? TextAlign.center : null,
          style: estiloTitulo(
            id,
            texto,
            elegida: elegida,
          )?.copyWith(color: elegida ? t.successText : t.text),
        ),
        if (subtitulo != null)
          Text(
            subtitulo!,
            textAlign: centrada ? TextAlign.center : null,
            style: texto.bodySmall?.copyWith(color: t.textMuted),
          ),
      ],
    );

    // Centrada: los textos solos, en columna. En fila: inicio, textos y fin.
    final Widget contenido = centrada
        ? textos
        : Row(
            children: [
              if (inicio != null) ...[
                inicio!,
                const SizedBox(width: AppSpacing.ms),
              ],
              Expanded(child: textos),
              if (fin != null) ...[const SizedBox(width: AppSpacing.ms), fin!],
            ],
          );
    final alineacion = centrada ? Alignment.center : Alignment.centerLeft;
    // Centrada va en un chip estrecho (hasta cuatro en fila, con el
    // cronómetro): el relleno mínimo a los lados.
    final relleno = EdgeInsets.symmetric(
      horizontal: centrada ? AppSpacing.xs : AppSpacing.md,
      vertical: AppSpacing.ms,
    );

    final Widget caja;
    if (elegida) {
      final forma = _formaElegida(id, t);
      caja = Container(
        decoration: ShapeDecoration(
          shape: forma,
          color: t.primary.withValues(alpha: AppOpacidad.seleccion),
        ),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: alPulsarEfectivo,
            customBorder: forma,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: altoMinimo),
              child: Padding(
                padding: relleno,
                child: Align(alignment: alineacion, child: contenido),
              ),
            ),
          ),
        ),
      );
    } else {
      caja = ConstrainedBox(
        constraints: const BoxConstraints(minHeight: altoMinimo),
        child: SuperficieIdentidad(
          elegible: true,
          onTap: alPulsarEfectivo,
          relleno: relleno,
          child: Align(alignment: alineacion, child: contenido),
        ),
      );
    }

    return Semantics(
      container: true,
      button: true,
      selected: elegida,
      enabled: habilitada,
      child: Opacity(
        opacity: habilitada ? 1.0 : AppOpacidad.deshabilitado,
        child: caja,
      ),
    );
  }

  /// El filo `primaryTrazo`; en Dulce, a lápiz y más grueso ([grosorLapiz]),
  /// sin rayas: el relleno liso deja leer el título y la línea de debajo.
  static ShapeBorder _formaElegida(IdentidadPaleta id, TokensContextuales t) {
    final lado = BorderSide(color: t.primaryTrazo, width: 1.6);
    final forma = formaIdentidad(id, radio: id.radioSecundario, lado: lado);
    if (forma is BordeLapiz) {
      return forma.copyWith(side: lado.copyWith(width: grosorLapiz));
    }
    return forma;
  }

  /// El grosor del filo a lápiz de la elegida en Dulce: lo que la distingue
  /// de una no elegida, ahora que no lleva rayas.
  static const double grosorLapiz = 2.4;
}
