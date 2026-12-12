import '../models/manifiesto_arte.dart';
import 'mascota_assets.dart';
import 'prendas.dart';

/// Una prenda que toca pintar sobre Nori.
class CapaPrendaNori {
  /// El sitio (`Cuerpo`, `Cabeza`…), el código del producto y la ruta de su
  /// imagen en el arte de prendas.
  final String sitio;
  final String codigo;
  final String ruta;
  final PrendaArte prenda;

  const CapaPrendaNori({
    required this.sitio,
    required this.codigo,
    required this.ruta,
    required this.prenda,
  });
}

/// Qué capas componen a Nori para una fase y un ánimo.
class CapasNori {
  /// El cuerpo: el canónico si hay prendas; si no, el dibujo de siempre
  /// ([assetMascota]).
  final String cuerpo;

  /// Las prendas que tocan, en el orden de [ordenCapasPrenda].
  final List<CapaPrendaNori> prendas;

  /// El brote encima, o `null` si alguna prenda lo oculta o no hay prendas
  /// (el dibujo de siempre ya lo lleva).
  final String? brote;

  /// Píxeles (del lienzo de 1024) que se sube el brote.
  final int subida;

  const CapasNori({
    required this.cuerpo,
    required this.prendas,
    required this.brote,
    required this.subida,
  });
}

/// La decisión de qué se pinta de Nori: la comparten `NoriVestida` y el
/// retrato del widget. Una prenda toca si su código está en [manifiesto], la
/// fase está en sus `fases` y tiene imagen para la fase y el ánimo.
///
/// [disponible] deja fuera las prendas cuyo fichero aún no ha llegado: `oculta`
/// y la subida del brote solo cuentan para las que se pintan. Sin él, todas las
/// que tocan cuentan.
CapasNori capasNori({
  String? fase,
  String? estado,
  required Map<String, String> puestas,
  required ManifiestoArte manifiesto,
  bool Function(String ruta)? disponible,
}) {
  final f = faseYSufijoMascota(fase: fase, estado: estado);
  final prendas = <CapaPrendaNori>[];
  for (final sitio in ordenCapasPrenda) {
    final codigo = puestas[sitio];
    if (codigo == null) continue;
    final prenda = manifiesto.prendas[codigo];
    if (prenda == null || !prenda.fases.contains(f.fase)) continue;
    // Las caras de comer tienen la silueta de `sonriente`: la ropa, la suya.
    final ruta = prenda.imagenPara(
      f.fase,
      esCaraDeComer(f.sufijo) ? 'sonriente' : f.sufijo,
    );
    if (ruta == null) continue;
    if (disponible != null && !disponible(ruta)) continue;
    prendas.add(
      CapaPrendaNori(sitio: sitio, codigo: codigo, ruta: ruta, prenda: prenda),
    );
  }
  if (prendas.isEmpty) {
    return CapasNori(
      cuerpo: assetMascota(fase: fase, estado: estado),
      prendas: const [],
      brote: null,
      subida: 0,
    );
  }
  final oculta = prendas.any((c) => c.prenda.oculta.contains('brote'));
  final subida = prendas
      .map((c) => c.prenda.subidaBroteEn(f.fase))
      .fold<int>(0, (a, b) => b > a ? b : a);
  return CapasNori(
    cuerpo: assetCuerpoMascota(fase: fase, estado: estado),
    prendas: prendas,
    brote: oculta ? null : assetBroteMascota(fase: fase, estado: estado),
    subida: subida,
  );
}
