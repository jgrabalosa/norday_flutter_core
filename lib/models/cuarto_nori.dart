import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Ruta del JSON de las casillas del cuarto de Nori (fuente de verdad de todas
/// las medidas; ver `docs/funcionamiento/cuarto-nori.md`).
const String rutaCasillasCuarto =
    'packages/norday_flutter_core/assets/cuarto/casillas_nori_v1.json';

/// Por dónde se apoya lo que va en una casilla.
enum ApoyoCasilla {
  /// De pie: el centro del borde de abajo toca el suelo.
  abajoCentro,

  /// Plano (ventana, alfombra, cortina): sin punto de apoyo.
  centro,

  /// Colgado: el centro del borde de arriba cuelga de un cable.
  arribaCentro,
}

ApoyoCasilla _apoyoDe(String valor, String donde) {
  switch (valor) {
    case 'abajo_centro':
      return ApoyoCasilla.abajoCentro;
    case 'centro':
      return ApoyoCasilla.centro;
    case 'arriba_centro':
      return ApoyoCasilla.arribaCentro;
  }
  throw FormatException('$donde.apoyo: valor desconocido «$valor»');
}

/// Qué sombras lleva una casilla (ver «sombras» del JSON).
enum TipoSombra {
  /// Bajo el apoyo: núcleo oscuro y otra más ancha y suave.
  contacto,

  /// La silueta desplazada sobre la pared.
  pared,

  /// Bajo cada pata de un mueble sobre patas.
  patas,
}

TipoSombra _sombraDe(String valor, String donde) {
  switch (valor) {
    case 'contacto':
      return TipoSombra.contacto;
    case 'pared':
      return TipoSombra.pared;
    case 'patas':
      return TipoSombra.patas;
  }
  throw FormatException('$donde.sombras: valor desconocido «$valor»');
}

Map<String, dynamic> _mapa(Object? valor, String donde) {
  if (valor is Map) return Map<String, dynamic>.from(valor);
  throw FormatException('Falta «$donde» (o no es un objeto)');
}

double _numero(Map<String, dynamic> m, String clave, String donde) {
  final v = m[clave];
  if (v is num) return v.toDouble();
  throw FormatException('Falta «$donde.$clave» (o no es un número)');
}

List<double> _lista(
  Map<String, dynamic> m,
  String clave,
  String donde,
  int largo,
) {
  final v = m[clave];
  if (v is List && v.length == largo && v.every((e) => e is num)) {
    return [for (final e in v) (e as num).toDouble()];
  }
  throw FormatException(
    'Falta «$donde.$clave» (o no es una lista de $largo números)',
  );
}

/// Una casilla del cuarto: dónde está (fracciones del cuarto), el tamaño del
/// lienzo de sus piezas, cómo se apoya y, la ventana, dónde está el cristal.
@immutable
class CasillaCuarto {
  final String id;

  /// Extremos en fracción del ancho del cuarto. Pueden salirse de 0-1.
  final double x0, x1;

  /// Extremos en fracción del alto del cuarto. Una `y` negativa está por
  /// encima del cuarto, en el techo.
  final double y0, y1;

  /// Tamaño en unidades de H (la unidad de medida del cuarto).
  final double anchoH, altoH;

  /// Tamaño del lienzo de entrega de todas las piezas de la casilla.
  final Size lienzo;
  final ApoyoCasilla apoyo;

  /// «frente», «girado_al_centro», «aplastada»… o `null`.
  final String? angulo;

  /// El hueco transparente del marco dentro de su lienzo (fracciones).
  /// Solo la ventana lo trae.
  final Rect? cristalFraccion;

  /// Las sombras que lleva (campo «sombras»); vacía si falta. Inmodificable.
  final List<TipoSombra> sombras;

  /// `true` si se puede quitar del todo (la cortina). Si falta, `false`.
  final bool opcional;

  const CasillaCuarto({
    required this.id,
    required this.x0,
    required this.x1,
    required this.y0,
    required this.y1,
    required this.anchoH,
    required this.altoH,
    required this.lienzo,
    required this.apoyo,
    this.angulo,
    this.cristalFraccion,
    this.sombras = const [],
    this.opcional = false,
  });

  /// Lee una casilla. Los campos desconocidos se ignoran; si falta uno
  /// necesario, [FormatException] con su nombre.
  factory CasillaCuarto.desdeJson(String id, Object? json) {
    final donde = 'casillas.$id';
    final m = _mapa(json, donde);
    final x = _lista(m, 'x', donde, 2);
    final y = _lista(m, 'y', donde, 2);
    final lienzo = _lista(m, 'lienzo_px', donde, 2);
    final apoyo = m['apoyo'];
    if (apoyo is! String) {
      throw FormatException('Falta «$donde.apoyo»');
    }
    Rect? cristal;
    if (m.containsKey('cristal_fraccion')) {
      final c = _lista(m, 'cristal_fraccion', donde, 4);
      cristal = Rect.fromLTRB(c[0], c[1], c[2], c[3]);
    }
    final angulo = m['angulo'];
    final crudas = m['sombras'];
    final sombras = <TipoSombra>[];
    if (crudas is List) {
      for (final s in crudas) {
        sombras.add(_sombraDe('$s', donde));
      }
    }
    return CasillaCuarto(
      id: id,
      x0: x[0],
      x1: x[1],
      y0: y[0],
      y1: y[1],
      anchoH: _numero(m, 'ancho_H', donde),
      altoH: _numero(m, 'alto_H', donde),
      lienzo: Size(lienzo[0], lienzo[1]),
      apoyo: _apoyoDe(apoyo, donde),
      angulo: angulo is String ? angulo : null,
      cristalFraccion: cristal,
      sombras: List.unmodifiable(sombras),
      opcional: m['opcional'] == true,
    );
  }
}

/// Un fondo intercambiable (techo, pared, suelo) o el exterior de la ventana.
@immutable
class FondoCuarto {
  final String id;

  /// Rectángulo en píxeles de la pantalla de referencia. `null` en el
  /// exterior, que vive dentro del cristal de la ventana.
  final Rect? px;

  /// Casilla dentro de la que vive (el exterior: «ventana»).
  final String? dentroDe;

  const FondoCuarto({required this.id, this.px, this.dentroDe});

  factory FondoCuarto.desdeJson(String id, Object? json) {
    final donde = 'fondos.$id';
    final m = _mapa(json, donde);
    final dentroDe = m['dentro_de'];
    Rect? px;
    if (dentroDe == null || m.containsKey('px')) {
      final p = _lista(m, 'px', donde, 4);
      px = Rect.fromLTRB(p[0], p[1], p[2], p[3]);
    }
    return FondoCuarto(
      id: id,
      px: px,
      dentroDe: dentroDe is String ? dentroDe : null,
    );
  }
}

/// Las casillas del cuarto de Nori, tal como están en
/// `assets/cuarto/casillas_nori_v1.json`. Todas las medidas salen de aquí.
@immutable
class CasillasCuarto {
  /// Texto de versión del JSON, solo informativo.
  final String? version;

  /// Pantalla de referencia (1080 × 2340).
  final Size pantallaRef;

  /// Tamaño del cuarto en la pantalla de referencia.
  final Size cuartoPx;

  /// Dónde está el borde de arriba del cuarto en la pantalla de referencia.
  final double cuartoArribaPx;

  /// La línea pared/suelo, en fracción del alto del cuarto.
  final double lineaParedSuelo;

  /// Lo que mide una H en la pantalla de referencia.
  final double hPx;

  /// El recorte del cuarto (de arriba a abajo) en la referencia.
  final double recorteCuartoDesde, recorteCuartoHasta;

  /// La zona de los botones redondos en la referencia.
  final double botonesDesde, botonesHasta;

  /// Dónde empieza la hoja en la referencia.
  final double hojaDesdePx;

  /// La línea del horizonte en la pantalla de referencia (y): las sombras de
  /// contacto se aplastan según la distancia a ella.
  final double horizontePx;

  /// El color de todas las sombras (sin opacidad).
  final Color colorSombra;

  /// Las casillas, en el orden del JSON.
  final Map<String, CasillaCuarto> casillas;

  /// Los fondos, en el orden del JSON.
  final Map<String, FondoCuarto> fondos;

  const CasillasCuarto({
    this.version,
    required this.pantallaRef,
    required this.cuartoPx,
    required this.cuartoArribaPx,
    required this.lineaParedSuelo,
    required this.hPx,
    required this.recorteCuartoDesde,
    required this.recorteCuartoHasta,
    required this.botonesDesde,
    required this.botonesHasta,
    required this.hojaDesdePx,
    required this.horizontePx,
    required this.colorSombra,
    required this.casillas,
    required this.fondos,
  });

  /// Todos los id de casillas y fondos: lo que puede equiparse.
  List<String> get ids => [...casillas.keys, ...fondos.keys];

  /// Lee el JSON ya decodificado. Campos desconocidos se ignoran; si falta uno
  /// necesario, [FormatException] con su nombre.
  factory CasillasCuarto.desdeJson(Object? json) {
    final m = _mapa(json, 'raíz');
    final pantalla = _lista(m, 'pantalla_ref', 'raíz', 2);
    final cuarto = _lista(m, 'cuarto_px', 'raíz', 2);
    final recorte = _lista(m, 'recorte_cuarto_px', 'raíz', 2);
    final botones = _lista(m, 'botones_px', 'raíz', 2);
    final casillasJson = _mapa(m['casillas'], 'casillas');
    final fondosJson = _mapa(m['fondos'], 'fondos');
    final version = m['version'];
    final sombrasJson = m['sombras'];
    final c = sombrasJson is Map ? sombrasJson['color'] : null;
    if (c is! List ||
        c.length != 3 ||
        !c.every((e) => e is int && e >= 0 && e <= 255)) {
      throw const FormatException(
        'Falta «sombras.color» (o no es [r, g, b] de enteros 0-255)',
      );
    }
    return CasillasCuarto(
      version: version is String ? version : null,
      pantallaRef: Size(pantalla[0], pantalla[1]),
      cuartoPx: Size(cuarto[0], cuarto[1]),
      cuartoArribaPx: _numero(m, 'cuarto_arriba_px', 'raíz'),
      lineaParedSuelo: _numero(m, 'linea_pared_suelo', 'raíz'),
      hPx: _numero(m, 'H_px_pantalla', 'raíz'),
      recorteCuartoDesde: recorte[0],
      recorteCuartoHasta: recorte[1],
      botonesDesde: botones[0],
      botonesHasta: botones[1],
      hojaDesdePx: _numero(m, 'hoja_desde_px', 'raíz'),
      horizontePx: _numero(m, 'horizonte_px', 'raíz'),
      colorSombra: Color.fromARGB(255, c[0] as int, c[1] as int, c[2] as int),
      casillas: Map.unmodifiable({
        for (final e in casillasJson.entries)
          e.key: CasillaCuarto.desdeJson(e.key, e.value),
      }),
      // «nota» y cualquier otro valor que no sea un objeto se ignoran.
      fondos: Map.unmodifiable({
        for (final e in fondosJson.entries)
          if (e.value is Map) e.key: FondoCuarto.desdeJson(e.key, e.value),
      }),
    );
  }

  static CasillasCuarto? _guardadas;

  /// Las casillas ya leídas, o `null` si aún no se han cargado.
  static CasillasCuarto? get cargadas => _guardadas;

  /// Lee el JSON del asset del core una sola vez y lo guarda. [bundle] es para
  /// los tests (por defecto, `rootBundle`).
  static Future<CasillasCuarto> cargar({AssetBundle? bundle}) async {
    final guardadas = _guardadas;
    if (guardadas != null) return guardadas;
    final texto = await (bundle ?? rootBundle).loadString(rutaCasillasCuarto);
    final leidas = CasillasCuarto.desdeJson(jsonDecode(texto));
    _guardadas = leidas;
    return leidas;
  }

  /// Olvida lo guardado por [cargar]. Solo para tests.
  @visibleForTesting
  static void olvidar() => _guardadas = null;
}
