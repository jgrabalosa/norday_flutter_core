import 'package:flutter/material.dart';

import 'app_theme.dart';

/// Cómo se resuelve visualmente una tarjeta/superficie de esta identidad.
/// No hay "default": cada identidad declara la suya explícitamente.
enum FormaIdentidad {
  /// Profundidad — degradado + sombra en 3 capas + inset highlight.
  glass,

  /// Neotokyo+ — esquina cortada real vía clip-path.
  chamfer,

  /// Dulce — radio casi total, sombra de color "glow".
  pill,
}

/// Qué se pinta detrás de las pantallas de esta identidad, y qué dibuja su
/// capa de progreso.
///
/// Separado de [FormaIdentidad] a propósito, aunque hoy sean uno a uno:
/// `forma` dice cómo se resuelve una tarjeta y esto dice qué hay detrás de la
/// pantalla entera. Confundirlos es lo que haría que tocar una superficie
/// cambiase el cielo sin querer.
enum FondoIdentidadTipo {
  /// Profundidad — campo estelar y constelación del día.
  cielo,

  /// Neotokyo+ — una ciudad cuyas ventanas se encienden con el progreso.
  ciudad,

  /// Dulce — burbujas que se acumulan con el progreso.
  acumulacion,
}

/// Cuánta luz conserva el fondo en el nivel [NivelFondo.habitacion], igual en
/// los tres fondos. H38: subió de 0,55 a 0,8 porque las pantallas secundarias
/// se veían «poco acompañadas». Un solo sitio para ajustarlo o revertirlo.
const double atenuacionFondoHabitacion = 0.8;

/// A qué distancia está el mundo en esta pantalla.
///
/// No es un número a propósito. La atenuación con la que Profundidad apaga su cielo
/// sólo significa algo para un campo de estrellas: Neotokyo+ apagará su ciudad.
/// Aquí se dice el nivel; la traducción es de cada
/// identidad.
enum NivelFondo {
  /// Nivel 1 — las pestañas del shell y las pantallas de mucho cielo. El mundo
  /// entero.
  mundo,

  /// Nivel 2 — lo que se abre encima con `Navigator.push`: Colección, Logros,
  /// Tienda, Perfil y Mascota. Habitaciones del mismo mundo.
  habitacion,
}

/// Una identidad completa: color, tipografía, radios, forma y tiempo.
///
/// El paso anterior del sistema sólo tenía color (`TokensContextuales`), y eso
/// hacía que dos temas distintos fueran la misma pantalla repintada. Aquí el
/// color es sólo uno de los cinco ejes: cambiar de identidad cambia también
/// con qué letra se escribe, cuánto se redondea, cómo se resuelve una
/// superficie y a qué ritmo respira la pantalla.
///
/// `tokens` sigue siendo el modelo de color de siempre, sin tocar: quien hoy
/// sólo consume color no se entera de que existe nada de esto.
class IdentidadPaleta {
  /// Código de producto en el catálogo de tienda — el mismo que manda el
  /// backend en el inventario. Nada de ids cableados en el cliente.
  final String codigo;

  /// Nombre visible, ej. "Neotokyo+".
  final String nombre;

  /// Los colores — el modelo existente, sin tocar.
  final TokensContextuales tokens;

  /// Familia para títulos, cifras, chips y UI corta. Es la única que admite
  /// mayúsculas, tracking o itálica.
  ///
  /// Los nombres son los de Google Fonts tal cual (`GoogleFonts.getFont`
  /// resuelve por este string): si no coincide exactamente, no hay fuente.
  final String fontDisplay;

  /// Familia del cuerpo. Es SIEMPRE la más legible de la identidad — nunca
  /// mayúsculas, tracking ni itálica: esas variaciones son sólo para
  /// [fontDisplay], jamás para párrafos largos.
  final String fontBody;

  /// Familia de un detalle puntual y único de la identidad (ej. Caveat en
  /// Dulce). Nunca de uso general: si aparece dos veces en una pantalla, se
  /// está usando mal.
  final String? fontAcento;

  /// El peso de `body*`: más de 400 si la letra de lectura es fina.
  final FontWeight pesoLectura;

  /// Familia de los nombres de ítem (`titleMedium`: un hábito, un producto, un
  /// logro) y de los botones (`labelLarge`). `null`, las de siempre. Dulce pone
  /// aquí su manuscrita: tiene encanto en una palabra y cansa en un párrafo
  /// (D-158).
  final String? fontNombres;

  /// Multiplica el tamaño de lo que va en [fontNombres]. Existe porque las
  /// letras manuscritas son más pequeñas a igual tamaño.
  final double escalaNombres;

  /// Radio del elemento protagonista de la pantalla: tarjeta de identidad,
  /// burbuja de mascota, tarjeta de swipe.
  final double radioHero;

  /// Radio de listas y tarjetas de contenido: un hábito, una fila de lista.
  final double radioSecundario;

  /// Corte de la esquina. Sólo se usa si [forma] es [FormaIdentidad.chamfer].
  ///
  /// Token único a propósito: el mismo valor en las cuatro apariciones (badge,
  /// burbuja, chip, tarjeta). Antes salían valores distintos por descuido y el
  /// corte dejaba de leerse como un rasgo de la identidad.
  final double chaflan;

  /// Espaciado de letra de una etiqueta corta en MAYÚSCULAS (chip, etiqueta
  /// de campo, pestaña, nota, nombre en la tienda), en fracción del tamaño de
  /// la letra (em). Sólo lo usa la identidad que escribe en mayúsculas; las
  /// demás lo dejan a 0.
  ///
  /// Un solo valor para todas: antes había cinco escritos a mano (0.6, 1.1,
  /// 1.2 y 1.4 px) y el rasgo dejaba de leerse como de la identidad.
  final double espaciadoEtiqueta;

  /// Espaciado de letra de un titular grande en MAYÚSCULAS (la celebración de
  /// nivel), en em. Más cerrado que el de etiqueta: a 40 px, 0.10 em
  /// desmontaría la palabra.
  final double espaciadoTitular;

  /// El espaciado de etiqueta en píxeles para una letra de [tamano].
  double espaciadoEtiquetaPara(double tamano) => espaciadoEtiqueta * tamano;

  /// El espaciado de titular en píxeles para una letra de [tamano].
  double espaciadoTitularPara(double tamano) => espaciadoTitular * tamano;

  /// Cómo se pinta una superficie en esta identidad.
  final FormaIdentidad forma;

  /// Qué hay detrás de las pantallas de esta identidad.
  final FondoIdentidadTipo fondo;

  /// El ritmo del gesto propio de la identidad (breathing, flicker, bloom,
  /// jelly). Aquí sólo vive el dato: cada pantalla que lo consuma tiene que
  /// respetar `MediaQuery.of(context).disableAnimations`, igual que ya hace
  /// `MascotaAnimadaViva`.
  final Duration duracionAnimacionFirma;

  /// Cuánto dura una transición puntual en esta identidad: una fila que se
  /// hunde al completarse, un elemento que cambia de sitio.
  ///
  /// NO confundir con [duracionAnimacionFirma], que es el periodo de un bucle
  /// en reposo (2,4-4 s). Esto es un gesto que empieza y acaba, y vive en el
  /// orden de los 200-400 ms. Son dos conceptos distintos y separados a
  /// propósito: ajustar el latido de un halo no debe cambiar cómo cae una fila.
  ///
  /// Quien no lo declare se queda en 280 ms y no cambia nada.
  final Duration duracionTransicion;

  /// La curva de esa transición. Es lo que hace que el movimiento se lea como
  /// identidad y no sólo como velocidad: Dulce rebota al aterrizar, Neotokyo+
  /// para en seco.
  ///
  /// Quien no lo declare se queda en `Curves.easeOutCubic`.
  final Curve curvaTransicion;

  /// Colores de la insignia «Nuevo» de la tienda (marketing, contraste ≥ 5,8:1).
  final Color insigniaNuevoFondo;
  final Color insigniaNuevoTexto;

  /// Colores de la insignia «Temporada» de la tienda.
  final Color insigniaTemporadaFondo;
  final Color insigniaTemporadaTexto;

  const IdentidadPaleta({
    required this.insigniaNuevoFondo,
    required this.insigniaNuevoTexto,
    required this.insigniaTemporadaFondo,
    required this.insigniaTemporadaTexto,
    required this.codigo,
    required this.nombre,
    required this.tokens,
    required this.fontDisplay,
    required this.fontBody,
    this.fontAcento,
    this.pesoLectura = FontWeight.w400,
    this.fontNombres,
    this.escalaNombres = 1.0,
    required this.radioHero,
    required this.radioSecundario,
    this.chaflan = 10.0,
    this.espaciadoEtiqueta = 0.0,
    this.espaciadoTitular = 0.0,
    required this.forma,
    required this.fondo,
    required this.duracionAnimacionFirma,
    this.duracionTransicion = const Duration(milliseconds: 280),
    this.curvaTransicion = Curves.easeOutCubic,
  });
}

/// El tamaño [base] en la letra de los nombres y los botones de esta identidad.
/// Para los pocos que no salen de la escala del tema.
double tamanoNombres(IdentidadPaleta id, double base) =>
    id.fontNombres == null ? base : base * id.escalaNombres;
