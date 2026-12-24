import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/painting.dart';
import 'package:norday_flutter_core/mundo/galaxia_arte.dart';
import 'package:norday_flutter_core/mundo/galaxia_cuentas.dart';

/// Las figuras y los sitios de verdad.
String jsonGalaxia() =>
    File('test/mundo/datos_galaxia.json').readAsStringSync();

DatosGalaxia datosGalaxia() => DatosGalaxia.deJson(jsonGalaxia());

Future<Uint8List> _png(
  int ancho,
  int alto,
  void Function(Canvas lienzo) dibuja,
) async {
  final g = ui.PictureRecorder();
  dibuja(Canvas(g));
  final dibujo = g.endRecording();
  final imagen = await dibujo.toImage(ancho, alto);
  final bytes = await imagen.toByteData(format: ui.ImageByteFormat.png);
  imagen.dispose();
  dibujo.dispose();
  return bytes!.buffer.asUint8List();
}

const Color azulDeMentira = Color(0xFF0000FF);

/// Una galaxia pequeña y de colores planos: el cielo azul oscuro, los discos
/// con la mitad izquierda verde y las nebulosas azules. Con ella se carga el
/// arte igual que con el de verdad. [pedidos] apunta qué se ha leído.
Future<Future<Uint8List> Function(String)> lectorDeMentira({
  List<String>? pedidos,
  Set<String> faltan = const {},
}) async {
  Future<Uint8List> plano(Color c, {int ancho = 54, int alto = 117}) =>
      _png(ancho, alto, (l) => l.drawPaint(Paint()..color = c));
  final cielo = await plano(const Color(0xFF000040));
  final nebulosa = await plano(azulDeMentira);
  final negro = await plano(const Color(0xFF000000), ancho: 80, alto: 120);
  final pieza = await plano(const Color(0x00000000), ancho: 20, alto: 20);
  final disco = await _png(160, 160, (l) {
    l
      ..drawPaint(Paint()..color = const Color(0xFF000000))
      ..drawRect(
        const Rect.fromLTWH(0, 0, 80, 160),
        Paint()..color = const Color(0xFF00FF00),
      );
  });
  return (fichero) async {
    pedidos?.add(fichero);
    if (faltan.contains(fichero)) throw StateError('falta $fichero');
    if (fichero == 'datos.json') {
      return Uint8List.fromList(jsonGalaxia().codeUnits);
    }
    if (fichero == 'cielo.webp') return cielo;
    return switch (fichero[0]) {
      'x' => negro,
      'n' when !fichero.startsWith('nori') => nebulosa,
      'g' when RegExp(r'^g\d').hasMatch(fichero) => disco,
      _ => pieza,
    };
  };
}

Future<ArteGalaxia> arteDeMentira() async =>
    ArteGalaxia.carga(await lectorDeMentira(), shaders: 'shaders');
