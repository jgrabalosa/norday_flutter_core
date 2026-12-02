import 'dart:ui' show Rect;

import '../theme/casa_nori.dart';
import '../theme/prendas.dart';

/// El manifiesto del arte de las prendas de Nori: por prenda, cómo se pinta.
/// Ver `docs/funcionamiento/arte-prendas.md`.
///
/// Viene de fuera (el servidor), así que `fromJson` es tolerante: lo que no
/// entiende lo ignora en vez de lanzar. Quien necesite saber si el documento
/// entero es válido (la versión) lo comprueba antes, en el servicio.
class ManifiestoArte {
  final int version;
  final DateTime? nieveDesde;
  final DateTime? nieveHasta;

  /// Los periodos en que la Nori del login lleva prendas (T-036). Vacía si el
  /// manifiesto no trae el apartado `login`.
  final List<PeriodoLogin> login;

  /// Por código de producto del backend.
  final Map<String, PrendaArte> prendas;

  /// Los objetos de la casa (T-068b1), por código de producto. Vacío si el
  /// manifiesto no trae el apartado `objetos`.
  final Map<String, ObjetoArte> objetos;

  /// Las comidas de Nori (T-079a), por código de producto. Vacío si el
  /// manifiesto no trae el apartado `comidas`.
  final Map<String, ComidaArte> comidas;

  const ManifiestoArte({
    required this.version,
    this.nieveDesde,
    this.nieveHasta,
    this.login = const [],
    this.prendas = const {},
    this.objetos = const {},
    this.comidas = const {},
  });

  /// Sin prendas ni nieve: lo que hay cuando nunca se bajó nada.
  static const ManifiestoArte vacio = ManifiestoArte(version: 1);

  factory ManifiestoArte.fromJson(Map<String, dynamic> json) {
    final nieve = json['nieve'];
    DateTime? desde;
    DateTime? hasta;
    if (nieve is Map) {
      desde = _fecha(nieve['desde']);
      hasta = _fecha(nieve['hasta']);
    }
    final prendas = <String, PrendaArte>{};
    final crudas = json['prendas'];
    if (crudas is Map) {
      crudas.forEach((codigo, valor) {
        if (codigo is String && valor is Map) {
          prendas[codigo] = PrendaArte.fromJson(
            Map<String, dynamic>.from(valor),
          );
        }
      });
    }
    final periodos = <PeriodoLogin>[];
    final crudos = json['login'];
    if (crudos is List) {
      for (final crudo in crudos) {
        if (crudo is! Map) continue;
        final d = _fecha(crudo['desde']);
        final h = _fecha(crudo['hasta']);
        if (d == null || h == null || d.isAfter(h)) continue;
        final codigos = crudo['prendas'];
        periodos.add(
          PeriodoLogin(
            desde: d,
            hasta: h,
            prendas: codigos is List
                ? List.unmodifiable(codigos.whereType<String>())
                : const [],
          ),
        );
      }
    }
    final comidas = <String, ComidaArte>{};
    final crudasComidas = json['comidas'];
    if (crudasComidas is Map) {
      crudasComidas.forEach((codigo, valor) {
        if (codigo is! String || valor is! Map) return;
        final comida = ComidaArte.fromJson(Map<String, dynamic>.from(valor));
        if (comida != null) comidas[codigo] = comida;
      });
    }
    final objetos = <String, ObjetoArte>{};
    final crudosObjetos = json['objetos'];
    if (crudosObjetos is Map) {
      crudosObjetos.forEach((codigo, valor) {
        if (codigo is! String || valor is! Map) return;
        final objeto = ObjetoArte.fromJson(Map<String, dynamic>.from(valor));
        if (objeto != null) objetos[codigo] = objeto;
      });
    }
    return ManifiestoArte(
      version: json['version'] is int ? json['version'] as int : 0,
      nieveDesde: desde,
      nieveHasta: hasta,
      login: List.unmodifiable(periodos),
      prendas: Map.unmodifiable(prendas),
      objetos: Map.unmodifiable(objetos),
      comidas: Map.unmodifiable(comidas),
    );
  }

  /// `true` solo entre `desde` y `hasta`, ambos incluidos, comparando la
  /// fecha (sin hora) de [hoy]. Sin las dos fechas, `false`.
  bool nieveActiva(DateTime hoy) {
    final desde = nieveDesde;
    final hasta = nieveHasta;
    if (desde == null || hasta == null) return false;
    final dia = DateTime(hoy.year, hoy.month, hoy.day);
    return !dia.isBefore(desde) && !dia.isAfter(hasta);
  }

  /// Lo que lleva la Nori del login en [hoy]: sitio → código de producto, con
  /// el sitio como en `sitiosPrenda` (`Cabeza`, `Cuerpo`), que es lo que lee
  /// `NoriVestida`. Solo cuentan los periodos que incluyen la fecha de [hoy]
  /// (ambos días incluidos), las prendas que están en [prendas] y cuyo `sitio`
  /// es uno de `sitiosPrenda`. Si dos caen en el mismo sitio, gana la primera.
  /// Sin el apartado o fuera de fechas, vacío.
  Map<String, String> prendasLogin(DateTime hoy) {
    final dia = DateTime(hoy.year, hoy.month, hoy.day);
    final resultado = <String, String>{};
    for (final periodo in login) {
      if (dia.isBefore(periodo.desde) || dia.isAfter(periodo.hasta)) continue;
      for (final codigo in periodo.prendas) {
        final prenda = prendas[codigo];
        if (prenda == null) continue;
        final sitio = sitiosPrenda.firstWhere(
          (s) => s.toLowerCase() == prenda.sitio.toLowerCase(),
          orElse: () => '',
        );
        if (sitio.isEmpty) continue;
        resultado.putIfAbsent(sitio, () => codigo);
      }
    }
    return Map.unmodifiable(resultado);
  }

  static DateTime? _fecha(Object? valor) {
    if (valor is! String) return null;
    final m = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$').firstMatch(valor);
    if (m == null) return null;
    return DateTime(
      int.parse(m.group(1)!),
      int.parse(m.group(2)!),
      int.parse(m.group(3)!),
    );
  }
}

/// Un periodo de la Nori del login: entre [desde] y [hasta], ambos incluidos,
/// lleva las [prendas] (códigos de producto).
class PeriodoLogin {
  final DateTime desde;
  final DateTime hasta;
  final List<String> prendas;

  const PeriodoLogin({
    required this.desde,
    required this.hasta,
    this.prendas = const [],
  });
}

/// Un objeto de la casa (T-068b1): dónde va y su imagen. Una sola imagen, sin
/// fases ni estados.
class ObjetoArte {
  /// Una casilla de [casillasCasa] (`alfombra`, `planta`, `lampara_leer`...),
  /// en minúscula.
  final String sitio;

  /// Ruta relativa a `<servidor>/arte/`.
  final String imagen;

  /// Máscara del hueco de la ventana, ruta relativa a `<servidor>/arte/`.
  final String? cristal;

  /// La tarjeta del objeto (256 × 256), ruta relativa a `<servidor>/arte/`.
  final String? tarjeta;

  /// El brillo de noche de las lámparas, ruta relativa a `<servidor>/arte/`.
  final String? luz;

  /// Dónde apoya cada pata, en px del lienzo de la pieza. Vacía si no hay.
  final List<PataObjeto> patas;

  /// La caja de lo dibujado (alfa > 40) en px del lienzo: `[x0, y0, x1, y1]`
  /// como un [Rect], con `x1` e `y1` INCLUIDOS (el último píxel dibujado, no el
  /// siguiente). `null` si falta o no vale.
  final Rect? silueta;

  /// La caja del cristal de la ventana puesta, en px del lienzo de la pieza:
  /// `[x0, y0, x1, y1]` como un [Rect] con los extremos INCLUIDOS (el último
  /// píxel del cristal). `null` si falta o no vale.
  final Rect? cristalCaja;

  /// De dónde a dónde llega la pieza en sus filas de abajo y la fila de abajo,
  /// en px del lienzo, extremos incluidos. `null` si falta o no vale.
  final BaseObjeto? base;

  const ObjetoArte({
    required this.sitio,
    required this.imagen,
    this.cristal,
    this.tarjeta,
    this.luz,
    this.patas = const [],
    this.silueta,
    this.base,
    this.cristalCaja,
  });

  /// `null` si falta la imagen o el sitio no es una casilla de [casillasCasa]
  /// (los cinco sitios viejos, como `Suelo`, también se rechazan tal cual). El sitio se compara sin
  /// mayúsculas y se guarda en minúscula.
  static ObjetoArte? fromJson(Map<String, dynamic> json) {
    final imagen = json['imagen'];
    final sitioCrudo = json['sitio'];
    if (imagen is! String || imagen.isEmpty) return null;
    if (sitioCrudo is! String) return null;
    // `Suelo` (con mayúscula) es el sitio viejo; `suelo` es una casilla nueva.
    // Los cinco sitios viejos, tal cual vienen, se rechazan.
    if (const {
      'Fondo',
      'Suelo',
      'Izquierda',
      'Derecha',
      'Arriba',
    }.contains(sitioCrudo)) {
      return null;
    }
    final sitio = sitioCrudo.toLowerCase();
    if (!casillasCasa.contains(sitio)) return null;
    return ObjetoArte(
      sitio: sitio,
      imagen: imagen,
      cristal: _ruta(json['cristal']),
      tarjeta: _ruta(json['tarjeta']),
      luz: _ruta(json['luz']),
      patas: _patas(json['patas']),
      silueta: _silueta(json['silueta']),
      base: _base(json['base']),
      cristalCaja: _cristalCaja(json['cristal_caja']),
    );
  }

  /// `[x0, y0, x1, y1]` con extremos incluidos: `Rect.fromLTRB(x0, y0, x1 + 1,
  /// y1 + 1)`. 4 números finitos con `x0 <= x1` y `y0 <= y1`.
  static Rect? _cristalCaja(Object? valor) {
    final n = _numeros(valor, 4);
    if (n == null || n[0] > n[2] || n[1] > n[3]) return null;
    return Rect.fromLTRB(n[0], n[1], n[2] + 1, n[3] + 1);
  }

  /// `[x0, y0, x1, y1]`: 4 números finitos con `x0 <= x1` y `y0 <= y1`.
  static Rect? _silueta(Object? valor) {
    final n = _numeros(valor, 4);
    if (n == null || n[0] > n[2] || n[1] > n[3]) return null;
    return Rect.fromLTRB(n[0], n[1], n[2], n[3]);
  }

  /// `[xa, xb, yb]`: 3 números finitos con `xa <= xb`.
  static BaseObjeto? _base(Object? valor) {
    final n = _numeros(valor, 3);
    if (n == null || n[0] > n[1]) return null;
    return BaseObjeto(xa: n[0], xb: n[1], yb: n[2]);
  }

  static List<double>? _numeros(Object? valor, int largo) {
    if (valor is! List || valor.length != largo) return null;
    final r = <double>[];
    for (final e in valor) {
      if (e is! num || !e.isFinite) return null;
      r.add(e.toDouble());
    }
    return r;
  }

  /// Solo un texto no vacío; si no, `null`.
  static String? _ruta(Object? valor) =>
      valor is String && valor.isNotEmpty ? valor : null;

  /// Lista de `[x, y, ancho]` con x >= 0, y >= 0 y ancho > 0. Si cualquiera no
  /// vale, ninguna (el objeto entra igual).
  static List<PataObjeto> _patas(Object? valor) {
    if (valor is! List) return const [];
    final patas = <PataObjeto>[];
    for (final p in valor) {
      if (p is! List || p.length != 3 || !p.every((e) => e is num)) {
        return const [];
      }
      final x = (p[0] as num).toDouble();
      final y = (p[1] as num).toDouble();
      final ancho = (p[2] as num).toDouble();
      if (!(x >= 0) || !(y >= 0) || !(ancho > 0)) return const [];
      patas.add(PataObjeto(x: x, y: y, ancho: ancho));
    }
    return List.unmodifiable(patas);
  }
}

/// Una pata de un mueble: dónde apoya y cuánto mide de ancho, en px del lienzo
/// de la pieza.
class PataObjeto {
  final double x, y, ancho;

  const PataObjeto({required this.x, required this.y, required this.ancho});
}

/// Dónde apoya una pieza: de [xa] a [xb] en sus filas de abajo y [yb], la fila
/// de abajo, en px del lienzo (extremos incluidos).
class BaseObjeto {
  final double xa, xb, yb;

  const BaseObjeto({required this.xa, required this.xb, required this.yb});
}

/// Cómo se pinta una prenda.
class PrendaArte {
  /// `cabeza`, `cuerpo`…
  final String sitio;
  final List<String> fases;

  /// Capas de Nori que esta prenda tapa (hoy solo `brote`).
  final List<String> oculta;

  /// Píxeles del lienzo de 1024, por fase.
  final Map<String, int> subidaBrote;

  /// Clave `<fase>` o `<fase>_<estado>`; valor, ruta relativa a `<servidor>/arte/`.
  final Map<String, String> imagenes;

  const PrendaArte({
    required this.sitio,
    this.fases = const [],
    this.oculta = const [],
    this.subidaBrote = const {},
    this.imagenes = const {},
  });

  factory PrendaArte.fromJson(Map<String, dynamic> json) {
    final subida = <String, int>{};
    final crudaSubida = json['subidaBrote'];
    if (crudaSubida is Map) {
      crudaSubida.forEach((fase, px) {
        if (fase is String && px is num) subida[fase] = px.toInt();
      });
    }
    final imagenes = <String, String>{};
    final crudaImagenes = json['imagenes'];
    if (crudaImagenes is Map) {
      crudaImagenes.forEach((clave, ruta) {
        if (clave is String && ruta is String) imagenes[clave] = ruta;
      });
    }
    return PrendaArte(
      sitio: json['sitio'] is String ? json['sitio'] as String : '',
      fases: _lista(json['fases']),
      oculta: _lista(json['oculta']),
      subidaBrote: Map.unmodifiable(subida),
      imagenes: Map.unmodifiable(imagenes),
    );
  }

  /// La ruta de `<fase>_<estado>`; si no hay, la de `<fase>`; si tampoco,
  /// `null`.
  String? imagenPara(String fase, String estado) =>
      imagenes['${fase}_$estado'] ?? imagenes[fase];

  /// La subida del brote en [fase], o 0.
  int subidaBroteEn(String fase) => subidaBrote[fase] ?? 0;

  static List<String> _lista(Object? valor) =>
      valor is List ? List.unmodifiable(valor.whereType<String>()) : const [];
}

/// La imagen de una comida de Nori (T-079a): una sola, como un objeto. Sin
/// imagen, no entra en el manifiesto: la hoja pinta su icono.
class ComidaArte {
  /// Ruta relativa a `<servidor>/arte/`.
  final String imagen;

  const ComidaArte({required this.imagen});

  /// `null` si no trae una imagen con texto.
  static ComidaArte? fromJson(Map<String, dynamic> json) {
    final imagen = json['imagen'];
    if (imagen is! String || imagen.isEmpty) return null;
    return ComidaArte(imagen: imagen);
  }
}
