import 'dart:async';
import 'dart:io';
import 'dart:ui' as ui;
import 'dart:ui' show Canvas, FilterQuality, Paint, Rect;

import 'package:flutter/services.dart';

import '../models/manifiesto_arte.dart';
import '../theme/capas_nori.dart';
import '../widgets/imagen_mascota.dart' show ladoOriginalMascota;
import 'arte_prendas_service.dart';

/// Lo que deja [RetratoWidgetNori.componer].
class RetratosComponidos {
  /// Ruta absoluta del PNG de cada ánimo.
  final Map<String, String> rutas;

  /// Rutas de arte de las prendas que sí se pintaron (en alguna cara).
  final Set<String> pintadas;

  const RetratosComponidos({required this.rutas, required this.pintadas});
}

/// Una caja cuadrada del lienzo.
typedef CajaRecorte = ({int x, int y, int lado});

/// La Nori del widget de la pantalla de inicio: ya vestida, recortada y en PNG
/// (T-009i). Se compone a mano con `dart:ui`, sin `BuildContext`, con la misma
/// decisión de capas que `NoriVestida` ([capasNori]).
class RetratoWidgetNori {
  RetratoWidgetNori._();

  static const List<String> animos = [
    'dormida',
    'feliz',
    'exultante',
    'triste',
  ];

  /// Lado del PNG final.
  static const int ladoSalida = 512;

  /// Margen alrededor de Nori, sobre el lado de la caja.
  static const double margen = 0.04;

  /// Alfa a partir del cual un píxel cuenta como Nori.
  static const int umbralAlfa = 8;

  /// La caja cuadrada, centrada y sin salirse del lienzo, que contiene todo lo
  /// no transparente (alfa > [umbralAlfa]) de todas las imágenes RGBA de
  /// [ancho]×[alto], con [margen] por cada lado. Sin nada visible, el lienzo
  /// entero (el menor de los dos lados).
  static CajaRecorte cajaComun({
    required List<Uint8List> rgba,
    required int ancho,
    required int alto,
    double margen = RetratoWidgetNori.margen,
  }) {
    var minX = ancho, minY = alto, maxX = -1, maxY = -1;
    for (final px in rgba) {
      for (var y = 0; y < alto; y++) {
        final fila = y * ancho * 4;
        for (var x = 0; x < ancho; x++) {
          if (px[fila + x * 4 + 3] > umbralAlfa) {
            if (x < minX) minX = x;
            if (x > maxX) maxX = x;
            if (y < minY) minY = y;
            if (y > maxY) maxY = y;
          }
        }
      }
    }
    final tope = ancho < alto ? ancho : alto;
    if (maxX < 0) return (x: 0, y: 0, lado: tope);
    final w = maxX - minX + 1;
    final h = maxY - minY + 1;
    final mayor = w > h ? w : h;
    var lado = (mayor * (1 + 2 * margen)).ceil();
    if (lado > tope) lado = tope;
    final cx = (minX + maxX + 1) / 2;
    final cy = (minY + maxY + 1) / 2;
    var x = (cx - lado / 2).round();
    var y = (cy - lado / 2).round();
    if (x < 0) x = 0;
    if (y < 0) y = 0;
    if (x + lado > ancho) x = ancho - lado;
    if (y + lado > alto) y = alto - lado;
    return (x: x, y: y, lado: lado);
  }

  /// Compone las cuatro caras para [fase] y las guarda en [carpeta] como
  /// `nori_<ánimo>.png` (primero un `.part`, luego se renombra). Lanza si algo
  /// falla; una prenda que no se puede traer simplemente no se pinta.
  ///
  /// [imagen] sustituye a `ArtePrendasService().imagen` (para pruebas).
  static Future<RetratosComponidos> componer({
    required String fase,
    required Map<String, String> puestas,
    required ManifiestoArte manifiesto,
    required Directory carpeta,
    Future<File?> Function(String ruta)? imagen,
  }) async {
    final pedir = imagen ?? ArtePrendasService().imagen;
    final cacheAssets = <String, ui.Image>{};
    final cachePrendas = <String, ui.Image?>{};
    final lienzos = <ui.Image>[];
    final recortadas = <ui.Image>[];
    final pintadas = <String>{};
    try {
      Future<ui.Image> asset(String ruta) async {
        final hecho = cacheAssets[ruta];
        if (hecho != null) return hecho;
        final datos = await rootBundle.load(
          'packages/norday_flutter_core/$ruta',
        );
        final img = await _decodificar(datos.buffer.asUint8List());
        return cacheAssets[ruta] = img;
      }

      Future<ui.Image?> prenda(String ruta) async {
        if (cachePrendas.containsKey(ruta)) return cachePrendas[ruta];
        ui.Image? img;
        try {
          final f = await pedir(ruta);
          if (f != null) img = await _decodificar(await f.readAsBytes());
        } catch (_) {
          img = null;
        }
        return cachePrendas[ruta] = img;
      }

      final lado = ladoOriginalMascota.toDouble();
      final destino = Rect.fromLTWH(0, 0, lado, lado);
      for (final animo in animos) {
        final candidatas = capasNori(
          fase: fase,
          estado: animo,
          puestas: puestas,
          manifiesto: manifiesto,
        );
        for (final c in candidatas.prendas) {
          await prenda(c.ruta);
        }
        // Como en NoriVestida: `oculta` y la subida solo cuentan para las
        // prendas que sí se pintan.
        final capas = capasNori(
          fase: fase,
          estado: animo,
          puestas: puestas,
          manifiesto: manifiesto,
          disponible: (ruta) => cachePrendas[ruta] != null,
        );
        final grabadora = ui.PictureRecorder();
        final lienzo = Canvas(grabadora, destino);
        _pintar(lienzo, await asset(capas.cuerpo), destino);
        for (final c in capas.prendas) {
          _pintar(lienzo, cachePrendas[c.ruta]!, destino);
          pintadas.add(c.ruta);
        }
        final brote = capas.brote;
        if (brote != null) {
          lienzo.save();
          lienzo.translate(0, -capas.subida.toDouble());
          _pintar(lienzo, await asset(brote), destino);
          lienzo.restore();
        }
        final foto = grabadora.endRecording();
        lienzos.add(
          await foto.toImage(ladoOriginalMascota, ladoOriginalMascota),
        );
        foto.dispose();
      }

      final bytes = <Uint8List>[];
      for (final l in lienzos) {
        final d = await l.toByteData(format: ui.ImageByteFormat.rawRgba);
        if (d == null) throw StateError('sin píxeles');
        bytes.add(d.buffer.asUint8List());
      }
      final caja = cajaComun(
        rgba: bytes,
        ancho: ladoOriginalMascota,
        alto: ladoOriginalMascota,
      );

      await carpeta.create(recursive: true);
      final rutas = <String, String>{};
      for (var i = 0; i < animos.length; i++) {
        final grabadora = ui.PictureRecorder();
        final lienzo = Canvas(
          grabadora,
          Rect.fromLTWH(0, 0, ladoSalida.toDouble(), ladoSalida.toDouble()),
        );
        lienzo.drawImageRect(
          lienzos[i],
          Rect.fromLTWH(
            caja.x.toDouble(),
            caja.y.toDouble(),
            caja.lado.toDouble(),
            caja.lado.toDouble(),
          ),
          Rect.fromLTWH(0, 0, ladoSalida.toDouble(), ladoSalida.toDouble()),
          Paint()..filterQuality = FilterQuality.high,
        );
        final foto = grabadora.endRecording();
        final img = await foto.toImage(ladoSalida, ladoSalida);
        foto.dispose();
        recortadas.add(img);
        final png = await img.toByteData(format: ui.ImageByteFormat.png);
        if (png == null) throw StateError('sin PNG');
        final ruta = '${carpeta.path}/nori_${animos[i]}.png';
        final parcial = File('$ruta.part');
        await parcial.writeAsBytes(png.buffer.asUint8List(), flush: true);
        await parcial.rename(ruta);
        rutas[animos[i]] = ruta;
      }
      return RetratosComponidos(rutas: rutas, pintadas: pintadas);
    } finally {
      for (final i in [
        ...cacheAssets.values,
        ...cachePrendas.values.whereType<ui.Image>(),
        ...lienzos,
        ...recortadas,
      ]) {
        i.dispose();
      }
    }
  }

  static void _pintar(Canvas c, ui.Image img, Rect destino) {
    c.drawImageRect(
      img,
      Rect.fromLTWH(0, 0, img.width.toDouble(), img.height.toDouble()),
      destino,
      Paint()..filterQuality = FilterQuality.high,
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
