import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';

import 'galaxia_arte.dart';
import 'galaxia_cuentas.dart';
import 'galaxia_escena.dart';

const double _vuelta = 2 * math.pi;

/// Muchos trozos del atlas de una sola vez.
class _Lote {
  int _n = 0;
  Float32List _sitios = Float32List(4 * 512);
  Float32List _trozos = Float32List(4 * 512);
  Int32List _colores = Int32List(512);

  void vacia() => _n = 0;

  void _crece() {
    final cabe = _colores.length * 2;
    _sitios = Float32List(4 * cabe)..setAll(0, _sitios);
    _trozos = Float32List(4 * cabe)..setAll(0, _trozos);
    _colores = Int32List(cabe)..setAll(0, _colores);
  }

  /// Un trozo centrado en (x, y), de [lado] píxeles. [tinte] es un RGB.
  void pon(
    TrozoAtlas t,
    double x,
    double y,
    double lado,
    double alfa, [
    int tinte = 0xFFFFFF,
  ]) {
    final a = (alfa * 255).round();
    if (a <= 0) return;
    if (_n == _colores.length) _crece();
    final i = _n * 4;
    _sitios[i] = lado / t.lado;
    _sitios[i + 1] = 0;
    _sitios[i + 2] = x - lado / 2;
    _sitios[i + 3] = y - lado / 2;
    _trozos[i] = t.izquierda;
    _trozos[i + 1] = t.arriba;
    _trozos[i + 2] = t.izquierda + t.lado;
    _trozos[i + 3] = t.arriba + t.lado;
    _colores[_n] = math.min(a, 255) << 24 | tinte;
    _n++;
  }

  void pinta(Canvas lienzo, ui.Image atlas, Paint pincel) {
    if (_n == 0) return;
    lienzo.drawRawAtlas(
      atlas,
      Float32List.sublistView(_sitios, 0, _n * 4),
      Float32List.sublistView(_trozos, 0, _n * 4),
      Int32List.sublistView(_colores, 0, _n),
      BlendMode.modulate,
      null,
      pincel,
    );
  }
}

/// Un planeta de una constelación completa: a qué distancia da vueltas, dónde
/// empieza (grados), lo grande que es, qué foto lleva y cuánto tarda.
typedef _Planeta = ({
  double lejos,
  double desde,
  double radio,
  String foto,
  double tarda, //
});

/// Los sistemas de planetas, por estrella de la figura: inclinación y giro de
/// las órbitas, en grados, y sus planetas.
const Map<int, (double, double, List<_Planeta>)> _sistemas = {
  3: (
    68,
    -14,
    [
      (lejos: .40, desde: 205, radio: .034, foto: 'rojo', tarda: 17),
      (lejos: .62, desde: 322, radio: .052, foto: 'tierra', tarda: 29),
      (lejos: .90, desde: 160, radio: .068, foto: 'gigante', tarda: 47),
    ],
  ),
  5: (
    62,
    24,
    [
      (lejos: .34, desde: 235, radio: .050, foto: 'helado', tarda: 21),
      (lejos: .54, desde: 12, radio: .036, foto: 'gris', tarda: 38),
    ],
  ),
  7: (
    68,
    12,
    [(lejos: .28, desde: 318, radio: .040, foto: 'gas', tarda: 19)], //
  ),
  1: (
    66,
    -30,
    [(lejos: .30, desde: 205, radio: .040, foto: 'helado', tarda: 23)],
  ),
};

/// Nori en su roca: tamaño y sitio, por marco de cerca.
const List<(double, double, double)> _sitiosNori = [
  (168.75, -1.55, -4.02),
  (168.75, -1.55, -4.02),
  (128.6, -2.15, -5.15),
  (128.6, -2.15, -5.15),
  (98.2, -2.9, -6.6),
];

/// El gigante de anillos de la esquina: sitio, radio y cuánto se ve.
const List<(double, double, double, double)> _sitiosGigante = [
  (1250, 640, 200, 0),
  (416, 656, 172, 1),
  (405, 607, 78, 1),
  (432, 624, 44, 1),
  (640, 640, 20, 0),
];

/// Pinta una [EscenaGalaxia]. Traducción de la página de prueba que aprobó
/// Quim (24-dic-2026): los fondos ya están hechos; las estrellas, los hilos y
/// los planetas se pintan aquí.
class PintorGalaxia extends CustomPainter {
  PintorGalaxia({required this.arte, required this.escena, super.repaint});

  final ArteGalaxia arte;
  final EscenaGalaxia escena;

  static final _Lote _luces = _Lote();
  static final _Lote _luzNueva = _Lote();
  static final _Lote _soles = _Lote();

  @override
  bool shouldRepaint(PintorGalaxia old) =>
      old.arte != arte || old.escena != escena;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    canvas.save();
    canvas.clipRect(Offset.zero & size);
    final fase = escena.fase;
    if (fase.lejos) {
      _fondoLejos(canvas, size, fase);
    } else {
      _fondoCerca(canvas, size, fase);
    }
    _Dibujo(
      canvas,
      size,
      arte,
      escena,
      fase,
      _luces,
      _luzNueva,
      _soles,
    ).pinta();
    canvas.restore();
  }

  // ── Los fondos ──────────────────────────────────────────

  void _fondoLejos(Canvas canvas, Size size, FaseGalaxia f) {
    final cielo = arte.fondo('cielo');
    final de = marcosGalaxia[f.de];
    if (cielo == null) {
      // Aún se está abriendo: se sigue viendo la nebulosa.
      final foto = arte.fondo('n$de');
      if (foto != null) {
        _capa(
          canvas,
          size,
          foto,
          centro: escena.centro,
          escala: escena.escalaFondo * 1.04,
          alfa: 1,
        );
      }
      return;
    }
    final a = marcosGalaxia[f.a];
    final t = f.t;
    final zoom = escena.mirada.zoom;
    final vaiven = escena.vaiven;
    final vx = escena.mirada.x + vaiven.dx * .5;
    final vy = escena.mirada.y + vaiven.dy * .5;

    // Mientras nace la galaxia solo hay un disco, el de 100, que crece; luego
    // se pasa de uno a otro. Si uno aún no está abierto, el otro va entero.
    ui.Image? discoA;
    ui.Image? discoB;
    ui.Image? vecinasA;
    ui.Image? vecinasB;
    double alfaA, alfaB, alfaVa, alfaVb;
    var razonA = 1.0;
    var razonB = 1.0;
    var escalaA = 1.0;
    var escalaB = 1.0;
    var encoge = 1.0;
    if (f.deCerca) {
      discoA = arte.fondo('g$a');
      vecinasA = arte.fondo('x$a');
      encoge = 1 / mezclaMundo(.42, 1, t);
      alfaA = suaveMundo(t * 1.3);
      alfaVa = suaveMundo(t * 2 - 1);
      alfaB = alfaVb = 0;
    } else {
      discoA = arte.fondo('g$de');
      discoB = arte.fondo('g$a');
      vecinasA = arte.fondo('x$de');
      vecinasB = arte.fondo('x$a');
      final g = suaveMundo((t - .1) / .8);
      alfaA = discoB == null ? 1 : 1 - g;
      alfaB = discoA == null ? 1 : g;
      alfaVa = 1 - suaveMundo(t * 2.4);
      alfaVb = suaveMundo(t * 1.8 - .8);
      razonA = f.ancho / anchoFoto[f.de];
      razonB = f.ancho / anchoFoto[f.a];
      escalaA = anchoFoto[f.de] / f.ancho;
      escalaB = anchoFoto[f.a] / f.ancho;
    }
    if (discoA == null) alfaA = 0;
    if (discoB == null) alfaB = 0;
    if (vecinasA == null) alfaVa = 0;
    if (vecinasB == null) alfaVb = 0;

    final escalaCielo = escena.escalaFondo * 1.04;
    final s = arte.disco;
    var i = 0;
    void n(double x) => s.setFloat(i++, x);
    void n3(List<double> l) {
      n(l[0]);
      n(l[1]);
      n(l[2]);
    }

    n(escena.centro.dx);
    n(escena.centro.dy);
    n(vx);
    n(vy);
    n(escena.escala * zoom);
    n(cielo.width * escalaCielo);
    n(cielo.height * escalaCielo);
    n(1600);
    n(1600);
    n(1080);
    n(1620);
    n(alfaA);
    n(alfaB);
    n(razonA);
    n(razonB);
    n(alfaVa);
    n(alfaVb);
    n(escalaA);
    n(escalaB);
    n(encoge);
    n(escena.giro % _vuelta);
    n(CamaraGalaxia.foco);
    n3(CamaraGalaxia.ojo);
    n3(CamaraGalaxia.frente);
    n3(CamaraGalaxia.derecha);
    n3(CamaraGalaxia.arriba);
    final fotos = [cielo, discoA, discoB, vecinasA, vecinasB];
    for (var k = 0; k < fotos.length; k++) {
      s.setImageSampler(k, fotos[k] ?? cielo, filterQuality: FilterQuality.low);
    }
    canvas.drawRect(Offset.zero & size, Paint()..shader = s);

    if (f.deCerca && t < 1) {
      final n50 = arte.fondo('n$de');
      if (n50 != null) {
        final r = mezclaMundo(1, .42, t);
        final k = mezclaMundo(escena.escalaFondo, escena.escala, t) * zoom;
        final y = .52 * unidadCerca * (r - (1 - t));
        _capa(
          canvas,
          size,
          n50,
          centro: escena.centro + Offset(-vx, y - vy) * k,
          escala: r * k,
          alfa: 1 - suaveMundo(t * 1.25),
          pluma: .001 + .16 * suaveMundo(t * 7),
        );
      }
    }
    final nube = escena.nube;
    final fotoNube = nube == null ? null : arte.fondo(nube);
    if (fotoNube != null) {
      _capa(
        canvas,
        size,
        fotoNube,
        centro: escena.centro,
        escala: escalaCielo,
        alfa: suaveMundo((zoom - 1.3) / 2.6) * .92,
      );
    }
  }

  void _fondoCerca(Canvas canvas, Size size, FaseGalaxia f) {
    final datos = arte.datos;
    final t = f.t;
    final ga = datos.marcoCerca(f.de);
    final gb = datos.marcoCerca(f.a, alEmpezar: f.de == 0);
    final q = gb[3] / ga[3];
    final ma = math.pow(q, t).toDouble();
    final mb = ma / q;
    final cx = mezclaMundo(ga[1], gb[1], t);
    final cy = mezclaMundo(ga[2], gb[2], t);
    final k = escena.escalaFondo * escena.mirada.zoom;
    final vaiven = escena.vaiven;
    final mira = Offset(
      escena.mirada.x + vaiven.dx * .5,
      escena.mirada.y + vaiven.dy * .5,
    );
    Offset sitio(List<double> g, double m) =>
        escena.centro +
        (Offset(unidadCerca * (cx - g[1] * m), -unidadCerca * (cy - g[2] * m)) -
                mira) *
            k;

    final fotoA = arte.fondo('n${marcosGalaxia[f.de]}');
    final fotoB = arte.fondo('n${marcosGalaxia[f.a]}');
    if (f.a != f.de && fotoB != null) {
      _capa(
        canvas,
        size,
        fotoB,
        centro: sitio(gb, mb),
        escala: mb * k,
        alfa: 1,
      );
    }
    if (fotoA != null && (t < 1 || fotoB == null)) {
      final sola = f.a == f.de || t == 0 || fotoB == null;
      _capa(
        canvas,
        size,
        fotoA,
        centro: sitio(ga, ma),
        escala: ma * k,
        alfa: sola ? 1 : 1 - suaveMundo(t * 1.2),
        pluma: sola ? 0 : .001 + .10 * suaveMundo(t * 5),
      );
    }
  }

  void _capa(
    Canvas canvas,
    Size size,
    ui.Image foto, {
    required Offset centro,
    required double escala,
    required double alfa,
    double pluma = 0,
  }) {
    if (alfa < .004) return;
    final w = foto.width * escala;
    final h = foto.height * escala;
    final donde = Rect.fromCenter(center: centro, width: w, height: h);
    if (pluma == 0) {
      // En espejo: en una pantalla alargada la foto no llega abajo del todo.
      canvas.drawRect(
        Offset.zero & size,
        Paint()
          ..color = Color.fromRGBO(0, 0, 0, alfa)
          ..shader = ui.ImageShader(
            foto,
            TileMode.mirror,
            TileMode.mirror,
            (Matrix4.identity()
                  ..translateByDouble(donde.left, donde.top, 0, 1)
                  ..scaleByDouble(escala, escala, 1, 1))
                .storage,
            filterQuality: FilterQuality.low,
          ),
      );
      return;
    }
    final s = arte.capa
      ..setFloat(0, centro.dx)
      ..setFloat(1, centro.dy)
      ..setFloat(2, w)
      ..setFloat(3, h)
      ..setFloat(4, alfa)
      ..setFloat(5, pluma)
      ..setImageSampler(0, foto, filterQuality: FilterQuality.low);
    canvas.drawRect(
      donde.intersect(Offset.zero & size),
      Paint()..shader = s, //
    );
  }
}

/// Lo que se pinta encima de los fondos en un fotograma.
class _Dibujo {
  _Dibujo(
    this.lienzo,
    this.size,
    this.arte,
    this.escena,
    this.fase,
    this.luces,
    this.luzNueva,
    this.soles,
  ) : datos = arte.datos,
      v = escena.v,
      zoom = escena.mirada.zoom,
      reloj = escena.reloj,
      quieta = escena.quieta,
      grupo = escena.grupo,
      escala = escena.escala,
      e = escena.escala * escena.mirada.zoom,
      desvio = Offset(
        escena.mirada.x + escena.vaiven.dx,
        escena.mirada.y + escena.vaiven.dy,
      ),
      sitios = escena.sitios;

  final Canvas lienzo;
  final Size size;
  final ArteGalaxia arte;
  final EscenaGalaxia escena;
  final FaseGalaxia fase;
  final _Lote luces;
  final _Lote luzNueva;
  final _Lote soles;
  final DatosGalaxia datos;
  final double v;
  final double zoom;
  final double reloj;
  final bool quieta;
  final int? grupo;
  final double escala;

  /// Píxeles de pantalla por medida de diseño, con el acercamiento.
  final double e;
  final Offset desvio;
  final List<SitioConstelacion?> sitios;

  late final List<List<Offset>?> _estrellas = [
    for (final (i, s) in sitios.indexed)
      s == null
          ? null
          : [
              for (final p in datos.figura(i).estrellas)
                _pantalla(s.punto(p)), //
            ],
  ];

  bool get _cerca => fase.deCerca;

  Offset _pantalla(Offset p) => escena.centro + (p - desvio) * e;

  /// Si la estrella [j] de la constelación [i] ya ha nacido.
  bool _viva(int i, int j) =>
      i * piezasPorConstelacion + turnoEstrella[j] < v - .02;

  bool _llena(int i) => v >= (i + 1) * piezasPorConstelacion - .02;

  void pinta() {
    luces.vacia();
    luzNueva.vacia();
    soles.vacia();
    _titilan();
    _figuras();
    _hilos();
    _losAstros();
    _gigante();
    _nori();
  }

  /// Las estrellas sueltas del cielo, que titilan.
  void _titilan() {
    for (var k = 0; k < 46; k++) {
      final p =
          .5 + .5 * math.sin(reloj * (.6 + azarMundo(k + 0.0) * 1.7) + k * 9);
      final lado = (2 + 4 * azarMundo(k + 60)) * 1.6 * 2;
      final tinte = (azarMundo(k + 90) * AtlasGalaxia.tintes).floor();
      luces.pon(
        arte.atlas.halos[AtlasGalaxia.nivel(lado)][tinte],
        azarMundo(k + 20) * size.width,
        azarMundo(k + 40) * size.height,
        lado,
        p * p * .8,
      );
    }
  }

  /// El dibujo de cada figura, muy tenue; el de la recién completa o la que se
  /// mira, más claro.
  void _figuras() {
    if (fase.de == 0 && fase.t < .6) return;
    final t = fase.t;
    final base = switch (fase.de) {
      < 4 => .30,
      4 => mezclaMundo(.28, .20, t),
      5 => .20 * (1 - suaveMundo(t * 3)),
      _ => 0.0,
    };
    final desde = reloj - escena.fiesta;
    final pasada = desde >= 0 && desde < 4
        ? math.sin(desde / 4 * math.pi)
        : 0.0;
    final pincel = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    for (final (i, s) in sitios.indexed) {
      if (s == null) continue;
      final llena = _llena(i);
      final deCerca = i == grupo ? suaveMundo((zoom - 1) / 2) : 0.0;
      var alfa = math.max(base * (llena ? 1 : .45), deCerca * .75);
      if (llena && i == escena.ultimaCompleta) {
        alfa = math.max(alfa, pasada * .9);
      }
      if (grupo != null && i != grupo) alfa *= .3;
      if (alfa < .02) continue;
      final u = s.unidad * e;
      final c = _pantalla(Offset(s.x, s.y));
      lienzo
        ..save()
        ..translate(c.dx, c.dy)
        ..rotate(s.giro)
        ..scale(u * s.espejo, u);
      final dibujo = arte.dibujos[DatosGalaxia.numeroFigura(i)];
      lienzo
        ..drawPath(
          dibujo,
          pincel
            ..color = Color.fromRGBO(255, 207, 138, alfa * .22)
            ..strokeWidth = 7 / u,
        )
        ..drawPath(
          dibujo,
          pincel
            ..color = Color.fromRGBO(255, 207, 138, alfa)
            ..strokeWidth = 1.1 / u,
        )
        ..restore();
    }
  }

  /// Con el borde suave, lo que se ve son 1,6 de ancho: la misma luz que el
  /// cuadrado de 1,4 de la página.
  static const double _ladoMota = 2;

  /// Los hilos que unen las estrellas y las motas que corren por ellos.
  void _hilos() {
    if (fase.de != 0 || fase.t > .5) {
      final nivel = _cerca
          ? mezclaMundo(.80, fase.a == 5 ? .50 : .80, fase.t)
          : mezclaMundo(
              const [.50, .34, .20][fase.de - 5],
              const [.50, .34, .20][fase.a - 5],
              fase.t,
            );
      // Con muchas, solo los de las últimas: los demás ya no se ven.
      final desde = v < 700 ? 0 : sitios.length - 6;
      _traza(
        (i) => i != grupo && i >= desde,
        nivel * (grupo == null ? 1 : .35), //
      );
      if (grupo != null) _traza((i) => i == grupo, .85);
    }
    if (quieta || !(_cerca || grupo != null)) return;
    for (var i = 0; i < sitios.length; i++) {
      final est = _estrellas[i];
      if (est == null || (!_cerca && i != grupo)) continue;
      final hilos = datos.figura(i).hilos;
      for (var k = 0; k < hilos.length; k++) {
        final (p, q) = hilos[k];
        if (!_viva(i, p) || !_viva(i, q)) continue;
        final a = est[p];
        final d = est[q] - a;
        final largo = math.max(1.0, d.distance);
        for (var m = 0; m < 5; m++) {
          final w = (reloj * .05 + azarMundo(i * 91.0 + k * 7 + m)) % 1;
          final fuerza = math.sin(w * math.pi);
          final o = (azarMundo(i + k * 13.0 + m * 3) - .5) * 9 * fuerza;
          luces.pon(
            AtlasGalaxia.mota,
            a.dx + d.dx * w - d.dy / largo * o,
            a.dy + d.dy * w + d.dx / largo * o,
            _ladoMota,
            fuerza * .75,
            0xFFDCA4,
          );
        }
      }
    }
  }

  void _traza(bool Function(int i) cuales, double fuerza) {
    if (fuerza < .02) return;
    final camino = Path();
    for (var i = 0; i < sitios.length; i++) {
      final est = _estrellas[i];
      if (est == null || !cuales(i)) continue;
      for (final (p, q) in datos.figura(i).hilos) {
        if (!_viva(i, p) || !_viva(i, q)) continue;
        camino
          ..moveTo(est[p].dx, est[p].dy)
          ..lineTo(est[q].dx, est[q].dy);
      }
    }
    final pincel = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    lienzo
      ..drawPath(
        camino,
        pincel
          ..color = Color.fromRGBO(255, 192, 106, fuerza * .20)
          ..strokeWidth = 5.5,
      )
      ..drawPath(
        camino,
        pincel
          ..color = Color.fromRGBO(255, 227, 180, fuerza)
          ..strokeWidth = 1.15,
      );
  }

  /// Las estrellas, la que nace y los planetas. Por capas y no una a una, para
  /// que salgan todas en dos golpes.
  void _losAstros() {
    final ultima = (v - 1e-6).ceil() - 1;
    ({Offset p, double e})? nueva;
    final delante = <VoidCallback>[];
    for (final (i, s) in sitios.indexed) {
      final est = _estrellas[i];
      if (s == null || est == null) continue;
      final u = s.unidad * e;
      final apagada = grupo != null && i != grupo ? .5 : 1.0;
      var alfaPlanetas = 0.0;
      if (_llena(i) && u > 24) {
        final sale = i == escena.ultimaCompleta
            ? suaveMundo((reloj - escena.fiesta) / 2.5)
            : 1.0;
        alfaPlanetas = sale * suaveMundo((u - 24) / 10) * apagada;
      }
      for (var j = 0; j < piezasPorConstelacion; j++) {
        final id = i * piezasPorConstelacion + turnoEstrella[j];
        if (id > ultima) continue;
        final p = est[j];
        if (p.dx < -80 ||
            p.dy < -80 ||
            p.dx > size.width + 80 ||
            p.dy > size.height + 80) {
          continue;
        }
        final nace = id == ultima;
        final edad = 1 - (id + .5) / math.max(v, 1);
        final tinte =
            (entreMundo(edad * 1.08, 0, 1) * (AtlasGalaxia.tintes - 1)).round();
        var r = math.max(
          _cerca ? 1.5 : 1.0,
          tallaEstrella[j] * u * (_cerca ? 1.05 : .55 * 1.25),
        );
        var alfa = 1.0;
        if (fase.de == 0) r = mezclaMundo(.120 * unidadCerca * e, r, fase.t);
        if (nace) {
          final c = quieta
              ? 1.0
              : entreMundo((reloj - escena.naceEn) / 1.1, 0, 1);
          nueva = (p: p, e: c);
          r = math.max(r, 2.6);
          if (c < 1) {
            alfa = .4 + .6 * c;
            r *= (1 + 1.9 * math.pow(1 - c, 3)) * math.min(1, c * 4);
          }
          _discoQueNace(p, u, alfa, apagada);
        }
        final conPlanetas =
            alfaPlanetas > 0 &&
            _sistemas.containsKey(j) &&
            (j == 3 || j == 5 || i == 0 || i == grupo);
        if (conPlanetas) {
          _planetas(p, u, j, i, alfaPlanetas, delante: false);
          delante.add(
            () => _planetas(p, u, j, i, alfaPlanetas, delante: true), //
          );
        }
        final brillo = quieta
            ? 1.0
            : .88 +
                  .12 *
                      math.sin(
                        reloj * (1.1 + azarMundo(id + 0.0) * 1.8) + id * 2.4,
                      );
        final fuerza = brillo * alfa * apagada;
        final halo = r * (r > 6 ? 5.2 : 6.4) * 2;
        final lote = nace ? luzNueva : luces;
        lote.pon(
          arte.atlas.halos[AtlasGalaxia.nivel(halo)][tinte],
          p.dx,
          p.dy,
          halo,
          fuerza,
        );
        if (j == 3 || nace) {
          lote.pon(
            arte.atlas.cruz,
            p.dx,
            p.dy,
            math.min(r * 13, 300) * 2,
            (j == 3 ? .62 : .5) * fuerza,
          );
        }
        if (r > 5) {
          final sol = r * 1.06 * 2;
          soles.pon(
            arte.atlas.soles[AtlasGalaxia.nivel(sol)][tinte],
            p.dx,
            p.dy,
            sol,
            alfa,
          );
        }
      }
    }
    final pincel = Paint()..filterQuality = FilterQuality.low;
    luces.pinta(lienzo, arte.atlas.imagen, pincel);
    // La que nace suma su luz a la del disco del que sale.
    luzNueva.pinta(
      lienzo,
      arte.atlas.imagen,
      Paint()
        ..filterQuality = FilterQuality.low
        ..blendMode = BlendMode.plus,
    );
    soles.pinta(lienzo, arte.atlas.imagen, pincel);
    for (final f in delante) {
      f();
    }
    if (nueva != null && !quieta) _ondas(nueva.p, nueva.e);
  }

  /// El disco de polvo del que sale la última estrella.
  void _discoQueNace(Offset p, double u, double alfa, double apagada) {
    final radio = fase.de == 0
        ? mezclaMundo(1.18 * unidadCerca * e, .34 * u, fase.t)
        : math.max(.34 * u, 9.0);
    final rosa = arte.atlas.rosa;
    _foto(
      arte.atlas.imagen,
      p,
      radio * 1.7 * 2,
      radio * 1.7 * 2,
      .75 * alfa,
      trozo: Rect.fromLTWH(rosa.izquierda, rosa.arriba, rosa.lado, rosa.lado),
    );
    lienzo
      ..save()
      ..translate(p.dx, p.dy)
      ..rotate(fase.de == 0 ? .28 : -.31)
      ..scale(1, .39)
      ..rotate(reloj * .22);
    _foto(
      arte.piezas['disco']!,
      Offset.zero,
      radio * 2,
      radio * 2,
      .92 * alfa * apagada,
    );
    lienzo.restore();
  }

  void _planetas(
    Offset p,
    double u,
    int j,
    int i,
    double alfa, {
    required bool delante,
  }) {
    final (inclinacion, giro, planetas) = _sistemas[j]!;
    final g = (giro + i * 17) * math.pi / 180;
    final ci = math.cos(inclinacion * math.pi / 180);
    final si = math.sin(inclinacion * math.pi / 180);
    final cg = math.cos(g);
    final sg = math.sin(g);
    for (final o in planetas) {
      final rr = o.lejos * u * .92;
      if (!delante) {
        lienzo
          ..save()
          ..translate(p.dx, p.dy)
          ..rotate(-g)
          ..drawOval(
            Rect.fromCenter(
              center: Offset.zero,
              width: rr * 2,
              height: rr * ci * 2,
            ),
            Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = math.max(1, .0045 * u)
              ..color = Color.fromRGBO(255, 217, 160, alfa * .30),
          )
          ..restore();
      }
      final t = o.desde * math.pi / 180 + reloj * _vuelta / o.tarda;
      final c = math.cos(t);
      final n = math.sin(t);
      final z = n * si;
      if ((z < 0) != delante) continue;
      final aqui = Offset(
        p.dx + rr * (c * cg - n * sg * ci),
        p.dy - rr * (c * sg + n * cg * ci),
      );
      final q = math.max(2.0, o.radio * u * 1.15);
      final foto = arte.piezas[o.foto]!;
      if (o.foto == 'gigante') {
        final k = q / 172;
        _foto(foto, aqui, foto.width * k, foto.height * k, alfa);
        continue;
      }
      _foto(foto, aqui, q * 2.24, q * 2.24, alfa);
      // La sombra, del lado contrario a su estrella.
      final b = -z * q * .5;
      lienzo
        ..save()
        ..translate(aqui.dx, aqui.dy)
        ..rotate(math.atan2(p.dy - aqui.dy, p.dx - aqui.dx))
        ..drawCircle(
          Offset.zero,
          q * 1.03,
          Paint()
            ..color = Color.fromRGBO(0, 0, 0, alfa)
            ..shader = ui.Gradient.linear(
              Offset(b + q * .45, 0),
              Offset(b - q * .35, 0),
              const [Color(0x0006070C), Color.fromRGBO(8, 8, 16, .84)],
            ),
        )
        ..restore();
    }
  }

  /// El destello de la estrella que nace y el pulso que dice cuál es la última
  /// cuando se ve de lejos.
  void _ondas(Offset p, double nacer) {
    final pincel = Paint()..style = PaintingStyle.stroke;
    if (nacer < 1) {
      lienzo.drawCircle(
        p,
        14 + 90 * nacer,
        pincel
          ..strokeWidth = 2
          ..color = Color.fromRGBO(255, 217, 168, (1 - nacer) * .9),
      );
    }
    if (!_cerca && grupo == null) {
      final w = (reloj * .5) % 1;
      lienzo.drawCircle(
        p,
        7 + 15 * w,
        pincel
          ..strokeWidth = 1.4
          ..color = Color.fromRGBO(255, 194, 214, (1 - w) * .8),
      );
    }
  }

  /// Lo de delante se aparta al acercarse.
  double get _delante => 1 - suaveMundo((zoom - 1) / .3);

  double get _tCerca => fase.de >= 4 ? 0 : fase.t;

  void _gigante() {
    final a = _sitiosGigante[math.min(fase.de, 4)];
    final b = _sitiosGigante[math.min(fase.a, 4)];
    final t = _tCerca;
    final alfa = mezclaMundo(a.$4, b.$4, t) * _delante;
    if (alfa <= .01) return;
    final radio = math.exp(mezclaMundo(math.log(a.$3), math.log(b.$3), t));
    final foto = arte.piezas['gigante']!;
    final k = radio / 172 * escala;
    final sx = escena.vaiven.dx;
    final sy = escena.vaiven.dy;
    _foto(
      foto,
      Offset(
        escena.centro.dx + (mezclaMundo(a.$1, b.$1, t) - sx * 2) * escala,
        math.min(
              escena.centro.dy + mezclaMundo(a.$2, b.$2, t) * escala,
              escena.suelo - radio * escala * 1.25,
            ) -
            sy * 2 * escala,
      ),
      foto.width * k,
      foto.height * k,
      alfa,
    );
  }

  void _nori() {
    final alfa = _delante;
    if (alfa <= .01) return;
    final a = _sitiosNori[math.min(fase.de, 4)];
    final b = _sitiosNori[math.min(fase.a, 4)];
    final t = _tCerca;
    final u = mezclaMundo(a.$1, b.$1, t) * escala;
    final x = mezclaMundo(a.$2 * a.$1, b.$2 * b.$1, t) * escala;
    final y = -mezclaMundo(a.$3 * a.$1, b.$3 * b.$1, t) * .985 * escala;
    final deFiesta = reloj - escena.fiesta >= 0 && reloj - escena.fiesta < 4;
    final arriba = math.min(
      escena.centro.dy + y - 1.828 * u,
      escena.suelo - 3.32 * u,
    );
    final mecido = quieta ? 0.0 : math.sin(reloj * .7) * 2;
    _foto(
      arte.piezas[deFiesta ? 'nori2' : 'nori']!,
      Offset(
        escena.centro.dx + x + .25 * u - escena.vaiven.dx * 1.5 * escala,
        arriba + 4.05 * u / 2 - escena.vaiven.dy * 1.5 * escala + mecido,
      ),
      5.4 * u,
      4.05 * u,
      alfa,
    );
  }

  void _foto(
    ui.Image foto,
    Offset centro,
    double ancho,
    double alto,
    double alfa, {
    Rect? trozo,
  }) => lienzo.drawImageRect(
    foto,
    trozo ?? Rect.fromLTWH(0, 0, foto.width.toDouble(), foto.height.toDouble()),
    Rect.fromCenter(center: centro, width: ancho, height: alto),
    Paint()
      ..color = Color.fromRGBO(0, 0, 0, alfa)
      ..filterQuality = trozo == null
          ? FilterQuality.medium
          : FilterQuality.low,
  );
}
