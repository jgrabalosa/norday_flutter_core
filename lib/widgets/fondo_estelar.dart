import 'dart:math';

import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../theme/identidad_paleta.dart';

// ── Ajustes del cielo (H38) ────────────────────────────────────────────────
// Propuesta para probar en el móvil: todo lo que se quiera tocar está aquí.

/// Estrellas pequeñas añadidas a las 44 de siempre.
const int _numPequenas = 60;

/// Estrellas destacadas (con halo y destello en cruz).
const int _numDestacadas = 6;

/// El bucle del reloj, en segundos. 420 = mcm(3..7): cada estrella da un
/// número entero de ciclos de parpadeo y el bucle no tiene salto.
const double _bucleSegundos = 420.0;

/// Ciclo de parpadeo de cada estrella: 3 a 7 s (se reparte `_bucleSegundos / n`).
const int _ciclosMin = 60; // 420 / 60 = 7 s
const int _ciclosMax = 140; // 420 / 140 = 3 s

/// Alfa mínimo del parpadeo, como fracción de la opacidad de la estrella.
const double _parpadeoMinNormal = 0.75;
const double _parpadeoMinDestacada = 0.85;

/// Halo y destello de las destacadas.
const double _radioHalo = 10.0;
const double _alfaHalo = 0.35;
const double _largoDestello = 14.0;
const double _alfaDestello = 0.55;
const double _grosorDestello = 0.8;

/// Estrella fugaz: cada 14 a 22 s, 0,9 s de trayecto, 70 px de cola.
const double _fugazIntervaloMin = 14.0;
const double _fugazIntervaloMax = 22.0;
const double _fugazDuracion = 0.9;
const double _fugazLargo = 70.0;
const double _fugazGrosor = 1.6;
const double _fugazAlfaMax = 0.9;

/// Nebulosas. La del `primary` (verde en Profundidad) ya no está.
const Color _azulNebulosa = Color(0xFF4060AA);
const double _alfaAzulNebulosa = 0.20;
const Color _azulSuperior = Color(0xFF3A5BD0);
const Color _violeta = Color(0xFF5B4BC4);
const double _alfaNebulosaNueva = 0.18;

/// Una estrella del cielo de Profundidad. Posición normalizada 0..1 para que
/// valga a cualquier tamaño de pantalla.
class _Estrella {
  final double x;
  final double y;
  final double radio;
  final double opacidad;

  /// Fase del parpadeo (0..1) y número de ciclos en el bucle.
  final double fase;
  final int ciclos;
  final bool destacada;

  const _Estrella({
    required this.x,
    required this.y,
    required this.radio,
    required this.opacidad,
    this.fase = 0,
    this.ciclos = _ciclosMin,
    this.destacada = false,
  });

  _Estrella conParpadeo(double fase, int ciclos) => _Estrella(
    x: x,
    y: y,
    radio: radio,
    opacidad: opacidad,
    fase: fase,
    ciclos: ciclos,
    destacada: destacada,
  );
}

/// Una estrella fugaz: cuándo sale (s dentro del bucle) y por dónde.
class _Fugaz {
  final double inicio;
  final double x0; // 0..1 del ancho
  final double y0; // 0..1 del alto (tercio de arriba)

  const _Fugaz(this.inicio, this.x0, this.y0);
}

const List<double> _radiosEstrella = [0.8, 0.8, 1.0, 1.0, 1.1, 1.4, 1.7];

List<_Estrella> _generarEstrellas() {
  final random = Random(7);
  // Las 44 de siempre, primero y en el mismo orden de la semilla: no cambian
  // de sitio.
  final base = List.generate(44, (_) {
    return _Estrella(
      x: random.nextDouble(),
      y: random.nextDouble(),
      radio: _radiosEstrella[random.nextInt(_radiosEstrella.length)],
      opacidad: 0.18 + random.nextDouble() * (0.85 - 0.18),
    );
  });
  final pequenas = List.generate(_numPequenas, (_) {
    return _Estrella(
      x: random.nextDouble(),
      y: random.nextDouble(),
      radio: 0.5 + random.nextDouble() * 0.2,
      opacidad: 0.2 + random.nextDouble() * 0.3,
    );
  });
  final destacadas = List.generate(_numDestacadas, (_) {
    return _Estrella(
      x: random.nextDouble(),
      y: random.nextDouble(),
      radio: 1.6 + random.nextDouble() * 0.3,
      opacidad: 0.9,
      destacada: true,
    );
  });
  // Fase y velocidad, con su propia semilla para no mover nada de lo anterior.
  final r = Random(11);
  return [
    for (final e in [...base, ...pequenas, ...destacadas])
      e.conParpadeo(
        r.nextDouble(),
        _ciclosMin + r.nextInt(_ciclosMax - _ciclosMin + 1),
      ),
  ];
}

List<_Fugaz> _generarFugaces() {
  final r = Random(23);
  final lista = <_Fugaz>[];
  var t = _fugazIntervaloMin + r.nextDouble() * 4;
  while (t + _fugazDuracion < _bucleSegundos) {
    lista.add(
      _Fugaz(t, 0.05 + r.nextDouble() * 0.4, 0.04 + r.nextDouble() * 0.2),
    );
    t +=
        _fugazIntervaloMin +
        r.nextDouble() * (_fugazIntervaloMax - _fugazIntervaloMin);
  }
  return lista;
}

/// Semilla fija y generadas una única vez al cargar el fichero: el cielo tiene
/// que ser idéntico en cada arranque y en cada `build`, nunca recalculado
/// dentro de `paint`.
final List<_Estrella> _estrellas = _generarEstrellas();
final List<_Fugaz> _fugaces = _generarFugaces();

/// Campo estelar de Profundidad: dos nebulosas difusas y un cielo de tres
/// capas de estrellas (44 de siempre, pequeñas y destacadas) que parpadea muy
/// suave, con una estrella fugaz de vez en cuando en el nivel `mundo`.
///
/// Con «reducir movimiento» no se anima: el cielo, quieto y completo.
///
/// NO se exporta en el barrel. La puerta es `FondoIdentidad`, que es quien
/// decide si esta identidad tiene cielo. Aquí ya no se comprueba nada: si este
/// widget se construye es porque el despacho ya dijo que sí.
class FondoEstelar extends StatefulWidget {
  /// Los colores de la identidad, que los da el despachador. Este widget no
  /// lee ningún notifier: quien escucha es `FondoIdentidad`.
  final TokensContextuales tokens;

  /// Ver [NivelFondo].
  final NivelFondo nivel;

  /// Si salen las destacadas. Debajo de unas letras se leen como suciedad, así
  /// que las pantallas con texto no las llevan (D-158).
  final bool conDestacadas;

  const FondoEstelar({
    super.key,
    required this.tokens,
    required this.nivel,
    this.conDestacadas = true,
  });

  @override
  State<FondoEstelar> createState() => _FondoEstelarState();
}

class _FondoEstelarState extends State<FondoEstelar>
    with SingleTickerProviderStateMixin {
  late final AnimationController _reloj = AnimationController(
    vsync: this,
    duration: Duration(milliseconds: (_bucleSegundos * 1000).round()),
  );

  bool _animar = false;

  /// Cuánta luz llega. Es el mismo cielo en los dos casos —las mismas
  /// estrellas en las mismas posiciones, las mismas nebulosas—, sólo que más
  /// lejos. Las destacadas van aparte: [FondoEstelar.conDestacadas].
  ///
  /// Un solo factor para nebulosas y estrellas, y no uno por cosa, porque es
  /// lo que hace la distancia de verdad: todo se apaga a la vez.
  double get _atenuacion =>
      widget.nivel == NivelFondo.mundo ? 1.0 : atenuacionFondoHabitacion;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final sinMovimiento = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final animar = !sinMovimiento;
    if (animar == _animar && (animar == _reloj.isAnimating)) return;
    _animar = animar;
    if (animar) {
      _reloj.repeat();
    } else {
      _reloj.stop();
      _reloj.value = 0;
    }
  }

  @override
  void dispose() {
    _reloj.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: AnimatedBuilder(
        animation: _reloj,
        builder: (context, _) => CustomPaint(
          painter: _FondoEstelarPainter(
            widget.tokens,
            _atenuacion,
            conDestacadas: widget.conDestacadas,
            animada: _animar,
            conFugaz: _animar && widget.nivel == NivelFondo.mundo,
            segundos: _reloj.value * _bucleSegundos,
          ),
        ),
      ),
    );
  }
}

class _FondoEstelarPainter extends CustomPainter {
  /// Los tokens de la identidad equipada, pasados por el widget: el painter
  /// no lee ningún notifier global.
  final TokensContextuales tokens;

  /// Ver [_FondoEstelarState._atenuacion].
  final double atenuacion;

  /// Ver [FondoEstelar.conDestacadas].
  final bool conDestacadas;

  /// Si el cielo parpadea. Quieto, las estrellas van a su opacidad completa.
  final bool animada;

  /// Si puede cruzar una estrella fugaz.
  final bool conFugaz;

  /// El reloj, en segundos dentro del bucle.
  final double segundos;

  const _FondoEstelarPainter(
    this.tokens,
    this.atenuacion, {
    required this.conDestacadas,
    required this.animada,
    required this.conFugaz,
    required this.segundos,
  });

  /// De `minimo` a 1 según la fase de la estrella; 1 si el cielo está quieto.
  double _parpadeo(_Estrella e, double minimo) {
    if (!animada) return 1.0;
    final ciclo = segundos * e.ciclos / _bucleSegundos + e.fase;
    final s = 0.5 + 0.5 * sin(2 * pi * ciclo);
    return minimo + (1 - minimo) * s;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;

    // Las nebulosas van antes que las estrellas: son el fondo del fondo.
    _nebulosa(
      canvas,
      rect,
      _azulSuperior,
      const Alignment(0.6, -0.9),
      1.1,
      _alfaNebulosaNueva,
    );
    _nebulosa(
      canvas,
      rect,
      _violeta,
      const Alignment(-0.8, 0.5),
      1.0,
      _alfaNebulosaNueva,
    );
    _nebulosa(
      canvas,
      rect,
      _azulNebulosa,
      const Alignment(-0.64, 0.64),
      1.0,
      _alfaAzulNebulosa,
    );

    final pinturaEstrella = Paint();
    for (final estrella in _estrellas) {
      if (estrella.destacada && !conDestacadas) continue;
      final minimo = estrella.destacada
          ? _parpadeoMinDestacada
          : _parpadeoMinNormal;
      final alfa = estrella.opacidad * _parpadeo(estrella, minimo) * atenuacion;
      final centro = Offset(estrella.x * size.width, estrella.y * size.height);
      if (estrella.destacada) {
        _destacada(canvas, centro, estrella.radio, alfa);
        continue;
      }
      pinturaEstrella.color = tokens.text.withValues(alpha: alfa);
      canvas.drawCircle(centro, estrella.radio, pinturaEstrella);
    }

    if (conFugaz) _fugaz(canvas, size);
  }

  void _nebulosa(
    Canvas canvas,
    Rect rect,
    Color color,
    Alignment centro,
    double radio,
    double alfa,
  ) {
    final pintura = Paint()
      ..shader = RadialGradient(
        center: centro,
        radius: radio,
        colors: [
          color.withValues(alpha: alfa * atenuacion),
          color.withValues(alpha: 0.0),
        ],
        stops: const [0.0, 0.68],
      ).createShader(rect);
    canvas.drawRect(rect, pintura);
  }

  void _destacada(Canvas canvas, Offset c, double radio, double alfa) {
    // Halo: degradado radial de 10 px en el color de los puntos.
    final halo = Paint()
      ..shader = RadialGradient(
        colors: [
          tokens.points.withValues(alpha: _alfaHalo * alfa),
          tokens.points.withValues(alpha: 0.0),
        ],
      ).createShader(Rect.fromCircle(center: c, radius: _radioHalo));
    canvas.drawCircle(c, _radioHalo, halo);

    // Destello en cruz.
    final cruz = Paint()
      ..color = Colors.white.withValues(alpha: _alfaDestello * alfa)
      ..strokeWidth = _grosorDestello
      ..strokeCap = StrokeCap.round;
    const m = _largoDestello / 2;
    canvas.drawLine(c.translate(-m, 0), c.translate(m, 0), cruz);
    canvas.drawLine(c.translate(0, -m), c.translate(0, m), cruz);

    canvas.drawCircle(
      c,
      radio,
      Paint()..color = tokens.text.withValues(alpha: alfa),
    );
  }

  void _fugaz(Canvas canvas, Size size) {
    for (final f in _fugaces) {
      final p = (segundos - f.inicio) / _fugazDuracion;
      if (p < 0 || p > 1) continue;
      // Izquierda a derecha y algo hacia abajo, por el tercio de arriba.
      final cabeza = Offset(
        (f.x0 + 0.4 * p) * size.width,
        (f.y0 + 0.1 * p) * size.height,
      );
      final dir = Offset(0.4 * size.width, 0.1 * size.height);
      final unit = dir / dir.distance;
      final cola = cabeza - unit * _fugazLargo;
      // 0 en los extremos del trayecto, `_fugazAlfaMax` en el centro.
      final envolvente = sin(pi * p) * _fugazAlfaMax * atenuacion;
      final pintura = Paint()
        ..strokeWidth = _fugazGrosor
        ..strokeCap = StrokeCap.round
        ..shader = LinearGradient(
          colors: [
            Colors.white.withValues(alpha: 0.0),
            Colors.white.withValues(alpha: envolvente),
          ],
        ).createShader(Rect.fromPoints(cola, cabeza));
      canvas.drawLine(cola, cabeza, pintura);
    }
  }

  // `TokensContextuales` no define `operator ==`, así que comparar el objeto
  // entero compara referencias, no valores. Se comparan los campos que el
  // painter usa de verdad, y el reloj.
  @override
  bool shouldRepaint(covariant _FondoEstelarPainter oldDelegate) =>
      oldDelegate.tokens.points != tokens.points ||
      oldDelegate.tokens.text != tokens.text ||
      oldDelegate.atenuacion != atenuacion ||
      oldDelegate.conDestacadas != conDestacadas ||
      oldDelegate.animada != animada ||
      oldDelegate.conFugaz != conFugaz ||
      oldDelegate.segundos != segundos;
}
