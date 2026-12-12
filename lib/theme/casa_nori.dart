import 'package:flutter/foundation.dart';

import '../l10n/norday_core_localizations.dart';

/// Las casillas del cuarto de Nori (T-111e1): el id de una casilla es la
/// categoría del producto que va en ella, en minúscula, igual que los ids de
/// `assets/cuarto/casillas_nori_v1.json` (pared, suelo y techo no tienen caja
/// en ese JSON). Es el orden de la tienda y de las pestañas de Decorar. La
/// ventana ya se compra (T-112a) y por eso está aquí; `nori` no, porque no es
/// un producto.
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
  'ventana',
  'cortina',
  'pared',
  'suelo',
  'techo',
];

/// Las casillas que forman el cuarto: no se pueden quitar, siempre hay una
/// puesta (la básica de serie, [piezasBasicasCuarto]) y su pestaña no lleva
/// «Nada» (H30).
const Set<String> casillasEstructura = {'pared', 'suelo', 'techo'};

/// Las casillas que necesitan otra puesta (T-176): casilla → la que necesita.
/// El despertador va encima de la mesilla; sin ella flotaría en la pared.
const Map<String, String> casillaNecesita = {'despertador': 'mesilla'};

/// Si [casilla] se puede pintar o poner con lo que hay en [casa]: o no necesita
/// nada, o su casilla necesaria tiene algo puesto.
bool casillaDisponible(String casilla, Map<String, String> casa) {
  final necesaria = casillaNecesita[casilla];
  return necesaria == null || casa[necesaria] != null;
}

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
    case 'ventana':
      return l.casillaVentana;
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

/// El objeto que se regala al abrir la casa por primera vez (T-068b2): la
/// alfombra redonda. El backend lo da al registrarse con el core 0.65.0 o más;
/// a las cuentas de antes, el core lo compra una vez al abrir la casa (ver
/// `MascotaScreen._asegurarBasicas`).
const String codigoAlfombraRegalo = 'OBJETO_ALFOMBRA_REDONDA';

/// La habitación básica de serie (T-112e): casilla → código de producto
/// (backend T-112a, colección CASA, 0 puntos). `MascotaScreen._asegurarBasicas`
/// las consigue y pone las que falten, una vez por cuenta, EN ESTE ORDEN.
const Map<String, String> piezasBasicasCuarto = {
  'techo': 'OBJETO_TECHO_BASICA',
  'pared': 'OBJETO_PARED_BASICA',
  'suelo': 'OBJETO_SUELO_BASICA',
  'ventana': 'OBJETO_VENTANA_BASICA',
  'cortina': 'OBJETO_CORTINA_BASICA',
  'cama': 'OBJETO_CAMA_BASICA',
  'libreria': 'OBJETO_LIBRERIA_BASICA',
  'lampara_techo': 'OBJETO_LAMPARA_TECHO_BASICA',
  'alfombra': codigoAlfombraRegalo,
};
