import 'dart:async';
import 'dart:io';
import 'dart:ui' as ui;
import 'dart:ui' show Canvas, FilterQuality, Paint, Rect;

import 'package:flutter/services.dart';

import '../models/cuarto_nori.dart';
import '../models/geometria_cuarto.dart';
import '../models/manifiesto_arte.dart';
import '../theme/casa_nori.dart';
import '../theme/exterior_cuarto.dart';
import 'arte_prendas_service.dart';

/// Lo que deja [CuartoWidgetNori.componer].
class CuartoComponido {
  /// Ruta absoluta del PNG.
  final String ruta;

  /// Rutas de arte que sí se pintaron.
  final Set<String> pintadas;

  const CuartoComponido({required this.ruta, required this.pintadas});
}

/// El cuarto de Nori para el widget de la pantalla de inicio: sin techo y sin
/// Nori, con lo puesto en la casa y el exterior del momento, en un PNG
/// cuadrado. Se compone a mano con `dart:ui`, sin `BuildContext` (como
/// `RetratoWidgetNori`). Va sin sombras ni luces: el widget pone a Nori encima.
class CuartoWidgetNori {
  CuartoWidgetNori._();

  /// Lado del PNG final.
  static const int ladoSalida = 640;

  /// Nombre del fichero dentro de la carpeta.
  static const String nombreFichero = 'cuarto.png';

  /// Las casillas con pieza, de atrás adelante (sin pared, suelo ni techo, que
  /// son fondos, ni la lámpara de techo, que cuelga de un techo que no está).
  static const List<String> _orden = [
    'ventana',
    'cortina',
    'libreria',
    'planta',
    'lampara_leer',
    'sillon',
    'mesilla',
    'despertador',
    'cama',
    'alfombra',
  ];

  static const ui.Color _colorPared = ui.Color(0xFFF3E7CF);
  static const ui.Color _colorSuelo = ui.Color(0xFFD9B98A);

  /// Las rutas de arte de [casa] según [manifiesto] (lo que habría que pintar).
  static Set<String> rutasDe(
    Map<String, String> casa,
    ManifiestoArte manifiesto,
  ) {
    final r = <String>{};
    for (final c in casillasCasa) {
      final codigo = casillaDisponible(c, casa) ? casa[c] : null;
      final ruta = codigo == null ? null : manifiesto.objetos[codigo]?.imagen;
      if (ruta != null) r.add(ruta);
    }
    return r;
  }

  /// Compone el cuarto y lo guarda en `[carpeta]/cuarto.png` (primero `.part`,
  /// luego se renombra). Lanza si algo falla; una pieza que no se puede traer
  /// no se pinta.
  ///
  /// [casillas], [imagen] y [bundle] sustituyen a `CasillasCuarto.cargar`,
  /// `ArtePrendasService().imagen` y `rootBundle` (para pruebas).
  static Future<CuartoComponido> componer({
    required Map<String, String> casa,
    required ManifiestoArte manifiesto,
    required EstadoExterior exterior,
    required Directory carpeta,
    CasillasCuarto? casillas,
    Future<File?> Function(String ruta)? imagen,
    AssetBundle? bundle,
  }) async {
    final datos = casillas ?? await CasillasCuarto.cargar();
    final pedir = imagen ?? ArtePrendasService().imagen;
    final assets = bundle ?? rootBundle;
    final imagenes = <ui.Image>[];
    final pintadas = <String>{};
    try {
      final g = GeometriaCuarto.calcular(datos, datos.pantallaRef);

      Future<ui.Image?> deRuta(String ruta) async {
        try {
          final f = await pedir(ruta);
          if (f == null) return null;
          final i = await _decodificar(await f.readAsBytes());
          imagenes.add(i);
          return i;
        } catch (_) {
          return null;
        }
      }

      Future<ui.Image?> pieza(String casilla) async {
        final codigo = casillaDisponible(casilla, casa) ? casa[casilla] : null;
        final ruta = codigo == null ? null : manifiesto.objetos[codigo]?.imagen;
        if (ruta == null) return null;
        final i = await deRuta(ruta);
        if (i != null) pintadas.add(ruta);
        return i;
      }

      ui.Image? cielo;
      try {
        final d = await assets.load(
          'packages/norday_flutter_core/assets/cuarto/'
          'exterior_${exterior.name}.webp',
        );
        cielo = await _decodificar(d.buffer.asUint8List());
        imagenes.add(cielo);
      } catch (_) {
        cielo = null;
      }

      final pared = await pieza('pared');
      final suelo = await pieza('suelo');
      final piezas = <String, ui.Image>{};
      for (final c in _orden) {
        final i = await pieza(c);
        if (i != null) piezas[c] = i;
      }

      final ancho = g.pantalla.width;
      final alto = g.pantalla.height;
      final grab = ui.PictureRecorder();
      final lienzo = Canvas(grab, Rect.fromLTWH(0, 0, ancho, alto));

      // Exterior detrás de la pared, en el hueco del cristal.
      final hueco = g.exterior;
      if (hueco != null && piezas.containsKey('ventana')) {
        if (cielo != null) {
          _cubrir(lienzo, cielo, hueco);
        } else {
          lienzo.drawRect(hueco, Paint()..color = const ui.Color(0xFF7EC3EE));
        }
      }

      // Pared (con el hueco del cristal) y suelo.
      final rp = g.fondos['pared'];
      if (rp != null) {
        lienzo.save();
        if (hueco != null && piezas.containsKey('ventana')) {
          lienzo.clipPath(
            ui.Path.combine(
              ui.PathOperation.difference,
              ui.Path()..addRect(rp),
              ui.Path()..addRect(hueco),
            ),
          );
        }
        if (pared != null) {
          _anchoArriba(lienzo, pared, rp);
        } else {
          lienzo.drawRect(rp, Paint()..color = _colorPared);
        }
        lienzo.restore();
      }
      final rs = g.fondos['suelo'];
      if (rs != null) {
        if (suelo != null) {
          _anchoArriba(lienzo, suelo, rs);
        } else {
          lienzo.drawRect(rs, Paint()..color = _colorSuelo);
        }
      }

      for (final c in _orden) {
        final i = piezas[c];
        final r = g.casillas[c];
        if (i == null || r == null) continue;
        _contener(lienzo, i, r);
      }

      final foto = grab.endRecording();
      final completo = await foto.toImage(ancho.round(), alto.round());
      foto.dispose();
      imagenes.add(completo);

      // Cuadrado: el ancho del cuarto, desde 8 px sobre la ventana (sin
      // techo), sin salirse del lienzo.
      final arriba = g.casillas['ventana']?.top ?? g.cuarto.top;
      final lado = g.cuarto.width.clamp(1.0, ancho);
      final y = (arriba - 8 * g.k).clamp(0.0, (alto - lado).clamp(0.0, alto));
      final x = g.cuarto.left.clamp(0.0, (ancho - lado).clamp(0.0, ancho));
      final salida = ui.PictureRecorder();
      final lz = Canvas(
        salida,
        Rect.fromLTWH(0, 0, ladoSalida.toDouble(), ladoSalida.toDouble()),
      );
      lz.drawImageRect(
        completo,
        Rect.fromLTWH(x, y, lado, lado),
        Rect.fromLTWH(0, 0, ladoSalida.toDouble(), ladoSalida.toDouble()),
        Paint()..filterQuality = FilterQuality.high,
      );
      final fotoFinal = salida.endRecording();
      final img = await fotoFinal.toImage(ladoSalida, ladoSalida);
      fotoFinal.dispose();
      imagenes.add(img);
      final png = await img.toByteData(format: ui.ImageByteFormat.png);
      if (png == null) throw StateError('sin PNG');

      await carpeta.create(recursive: true);
      final ruta = '${carpeta.path}/$nombreFichero';
      final parcial = File('$ruta.part');
      await parcial.writeAsBytes(png.buffer.asUint8List(), flush: true);
      await parcial.rename(ruta);
      return CuartoComponido(ruta: ruta, pintadas: pintadas);
    } finally {
      for (final i in imagenes) {
        i.dispose();
      }
    }
  }

  static Rect _origen(ui.Image i) =>
      Rect.fromLTWH(0, 0, i.width.toDouble(), i.height.toDouble());

  static Paint get _pincel => Paint()..filterQuality = FilterQuality.high;

  /// [i] llenando [r] entera (cubre y recorta lo que sobra, centrado).
  static void _cubrir(Canvas c, ui.Image i, Rect r) {
    final o = _origen(i);
    final e = (r.width / o.width) > (r.height / o.height)
        ? r.width / o.width
        : r.height / o.height;
    if (!e.isFinite || e <= 0) return;
    final w = r.width / e;
    final h = r.height / e;
    final src = Rect.fromLTWH((o.width - w) / 2, (o.height - h) / 2, w, h);
    c.drawImageRect(i, src, r, _pincel);
  }

  /// [i] al ancho de [r], alineada arriba; lo que sobra por abajo se corta.
  static void _anchoArriba(Canvas c, ui.Image i, Rect r) {
    final o = _origen(i);
    if (o.width <= 0 || r.isEmpty) return;
    final alto = o.height * r.width / o.width;
    c.save();
    c.clipRect(r);
    c.drawImageRect(i, o, Rect.fromLTWH(r.left, r.top, r.width, alto), _pincel);
    c.restore();
  }

  /// [i] entera dentro de [r], centrada y sin deformar.
  static void _contener(Canvas c, ui.Image i, Rect r) {
    final o = _origen(i);
    if (o.isEmpty || r.isEmpty) return;
    final e = (r.width / o.width) < (r.height / o.height)
        ? r.width / o.width
        : r.height / o.height;
    final w = o.width * e;
    final h = o.height * e;
    c.drawImageRect(
      i,
      o,
      Rect.fromLTWH(
        r.left + (r.width - w) / 2,
        r.top + (r.height - h) / 2,
        w,
        h,
      ),
      _pincel,
    );
  }

  static Future<ui.Image> _decodificar(Uint8List datos) async {
    final codec = await ui.instantiateImageCodec(datos);
    try {
      return (await codec.getNextFrame()).image;
    } finally {
      codec.dispose();
    }
  }
}
