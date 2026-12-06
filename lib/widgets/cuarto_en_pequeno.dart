import 'dart:async';
import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models/cuarto_nori.dart';
import '../models/forma_pieza.dart';
import '../models/geometria_cuarto.dart';
import '../services/arte_prendas_service.dart';
import '../services/manifiesto_compartido.dart';
import '../theme/casa_nori.dart';
import '../theme/mascota_refresh.dart';
import '../theme/prendas.dart';
import 'cuarto_nori.dart';
import 'nori_vestida.dart';
import 'objeto_casa.dart';

/// Las piezas del cuarto con [mapa] (casilla → código) puesto: una
/// [ObjetoCasa] sin dibujo de reserva por cada casilla con algo. Pared, suelo y
/// techo van en una caja del tamaño de su fondo (`CuartoNori` los mete en un
/// `FittedBox`); si el fondo no está en el JSON, esa pieza no entra. Lo
/// comparten la pantalla de Nori y la ficha de la Tienda.
Map<String, Widget> piezasDelCuarto(
  Map<String, String> mapa,
  CasillasCuarto? casillas, {
  Future<File?> Function(String ruta)? imagen,
}) {
  final piezas = <String, Widget>{};
  for (final c in casillasCasa) {
    final codigo = mapa[c];
    if (codigo == null) continue;
    final pieza = ObjetoCasa(
      codigo: codigo,
      sitio: c,
      conReserva: false,
      imagen: imagen,
    );
    final fondo = casillas?.fondos[c];
    if (fondo != null) {
      final px = fondo.px;
      if (px == null) continue;
      piezas[c] = SizedBox.fromSize(size: px.size, child: pieza);
    } else if (c == 'pared' || c == 'suelo' || c == 'techo') {
      continue;
    } else {
      piezas[c] = pieza;
    }
  }
  return piezas;
}

/// La forma de cada pieza de [mapa] (silueta, base y patas del manifiesto,
/// entre el lienzo de su casilla). Una pieza a la que le falte la silueta o la
/// base no lleva forma: sin sombra. Sin Nori: la añade quien la pinta.
Map<String, FormaPieza> formasDelCuarto(
  Map<String, String> mapa,
  CasillasCuarto? casillas,
) {
  final formas = <String, FormaPieza>{};
  if (casillas == null) return formas;
  final objetos = manifiestoArteNotifier.value.objetos;
  for (final c in casillasCasa) {
    final codigo = mapa[c];
    final objeto = codigo == null ? null : objetos[codigo];
    final casilla = casillas.casillas[c];
    if (objeto == null || casilla == null) continue;
    final forma = FormaPieza.deObjeto(objeto, casilla.lienzo);
    if (forma != null) formas[c] = forma;
  }
  return formas;
}

/// La ruta (en el manifiesto) de la máscara del cristal de la ventana de
/// [mapa], o `null` sin ventana o sin máscara.
String? rutaCristalDelCuarto(Map<String, String> mapa) {
  final codigo = mapa['ventana'];
  return codigo == null
      ? null
      : manifiestoArteNotifier.value.objetos[codigo]?.cristal;
}

/// La caja del cristal de la ventana de [mapa] en fracciones de su lienzo, o
/// `null` sin ventana, sin caja en el manifiesto o sin casilla en el JSON.
Rect? cajaCristalDelCuarto(Map<String, String> mapa, CasillasCuarto? casillas) {
  final codigo = mapa['ventana'];
  if (codigo == null) return null;
  final caja = manifiestoArteNotifier.value.objetos[codigo]?.cristalCaja;
  final lienzo = casillas?.casillas['ventana']?.lienzo;
  if (caja == null || lienzo == null) return null;
  if (lienzo.width <= 0 || lienzo.height <= 0) return null;
  return Rect.fromLTRB(
    caja.left / lienzo.width,
    caja.top / lienzo.height,
    caja.right / lienzo.width,
    caja.bottom / lienzo.height,
  );
}

/// El cuarto de Nori en pequeño (D-98, la ficha de la Tienda): [casa] (lo
/// puesto con la pieza a prueba ya encima), Nori quieta con sus prendas y, si
/// hay [casillaProbando], su casilla con el filo discontinuo. Sin botones, sin
/// hoja ni toques: solo se mira. Se pinta con la geometría de la pantalla de
/// referencia (1080 × 2340) a su ancho y se recorta por debajo de la
/// alfombra. De día, siempre.
class CuartoEnPequeno extends StatefulWidget {
  final Map<String, String> casa;
  final String? casillaProbando;

  /// El ancho más grande que ocupa.
  final double anchoMaximo;

  /// Seams de test: de dónde salen las casillas y los ficheros del arte.
  final Future<CasillasCuarto> Function()? cargarCasillas;
  final Future<File?> Function(String ruta)? imagen;

  const CuartoEnPequeno({
    super.key,
    required this.casa,
    this.casillaProbando,
    this.anchoMaximo = 320,
    this.cargarCasillas,
    this.imagen,
  });

  @override
  State<CuartoEnPequeno> createState() => _CuartoEnPequenoState();
}

class _CuartoEnPequenoState extends State<CuartoEnPequeno> {
  CasillasCuarto? _casillas;
  String? _rutaCristal;
  ImageProvider? _mascaraCristal;

  @override
  void initState() {
    super.initState();
    manifiestoArteNotifier.addListener(_alCambiarManifiesto);
    unawaited(asegurarManifiesto());
    unawaited(_cargarCasillas());
    _sincronizarCristal();
  }

  @override
  void didUpdateWidget(CuartoEnPequeno anterior) {
    super.didUpdateWidget(anterior);
    _sincronizarCristal();
  }

  @override
  void dispose() {
    manifiestoArteNotifier.removeListener(_alCambiarManifiesto);
    super.dispose();
  }

  Future<void> _cargarCasillas() async {
    try {
      final casillas = await (widget.cargarCasillas ?? CasillasCuarto.cargar)();
      if (mounted) setState(() => _casillas = casillas);
    } catch (e) {
      debugPrint('CuartoEnPequeno: no se pudieron leer las casillas: $e');
    }
  }

  void _alCambiarManifiesto() {
    if (!mounted) return;
    setState(_sincronizarCristal);
  }

  /// Si cambió la ruta del cristal, pide el fichero sin esperar. Nunca lanza.
  void _sincronizarCristal() {
    final ruta = rutaCristalDelCuarto(widget.casa);
    if (ruta == _rutaCristal) return;
    _rutaCristal = ruta;
    _mascaraCristal = null;
    if (ruta == null) return;
    final imagen = widget.imagen ?? ArtePrendasService().imagen;
    unawaited(() async {
      File? fichero;
      try {
        fichero = await imagen(ruta);
      } catch (_) {
        fichero = null;
      }
      if (fichero == null || !mounted || _rutaCristal != ruta) return;
      setState(() => _mascaraCristal = FileImage(fichero!));
    }());
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, caja) {
        final ancho = math.min(caja.maxWidth, widget.anchoMaximo);
        final pantalla = Size(ancho, ancho * 2340 / 1080);
        final casillas = _casillas;
        if (casillas == null || ancho <= 0) {
          return SizedBox(height: ancho * 1450 / 1080);
        }
        final g = GeometriaCuarto.calcular(casillas, pantalla);
        // Hasta un poco por debajo de lo más bajo del cuarto (la alfombra).
        final abajo = [
          g.cuarto.bottom,
          for (final r in g.casillas.values) r.bottom,
        ].reduce(math.max);
        final alto = math.min(pantalla.height, abajo + 24 * g.k);
        final rectNori = g.casillas['nori'];
        final fase = faseMascotaNotifier.value ?? 'CRIA';
        return Center(
          child: SizedBox(
            key: const ValueKey('cuarto_en_pequeno'),
            width: ancho,
            height: alto,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: OverflowBox(
                alignment: Alignment.topCenter,
                minWidth: pantalla.width,
                maxWidth: pantalla.width,
                minHeight: pantalla.height,
                maxHeight: pantalla.height,
                child: CuartoNori(
                  casillas: casillas,
                  piezas: piezasDelCuarto(
                    widget.casa,
                    casillas,
                    imagen: widget.imagen,
                  ),
                  formas: {
                    ...formasDelCuarto(widget.casa, casillas),
                    if (rectNori != null) 'nori': formaNori(rectNori, fase),
                  },
                  nori: _NoriQuieta(fase: fase),
                  mascaraCristal: _mascaraCristal,
                  cajaCristal: cajaCristalDelCuarto(widget.casa, casillas),
                  casillaProbando: widget.casillaProbando,
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Nori en su casilla, quieta y con lo que lleva puesto: un cuadrado de lado
/// T con los pies en el borde de abajo de la casilla ([cajaNori]).
class _NoriQuieta extends StatelessWidget {
  final String fase;

  const _NoriQuieta({required this.fase});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, caja) {
        final casilla = Offset.zero & Size(caja.maxWidth, caja.maxHeight);
        final cuadro = cajaNori(casilla, fase);
        final lado = math.max(0.0, cuadro.width);
        return Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned.fromRect(
              rect: cuadro,
              child: NoriVestida(
                fase: fase,
                estado: 'feliz',
                tamano: lado,
                prendas: prendasEquipadasNotifier,
              ),
            ),
          ],
        );
      },
    );
  }
}
