import 'dart:math' as math;
import 'dart:ui';

import 'galaxia_arte.dart';
import 'galaxia_cuentas.dart';

/// Hacia dónde se mira y cuánto se acerca la vista.
class MiradaGalaxia {
  const MiradaGalaxia(this.x, this.y, this.zoom);

  static const MiradaGalaxia entera = MiradaGalaxia(0, 0, 1);

  final double x;
  final double y;
  final double zoom;

  MiradaGalaxia hacia(MiradaGalaxia b, double t) => MiradaGalaxia(
    mezclaMundo(x, b.x, t),
    mezclaMundo(y, b.y, t),
    math.exp(mezclaMundo(math.log(zoom), math.log(b.zoom), t)),
  );
}

/// El estado de la galaxia en un momento: cuántas piezas tiene, cuánto ha
/// girado y qué se está mirando. La mueve [avanza]; la pinta `PintorGalaxia`.
///
/// No sabe de widgets ni de relojes: el tiempo se lo da quien la usa, y así
/// los tests lo llevan a mano.
class EscenaGalaxia {
  EscenaGalaxia(this.datos, {required int piezas})
    : _piezas = piezas.clamp(1, maximoPiezasGalaxia),
      v = piezas.clamp(1, maximoPiezasGalaxia).toDouble();

  /// Radianes por segundo: una vuelta cada 400 s.
  static const double _girando = .9 * math.pi / 180;

  /// Lo que tarda en salir la estrella nueva tras pedirla, y la fiesta de la
  /// constelación completa.
  static const double _esperaNacer = .35;
  static const double _esperaFiesta = .9;

  final DatosGalaxia datos;

  int _piezas;

  /// Las que hay.
  int get piezas => _piezas;

  /// Las que se ven, que van detrás de [piezas] mientras crece.
  double v;

  /// Cuánto ha girado el disco, en radianes.
  double giro = 0;

  /// Los segundos que lleva moviéndose.
  double reloj = 0;

  /// Cuándo nace la última estrella y cuándo empezó la última fiesta.
  double naceEn = -9;
  double fiesta = -9;

  /// La constelación que se mira de cerca, si hay alguna.
  int? grupo;

  MiradaGalaxia mirada = MiradaGalaxia.entera;

  /// Sin movimiento: todo salta a su sitio.
  bool quieta = false;

  /// Si está creciendo deprisa (se arrastra el deslizador): sin nacimientos.
  bool deprisa = false;

  // ── La pantalla ─────────────────────────────────────────

  Size _tamano = Size.zero;
  double _arriba = 0;
  double _abajo = 0;

  Size get tamano => _tamano;

  /// Píxeles de pantalla por medida de diseño, y los de los fondos, que tapan
  /// siempre toda la pantalla.
  double escala = 1;
  double escalaFondo = 1;

  /// Dónde cae el centro del dibujo.
  Offset centro = Offset.zero;

  double get techo => _arriba;
  double get suelo => _tamano.height - _abajo;

  /// Lo que mide la pantalla y lo que tapan arriba y abajo los textos y los
  /// mandos.
  void mide(Size tamano, {double arriba = 0, double abajo = 0}) {
    _tamano = tamano;
    _arriba = arriba;
    _abajo = abajo;
    final w = tamano.width;
    final h = tamano.height;
    escala = math.max(math.min(w / 1080, h / 2250), w / 1400);
    escalaFondo = math.max(w / 1050, h / 2280);
    centro = Offset(w / 2, h * .425);
  }

  // ── Lo que hay ──────────────────────────────────────────

  FaseGalaxia get fase => FaseGalaxia.con(v);

  /// Las constelaciones que se ven, también las que están a medias.
  int get constelaciones => (v / piezasPorConstelacion - 1e-6).ceil();

  /// Las que hay, contando la que está a medias.
  int get constelacionesQueHay => (_piezas / piezasPorConstelacion).ceil();

  /// La última completa (-1 si no hay): la que se enciende en la fiesta.
  int get ultimaCompleta => _piezas ~/ piezasPorConstelacion - 1;

  /// Dónde está cada constelación. Las que en esta fase no están, `null`.
  List<SitioConstelacion?> get sitios {
    final f = fase;
    return [for (var i = 0; i < constelaciones; i++) datos.sitioEn(f, i, giro)];
  }

  /// El vaivén de la cámara, en medidas de diseño.
  Offset get vaiven => quieta
      ? Offset.zero
      : Offset(math.sin(reloj * .13) * 9, math.cos(reloj * .11) * 7);

  /// Los fondos que hacen falta para pintar esto.
  Set<String> get fondos => ArteGalaxia.fondosPara(fase, nube: nube);

  /// El fondo en el que se entra al acercarse a una constelación de lejos.
  String? get nube {
    if (!fase.lejos || mirada.zoom <= 1.05) return null;
    return (grupo ?? _ultimoGrupo).isOdd ? 'n20' : 'n30';
  }

  /// Para que la nube no cambie mientras se aleja.
  int _ultimoGrupo = 0;

  /// Pone las que hay ahora. Si es una más, nace una estrella; si con ella se
  /// completa una constelación, además hay fiesta.
  void pon(int cuantas) {
    final nuevas = cuantas.clamp(1, maximoPiezasGalaxia);
    if (nuevas == _piezas) return;
    final unaMas = nuevas == _piezas + 1;
    _piezas = nuevas;
    final g = grupo;
    if (g != null && g >= constelacionesQueHay) mira(null);
    fiesta = -9;
    if (unaMas && !deprisa && !quieta) {
      naceEn = reloj + _esperaNacer;
      if (nuevas % piezasPorConstelacion == 0) fiesta = reloj + _esperaFiesta;
    }
  }

  /// Acerca la vista a una constelación, o la aleja con `null`.
  void mira(int? constelacion) {
    grupo = constelacion;
    if (constelacion != null) _ultimoGrupo = constelacion;
  }

  /// La vista que deja una constelación entera en el hueco entre los textos y
  /// los mandos.
  MiradaGalaxia encuadre(int i) {
    final s = i < constelaciones ? datos.sitioEn(fase, i, giro) : null;
    if (s == null || escala <= 0) return MiradaGalaxia.entera;
    var x0 = double.infinity;
    var x1 = double.negativeInfinity;
    var y0 = double.infinity;
    var y1 = double.negativeInfinity;
    final figura = datos.figura(i);
    for (final p in figura.estrellas.followedBy(
      figura.dibujo.expand((l) => l),
    )) {
      final q = s.punto(p);
      x0 = math.min(x0, q.dx);
      x1 = math.max(x1, q.dx);
      y0 = math.min(y0, q.dy);
      y1 = math.max(y1, q.dy);
    }
    final hueco = math.max(1.0, suelo - techo);
    final escalaVista = math.min(
      _tamano.width * .74 / (x1 - x0),
      hueco * .66 / (y1 - y0),
    );
    return MiradaGalaxia(
      (x0 + x1) / 2,
      (y0 + y1) / 2 + (centro.dy - (techo + suelo) / 2) / escalaVista,
      math.max(1, escalaVista / escala),
    );
  }

  /// La constelación que hay bajo un toque, si hay alguna.
  int? enPunto(Offset toque) {
    if (v < 2) return null;
    int? cual;
    var minima = double.infinity;
    final lista = sitios;
    for (var i = 0; i < lista.length; i++) {
      final s = lista[i];
      if (s == null) continue;
      final e = escala * mirada.zoom;
      final p =
          centro + Offset((s.x - mirada.x) * e, (s.y - mirada.y) * e) - toque;
      final d = p.distance;
      if (d < math.max(26, s.unidad * e * 1.4) && d < minima) {
        minima = d;
        cual = i;
      }
    }
    return cual;
  }

  /// Pasan [dt] segundos.
  void avanza(double dt) {
    final g = grupo;
    if (quieta) {
      v = _piezas.toDouble();
      fiesta = -9;
      mirada = g == null ? MiradaGalaxia.entera : encuadre(g);
      return;
    }
    reloj += dt;
    giro += dt * _girando;
    final falta = _piezas - v;
    if (falta.abs() < .003) {
      v = _piezas.toDouble();
    } else if (falta.abs() <= 1.01) {
      v += falta.sign * math.min(falta.abs(), dt * 1.5);
    } else {
      v += falta * math.min(1, dt * (deprisa ? 9 : 5));
    }
    mirada = mirada.hacia(
      g == null ? MiradaGalaxia.entera : encuadre(g),
      math.min(1, dt * 4.5),
    );
  }
}
