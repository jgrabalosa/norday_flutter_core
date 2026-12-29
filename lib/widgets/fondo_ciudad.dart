import 'dart:math';

import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../theme/identidad_paleta.dart';
import '../theme/progreso_dia.dart';

/// Un edificio del perfil de la ciudad de Neotokyo+.
///
/// [x] y [ancho] son fracciones del ancho de la pantalla; [alto] es una
/// fracción de la banda de ciudad, no de la pantalla. Normalizado para que el
/// mismo perfil valga a cualquier tamaño, igual que las estrellas de
/// Profundidad.
class _Bloque {
  final double x;
  final double ancho;
  final double alto;

  const _Bloque({required this.x, required this.ancho, required this.alto});
}

/// El perfil de la ciudad, escrito a mano y no generado.
///
/// En Profundidad las 44 estrellas salen de un `Random(7)` porque da igual
/// dónde caiga cada una. Aquí no: un perfil urbano tiene ritmo —torres altas
/// y estrechas junto a bloques bajos y anchos— y eso se elige, no se sortea.
/// Además así no hay semilla que pueda cambiar de significado entre versiones
/// de Dart.
///
/// Empieza en -0.02 y acaba pasado el 1.0 a propósito: la ciudad se sale por
/// los dos lados y no enseña sus extremos.
const List<_Bloque> _bloques = [
  _Bloque(x: -0.0200, ancho: 0.1007, alto: 0.6918),
  _Bloque(x: 0.0998, ancho: 0.1019, alto: 0.6555),
  _Bloque(x: 0.2168, ancho: 0.0766, alto: 0.6583),
  _Bloque(x: 0.3089, ancho: 0.1314, alto: 0.3659),
  _Bloque(x: 0.4519, ancho: 0.0682, alto: 0.8668),
  _Bloque(x: 0.5364, ancho: 0.0638, alto: 0.9875),
  _Bloque(x: 0.6198, ancho: 0.1189, alto: 0.7309),
  _Bloque(x: 0.7485, ancho: 0.0614, alto: 0.6699),
  _Bloque(x: 0.8186, ancho: 0.0771, alto: 0.4694),
  _Bloque(x: 0.9041, ancho: 0.1018, alto: 0.6084),
];

/// Qué parte de la pantalla ocupa la ciudad, medida desde abajo.
///
/// Subida de 0.42 a 0.60: a 0.42 la silueta se leía como un zócalo decorativo
/// al pie de la pantalla. A 0.60 se mete en la zona de la lista y la ciudad
/// pasa a ser el sitio donde ocurre la pantalla, que es lo que Neotokyo+
/// quiere decir. El perfil no cambia: las alturas de `_bloques` son
/// fracciones de esta banda, así que sube entero conservando su ritmo.
///
/// Las tarjetas secundarias de Neotokyo+ son transparentes desde la v0.40.0
/// (decisión de Quim, 18-oct); las protagonistas siguen opacas a propósito. El
/// aro del check tiene su base propia (`colorBase`), así que ya no depende de
/// que la tarjeta sea opaca.
const double _bandaCiudad = 0.60;

/// La rejilla de ventanas, en píxeles lógicos y NO normalizada.
///
/// Es deliberado: si el tamaño de la ventana fuese una fracción de la
/// pantalla, en un móvil alto saldrían estiradas —5 de ancho por 17 de alto,
/// medido—. En píxeles se mantienen cuadradas y sólo cambia cuántas caben,
/// que es justo lo que hace una ciudad de verdad al alejarse.
const double _ventanaAncho = 4.0;
const double _ventanaAlto = 6.0;
const double _pasoX = 10.0;
const double _pasoY = 14.0;
const double _margenLateral = 5.0;
const double _margenSuperior = 8.0;

/// Amarillo de ventana encendida. Literal y no token, como el azul de nebulosa
/// de `FondoEstelar`: ninguna paleta tiene un amarillo, y éste es de la
/// ciudad, no de la identidad.
const Color _amarilloVentana = Color(0xFFFFE347);

/// Decide, sin guardar nada, si una ventana concreta está encendida.
///
/// La web baraja un array de ventanas y enciende las N primeras. Aquí no se
/// puede: cuántas ventanas hay depende del tamaño de la pantalla, así que un
/// array barajado de longitud fija no valdría. Esto da un valor estable en
/// 0..1 para cada posición, y se enciende si cae por debajo de la fracción.
/// Mismo efecto disperso, sin estado, y correcto a cualquier tamaño.
double _ruido(int bloque, int columna, int fila) {
  var h = (bloque * 73856093) ^ (columna * 19349663) ^ (fila * 83492791);
  h = h & 0x7FFFFFFF;
  h = (h ^ (h >> 13)) * 1274126177;
  h = h & 0x7FFFFFFF;
  return (h % 100000) / 100000.0;
}

/// Qué fracción de las ventanas va encendida con este progreso.
///
/// El 0.55 es el mismo tope que usa la landing: ni con el día entero
/// completado se enciende la ciudad al completo. Una ciudad con TODAS las
/// ventanas dadas no parece una ciudad viva, parece un error.
///
/// Con `total` a cero la fracción es cero, pero los edificios SÍ se pintan:
/// los bloques son el equivalente del cielo, no del progreso.
double _fraccionDe(ProgresoDia p) => p.total > 0 ? p.avance * 0.55 : 0.0;

/// Las «ventanas de ambiente» (T-236, H38; propuesta para probar): unas pocas
/// ventanas que se encienden y se apagan despacio por su cuenta, sin relación
/// con el progreso. Ajustes aquí; para quitarlas, `_ventanasAmbiente = 0`.
const int _ventanasAmbiente = 9;
const int _semillaAmbiente = 38;
const int _periodoMinimo = 5;
const int _periodoMaximo = 11;

/// Lo que dura el fundido de encendido y de apagado, en segundos.
const double _fundidoAmbiente = 0.8;

/// Alfa de una ventana de ambiente a pleno (antes de la atenuación).
const double _alfaAmbiente = 0.25;

/// Los periodos son segundos enteros, así que el bucle del controlador, que dura
/// el mínimo común múltiplo de 5..11, empalma sin salto.
const int _bucleAmbienteSegundos = 27720;

/// Una ventana de ambiente: dónde (bloque y posición relativa en su rejilla) y
/// cuándo (periodo y fase en segundos).
class _Ambiente {
  final int bloque;
  final double u;
  final double v;
  final int periodo;
  final double fase;

  const _Ambiente(this.bloque, this.u, this.v, this.periodo, this.fase);
}

final List<_Ambiente> _ambiente = () {
  final azar = Random(_semillaAmbiente);
  return [
    for (var i = 0; i < _ventanasAmbiente; i++)
      () {
        final periodo =
            _periodoMinimo + azar.nextInt(_periodoMaximo - _periodoMinimo + 1);
        return _Ambiente(
          // 3 y 10 son primos entre sí: cada ventana en un edificio distinto.
          (i * 3) % _bloques.length,
          azar.nextDouble(),
          azar.nextDouble(),
          periodo,
          azar.nextDouble() * periodo,
        );
      }(),
  ];
}();

/// Cuánta luz (0..1) tiene una ventana de ambiente a los [segundos] dados:
/// encendida la primera mitad de su periodo, con un fundido de
/// [_fundidoAmbiente] al encenderse y otro al apagarse, y apagada la segunda.
double _luzAmbiente(_Ambiente a, double segundos) {
  final ciclo = (segundos + a.fase) % a.periodo;
  final mitad = a.periodo / 2;
  if (ciclo >= mitad) return 0.0;
  return min(1.0, min(ciclo, mitad - ciclo) / _fundidoAmbiente);
}

/// Un solo parpadeo de neón al encenderse una ventana: se enciende, se va un
/// instante y vuelve para quedarse. Una vez y nada más: por debajo de los tres
/// destellos por segundo de WCAG 2.3.1.
double _parpadeo(double v) {
  if (v < 0.25) return v / 0.25;
  if (v < 0.45) return 0.15;
  return 1.0;
}

/// La ciudad de Neotokyo+: un perfil de edificios cuyas ventanas se encienden
/// con el progreso del día.
///
/// NO se exporta en el barrel. La puerta es `FondoIdentidad`.
///
/// A diferencia de `FondoEstelar`, este widget SÍ escucha el progreso: en
/// Neotokyo+ el fondo y la capa de progreso son la misma cosa —la ciudad es el
/// fondo y sus ventanas son el progreso—, así que no hace falta la capa de
/// delante.
///
/// Al marcar, las ventanas que se acaban de encender hacen un parpadeo de neón
/// (ver [_parpadeo]). Sólo cuando el avance sube en el mismo día: moverse por
/// la tira o deshacer no es un gesto. Con «Quitar animaciones», nada.
class FondoCiudad extends StatefulWidget {
  /// Los colores de la identidad, que los da el despachador.
  final TokensContextuales tokens;

  /// Ver [NivelFondo].
  final NivelFondo nivel;

  /// Las líneas de neón de las azoteas. Debajo de un texto, no: cruzan las
  /// letras como un tachado.
  final bool conCantos;

  const FondoCiudad({
    super.key,
    required this.tokens,
    required this.nivel,
    this.conCantos = true,
  });

  @override
  State<FondoCiudad> createState() => _FondoCiudadState();
}

class _FondoCiudadState extends State<FondoCiudad>
    with TickerProviderStateMixin {
  late final AnimationController _gesto = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 600),
    value: 1,
  );

  /// El bucle de las ventanas de ambiente, aparte del gesto. Su valor, por
  /// [_bucleAmbienteSegundos], son los segundos.
  late final AnimationController _bucle = AnimationController(
    vsync: this,
    duration: const Duration(seconds: _bucleAmbienteSegundos),
  );

  bool _sinMovimiento = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Con «reducir movimiento» no corre ningún ticker: las ventanas quedan
    // quietas (ver [_luzAmbiente] y el painter).
    _sinMovimiento = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (_sinMovimiento) {
      _bucle.stop();
    } else if (!_bucle.isAnimating) {
      _bucle.repeat();
    }
  }

  ProgresoDia _progreso = progresoDiaNotifier.value;

  /// La fracción encendida ANTES del último marcado. Las ventanas entre ésta y
  /// la actual son las nuevas. `null` si no hay nada nuevo que animar.
  double? _desde;

  /// La ciudad más apagada, que es como Neotokyo+ dice "esto está más lejos".
  /// La misma atenuación que Profundidad aplica a su cielo (H38: 0,8), y por
  /// el mismo motivo: es la misma ciudad, no otra.
  double get _atenuacion =>
      widget.nivel == NivelFondo.mundo ? 1.0 : atenuacionFondoHabitacion;

  @override
  void initState() {
    super.initState();
    progresoDiaNotifier.addListener(_alCambiar);
  }

  void _alCambiar() {
    if (!mounted) return;
    final nuevo = progresoDiaNotifier.value;
    final sube =
        nuevo.fecha == _progreso.fecha && nuevo.avance > _progreso.avance;
    final sinMovimiento = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final antes = _progreso;
    setState(() {
      _progreso = nuevo;
      _desde = sube && !sinMovimiento ? _fraccionDe(antes) : null;
    });
    if (_desde != null) {
      _gesto.forward(from: 0);
    } else {
      _gesto.value = 1;
    }
  }

  @override
  void dispose() {
    progresoDiaNotifier.removeListener(_alCambiar);
    _gesto.dispose();
    _bucle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([_gesto, _bucle]),
      builder: (context, _) => CustomPaint(
        painter: _FondoCiudadPainter(
          widget.tokens,
          _atenuacion,
          _progreso,
          conCantos: widget.conCantos,
          desde: _desde,
          gesto: _gesto.value,
          segundos: _bucle.value * _bucleAmbienteSegundos,
          quieto: _sinMovimiento,
        ),
      ),
    );
  }
}

class _FondoCiudadPainter extends CustomPainter {
  final TokensContextuales tokens;
  final double atenuacion;
  final ProgresoDia progreso;

  /// Ver [FondoCiudad.conCantos].
  final bool conCantos;

  /// Ver `_FondoCiudadState._desde`.
  final double? desde;

  /// De 0 a 1, el recorrido del parpadeo de las ventanas nuevas.
  final double gesto;

  /// El tiempo del bucle de las ventanas de ambiente, en segundos.
  final double segundos;

  /// Sin movimiento: la mitad de las ventanas de ambiente encendidas (las de
  /// índice par) y quietas.
  final bool quieto;

  const _FondoCiudadPainter(
    this.tokens,
    this.atenuacion,
    this.progreso, {
    this.conCantos = true,
    this.desde,
    this.gesto = 1.0,
    this.segundos = 0.0,
    this.quieto = false,
  });

  /// Las ventanas de ambiente, encima de la ciudad. Una que cae en una ventana
  /// ya encendida por el progreso no se pinta: esas no cambian de significado.
  void _pintarAmbiente(
    Canvas canvas,
    Size size,
    double fraccion,
    double suelo,
    double banda,
  ) {
    for (var k = 0; k < _ambiente.length; k++) {
      final a = _ambiente[k];
      final luz = quieto ? (k.isEven ? 1.0 : 0.0) : _luzAmbiente(a, segundos);
      if (luz <= 0) continue;
      final b = _bloques[a.bloque];
      final izquierda = b.x * size.width;
      final ancho = b.ancho * size.width;
      final arriba = suelo - b.alto * banda;

      var columnas = 0;
      for (
        var vx = izquierda + _margenLateral;
        vx + _ventanaAncho <= izquierda + ancho - _margenLateral;
        vx += _pasoX
      ) {
        columnas++;
      }
      var filas = 0;
      for (
        var vy = arriba + _margenSuperior;
        vy + _ventanaAlto <= suelo;
        vy += _pasoY
      ) {
        filas++;
      }
      if (columnas == 0 || filas == 0) continue;

      final columna = min(columnas - 1, (a.u * columnas).floor());
      final fila = min(filas - 1, (a.v * filas).floor());
      if (_ruido(a.bloque, columna, fila) < fraccion) continue;

      canvas.drawRect(
        Rect.fromLTWH(
          izquierda + _margenLateral + columna * _pasoX,
          arriba + _margenSuperior + fila * _pasoY,
          _ventanaAncho,
          _ventanaAlto,
        ),
        Paint()
          ..color = tokens.textMuted.withValues(
            alpha: _alfaAmbiente * atenuacion * luz,
          ),
      );
    }
  }

  /// Ver [_fraccionDe].
  double get _fraccionEncendida => _fraccionDe(progreso);

  @override
  void paint(Canvas canvas, Size size) {
    final banda = size.height * _bandaCiudad;
    final suelo = size.height;

    final pinturaBloque = Paint()
      ..color = tokens.surface2.withValues(alpha: atenuacion);

    // Apagada y encendida se preparan una vez y se reutilizan: hay varios
    // cientos de ventanas y crear un Paint por ventana se nota.
    final apagada = Paint()
      ..color = _amarilloVentana.withValues(alpha: 0.04 * atenuacion);
    final encendida = Paint()
      ..color = _amarilloVentana.withValues(alpha: 0.80 * atenuacion);

    // El halo de las ventanas encendidas. Alfa 0.10 y NO más: a 0.15 el
    // `textMuted` de la identidad cae a 4.45 sobre el bloque y se sale de AA;
    // a 0.10 se queda en 5.15. La ventana en sí puede ir a 0.80 porque mide
    // 4x6 px y el texto la cruza como una mota; un halo tiene el tamaño de
    // una letra y por eso a él sí le aplica el límite.
    final halo = Paint()
      ..color = _amarilloVentana.withValues(alpha: 0.10 * atenuacion)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4.0);

    // El canto iluminado del edificio. Es una LÍNEA, no una superficie: no
    // aclara ningún área donde pueda caer texto, que es justo lo que impide
    // subir el halo de arriba. Alterna el rosa y el tercer color de la
    // identidad (el cian): la tríada del neón también en la silueta. Solo sin
    // texto encima ([conCantos]).
    final canto = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..color = tokens.primary.withValues(alpha: 0.45 * atenuacion);
    final cantoAcento = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..color = tokens.streak.withValues(alpha: 0.45 * atenuacion);

    final fraccion = _fraccionEncendida;

    for (var i = 0; i < _bloques.length; i++) {
      final b = _bloques[i];
      final izquierda = b.x * size.width;
      final ancho = b.ancho * size.width;
      final alto = b.alto * banda;
      final arriba = suelo - alto;

      canvas.drawRect(
        Rect.fromLTWH(izquierda, arriba, ancho, alto),
        pinturaBloque,
      );
      if (conCantos) {
        canvas.drawLine(
          Offset(izquierda, arriba),
          Offset(izquierda + ancho, arriba),
          i.isEven ? canto : cantoAcento,
        );
      }

      var columna = 0;
      for (
        var vx = izquierda + _margenLateral;
        vx + _ventanaAncho <= izquierda + ancho - _margenLateral;
        vx += _pasoX
      ) {
        var fila = 0;
        for (
          var vy = arriba + _margenSuperior;
          vy + _ventanaAlto <= suelo;
          vy += _pasoY
        ) {
          final rectVentana = Rect.fromLTWH(
            vx,
            vy,
            _ventanaAncho,
            _ventanaAlto,
          );
          final ruido = _ruido(i, columna, fila);
          final estaEncendida = ruido < fraccion;
          // Una ventana recién encendida parpadea; las demás, fijas.
          final esNueva = estaEncendida && desde != null && ruido >= desde!;
          final luz = esNueva ? _parpadeo(gesto) : 1.0;
          if (estaEncendida && luz > 0.5) {
            canvas.drawRect(rectVentana.inflate(3.0), halo);
          }
          if (estaEncendida && luz < 1.0) {
            canvas.drawRect(rectVentana, apagada);
            canvas.drawRect(
              rectVentana,
              Paint()
                ..color = _amarilloVentana.withValues(
                  alpha: 0.80 * atenuacion * luz,
                ),
            );
          } else {
            canvas.drawRect(rectVentana, estaEncendida ? encendida : apagada);
          }
          fila++;
        }
        columna++;
      }
    }
    _pintarAmbiente(canvas, size, fraccion, suelo, banda);
  }

  // Mismo motivo que en `_FondoEstelarPainter`: `TokensContextuales` no define
  // `operator ==`, así que se comparan los campos que el painter usa de
  // verdad. `ProgresoDia` sí lo define, así que ése se compara entero.
  @override
  bool shouldRepaint(covariant _FondoCiudadPainter oldDelegate) =>
      oldDelegate.tokens.surface2 != tokens.surface2 ||
      oldDelegate.tokens.primary != tokens.primary ||
      oldDelegate.tokens.streak != tokens.streak ||
      oldDelegate.atenuacion != atenuacion ||
      oldDelegate.conCantos != conCantos ||
      oldDelegate.progreso != progreso ||
      oldDelegate.desde != desde ||
      oldDelegate.gesto != gesto ||
      oldDelegate.tokens.textMuted != tokens.textMuted ||
      oldDelegate.segundos != segundos ||
      oldDelegate.quieto != quieto;
}
