import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../models/manifiesto_arte.dart';
import '../services/arte_prendas_service.dart';
import '../services/manifiesto_compartido.dart';
import '../theme/app_theme.dart';

/// El dibujo de una comida (T-079a): su imagen del manifiesto si ya llegó, y si
/// no (T-183b), un plato: la silueta del cuenco de Comer en un círculo. Pide la
/// imagen una sola vez, como `ObjetoCasa`. [manifiesto] e [imagen] son seams
/// para los tests.
class DibujoComida extends StatefulWidget {
  /// Código de producto de la comida.
  final String codigo;

  /// Lado del dibujo, en puntos.
  final double tamano;

  /// En silueta (T-108b): de un solo color apagado, sin detalle. Para lo que
  /// aún no se ha probado en el recetario.
  final bool silueta;

  final ValueListenable<ManifiestoArte>? manifiesto;
  final Future<File?> Function(String ruta)? imagen;

  const DibujoComida({
    super.key,
    required this.codigo,
    this.tamano = 32,
    this.silueta = false,
    this.manifiesto,
    this.imagen,
  });

  @override
  State<DibujoComida> createState() => _DibujoComidaState();
}

class _DibujoComidaState extends State<DibujoComida> {
  late ValueListenable<ManifiestoArte> _manifiesto;

  /// La ruta que se pinta ahora y su fichero, si ya llegó.
  String? _ruta;
  File? _fichero;

  /// Las rutas ya pedidas (llegaran o no): no se vuelven a pedir.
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
  void didUpdateWidget(covariant DibujoComida anterior) {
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

  void _actualizar() {
    final ruta = _manifiesto.value.comidas[widget.codigo]?.imagen;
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
    final tamano = widget.tamano;
    final silueta = widget.silueta;
    final dibujo = SizedBox(
      width: tamano,
      height: tamano,
      child: fichero != null
          ? Image.file(fichero, fit: BoxFit.contain, gaplessPlayback: true)
          : DecoratedBox(
              decoration: BoxDecoration(
                color: tokens(context).inactivo,
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Image.asset(
                  'assets/tienda/boton_comer.png',
                  package: 'norday_flutter_core',
                  width: tamano * 0.6,
                  height: tamano * 0.6,
                  color: tokens(context).textMuted,
                  colorBlendMode: BlendMode.srcIn,
                  excludeFromSemantics: true,
                ),
              ),
            ),
    );
    // En silueta, la imagen del manifiesto se pinta de un solo color apagado,
    // sin detalle (el icono ya lo va).
    if (!silueta || fichero == null) return dibujo;
    return ColorFiltered(
      colorFilter: ColorFilter.mode(tokens(context).textMuted, BlendMode.srcIn),
      child: dibujo,
    );
  }
}
