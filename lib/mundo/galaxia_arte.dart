import 'dart:convert';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';

import 'galaxia_cuentas.dart';

/// Un trozo del atlas: el cuadrado donde está el dibujo.
class TrozoAtlas {
  const TrozoAtlas(this.izquierda, this.arriba, this.lado);

  final double izquierda;
  final double arriba;
  final double lado;
}

/// Los destellos, soles y puntos de la galaxia en una sola imagen, para que la
/// tarjeta gráfica pinte mil estrellas de una vez (`drawRawAtlas`). Se dibujan
/// al cargar.
///
/// Cada destello va en tres tamaños y se usa el más cercano al que se ve:
/// encoger uno grande hasta 6 píxeles parpadea al moverse.
class AtlasGalaxia {
  AtlasGalaxia._(this.imagen, this.halos, this.soles, this.cruz, this.rosa)
    : _borrado = false;

  static const int tintes = 12;
  static const List<int> tamanos = [128, 48, 20];
  static const double _hueco = 8;
  static const double _ancho = 1024;

  final ui.Image imagen;

  /// Por tamaño y tinte.
  final List<List<TrozoAtlas>> halos;
  final List<List<TrozoAtlas>> soles;
  final TrozoAtlas cruz;
  final TrozoAtlas rosa;

  /// Un disco blanco de borde suave, para las motas: en un cuadrado se les ven
  /// las esquinas en el móvil.
  static const TrozoAtlas mota = TrozoAtlas(0, 0, 20);

  bool _borrado;

  /// El tamaño que toca para pintar algo de [lado] píxeles de pantalla.
  static int nivel(double lado) => lado > 48
      ? 0
      : lado > 20
      ? 1
      : 2;

  static Color _tinta(List<double> c, double alfa) {
    int canal(double v) =>
        (255 * math.pow(math.min(1, v), 1 / 1.6)).round().toInt();
    return Color.fromRGBO(canal(c[0]), canal(c[1]), canal(c[2]), alfa);
  }

  static Future<AtlasGalaxia> dibuja(ui.Image sol) async {
    final grabadora = ui.PictureRecorder();
    final lienzo = Canvas(grabadora);
    var x = mota.lado + _hueco;
    var y = 0.0;
    var alto = mota.lado;
    TrozoAtlas sitio(double lado) {
      if (x + lado + _hueco > _ancho) {
        x = 0;
        y += alto + _hueco;
        alto = 0;
      }
      final t = TrozoAtlas(x, y, lado);
      x += lado + _hueco;
      alto = math.max(alto, lado);
      return t;
    }

    _dibujaMota(lienzo);
    final cruz = sitio(256);
    _dibujaCruz(lienzo, cruz);
    final rosa = sitio(128);
    _dibujaRosa(lienzo, rosa);
    final halos = <List<TrozoAtlas>>[];
    final soles = <List<TrozoAtlas>>[];
    for (final lado in tamanos) {
      final h = <TrozoAtlas>[];
      final s = <TrozoAtlas>[];
      for (var k = 0; k < tintes; k++) {
        final luz = luzPorEdad(k / (tintes - 1));
        final a = sitio(lado.toDouble());
        _dibujaHalo(lienzo, a, luz);
        h.add(a);
        final b = sitio(lado.toDouble());
        _dibujaSol(lienzo, b, luz, sol);
        s.add(b);
      }
      halos.add(h);
      soles.add(s);
    }
    final dibujo = grabadora.endRecording();
    try {
      final imagen = await dibujo.toImage(_ancho.toInt(), (y + alto).ceil());
      return AtlasGalaxia._(imagen, halos, soles, cruz, rosa);
    } finally {
      dibujo.dispose();
    }
  }

  static Rect _rect(TrozoAtlas t) =>
      Rect.fromLTWH(t.izquierda, t.arriba, t.lado, t.lado);

  static void _dibujaMota(Canvas lienzo) => lienzo.drawRect(
    _rect(mota),
    Paint()
      ..shader = ui.Gradient.radial(
        _rect(mota).center,
        mota.lado / 2,
        const [Color(0xFFFFFFFF), Color(0xFFFFFFFF), Color(0x00FFFFFF)],
        const [0, .6, 1],
      ),
  );

  static void _dibujaHalo(Canvas lienzo, TrozoAtlas t, List<double> luz) {
    final centro = [for (final v in luz) mezclaMundo(v, 1, .65)];
    lienzo.drawRect(
      _rect(t),
      Paint()
        ..shader = ui.Gradient.radial(
          _rect(t).center,
          t.lado / 2,
          [
            _tinta(centro, .95),
            _tinta(centro, .85),
            _tinta(luz, .42),
            _tinta(luz, .16),
            _tinta(luz, .05),
            _tinta(luz, 0),
          ],
          const [0, .09, .16, .30, .55, 1],
        ),
    );
  }

  static void _dibujaSol(
    Canvas lienzo,
    TrozoAtlas t,
    List<double> luz,
    ui.Image sol,
  ) {
    final r = _rect(t);
    lienzo.saveLayer(r, Paint());
    lienzo.drawImageRect(
      sol,
      Offset.zero & Size(sol.width.toDouble(), sol.height.toDouble()),
      r,
      Paint()..filterQuality = FilterQuality.medium,
    );
    lienzo.drawRect(
      r,
      Paint()
        ..blendMode = BlendMode.srcATop
        ..color = _tinta(luz, .55),
    );
    lienzo.restore();
  }

  static void _dibujaRosa(Canvas lienzo, TrozoAtlas t) => lienzo.drawRect(
    _rect(t),
    Paint()
      ..shader = ui.Gradient.radial(
        _rect(t).center,
        t.lado / 2,
        const [
          Color.fromRGBO(255, 130, 170, .55),
          Color.fromRGBO(255, 110, 160, .18),
          Color.fromRGBO(255, 100, 150, 0),
        ],
        const [0, .5, 1],
      ),
  );

  static void _dibujaCruz(Canvas lienzo, TrozoAtlas t) {
    final c = _rect(t).center;
    const paradas = [0.0, .3, .5, .7, 1.0];
    const alfas = [0.0, .10, .9, .10, 0.0];
    final colores = [for (final a in alfas) Color.fromRGBO(255, 226, 176, a)];
    for (final (w, h) in const [(256.0, 5.0), (5.0, 200.0)]) {
      final media = w > h ? Offset(w / 2, 0) : Offset(0, h / 2);
      lienzo.drawOval(
        Rect.fromCenter(center: c, width: w, height: h),
        Paint()
          ..shader = ui.Gradient.linear(c - media, c + media, colores, paradas),
      );
    }
  }

  void libera() {
    if (_borrado) return;
    _borrado = true;
    imagen.dispose();
  }
}

/// El arte de la galaxia, listo para pintar.
///
/// De dónde salen los ficheros lo dice quien lo carga: hoy, los del
/// laboratorio; cuando salga de verdad, los que baje del servidor.
///
/// Los fondos son grandes (unos 10 MB cada uno una vez abiertos): se guardan
/// sin abrir y solo se abren los que hacen falta ahora ([pide]). Todos
/// abiertos a la vez pasarían de 100 MB.
class ArteGalaxia extends ChangeNotifier {
  ArteGalaxia._({
    required this.datos,
    required this._fondos,
    required this.piezas,
    required this.atlas,
    required this.disco,
    required this.capa,
    required this.peso,
    required this.dibujos,
  });

  /// Los fondos: se abren cuando hacen falta.
  static const List<String> nombresFondos = [
    'cielo', 'n1', 'n10', 'n20', 'n30', 'n50', //
    'g100', 'g400', 'g1000', 'x100', 'x400', 'x1000',
  ];

  /// Lo pequeño: se abre todo al cargar.
  static const List<String> nombresPiezas = [
    'gigante', 'tierra', 'rojo', 'helado', 'gris', 'gas', 'disco', 'sol', //
    'nori', 'nori2',
  ];

  /// Cuántos fondos hay abiertos como mucho: los que hacen falta a la vez en
  /// el peor caso ([fondosPara]).
  static const int maximoAbiertos = 6;

  /// Dónde están los shaders de este paquete en una app. En sus propios tests
  /// no hay prefijo: están en `shaders`.
  static const String carpetaShaders = 'packages/norday_flutter_core/shaders';

  final DatosGalaxia datos;
  final Map<String, Uint8List> _fondos;
  final Map<String, ui.Image> piezas;
  final AtlasGalaxia atlas;

  /// `shaders/mundo_disco.frag`.
  final ui.FragmentShader disco;

  /// `shaders/mundo_capa.frag`.
  final ui.FragmentShader capa;

  /// Lo que ocupan los ficheros, en bytes.
  final int peso;

  /// El dibujo de cada figura, en unidades de figura y con la y hacia abajo.
  final List<Path> dibujos;

  /// Los abiertos, del que hace más que no se usa al más reciente.
  final Map<String, ui.Image> _abiertos = {};
  final Map<String, Future<void>> _abriendo = {};

  /// Los que no se han podido abrir: no se vuelven a intentar en cada imagen.
  final Set<String> _rotos = {};
  bool _liberado = false;

  /// Carga todo menos los fondos, que solo se leen. [leer] recibe el nombre
  /// del fichero (`datos.json`, `n10.webp`…). Si falta algo, falla entero:
  /// media galaxia no se enseña.
  static Future<ArteGalaxia> carga(
    Future<Uint8List> Function(String fichero) leer, {
    String shaders = carpetaShaders,
  }) async {
    var peso = 0;
    Future<Uint8List> lee(String fichero) async {
      final b = await leer(fichero);
      peso += b.length;
      return b;
    }

    final fondos = <String, Uint8List>{};
    final piezas = <String, ui.Image>{};
    AtlasGalaxia? atlas;
    try {
      final datos = DatosGalaxia.deJson(utf8.decode(await lee('datos.json')));
      // `Future.wait` espera a todas aunque una falle: así se pueden soltar
      // las que sí se abrieron.
      await Future.wait([
        for (final n in nombresFondos)
          lee('$n.webp').then((b) => fondos[n] = b),
        for (final n in nombresPiezas)
          lee('$n.webp').then((b) async => piezas[n] = await _abre(b)),
      ]);
      final disco = await ui.FragmentProgram.fromAsset(
        '$shaders/mundo_disco.frag',
      );
      final capa = await ui.FragmentProgram.fromAsset(
        '$shaders/mundo_capa.frag',
      );
      atlas = await AtlasGalaxia.dibuja(piezas['sol']!);
      return ArteGalaxia._(
        datos: datos,
        fondos: fondos,
        piezas: piezas,
        atlas: atlas,
        disco: disco.fragmentShader(),
        capa: capa.fragmentShader(),
        peso: peso,
        dibujos: [for (final f in datos.figuras) _camino(f)],
      );
    } catch (_) {
      for (final i in piezas.values) {
        i.dispose();
      }
      atlas?.libera();
      rethrow;
    }
  }

  static Future<ui.Image> _abre(Uint8List bytes) async {
    final codec = await ui.instantiateImageCodec(bytes);
    try {
      return (await codec.getNextFrame()).image;
    } finally {
      codec.dispose();
    }
  }

  static Path _camino(FiguraGalaxia f) {
    final p = Path();
    for (final linea in f.dibujo) {
      p.addPolygon([for (final q in linea) Offset(q.dx, -q.dy)], false);
    }
    return p;
  }

  /// Los fondos que se ven en una fase, y solo esos: parada, la galaxia no
  /// guarda abierto el del marco siguiente. Con [nube], también el que
  /// envuelve una constelación al acercarse.
  static Set<String> fondosPara(FaseGalaxia f, {String? nube}) {
    final de = marcosGalaxia[f.de];
    final a = marcosGalaxia[f.a];
    if (!f.lejos) return {if (f.t < 1) 'n$de', if (f.t > 0) 'n$a'};
    return {
      'cielo',
      if (f.t < 1)
        if (f.deCerca) 'n$de' else ...{'g$de', 'x$de'},
      if (f.t > 0) ...{'g$a', 'x$a'},
      ?nube,
    };
  }

  /// Un fondo, si ya está abierto.
  ui.Image? fondo(String nombre) => _abiertos[nombre];

  /// Lo que ocupan los fondos abiertos, en bytes.
  int get memoria => _abiertos.values.fold(
    0,
    (suma, i) => suma + i.width * i.height * 4, //
  );

  /// Abre los fondos que falten y avisa al terminar cada uno; los que hace
  /// más que no se usan se cierran. El futuro acaba cuando están todos.
  Future<void> pide(Set<String> nombres) {
    if (_liberado) return Future.value();
    final faltan = <Future<void>>[];
    for (final n in nombres) {
      final abierto = _abiertos.remove(n);
      if (abierto != null) {
        _abiertos[n] = abierto;
      } else if (!_rotos.contains(n)) {
        faltan.add(_abriendo[n] ??= _abreFondo(n));
      }
    }
    return faltan.isEmpty ? Future.value() : Future.wait(faltan);
  }

  Future<void> _abreFondo(String nombre) async {
    try {
      final imagen = await _abre(_fondos[nombre]!);
      if (_liberado) {
        imagen.dispose();
        return;
      }
      _abiertos[nombre] = imagen;
      while (_abiertos.length > maximoAbiertos) {
        _abiertos.remove(_abiertos.keys.first)!.dispose();
      }
      notifyListeners();
    } catch (e) {
      _rotos.add(nombre);
      debugPrint('Mundo: no se ha podido abrir «$nombre»: $e');
    } finally {
      _abriendo.remove(nombre);
    }
  }

  /// Suelta la memoria de las imágenes. Después no se puede pintar.
  @override
  void dispose() {
    _liberado = true;
    for (final i in [...piezas.values, ..._abiertos.values]) {
      i.dispose();
    }
    _abiertos.clear();
    atlas.libera();
    disco.dispose();
    capa.dispose();
    super.dispose();
  }
}
