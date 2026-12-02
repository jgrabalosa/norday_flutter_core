import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../l10n/catalogos_core.dart';
import '../models/manifiesto_arte.dart';
import '../services/arte_prendas_service.dart';
import '../services/manifiesto_compartido.dart';

/// Un objeto de la casa (T-068b1) en su sitio: la imagen del manifiesto, o el
/// dibujo de reserva si no hay manifiesto, entrada, imagen o fichero. Nunca un
/// hueco ni un error. Ver `docs/funcionamiento/arte-prendas.md`.
///
/// Pide el manifiesto y el fichero como `NoriVestida`: [manifiesto] e
/// [imagen] son seams para los tests; por defecto, el manifiesto de la app y
/// `ArtePrendasService().imagen`.
class ObjetoCasa extends StatefulWidget {
  /// Código de producto del objeto (la clave de `objetos` del manifiesto).
  final String codigo;

  /// El sitio donde está (una casilla de `casillasCasa`): elige el
  /// dibujo de reserva.
  final String sitio;

  final ValueListenable<ManifiestoArte>? manifiesto;
  final Future<File?> Function(String ruta)? imagen;

  const ObjetoCasa({
    super.key,
    required this.codigo,
    required this.sitio,
    this.manifiesto,
    this.imagen,
  });

  @override
  State<ObjetoCasa> createState() => _ObjetoCasaState();
}

class _ObjetoCasaState extends State<ObjetoCasa> {
  late ValueListenable<ManifiestoArte> _manifiesto;

  /// La ruta que se pinta ahora y su fichero, si ya llegó.
  String? _ruta;
  File? _fichero;

  /// Las rutas ya pedidas (llegaran o no): no se vuelven a pedir en cada
  /// reconstrucción. Se olvidan si cambia el código.
  final Set<String> _pedidas = {};

  /// Los ficheros que ya llegaron, por ruta.
  final Map<String, File> _llegados = {};

  @override
  void initState() {
    super.initState();
    _manifiesto = widget.manifiesto ?? manifiestoArteNotifier;
    _manifiesto.addListener(_alCambiar);
    if (widget.manifiesto == null) unawaited(asegurarManifiesto());
    _actualizar();
  }

  @override
  void didUpdateWidget(covariant ObjetoCasa anterior) {
    super.didUpdateWidget(anterior);
    final manifiesto = widget.manifiesto ?? manifiestoArteNotifier;
    if (!identical(manifiesto, _manifiesto)) {
      _manifiesto.removeListener(_alCambiar);
      _manifiesto = manifiesto..addListener(_alCambiar);
    }
    if (anterior.codigo != widget.codigo) {
      _ruta = null;
      _fichero = null;
      _pedidas.clear();
      _llegados.clear();
    }
    _actualizar();
  }

  @override
  void dispose() {
    _manifiesto.removeListener(_alCambiar);
    super.dispose();
  }

  void _alCambiar() {
    if (!mounted) return;
    setState(_actualizar);
  }

  /// Mira el manifiesto y pide el fichero si la ruta cambió o aún no llegó.
  void _actualizar() {
    final objeto = _manifiesto.value.objetos[widget.codigo];
    final ruta = objeto?.imagen;
    if (ruta == null) {
      _ruta = null;
      _fichero = null;
      return;
    }
    if (ruta == _ruta) return;
    _ruta = ruta;
    _fichero = _llegados[ruta];
    if (_fichero == null && _pedidas.add(ruta)) _pedir(ruta);
  }

  /// Pide el fichero de [ruta]. `ArtePrendasService.imagen` ya devuelve `null`
  /// con una ruta mala, así que aquí no se valida.
  void _pedir(String ruta) {
    final imagen = widget.imagen ?? ArtePrendasService().imagen;
    unawaited(() async {
      File? fichero;
      try {
        fichero = await imagen(ruta);
      } catch (_) {
        fichero = null;
      }
      if (fichero == null) return;
      _llegados[ruta] = fichero;
      if (!mounted || _ruta != ruta) return;
      setState(() => _fichero = fichero);
    }());
  }

  @override
  Widget build(BuildContext context) {
    final fichero = _fichero;
    final Widget dibujo = fichero != null
        ? Image.file(fichero, fit: BoxFit.contain, gaplessPlayback: true)
        : CustomPaint(painter: _DibujoReserva(widget.sitio));
    final nombre = CatalogosCore.producto(context, widget.codigo, '');
    final pieza = SizedBox.expand(child: dibujo);
    if (nombre.isEmpty) return pieza;
    return Semantics(label: nombre, image: true, child: pieza);
  }
}

// Colores fijos a propósito: son solo del dibujo de reserva, que se ve sobre
// claro y sobre oscuro, hasta que llegue el arte de verdad.
const Color _relleno = Color(0xFF9E9E9E);
const Color _rellenoOscuro = Color(0xFF757575);
const Color _trazo = Color(0xFF424242);

/// El dibujo de reserva de un sitio: sencillo, con formas neutras.
class _DibujoReserva extends CustomPainter {
  final String sitio;

  const _DibujoReserva(this.sitio);

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final relleno = Paint()..color = _relleno;
    final oscuro = Paint()..color = _rellenoOscuro;
    final trazo = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeJoin = StrokeJoin.round
      ..color = _trazo;

    switch (sitio) {
      case 'alfombra':
      case 'Suelo':
        // Una alfombra vista de lado: una elipse ancha y baja.
        final rect = Rect.fromLTWH(
          size.width * 0.02,
          size.height * 0.25,
          size.width * 0.96,
          size.height * 0.7,
        );
        canvas.drawOval(rect, relleno);
        canvas.drawOval(rect, trazo);
      case 'planta':
      case 'Izquierda':
        // Una maceta con un tallo y tres hojas.
        final base = size.height * 0.95;
        final borde = size.height * 0.55;
        final maceta = Path()
          ..moveTo(size.width * 0.28, borde)
          ..lineTo(size.width * 0.72, borde)
          ..lineTo(size.width * 0.62, base)
          ..lineTo(size.width * 0.38, base)
          ..close();
        final tallo = Path()
          ..moveTo(size.width * 0.5, borde)
          ..lineTo(size.width * 0.5, size.height * 0.2);
        canvas.drawPath(tallo, trazo);
        canvas.drawPath(maceta, oscuro);
        canvas.drawPath(maceta, trazo);
        for (final hoja in [
          Rect.fromLTWH(
            size.width * 0.1,
            size.height * 0.2,
            size.width * 0.4,
            size.height * 0.2,
          ),
          Rect.fromLTWH(
            size.width * 0.5,
            size.height * 0.08,
            size.width * 0.4,
            size.height * 0.2,
          ),
          Rect.fromLTWH(
            size.width * 0.3,
            size.height * 0.4,
            size.width * 0.4,
            size.height * 0.16,
          ),
        ]) {
          canvas.drawOval(hoja, relleno);
          canvas.drawOval(hoja, trazo);
        }
      case 'lampara_leer':
      case 'Derecha':
        // Un poste con una pantalla arriba (una lámpara).
        final poste = Rect.fromLTWH(
          size.width * 0.47,
          size.height * 0.35,
          size.width * 0.06,
          size.height * 0.6,
        );
        canvas.drawRect(poste, oscuro);
        canvas.drawRect(poste, trazo);
        final pantalla = Path()
          ..moveTo(size.width * 0.2, size.height * 0.36)
          ..lineTo(size.width * 0.8, size.height * 0.36)
          ..lineTo(size.width * 0.66, size.height * 0.04)
          ..lineTo(size.width * 0.34, size.height * 0.04)
          ..close();
        canvas.drawPath(pantalla, relleno);
        canvas.drawPath(pantalla, trazo);
      case 'Arriba':
        // Una guirnalda: una línea y cinco triángulos colgando.
        final linea = Path()
          ..moveTo(0, size.height * 0.1)
          ..quadraticBezierTo(
            size.width * 0.5,
            size.height * 0.3,
            size.width,
            size.height * 0.1,
          );
        canvas.drawPath(linea, trazo);
        for (var i = 0; i < 5; i++) {
          final x = size.width * (0.1 + i * 0.2);
          final y = size.height * (0.12 + 0.06 * (i.isEven ? 1 : 0));
          final banderin = Path()
            ..moveTo(x - size.width * 0.08, y)
            ..lineTo(x + size.width * 0.08, y)
            ..lineTo(x, y + size.height * 0.45)
            ..close();
          canvas.drawPath(banderin, i.isEven ? relleno : oscuro);
          canvas.drawPath(banderin, trazo);
        }
      default:
        // Cualquier otra casilla: un rectángulo redondeado neutro.
        final caja = RRect.fromRectAndRadius(
          Rect.fromLTWH(
            size.width * 0.1,
            size.height * 0.1,
            size.width * 0.8,
            size.height * 0.8,
          ),
          Radius.circular(size.shortestSide * 0.18),
        );
        canvas.drawRRect(caja, relleno);
        canvas.drawRRect(caja, trazo);
    }
  }

  @override
  bool shouldRepaint(_DibujoReserva old) => old.sitio != sitio;
}
