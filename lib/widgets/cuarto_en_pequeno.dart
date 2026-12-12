import 'dart:async';
import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../models/cuarto_nori.dart';
import '../models/forma_pieza.dart';
import '../models/geometria_cuarto.dart';
import '../models/manifiesto_arte.dart';
import '../services/arte_prendas_service.dart';
import '../services/manifiesto_compartido.dart';
import '../theme/casa_nori.dart';
import '../theme/exterior_cuarto.dart';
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
///
/// Con [ficheros] (casilla → fichero ya bajado), la pieza de cada casilla es
/// ese fichero y una casilla que no esté en el mapa no entra: así no queda
/// nada por resolver (la postal de Nori). Sin él, [ObjetoCasa].
Map<String, Widget> piezasDelCuarto(
  Map<String, String> mapa,
  CasillasCuarto? casillas, {
  Future<File?> Function(String ruta)? imagen,
  Map<String, File>? ficheros,
}) {
  final piezas = <String, Widget>{};
  for (final c in casillasCasa) {
    final codigo = mapa[c];
    if (codigo == null || !casillaDisponible(c, mapa)) continue;
    final Widget pieza;
    if (ficheros != null) {
      final fichero = ficheros[c];
      if (fichero == null) continue;
      pieza = SizedBox.expand(
        child: Image.file(
          fichero,
          fit: BoxFit.contain,
          gaplessPlayback: true,
          // Un fichero roto no deja la postal esperando: hueco vacío.
          errorBuilder: (_, _, _) => const SizedBox.shrink(),
        ),
      );
    } else {
      pieza = ObjetoCasa(
        codigo: codigo,
        sitio: c,
        conReserva: false,
        imagen: imagen,
      );
    }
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

/// Las rutas (en el manifiesto) de las imágenes de las piezas de [mapa], con el
/// mismo criterio que [piezasDelCuarto]: una por casilla con algo puesto y
/// disponible, sin repetir. Una pieza sin entrada o sin imagen en el manifiesto
/// no aporta ruta.
List<String> rutasDelCuarto(Map<String, String> mapa) {
  final objetos = manifiestoArteNotifier.value.objetos;
  final rutas = <String>[];
  for (final c in casillasCasa) {
    final codigo = mapa[c];
    if (codigo == null || !casillaDisponible(c, mapa)) continue;
    final ruta = objetos[codigo]?.imagen;
    if (ruta != null && !rutas.contains(ruta)) rutas.add(ruta);
  }
  return rutas;
}

/// Las imágenes de las piezas de [mapa] tal como las pinta `CuartoNori` con la
/// geometría [g]: por casilla, su ruta en el manifiesto y el ancho en píxeles
/// al que [ObjetoCasa] la descomprime ([ObjetoCasa.anchoDescodificado]). Mismo
/// criterio que [piezasDelCuarto]: pared, suelo y techo, en la caja del tamaño
/// de su fondo (el `FittedBox` la escala después); el resto, en el rectángulo
/// de su casilla. Una pieza sin ruta, sin fondo o sin casilla no entra.
///
/// Sirve para descomprimir el cuarto antes de enseñarlo (T-241): con otro
/// ancho, la caché de imágenes no la reconocería y se volvería a descomprimir.
Map<String, ({String ruta, int ancho})> imagenesDelCuarto(
  Map<String, String> mapa,
  CasillasCuarto casillas,
  GeometriaCuarto g,
  double densidad,
) {
  final objetos = manifiestoArteNotifier.value.objetos;
  final res = <String, ({String ruta, int ancho})>{};
  for (final c in casillasCasa) {
    final codigo = mapa[c];
    if (codigo == null || !casillaDisponible(c, mapa)) continue;
    final ruta = objetos[codigo]?.imagen;
    if (ruta == null) continue;
    final double ancho;
    final fondo = casillas.fondos[c];
    if (fondo != null) {
      final px = fondo.px;
      if (px == null) continue;
      ancho = px.width;
    } else if (c == 'pared' || c == 'suelo' || c == 'techo') {
      continue;
    } else {
      final r = g.casillas[c];
      if (r == null || !(r.width > 0)) continue;
      ancho = r.width;
    }
    res[c] = (
      ruta: ruta,
      ancho: ObjetoCasa.anchoDescodificado(ancho, densidad),
    );
  }
  return res;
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
/// alfombra. Por la ventana se ve [exterior] (por defecto, la tarde).
///
/// Con [aSangre] (la postal de Nori, T-153a) ocupa todo el ancho y el alto que
/// le den, sin esquinas redondeadas y sin techo: el cuarto sube hasta dejar 8
/// px de referencia por encima de la ventana y por abajo se recorta donde caiga.
/// [casillas], [ficheros] y [mascaraCristal], si llegan ya preparados (ver
/// `prepararTarjetaNori`), se usan desde el primer fotograma y no se pide nada.
class CuartoEnPequeno extends StatefulWidget {
  final Map<String, String> casa;
  final String? casillaProbando;

  /// El ancho más grande que ocupa (no cuenta con [aSangre]).
  final double anchoMaximo;

  /// La fase de Nori; `null`: `faseMascotaNotifier.value ?? 'CRIA'`.
  final String? fase;

  /// Lo que se ve por la ventana.
  final EstadoExterior exterior;

  /// Casillas ya leídas: sin ellas, se leen con [cargarCasillas].
  final CasillasCuarto? casillas;

  /// Casilla → fichero de su pieza, ya bajado (ver [piezasDelCuarto]).
  final Map<String, File>? ficheros;

  /// La máscara del cristal ya resuelta; sin ella se pide con [imagen].
  final ImageProvider? mascaraCristal;

  /// Para la `NoriVestida` de Nori; por defecto, los compartidos.
  final ValueListenable<Map<String, String>>? prendas;
  final ValueListenable<ManifiestoArte>? manifiesto;

  /// Sin esquinas, a todo el ancho y alto de la caja, sin techo.
  final bool aSangre;

  /// Seams de test: de dónde salen las casillas y los ficheros del arte.
  final Future<CasillasCuarto> Function()? cargarCasillas;
  final Future<File?> Function(String ruta)? imagen;

  const CuartoEnPequeno({
    super.key,
    required this.casa,
    this.casillaProbando,
    this.anchoMaximo = 320,
    this.fase,
    this.exterior = EstadoExterior.tarde,
    this.casillas,
    this.ficheros,
    this.mascaraCristal,
    this.prendas,
    this.manifiesto,
    this.aSangre = false,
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
    if (widget.casillas == null) unawaited(_cargarCasillas());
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
    if (widget.mascaraCristal != null) return;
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
        final aSangre = widget.aSangre;
        final ancho = aSangre
            ? caja.maxWidth
            : math.min(caja.maxWidth, widget.anchoMaximo);
        final pantalla = Size(ancho, ancho * 2340 / 1080);
        final casillas = widget.casillas ?? _casillas;
        if (casillas == null || ancho <= 0 || !ancho.isFinite) {
          return SizedBox(
            height: aSangre && caja.hasBoundedHeight
                ? caja.maxHeight
                : (ancho.isFinite ? ancho * 1450 / 1080 : 0),
          );
        }
        final g = GeometriaCuarto.calcular(casillas, pantalla);
        double alto;
        double subida = 0;
        if (aSangre) {
          alto = caja.hasBoundedHeight ? caja.maxHeight : pantalla.height;
          // Arriba, 8 px de referencia por encima de la ventana: sin techo.
          final arriba = g.casillas['ventana']?.top ?? g.cuarto.top;
          subida = math.max(0.0, arriba - 8 * g.k);
        } else {
          // Hasta un poco por debajo de lo más bajo del cuarto (la alfombra).
          final abajo = [
            g.cuarto.bottom,
            for (final r in g.casillas.values) r.bottom,
          ].reduce(math.max);
          alto = math.min(pantalla.height, abajo + 24 * g.k);
        }
        final rectNori = g.casillas['nori'];
        final fase = widget.fase ?? faseMascotaNotifier.value ?? 'CRIA';
        final cuarto = CuartoNori(
          casillas: casillas,
          piezas: piezasDelCuarto(
            widget.casa,
            casillas,
            imagen: widget.imagen,
            ficheros: widget.ficheros,
          ),
          formas: {
            ...formasDelCuarto(widget.casa, casillas),
            if (rectNori != null) 'nori': formaNori(rectNori, fase),
          },
          nori: _NoriQuieta(
            fase: fase,
            prendas: widget.prendas,
            manifiesto: widget.manifiesto,
            imagen: widget.imagen,
          ),
          exterior: widget.exterior,
          mascaraCristal: widget.mascaraCristal ?? _mascaraCristal,
          cajaCristal: cajaCristalDelCuarto(widget.casa, casillas),
          casillaProbando: widget.casillaProbando,
        );
        final recortado = OverflowBox(
          alignment: Alignment.topCenter,
          minWidth: pantalla.width,
          maxWidth: pantalla.width,
          minHeight: pantalla.height,
          maxHeight: pantalla.height,
          child: subida > 0
              ? Transform.translate(offset: Offset(0, -subida), child: cuarto)
              : cuarto,
        );
        return Center(
          child: SizedBox(
            key: const ValueKey('cuarto_en_pequeno'),
            width: ancho,
            height: alto,
            child: aSangre
                ? ClipRect(child: recortado)
                : ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: recortado,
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
  final ValueListenable<Map<String, String>>? prendas;
  final ValueListenable<ManifiestoArte>? manifiesto;
  final Future<File?> Function(String ruta)? imagen;

  const _NoriQuieta({
    required this.fase,
    this.prendas,
    this.manifiesto,
    this.imagen,
  });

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
                prendas: prendas ?? prendasEquipadasNotifier,
                manifiesto: manifiesto,
                imagen: imagen,
              ),
            ),
          ],
        );
      },
    );
  }
}
