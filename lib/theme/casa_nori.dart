import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';

import '../l10n/norday_core_localizations.dart';

/// Por dónde se apoya lo que va en un sitio dentro de su caja.
@Deprecated('Sin montar desde T-111c; se borra en la limpieza del cuarto')
enum ApoyoSitio {
  /// De pie: lo que va en el sitio se pega al borde de abajo de la caja.
  abajo,

  /// Colgado: se pega al borde de arriba de la caja.
  arriba,
}

/// Un sitio de una zona de Nori: dónde está y cómo se apoya.
///
/// Es un dato, no código: la escena (`EscenaNori`) recorre la lista de sitios
/// de su zona y no sabe cuáles son. Un sitio nuevo se añade solo en
/// [zonaCasa].
@immutable
@Deprecated('Sin montar desde T-111c; se borra en la limpieza del cuarto')
class SitioZona {
  /// Identificador estable: la clave de [casaEquipadaNotifier], de `capas` y
  /// de `alTocarSitio`.
  final String id;

  /// La caja en fracciones (0 a 1) del área del escenario: la pantalla menos
  /// lo que tapa el panel. `null` es «todo el mundo» (el fondo).
  final Rect? caja;

  /// Por dónde se apoya lo que va dentro de la caja.
  final ApoyoSitio apoyo;

  /// Si se marca en Decorar (contorno de puntos y botón).
  final bool marcable;

  const SitioZona({
    required this.id,
    this.caja,
    this.apoyo = ApoyoSitio.abajo,
    this.marcable = true,
  });
}

/// Un sitio con el que Nori comparte escena: una zona es una lista de
/// sitios. Hoy solo hay la casa; más adelante habrá muebles fijos (una
/// estantería con huecos), que será otra zona o más sitios aquí.
@immutable
@Deprecated('Sin montar desde T-111c; se borra en la limpieza del cuarto')
class ZonaNori {
  final String id;
  final String nombre;
  final List<SitioZona> sitios;

  const ZonaNori({
    required this.id,
    required this.nombre,
    required this.sitios,
  });

  /// El sitio con ese [id], o `null`.
  SitioZona? sitio(String id) {
    for (final s in sitios) {
      if (s.id == id) return s;
    }
    return null;
  }
}

/// El sitio del fondo, el único sin caja: es todo el mundo.
@Deprecated('Sin montar desde T-111c; se borra en la limpieza del cuarto')
const String sitioFondo = 'Fondo';

/// La caja de Nori dentro del área del escenario (fracciones). No es un sitio:
/// Nori siempre está en el centro, apoyado en el suelo.
const Rect cajaNori = Rect.fromLTRB(0.30, 0.40, 0.70, 0.83);

/// Dónde acaba el suelo por arriba, en fracción del alto del área: el mundo
/// pinta ahí su suelo y Nori pisa esa línea.
const double lineaSuelo = 0.80;

/// La casa de Nori: cinco sitios. Todo lo demás se pinta a partir de estos
/// datos.
@Deprecated('Sin montar desde T-111c; se borra en la limpieza del cuarto')
const ZonaNori zonaCasa = ZonaNori(
  id: 'casa',
  nombre: 'Casa',
  sitios: [
    SitioZona(id: sitioFondo),
    SitioZona(id: 'Suelo', caja: Rect.fromLTRB(0.12, 0.80, 0.88, 0.94)),
    SitioZona(id: 'Izquierda', caja: Rect.fromLTRB(0.02, 0.46, 0.28, 0.80)),
    SitioZona(id: 'Derecha', caja: Rect.fromLTRB(0.72, 0.46, 0.98, 0.80)),
    SitioZona(
      id: 'Arriba',
      caja: Rect.fromLTRB(0.06, 0.07, 0.94, 0.25),
      apoyo: ApoyoSitio.arriba,
    ),
  ],
);

/// Las casillas del cuarto de Nori (T-111e1): el id de una casilla es la
/// categoría del producto que va en ella, en minúscula, igual que los ids de
/// `assets/cuarto/casillas_nori_v1.json` (pared, suelo y techo no tienen caja
/// en ese JSON). Es el orden de la tienda y de las pestañas de Decorar.
const List<String> casillasCasa = [
  'alfombra',
  'planta',
  'lampara_leer',
  'cama',
  'mesilla',
  'despertador',
  'libreria',
  'sillon',
  'lampara_techo',
  'cortina',
  'pared',
  'suelo',
  'techo',
];

/// El nombre de una casilla, traducido. Un id desconocido se ve tal cual.
String nombreCasilla(NordayCoreLocalizations l, String id) {
  switch (id) {
    case 'alfombra':
      return l.casillaAlfombra;
    case 'planta':
      return l.casillaPlanta;
    case 'lampara_leer':
      return l.casillaLamparaLeer;
    case 'cama':
      return l.casillaCama;
    case 'mesilla':
      return l.casillaMesilla;
    case 'despertador':
      return l.casillaDespertador;
    case 'libreria':
      return l.casillaLibreria;
    case 'sillon':
      return l.casillaSillon;
    case 'lampara_techo':
      return l.casillaLamparaTecho;
    case 'cortina':
      return l.casillaCortina;
    case 'pared':
      return l.casillaPared;
    case 'suelo':
      return l.casillaSuelo;
    case 'techo':
      return l.casillaTecho;
    default:
      return id;
  }
}

/// Lo que hay puesto en la casa: sitio → código de producto. Vacío si no hay
/// nada (la noche de serie). Igual que `prendasEquipadasNotifier`.
final ValueNotifier<Map<String, String>> casaEquipadaNotifier = ValueNotifier(
  const {},
);

/// Aplica lo puesto en la casa. Solo pinta: quién está equipado lo decide el
/// backend.
///
/// Se queda solo con las casillas de [casillasCasa], publica un mapa que no se
/// puede modificar desde fuera y no avisa si lo puesto no ha cambiado.
void aplicarCasaEquipada(Map<String, String> casa) {
  final nuevas = Map<String, String>.unmodifiable({
    for (final sitio in casillasCasa)
      if (casa[sitio] != null) sitio: casa[sitio]!,
  });
  if (mapEquals(nuevas, casaEquipadaNotifier.value)) return;
  casaEquipadaNotifier.value = nuevas;
}

/// Los momentos del cielo: lo que dice el fondo puesto.
enum MomentoCielo { noche, atardecer, lluvia }

/// Códigos de producto de los fondos con nombre.
const String codigoFondoAtardecer = 'FONDO_ATARDECER';
const String codigoFondoLluvia = 'FONDO_LLUVIA';

/// El objeto que se regala al abrir la casa por primera vez (T-068b2): la
/// alfombra redonda. El backend lo da al registrarse con el core 0.65.0 o más;
/// a las cuentas de antes, el core lo compra una vez al abrir la casa (ver
/// `MascotaScreen._asegurarAlfombra`).
const String codigoAlfombraRegalo = 'OBJETO_ALFOMBRA_REDONDA';

/// El momento del cielo de un código de fondo. `null` es la noche de serie, y
/// un código que no se conoce también.
@Deprecated('Sin montar desde T-111c; se borra en la limpieza del cuarto')
MomentoCielo momentoDeFondo(String? codigo) {
  switch (codigo) {
    case codigoFondoAtardecer:
      return MomentoCielo.atardecer;
    case codigoFondoLluvia:
      return MomentoCielo.lluvia;
    default:
      return MomentoCielo.noche;
  }
}
