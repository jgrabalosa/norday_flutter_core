import 'package:flutter/material.dart';

import 'app_theme.dart';

/// Marca «esto está dentro del cuarto de Nori». No lleva datos: sirve para que
/// las piezas que la app mete en el cuarto (como las ayudas `ayudaAnimo` y
/// `ayudaXp`) se pinten con la [PaletaCuarto] sin que la app lo sepa.
class EnElCuarto extends InheritedWidget {
  const EnElCuarto({super.key, required super.child});

  /// `true` si hay un [EnElCuarto] por encima de [context].
  static bool de(BuildContext context) =>
      context.getInheritedWidgetOfExactType<EnElCuarto>() != null;

  @override
  bool updateShouldNotify(EnElCuarto oldWidget) => false;
}

/// La paleta del cuarto de Nori (D-107).
///
/// **«El cuarto es un lugar, no una pantalla»:** todo lo que vive en el cuarto
/// (barra, botones, burbuja, hojas, avisos, ayudas, la tarjeta de estreno, su
/// esqueleto) va con esta paleta, radio 20 y la letra fija del cuarto, igual
/// en las tres identidades. Lo que se abre encima (celebraciones, diálogos) y
/// las pantallas a las que se navega siguen la identidad.
abstract final class PaletaCuarto {
  /// El crema base del cuarto: fondo de lo que se pega encima y texto sobre
  /// `verdeTexto`.
  static const Color crema = Color(0xFFFAF5EE);

  /// La barra de arriba del cuarto: crema al 60 %, deja ver el cuarto.
  static const Color barra = Color(0x99FAF5EE);

  /// Crema al 92 %: paneles que casi tapan lo de detrás.
  static const Color cremaOpaca = Color(0xEBFAF5EE);

  /// El borde fino de una tarjeta o panel sobre crema.
  static const Color borde = Color(0xFFE6D6C2);

  /// Un hueco o campo hundido sobre crema.
  static const Color hueco = Color(0xFFF1E4D2);

  /// La pista de una barra o un anillo de progreso.
  static const Color pista = Color(0xFFEADCCB);

  /// El trazo discontinuo (casillas vacías, huecos por rellenar).
  static const Color discontinuo = Color(0xFFD9C6AE);

  /// El texto principal: nombre, saldo. 11:1 sobre [crema].
  static const Color tinta = Color(0xFF3C2A1E);

  /// El texto secundario: estados, nivel, XP.
  static const Color tintaSuave = Color(0xFF6E5A48);

  /// El verde Nori como RELLENO (la barra de XP). **Nunca como texto**: sobre
  /// crema no llega a 4,5:1. Tampoco para aros: ahí, [verdeTexto].
  static const Color verde = Color(0xFF22B064);

  /// El verde cuando se escribe con él sobre crema (5:1), y el del fondo del
  /// botón principal. **Los aros y anillos del cuarto (elegido, puesto) van
  /// en este verde**: un componente pide 3:1 y el [verde] de relleno da 2,6.
  static const Color verdeTexto = Color(0xFF167841);

  /// La pared del cuarto.
  static const Color pared = Color(0xFFF3E7CF);

  /// El suelo del cuarto.
  static const Color suelo = Color(0xFFD9B98A);

  /// El techo del cuarto.
  static const Color techo = Color(0xFFF7EFE0);

  /// El radio de todo lo que vive en el cuarto.
  static const double radio = 20;

  /// La letra fija del cuarto: la tipografía de Profundidad (Space Grotesk en
  /// títulos, Manrope en cuerpo, la misma escala) sea cual sea la identidad
  /// equipada, con [tinta] como color.
  static TextTheme textoCuarto() => AppTheme.tipografiaDe(
    fuentesProfundidad,
  ).apply(bodyColor: tinta, displayColor: tinta);

  /// El botón principal de todo lo que vive en el cuarto: crema sobre
  /// [verdeTexto] (5:1), radio [radio], mínimo 48 de alto.
  static ButtonStyle estiloBoton() => FilledButton.styleFrom(
    backgroundColor: verdeTexto,
    foregroundColor: crema,
    minimumSize: const Size(48, 48),
    padding: const EdgeInsets.symmetric(
      horizontal: AppSpacing.lg,
      vertical: 14,
    ),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(radio)),
    textStyle: textoCuarto().labelLarge,
  );
}
