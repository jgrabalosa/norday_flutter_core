import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../theme/identidad_paleta.dart';
import 'lapiz.dart';
import 'superficie_identidad.dart';

/// El tema de la barra de abajo en esta identidad, el mismo en las tres apps
/// (D-158): la pestaña elegida va en una pastilla, con la forma de la identidad.
/// La barra sigue siendo una `NavigationBar` de Material, con su comportamiento
/// y su accesibilidad.
///
/// El estilo de las etiquetas lo pone quien llama, que tiene contexto: aquí solo
/// se le añaden el peso de la elegida ([pesoElegida]) y el color.
NavigationBarThemeData barraNavegacionIdentidad(
  IdentidadPaleta id,
  TokensContextuales t,
  TextStyle? estiloEtiqueta, {
  FontWeight? pesoElegida,
}) {
  final ({ShapeBorder forma, Color color}) indicador = switch (id.forma) {
    // Profundidad — pastilla redondeada con el radio de la identidad.
    FormaIdentidad.glass => (
      forma: formaIdentidad(id, radio: id.radioSecundario),
      color: t.primary.withValues(alpha: AppOpacidad.seleccion),
    ),
    // Neotokyo+ — el mismo corte de esquina de las tarjetas, con filo.
    FormaIdentidad.chamfer => (
      forma: BordeChaflan(
        chaflan: id.chaflan,
        side: BorderSide(color: t.primary, width: 1.2),
      ),
      color: t.primary.withValues(alpha: AppOpacidad.seleccion),
    ),
    // Dulce — la pestaña elegida va a lápiz, con el sombreado a rayas dentro:
    // sin relleno liso, como en la maqueta.
    FormaIdentidad.pill => (
      forma: BordeLapiz(
        radio: AppRadius.capsula,
        side: BorderSide(color: t.primaryTrazo, width: 1.3),
        rayas: t.primary,
      ),
      color: Colors.transparent,
    ),
  };

  return NavigationBarThemeData(
    backgroundColor: t.surface,
    indicatorColor: indicador.color,
    indicatorShape: indicador.forma,
    iconTheme: WidgetStateProperty.resolveWith(
      (estados) => IconThemeData(
        size: 24,
        color: estados.contains(WidgetState.selected)
            ? t.primaryTrazo
            : t.textMuted,
      ),
    ),
    labelTextStyle: WidgetStateProperty.resolveWith(
      (estados) => (estiloEtiqueta ?? const TextStyle()).copyWith(
        // Un nombre de Nori de 12 caracteres no rompe la barra.
        overflow: TextOverflow.ellipsis,
        // Los pesos son los del `textTheme`: la elegida, el de un nombre de
        // ítem; las demás, el del propio estilo de la etiqueta.
        fontWeight: estados.contains(WidgetState.selected)
            ? pesoElegida
            : estiloEtiqueta?.fontWeight,
        // El primario va aquí como TEXTO pequeño, así que en las identidades
        // claras manda la variante que contrasta.
        color: estados.contains(WidgetState.selected)
            ? t.successText
            : t.textMuted,
      ),
    ),
  );
}
