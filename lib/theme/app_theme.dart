import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import '../widgets/lapiz.dart';
import '../widgets/superficie_identidad.dart';
import 'identidad_paleta.dart';
import 'identidades_paleta.dart';

/// El color de los iconos de la barra de estado (la hora, la batería). La
/// barra de navegación de Android no se toca.
SystemUiOverlayStyle iconosBarraEstado({required bool iconosOscuros}) =>
    SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: iconosOscuros
          ? Brightness.dark
          : Brightness.light,
      // iOS lo dice al revés: el brillo de lo que hay debajo.
      statusBarBrightness: iconosOscuros ? Brightness.light : Brightness.dark,
    );

/// ── Design Tokens — Identidad oficial Norday ──
class AppColors {
  // Marca
  static const azulNoche = Color(0xFF0A1628);
  static const azulAcero = Color(0xFF23395D);
  static const verdeEsmeralda = Color(0xFF27C76F);
  static const verdeOscuro = Color(0xFF1EA85B);
  static const verdeClaro = Color(0xFF6EE7A8);
  static const grisMuyClaro = Color(0xFFEEF2F6);
  static const grisClaro = Color(0xFFD9E2EC);
  static const grisMedio = Color(0xFF6B7280);
  static const grisOscuro = Color(0xFF374151);

  // Semánticos (sobre la marca)
  static const primary = verdeEsmeralda;
  static const primaryDark = verdeOscuro;
  // Verde de "hecho" para iconos y rellenos, donde WCAG pide 3:1 y no 4.5:1.
  // Como TEXTO sobre los fondos claros no llega (2.59 sobre bgLight, 2.92
  // sobre surfaceLight): para eso está successTextLight.
  static const success = verdeOscuro;
  static const streak = Color(0xFFF97316);
  static const points = Color(0xFFF59E0B);
  static const danger = Color(0xFFEF4444);

  // Básico Claro (crudo frío: fondo un punto más oscuro, tarjetas en blanco roto)
  static const bgLight = Color(0xFFE6ECF2);
  static const surfaceLight = Color(0xFFF7F9FB);
  static const surface2Light = Color(0xFFCFDAE6);
  static const textLight = azulNoche;

  /// Gris secundario del tema claro. Más oscuro que `grisMedio` (#6B7280),
  /// que se quedaba en 4.06 sobre bgLight y 3.41 sobre surface2Light — por
  /// debajo del 4.5:1 de WCAG AA. Este pasa: 5.47 / 6.17 / 4.60.
  static const textMutedLight = Color(0xFF585E6A);

  /// `success` oscurecido para usarlo como TEXTO en el tema claro: 4.65 sobre
  /// bgLight y 5.24 sobre surfaceLight, frente al 2.59/2.92 del verde normal.
  /// Sobre surface2Light se queda en 3.90, así que ahí sólo vale a tamaño
  /// grande — de momento no se usa sobre ese fondo.
  static const successTextLight = Color(0xFF167841);

  /// Lo mismo para `streak`: el naranja normal se queda en 2.66 como texto
  /// sobre surfaceLight. Éste llega a 4.76 ahí, que es donde se usa (las
  /// cifras van dentro de Card). Sobre bgLight se queda en 4.22, así que
  /// directamente sobre el fondo sólo valdría a tamaño grande.
  static const streakTextLight = Color(0xFFB4530A);

  // Básico Oscuro DE MARCA (fondos Azul Noche / Azul Acero, no gris genérico)
  static const primaryDarkMode = verdeEsmeralda;
  static const successDarkMode = verdeClaro;
  static const streakDarkMode = Color(0xFFFF8226);
  static const pointsDarkMode = Color(0xFFFFB020);
  static const bgDark = azulNoche;
  static const surfaceDark = azulAcero;
  static const surface2Dark = Color(0xFF2C4570); // Azul Acero elevado
  static const textDark = grisMuyClaro;
  static const textMutedDark = Color(0xFFA3B3C9); // gris azulado sobre noche
}

/// ── Escala de espaciado: rejilla de 4 ──
///
/// 4, 8, 12, 16, 24, 32. Todo relleno, margen o hueco NUEVO sale de aquí; lo
/// que ya existe con otros valores (3, 5, 6, 10, 14…) se pasa a la rejilla
/// cuando se toque, no de golpe.
class AppSpacing {
  static const double xs = 4;
  static const double sm = 8;
  static const double ms = 12;
  static const double md = 16;
  static const double lg = 24;
  static const double xl = 32;
}

/// ── Radios oficiales (generosos, 16-24) ──
class AppRadius {
  static const double sm = 12; // inputs, botones
  static const double md = 16; // chips, sheets
  static const double lg = 20; // cards
  static const double xl = 24; // overlays, diálogos

  /// La cápsula: el radio de lo que es del todo redondo (la forma de botón de
  /// Dulce, un chip, una barra).
  static const double capsula = 999;
}

/// ── Opacidades con nombre ──
///
/// Una opacidad nueva sale de aquí; las sueltas que ya existen se irán pasando
/// a estos valores al tocar cada pieza.
class AppOpacidad {
  /// Lo que está ahí pero se apaga: un asa, un icono secundario.
  static const double apagado = 0.4;

  /// Lo que no se puede pulsar.
  static const double deshabilitado = 0.5;

  /// El borde que apenas se nota, el filo claro de una superficie.
  static const double bordeSuave = 0.12;

  /// El fondo de lo seleccionado (un segmento, una fila elegida).
  static const double seleccion = 0.16;

  /// El filo de una pieza que tiene que verse (un contorno, un trazo).
  static const double filo = 0.45;

  /// El velo que atenúa lo de detrás de algo que se abre encima.
  static const double velo = 0.54;
}

/// ── Movimiento con nombre ──
class AppMovimiento {
  /// Un cambio de estado pequeño: un check, un color, un asa.
  static const Duration corto = Duration(milliseconds: 200);

  /// Un cambio que mueve algo de sitio: una hoja, una tarjeta que entra.
  static const Duration medio = Duration(milliseconds: 280);

  /// Un cuarto o una escena entera que aparece de golpe: el fundido de entrada.
  static const Duration entrada = Duration(milliseconds: 250);

  /// La curva de todo lo que entra o se mueve.
  static const Curve curva = Curves.easeOutCubic;
}

/// Colores que cambian según el tema equipado — úsalos con tokens(context)
class TokensContextuales {
  final Color primary,
      success,
      streak,
      points,
      bg,
      surface,
      surface2,
      text,
      textMuted;

  /// El verde cuando se pinta como TEXTO. Como relleno o icono basta con
  /// `success` (WCAG pide 3:1 ahí, no 4.5:1); es al escribir con él cuando
  /// hace falta la variante oscura. Sólo lo declaran las paletas donde el
  /// verde de relleno no llega a 4.5:1 sobre su propio fondo — en las
  /// oscuras `success` ya contrasta de sobra y es su propio valor.
  final Color successText;

  /// Igual que `successText` pero para `streak`. Mismo criterio: como relleno
  /// o icono vale `streak`; al escribir con él hace falta la variante que
  /// contrasta sobre el fondo de su propia paleta.
  final Color streakText;

  /// Igual que `streakText` pero para `points`: como icono, borde o brillo
  /// vale `points`; al escribir con él —el "+X pts" flotante, la cifra de
  /// puntos de un logro— hace falta la variante que contrasta sobre el fondo
  /// de su propia paleta.
  final Color pointsText;

  /// La capa por encima de `surface`. La usan las identidades que resuelven
  /// la elevación por luminosidad en vez de por sombra. Quien no la declare
  /// se queda en `surface` y no cambia nada.
  final Color surfaceAlta;

  /// Lo que se dibuja donde no hay nada: la pista de una barra o un anillo de
  /// progreso, la celda de un heatmap sin datos, el día de descanso, el día no
  /// seleccionado, la identidad que aún no se posee, el hueco de un avatar sin
  /// asset y la caja de un esqueleto de carga.
  ///
  /// Las dos primeras familias son «la mitad ausente de un par
  /// presente/ausente» y la última es «contenido que todavía no ha llegado».
  /// Comparten token a propósito: visualmente hacen lo mismo —marcar un hueco
  /// sin llamar la atención— y deben pesar igual, porque a menudo se ven en la
  /// misma pantalla. Lo que NO entra aquí es una superficie: si algo es una
  /// capa del sistema de estratos, su color es `surface2`, no éste.
  ///
  /// Existe porque `surface2` hacía dos trabajos a la vez —la capa hundida del
  /// sistema de estratos y éste—, y eran el mismo color sólo mientras todo iba
  /// encima de una superficie opaca. En cuanto el contenido se apoya en el
  /// fondo de la identidad dejan de serlo: `surface2` sobre el fondo de
  /// Profundidad da 1.13 y desaparece.
  ///
  /// Cada paleta declara el suyo en vez de calcularse con una fórmula común,
  /// porque la misma fórmula NO pesa igual en las tres: para llegar al mismo
  /// contraste sobre su propio `bg`, cada identidad necesita un valor distinto.
  /// Los tres valores están medidos a ~2.0 de contraste
  /// sobre el `bg` de su paleta, que es lo que hace que el estado apagado pese
  /// igual en todas.
  ///
  /// No se rige por WCAG 1.4.11: esto no es el contorno de un control, es la
  /// mitad vacía de una figura, y la información la dan el `Semantics` y la
  /// mitad llena. Un control que además use este color se gana su presencia
  /// con lo suyo —grosor, borde—, no subiendo el token.
  ///
  /// Quien no lo declare se queda en `surface2` y no cambia nada.
  final Color inactivo;

  /// El aro del estado vacío de un control: hoy el `CheckCircular`.
  ///
  /// A diferencia de [inactivo], esto SÍ se rige por WCAG 1.4.11 y se mide a
  /// 3.0 como mínimo: no es la mitad vacía de una figura, es el contorno del
  /// control, y es lo único que dice que ahí hay algo pulsable. Antes lo
  /// pintaba `surface2` sobre el fondo de la fila y no se veía bien en las
  /// identidades actuales.
  ///
  /// Cada paleta declara el suyo, medido sobre el fondo real de su fila y
  /// verificado contra los fondos de cada identidad. La alfa de `textMuted`
  /// que hace falta NO es la misma en todas.
  ///
  /// Quien no lo declare se queda en `surface2`, que es como estaba.
  final Color aroVacio;

  /// El aro del `CheckCircular` vacío (y su check insinuado, al 0.15), y el
  /// check de muestra de la vista previa de la tienda.
  ///
  /// Existe aparte de [aroVacio] porque éste lo comparten otros: el contorno
  /// del tema (`ColorScheme.outline`), las estrellas de valoración, el
  /// indicador de nivel y los campos. Subirlo a otro color los cambiaría a
  /// todos.
  ///
  /// Hoy ninguna identidad lo declara distinto: todas se quedan en su
  /// [aroVacio] (en Profundidad fue amarillo hasta T-187c; en el móvil un aro
  /// naranja en cada hábito por hacer se leía como un aviso). Se conserva el
  /// campo por si una identidad futura lo necesita.
  ///
  /// Quien no lo declare se queda en su [aroVacio].
  final Color aroCheck;

  /// La tinta que va ENCIMA de `primary` cuando `primary` es relleno: el texto
  /// de un botón lleno, el icono de un FAB.
  ///
  /// Se rige por AA de texto normal, 4.5, porque eso es lo que es: el texto de
  /// los botones es `labelLarge`, 14px, y no llega al umbral de texto grande
  /// ni siendo negrita. Antes era `Colors.white` y ninguna
  /// pasaba en ninguna identidad.
  ///
  /// Los valores son los que la landing ya declaraba como `--tinta`, ajustados
  /// donde era necesario para superar el contraste mínimo.
  ///
  /// Quien no lo declare se queda en blanco, que es como estaba.
  final Color tinta;

  /// `primary` cuando se pinta como TRAZO: un icono, un borde, el chevron de
  /// «Ver detalle», el foco de un campo, el cursor. Se rige por WCAG 1.4.11
  /// (3:1), no por AA de texto: para escribir con el acento está
  /// `successText`.
  ///
  /// Existe por Dulce: su rosa de relleno (#FF6FA5) da 2.60 / 2.33 / 2.14
  /// sobre surface / bg / surface2 y no vale como trazo. En las identidades
  /// oscuras `primary` ya contrasta de sobra y es su propio valor.
  ///
  /// Quien no lo declare se queda en `primary`.
  final Color primaryTrazo;

  /// El fondo de una nota al margen: hoy la `BurbujaContexto`.
  ///
  /// No es una capa del sistema de estratos —eso es `surface2`— sino el papel
  /// de algo que se pega encima y se lee como ajeno a la pantalla. Se separa
  /// porque en Dulce `surface2` es el papel algo más oscuro (`#F6EFE3`) y una
  /// nota de papel sobre papel no se separa de la pantalla: es la misma
  /// pantalla un tono más.
  ///
  /// Quien no lo declare se queda en `surface2`, que es como estaba.
  final Color fondoNota;

  /// Lo que marca un hábito semanal y lo que habla de días o semanas: el chip
  /// semanal, la cabecera «Esta semana», el objetivo programado.
  ///
  /// Existe aparte de [streak] porque en Neotokyo+ `streak` es el cian que
  /// pinta además toda la decoración, y el cian de los estados es sólo «lo
  /// hecho» ([success]). Cambiar `streak` arrastraría la decoración.
  ///
  /// Quien no lo declare se queda en [streak], que es como estaba.
  final Color semanal;

  /// [semanal] cuando se pinta como TEXTO. Mismo criterio que [streakText].
  ///
  /// Quien no lo declare se queda en [semanal], o en [streakText] si tampoco
  /// hay `semanal`.
  final Color semanalText;

  /// La tinta que va ENCIMA de `success` cuando `success` es relleno: el
  /// check hecho. Se rige por AA, 4.5.
  ///
  /// Existe porque en Neotokyo+ `success` es cian y el blanco sobre él da
  /// 1.54.
  ///
  /// Quien no lo declare se queda en blanco, que es como estaba.
  final Color tintaExito;

  const TokensContextuales({
    required this.primary,
    required this.success,
    required this.streak,
    required this.points,
    required this.bg,
    required this.surface,
    required this.surface2,
    required this.text,
    required this.textMuted,
    Color? successText,
    Color? streakText,
    Color? pointsText,
    Color? surfaceAlta,
    Color? inactivo,
    Color? aroVacio,
    Color? aroCheck,
    Color? tinta,
    Color? primaryTrazo,
    Color? fondoNota,
    Color? semanal,
    Color? semanalText,
    Color? tintaExito,
  }) : successText = successText ?? success,
       streakText = streakText ?? streak,
       pointsText = pointsText ?? points,
       surfaceAlta = surfaceAlta ?? surface,
       inactivo = inactivo ?? surface2,
       aroVacio = aroVacio ?? surface2,
       aroCheck = aroCheck ?? aroVacio ?? surface2,
       tinta = tinta ?? Colors.white,
       primaryTrazo = primaryTrazo ?? primary,
       fondoNota = fondoNota ?? surface2,
       semanal = semanal ?? streak,
       semanalText = semanalText ?? semanal ?? streakText ?? streak,
       tintaExito = tintaExito ?? Colors.white;
}

/// Los colores de la identidad "Profundidad", la de serie.
///
/// Viven aquí y no junto al resto del catálogo (`identidades_paleta.dart`)
/// porque son además el valor de arranque de [temaEquipadoNotifier], y este
/// fichero es la capa de abajo: no puede importar el catálogo sin montar un
/// ciclo. El catálogo los referencia, así que hay una sola definición.
const TokensContextuales tokensProfundidad = TokensContextuales(
  primary: Color(0xFF27C76F),
  success: Color(0xFF27C76F),
  streak: Color(0xFFFFB020),
  points: Color(0xFFFFB020),
  bg: Color(0xFF070D19),
  // Escala de tres capas, de más hundida a más elevada: surface2 (hundida,
  // 101B2F) → surface (base, 1E2E4C) → surfaceAlta (elevada, 2B4068). La
  // jerarquía la lleva la luminosidad, no un degradado entre dos extremos.
  // Contrastes verificados con WebAIM sobre estos fondos:
  // text 12.04 sobre base y 9.17 sobre elevada; textMuted 6.35 y 4.84;
  // primary 6.12 y 4.66; streak 7.41 y 5.64. Todos pasan AA.
  surface: Color(0xFF1E2E4C),
  surface2: Color(0xFF101B2F),
  surfaceAlta: Color(0xFF2B4068),
  text: Color(0xFFEEF2F6),
  // 9.11 sobre bg, 6.35 sobre surface, 8.07 sobre surface2 y 4.84 sobre
  // surfaceAlta. Antes era #C7CFDA, a 1.40 de `text`: no se apartaba.
  textMuted: Color(0xFFA3B3C9),
  // `textMuted` al 0.29 sobre `bg`, resuelto a opaco. 2.02 de contraste.
  inactivo: Color(0xFF3F4551),
  // `textMuted` al 0.70 sobre `bg`, resuelto a opaco: el mismo valor que la
  // rama de base propia (`_TrazoCheck.base`) ya calculaba al vuelo. 6.42 sobre
  // el cielo.
  aroVacio: Color(0xFF8D95A0),
  // 6.19 sobre el verde. El mismo valor que la landing.
  tinta: Color(0xFF04342C),
);

/// Las dos familias tipográficas de la identidad equipada.
///
/// Es el mínimo que necesita [AppTheme.deTema] para construir el `TextTheme`:
/// la identidad completa (radios, forma, ritmo) no pinta nada aquí.
class FuentesIdentidad {
  /// Titulares, cifras y etiquetas cortas.
  final String display;

  /// Texto de lectura.
  final String body;

  /// El peso de `body*`. Quicksand (Dulce) es fina: a 400 se pierde en el
  /// papel claro.
  final FontWeight pesoLectura;

  /// La familia de los nombres de ítem (`titleMedium`) y de los botones
  /// (`labelLarge`), si la identidad tiene una propia. Solo Dulce: Caveat, su
  /// manuscrita. Lo que se lee nunca va en ella (D-158).
  final String? nombres;

  /// Cuánto se agrandan los roles de [nombres]: una manuscrita se lee menos a
  /// igual tamaño.
  final double escalaNombres;

  /// La forma de la identidad. Los temas de Material (botones, diálogos,
  /// tarjetas, hojas) la leen de aquí: `deTema` sólo recibe colores y fuentes.
  final FormaIdentidad forma;

  const FuentesIdentidad({
    this.forma = FormaIdentidad.glass,
    required this.display,
    required this.body,
    this.pesoLectura = FontWeight.w400,
    this.nombres,
    this.escalaNombres = 1.0,
  });
}

/// La tipografía de "Profundidad", la de serie: Space Grotesk para los
/// titulares y Manrope para el cuerpo.
///
/// Vive aquí por lo mismo que [tokensProfundidad] —ver la nota de arriba—:
/// este fichero es la capa de abajo y no puede importar el catálogo.
const FuentesIdentidad fuentesProfundidad = FuentesIdentidad(
  display: 'Space Grotesk',
  body: 'Manrope',
);

/// La tipografía de la identidad equipada.
///
/// Existe porque [AppTheme.deTema] recibe colores, no identidades, y necesita
/// saber con qué letra escribir sin importar `identidades_paleta.dart`. Lo
/// escribe `aplicarIdentidadEquipada`, igual que [temaEquipadoNotifier], y
/// siempre antes que aquél: los dos describen la misma identidad y el color es
/// el que dispara el repintado.
///
/// **Nadie tiene que escuchar aquí.** Quien redibuja al equipar sigue siendo el
/// `ValueListenableBuilder` sobre [temaEquipadoNotifier] que cada app monta en
/// su `MaterialApp`; para cuando ése salta, este valor ya está puesto.
final ValueNotifier<FuentesIdentidad> fuentesEquipadasNotifier =
    ValueNotifier<FuentesIdentidad>(fuentesProfundidad);

/// Los colores de la identidad equipada. Fallback de arranque: "Profundidad",
/// hasta que `Equipamiento.cargarDeUsuario` resuelva lo que el usuario lleva
/// puesto de verdad.
///
/// Sigue existiendo —y sigue siendo la forma correcta de consumir color—
/// aunque ahora una identidad sea bastante más que sus colores: quien sólo
/// necesita pintar escucha aquí. Quien necesita tipografía, forma o radio
/// escucha `identidadEquipadaNotifier`, que mueve los dos a la vez.
final ValueNotifier<TokensContextuales> temaEquipadoNotifier =
    ValueNotifier<TokensContextuales>(tokensProfundidad);

TokensContextuales tokens(BuildContext context) => temaEquipadoNotifier.value;

/// ── ThemeData ──
class AppTheme {
  /// ThemeData para el tema actualmente equipado — un único look, construido
  /// a partir de sus tokens. Todas las paletas (básicas o premium) pasan por aquí.
  static ThemeData deTema(TokensContextuales t) {
    // El brillo sale del fondo de la identidad: Dulce es clara. Con
    // `Brightness.dark` fijo, todo lo que Material pinta sin color propio
    // —lo que se escribe en un TextField, el título de un diálogo, un
    // TextButton— salía claro sobre claro en Dulce (1.13 en el formulario
    // de hábito).
    final brillo = ThemeData.estimateBrightnessForColor(t.bg);

    // `fromSeed` sólo rellena los roles que aquí no se fijan (contenedores de
    // secondary y tertiary, error). Todo lo que se ve a menudo sale de los
    // tokens, y `surfaceTint` transparente quita el velo de color que
    // Material 3 pone encima de las superficies elevadas.
    final scheme =
        ColorScheme.fromSeed(seedColor: t.primary, brightness: brillo).copyWith(
          primary: t.primary,
          onPrimary: t.tinta,
          surface: t.surface,
          onSurface: t.text,
          onSurfaceVariant: t.textMuted,
          surfaceContainerLowest: t.surface,
          surfaceContainerLow: t.surface,
          surfaceContainer: t.surface,
          surfaceContainerHigh: t.surfaceAlta,
          surfaceContainerHighest: t.surface2,
          outline: t.aroVacio,
          outlineVariant: t.inactivo,
          inverseSurface: t.text,
          onInverseSurface: t.surface,
          surfaceTint: Colors.transparent,
        );

    // La letra sale de la identidad equipada, no del parámetro: `deTema`
    // recibe sólo colores y las apps la llaman así desde antes de que una
    // identidad fuera algo más que su paleta. El color de toda la escala es
    // `text`: la base de Material trae el blanco del tema oscuro.
    final fuentes = fuentesEquipadasNotifier.value;
    final pill = fuentes.forma == FormaIdentidad.pill;
    final tipografia = _tipografia(
      fuentes,
    ).apply(bodyColor: t.text, displayColor: t.text);

    // La forma de los botones sale de `formaBotonIdentidad`; en Dulce lleva el
    // trazo de 1,4.
    final id = identidadEquipadaNotifier.value;
    BorderSide trazoDulce(double grosor) => pill
        ? BorderSide(color: t.primaryTrazo, width: grosor)
        : BorderSide.none;
    final formaBoton = formaBotonIdentidad(id, lado: trazoDulce(1.4));
    const relleno = EdgeInsets.symmetric(
      horizontal: AppSpacing.md,
      vertical: 14,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: t.bg,
      textTheme: tipografia,
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: t.primaryTrazo,
        selectionHandleColor: t.primaryTrazo,
        selectionColor: t.primary.withValues(alpha: 0.30),
      ),
      appBarTheme: AppBarTheme(
        // Transparente para que se vea el fondo de la identidad (la nebulosa),
        // y sin `scrolledUnderElevation` Material 3 la tiñe al hacer scroll.
        // Ninguna pantalla lo pone a mano.
        backgroundColor: Colors.transparent,
        foregroundColor: t.text,
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
        // La hora y la batería, según el fondo de la identidad. Sin esto,
        // Material las deduce del fondo transparente (que toma por negro) y
        // salen blancas también en Dulce.
        systemOverlayStyle: iconosBarraEstado(
          iconosOscuros:
              ThemeData.estimateBrightnessForColor(t.bg) == Brightness.light,
        ),
        // Explícito y no heredado: Material saca el título del AppBar de
        // `titleLarge`, que en esta escala es la cabecera de grupo y vale 16.
        // El título de una pantalla es `headlineSmall`.
        titleTextStyle: tipografia.headlineSmall?.copyWith(color: t.text),
      ),
      // Explícito y no heredado, por el mismo motivo que `appBarTheme`: hoy
      // Material 3 saca el título del diálogo de `headlineSmall`, que en esta
      // escala vale 20 y es el valor correcto, pero eso es una decisión de
      // Material y puede cambiar de versión. Apuntándolo aquí, el título de
      // un diálogo es 20 porque lo dice esta escala, no porque coincida.
      //
      // La FORMA llega por `fuentes.forma`, no por el catálogo: `deTema` recibe
      // colores y fuentes, y este fichero es la capa de abajo, que no puede
      // importar el catálogo sin montar un ciclo.
      dialogTheme: DialogThemeData(
        shape: formaIdentidad(id, radio: id.radioHero, lado: trazoDulce(1.6)),
        // La capa elevada: en Profundidad, `surfaceAlta`; en las demás es
        // `surface`. Sin esto Material la sacaba de un esquema oscuro y en
        // Dulce el diálogo salía negro con el título a 1.36.
        backgroundColor: t.surfaceAlta,
        surfaceTintColor: Colors.transparent,
        titleTextStyle: tipografia.headlineSmall?.copyWith(color: t.text),
        contentTextStyle: tipografia.bodyMedium?.copyWith(color: t.text),
      ),
      // La hoja: la forma de la identidad, sólo arriba, y el mismo fondo en
      // las tres. El asa, a `apagado`.
      bottomSheetTheme: BottomSheetThemeData(
        // El velo: en Dulce, el texto de la identidad y no el negro de Material
        // (sobre crema salía gris sucio). En las otras, el de siempre.
        modalBarrierColor: pill
            ? t.text.withValues(alpha: AppOpacidad.apagado)
            : null,
        backgroundColor: t.surface,
        modalBackgroundColor: t.surface,
        surfaceTintColor: Colors.transparent,
        showDragHandle: true,
        dragHandleColor: t.textMuted.withValues(alpha: AppOpacidad.apagado),
        dragHandleSize: const Size(32, 4),
        shape: switch (id.forma) {
          FormaIdentidad.glass => RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(
              top: Radius.circular(id.radioHero),
            ),
          ),
          FormaIdentidad.chamfer => BordeChaflan(chaflan: id.chaflan),
          FormaIdentidad.pill => BordeLapiz(
            radio: id.radioHero,
            side: trazoDulce(1.6),
          ),
        },
      ),
      // El aviso va invertido: el color del texto de fondo y la superficie
      // como letra. Así se separa de la pantalla en las tres identidades.
      snackBarTheme: SnackBarThemeData(
        backgroundColor: t.text,
        contentTextStyle: tipografia.bodyMedium?.copyWith(color: t.surface),
        actionTextColor: t.surface,
      ),
      cardTheme: CardThemeData(
        color: t.surface,
        // Sin sombra a proposito. La profundidad la decide SuperficieIdentidad
        // por identidad — glass y chamfer sin sombra, pill con su filo a lápiz
        // y su sombra a rayas— y esta sombra negra global la contradecia en
        // todo Card de Material que no pasa por ahi (Logros, Login,
        // SkeletonCard).
        elevation: 0,
        shape: pill
            ? BordeLapiz(
                radio: AppRadius.lg,
                side: BorderSide(color: t.primaryTrazo, width: 1.6),
              )
            : RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppRadius.lg),
              ),
      ),
      // Una sola forma de botón por identidad (`formaBotonIdentidad`), 48 de
      // alto y la letra de `labelLarge` de la identidad.
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: t.primary,
          foregroundColor: t.tinta,
          minimumSize: const Size(48, 48),
          padding: relleno,
          shape: formaBoton,
          textStyle: tipografia.labelLarge,
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: t.primary,
          foregroundColor: t.tinta,
          minimumSize: const Size(48, 48),
          padding: relleno,
          shape: formaBoton,
          textStyle: tipografia.labelLarge,
        ),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: ButtonStyle(
          minimumSize: const WidgetStatePropertyAll(Size(48, 48)),
          padding: WidgetStatePropertyAll(relleno),
          shape: WidgetStatePropertyAll(formaBotonIdentidad(id)),
          textStyle: WidgetStatePropertyAll(tipografia.labelLarge),
          // Con `fromMap` (y no `resolveWith`): dos temas iguales tienen que ser
          // iguales con `==`, o `AnimatedTheme` anima el tema en cada
          // reconstrucción, también con «reducir movimiento».
          backgroundColor: WidgetStateProperty.fromMap({
            WidgetState.selected: t.primary.withValues(
              alpha: AppOpacidad.seleccion,
            ),
            WidgetState.any: null,
          }),
          foregroundColor: WidgetStateProperty.fromMap({
            WidgetState.selected: t.successText,
            WidgetState.any: t.text,
          }),
        ),
      ),
      // El acento ESCRITO: un botón de texto o de contorno es texto, 4.5:1.
      // `successText` es esa variante (en Dulce el rosa de relleno da 2.60
      // como texto; en las oscuras es el mismo acento de siempre).
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(foregroundColor: t.successText),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: t.successText,
          minimumSize: const Size(48, 48),
          padding: relleno,
          shape: formaBoton,
          textStyle: tipografia.labelLarge,
          side: pill ? trazoDulce(1.4) : null,
        ),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(color: t.primaryTrazo),
      inputDecorationTheme: InputDecorationTheme(
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.sm),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.sm),
          borderSide: BorderSide(color: t.primaryTrazo, width: 2),
        ),
        floatingLabelStyle: TextStyle(color: t.successText),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: t.primary,
        foregroundColor: t.tinta,
      ),
    );
  }

  /// La escala tipográfica de la identidad equipada.
  ///
  /// La escala se declara aquí entera —tamaño y peso— y es la misma para las
  /// identidades. Lo que cambia con la identidad es la familia, el peso de lo
  /// que se lee ([FuentesIdentidad.pesoLectura]) y, sólo en los nombres y los
  /// botones, una escala ([FuentesIdentidad.escalaNombres]): la letra
  /// manuscrita de Dulce se lee menos a igual tamaño. Ninguna identidad toca
  /// los tamaños de titular ni los de lectura.
  /// Los roles de titular, cifra y etiqueta corta (`display*`, `headline*`,
  /// `title*`) van en [FuentesIdentidad.display]; los de texto de lectura
  /// (`body*`, `label*`) en [FuentesIdentidad.body], que es SIEMPRE la más
  /// legible de la identidad. `titleMedium` (el nombre de ítem) y `labelLarge`
  /// (los botones) van en [FuentesIdentidad.nombres] si la identidad la tiene.
  ///
  /// `fontAcento` no entra aquí a propósito: es un detalle puntual que se
  /// invoca a mano donde toca, nunca una familia de uso general.
  ///
  /// Tamaño y peso se aplican ANTES de resolver la familia, y no después como
  /// se hacía: google_fonts carga un fichero por variante y elige cuál mirando
  /// el peso del estilo de partida, así que un `copyWith(fontWeight:)`
  /// posterior cambiaba el número pero seguía pintando con el fichero regular.
  ///
  /// Y aquí entra la familia, nada más. Las mayúsculas y el tracking de
  /// Neotokyo+ las aplica cada pantalla donde tienen sentido —el titular, un
  /// chip, una cifra—: metidas en el tema global,
  /// Neotokyo+ pondría en mayúsculas hasta el cuerpo de un artículo.
  static TextTheme tipografiaDe(FuentesIdentidad fuentes) =>
      _tipografia(fuentes);

  static TextTheme _tipografia(FuentesIdentidad fuentes) {
    final base = ThemeData.dark().textTheme;
    // El tamaño de un nombre de ítem o un botón, por la escala de su letra.
    double nombre(double tamano) =>
        fuentes.nombres == null ? tamano : tamano * fuentes.escalaNombres;
    final escala = base.copyWith(
      // ── Titulares — familia display ──────────────────────────────────────
      // La cifra. Hoy, el saldo de puntos de Tienda y Logros.
      displaySmall: base.displaySmall?.copyWith(
        fontSize: 32,
        fontWeight: FontWeight.w800,
      ),
      // Título de pantalla.
      headlineMedium: base.headlineMedium?.copyWith(
        fontSize: 24,
        fontWeight: FontWeight.w700,
      ),
      // Título de sección, y también el título del AppBar: `deTema` lo apunta
      // explícitamente en `appBarTheme`, porque el de Material es `titleLarge`
      // y aquí `titleLarge` vale otra cosa.
      headlineSmall: base.headlineSmall?.copyWith(
        fontSize: 20,
        fontWeight: FontWeight.w700,
      ),
      // Cabecera de grupo y título de estado vacío.
      titleLarge: base.titleLarge?.copyWith(
        fontSize: 16,
        fontWeight: FontWeight.w700,
      ),
      // Nombre de ítem: un hábito, un producto, un logro. Va en la display a
      // propósito —es lo que se nombra, no lo que se lee—, salvo que la
      // identidad tenga una letra para los nombres (Dulce).
      titleMedium: base.titleMedium?.copyWith(
        fontSize: nombre(16),
        fontWeight: FontWeight.w700,
      ),
      // Antetítulo: la etiqueta que encabeza un grupo. El tracking es suyo,
      // no de quien lo usa.
      titleSmall: base.titleSmall?.copyWith(
        fontSize: 12,
        fontWeight: FontWeight.w800,
        letterSpacing: 1,
      ),
      // Título grande. Hoy sólo la pantalla de elección de identidad, que
      // titula por encima de un título de pantalla normal. Ocupa el hueco que
      // este comentario reservaba: el 22 estaba escrito a mano allí, fuera de
      // la escala y sin familia de titulares.
      // La escala de titulares va en pasos de 4 (16/20/24/28): con pasos de 2
      // no se distinguían.
      headlineLarge: base.headlineLarge?.copyWith(
        fontSize: 28,
        fontWeight: FontWeight.w700,
      ),
      // `displayLarge` y `displayMedium` siguen sin uso y sin tamaño
      // declarado, para que quepa algo mayor el día que haga falta.

      // ── Cuerpo — familia body ────────────────────────────────────────────
      // Texto largo, y título de `ListTile`, que hereda de aquí.
      bodyLarge: base.bodyLarge?.copyWith(
        fontSize: 16,
        fontWeight: fuentes.pesoLectura,
      ),
      // Texto corriente.
      bodyMedium: base.bodyMedium?.copyWith(
        fontSize: 14,
        fontWeight: fuentes.pesoLectura,
      ),
      // Metadato y subtítulo.
      bodySmall: base.bodySmall?.copyWith(
        fontSize: 12,
        fontWeight: fuentes.pesoLectura,
      ),
      // Botones.
      labelLarge: base.labelLarge?.copyWith(
        fontSize: nombre(14),
        fontWeight: FontWeight.w600,
      ),
      // Chips y contadores.
      labelMedium: base.labelMedium?.copyWith(
        fontSize: 12,
        fontWeight: FontWeight.w600,
      ),
      // Micro-etiqueta: el pie de una cifra, la leyenda de un heatmap. Es el
      // suelo de la escala, igual en las tres. No hay nada por debajo: si algo
      // pide menos de 11, el problema es el sitio, no el tamaño.
      labelSmall: base.labelSmall?.copyWith(
        fontSize: 11,
        fontWeight: FontWeight.w600,
      ),
    );

    // Una pasada por familia sobre la misma escala: cada una devuelve los
    // quince roles en la suya, y de cada una se conservan los que le tocan.
    final display = GoogleFonts.getTextTheme(fuentes.display, escala);
    final cuerpo = GoogleFonts.getTextTheme(fuentes.body, escala);
    final nombres = switch (fuentes.nombres) {
      final familia? => GoogleFonts.getTextTheme(familia, escala),
      null => null,
    };

    return TextTheme(
      displayLarge: display.displayLarge,
      displayMedium: display.displayMedium,
      displaySmall: display.displaySmall,
      headlineLarge: display.headlineLarge,
      headlineMedium: display.headlineMedium,
      headlineSmall: display.headlineSmall,
      titleLarge: display.titleLarge,
      titleMedium: (nombres ?? display).titleMedium,
      titleSmall: display.titleSmall,
      bodyLarge: cuerpo.bodyLarge,
      bodyMedium: cuerpo.bodyMedium,
      bodySmall: cuerpo.bodySmall,
      labelLarge: (nombres ?? cuerpo).labelLarge,
      labelMedium: cuerpo.labelMedium,
      labelSmall: cuerpo.labelSmall,
    );
  }
}
