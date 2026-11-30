import '../theme/casa_nori.dart';
import 'precio_tienda.dart';

/// La regla del escaparate de la tienda (T-069a1): en qué pestaña va cada
/// producto y qué sale en la franja «Temporada y novedades». Pura: sin
/// BuildContext ni backend. Los días se comparan por fecha, como
/// `precioEnTienda`.

/// Las cuatro pestañas del escaparate, en su orden.
enum PestanaTienda { nori, casa, identidades, comida }

/// Hasta cuántos días atrás cuenta algo como novedad.
const int diasNovedad = 30;

/// La pestaña de [producto]: las prendas, en Nori; lo de la casa (fondos y
/// objetos), en Casa; los temas y los avatares, en Identidades; y lo demás
/// (`Consumible`, `Protección` y lo que no se conozca), en Comida y pausas.
PestanaTienda pestanaDe(Map producto) {
  if (esPrenda(producto)) return PestanaTienda.nori;
  if (esDeCasa(producto)) return PestanaTienda.casa;
  final categoria = producto['categoria'];
  if (categoria == 'Tema' || categoria == 'Avatar') {
    return PestanaTienda.identidades;
  }
  return PestanaTienda.comida;
}

/// Si [producto] es de la casa: su categoría es un sitio de [sitiosCasa]
/// (el fondo o un objeto). Estos no salen en el catálogo de siempre: se ven
/// en el escaparate y en Decorar.
bool esDeCasa(Map producto) => sitiosCasa.contains(producto['categoria']);

/// Lo que dice la franja: la temporada (una colección con una oferta vigente y
/// la fecha en que acaba) y las novedades. Sin temporada, [coleccion] y [hasta]
/// son `null` y [deTemporada] vacía.
typedef FranjaEscaparate = ({
  String? coleccion,
  DateTime? hasta,
  List<Map> deTemporada,
  List<Map> novedades,
});

/// La franja del escaparate con el catálogo de [ahora].
///
/// - Temporada: de los productos con una oferta vigente hoy y `coleccion`, se
///   elige la colección cuya oferta vigente acaba antes. [deTemporada] son sus
///   productos con oferta vigente; [hasta], esa fecha.
/// - Novedades: los productos a la venta hoy, que no están en la temporada, con
///   `fechaAlta` de hace [diasNovedad] días o menos, o con una oferta vigente
///   cuyo `desde` es de esos días. Una `fechaAlta` mal escrita o ausente no
///   cuenta por sí sola, y una fecha de alta futura tampoco.
FranjaEscaparate franjaEscaparate(List<dynamic> catalogo, DateTime ahora) {
  final hoy = DateTime(ahora.year, ahora.month, ahora.day);
  final productos = [
    for (final p in catalogo)
      if (p is Map) p,
  ];

  String? coleccion;
  DateTime? hasta;
  for (final p in productos) {
    final nombreColeccion = p['coleccion'];
    if (nombreColeccion is! String) continue;
    final vigente = _ofertaVigente(p, hoy);
    if (vigente == null) continue;
    if (hasta == null || vigente.hasta.isBefore(hasta)) {
      hasta = vigente.hasta;
      coleccion = nombreColeccion;
    }
  }

  final deTemporada = <Map>[
    if (coleccion != null)
      for (final p in productos)
        if (p['coleccion'] == coleccion && _ofertaVigente(p, hoy) != null) p,
  ];
  final enTemporada = {for (final p in deTemporada) p['productoId']};

  final novedades = <Map>[];
  for (final p in productos) {
    if (precioEnTienda(p, ahora) == null) continue;
    if (enTemporada.contains(p['productoId'])) continue;
    final alta = _dia(p['fechaAlta']);
    final vigente = _ofertaVigente(p, hoy);
    final reciente =
        (alta != null && _reciente(alta, hoy)) ||
        (vigente != null && _reciente(vigente.desde, hoy));
    if (reciente) novedades.add(p);
  }

  return (
    coleccion: coleccion,
    hasta: hasta,
    deTemporada: List.unmodifiable(deTemporada),
    novedades: List.unmodifiable(novedades),
  );
}

/// La oferta que vale hoy de [producto], igual que la que usa `precioEnTienda`
/// (si se solapan, la de `desde` más reciente). `null` si no hay ninguna.
({DateTime desde, DateTime hasta, int precio})? _ofertaVigente(
  Map producto,
  DateTime hoy,
) {
  ({DateTime desde, DateTime hasta, int precio})? vigente;
  final crudas = producto['ofertas'];
  if (crudas is! List) return null;
  for (final o in crudas) {
    if (o is! Map) continue;
    final desde = _dia(o['desde']);
    final hasta = _dia(o['hasta']);
    final precio = o['precio'];
    if (desde == null || hasta == null || precio is! num) continue;
    if (hoy.isBefore(desde) || hoy.isAfter(hasta)) continue;
    if (vigente == null || desde.isAfter(vigente.desde)) {
      vigente = (desde: desde, hasta: hasta, precio: precio.toInt());
    }
  }
  return vigente;
}

/// `true` si [fecha] es de hoy o de hace [diasNovedad] días o menos.
bool _reciente(DateTime fecha, DateTime hoy) {
  final dias = _diasEntre(fecha, hoy);
  return dias >= 0 && dias <= diasNovedad;
}

/// Días completos de [desde] a [hasta], sin hora ni cambio de hora.
int _diasEntre(DateTime desde, DateTime hasta) => DateTime.utc(
  hasta.year,
  hasta.month,
  hasta.day,
).difference(DateTime.utc(desde.year, desde.month, desde.day)).inDays;

DateTime? _dia(Object? valor) {
  if (valor is! String) return null;
  final m = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$').firstMatch(valor);
  if (m == null) return null;
  return DateTime(
    int.parse(m.group(1)!),
    int.parse(m.group(2)!),
    int.parse(m.group(3)!),
  );
}
