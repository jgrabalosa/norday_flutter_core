import 'dart:convert';
import 'dart:math' as math;
import 'dart:ui';

/// Las cuentas de la galaxia de Profundidad: dónde está cada cosa según las
/// piezas que haya. Todo son funciones puras, sin reloj ni pantalla; quien
/// pinta es `PintorGalaxia`.
///
/// **Aquí no se sabe qué es una pieza** (una sesión, un hábito…): eso lo sabe
/// la app. Diez piezas son una constelación.
///
/// Medidas de diseño: 1080 de ancho, con el (0, 0) en el centro y la y hacia
/// abajo. Los números salen de la página de prueba que aprobó Quim el
/// 24-dic-2026 (`encargos/mundos-3d-galaxia-real.md`).

double mezclaMundo(double a, double b, double t) => a + (b - a) * t;

double entreMundo(double x, double a, double b) =>
    math.min(b, math.max(a, x)).toDouble();

/// De 0 a 1 arrancando y frenando despacio.
double suaveMundo(double t) {
  final x = entreMundo(t, 0, 1);
  return x * x * (3 - 2 * x);
}

/// Un número de 0 a 1 que siempre sale igual para el mismo [n].
double azarMundo(double n) {
  final x = math.sin(n * 127.1 + 311.7) * 43758.5453;
  return x - x.floorToDouble();
}

const double _rad = math.pi / 180;

/// Piezas de una constelación.
const int piezasPorConstelacion = 10;

/// Lo más que sabe enseñar la galaxia: cien constelaciones.
const int maximoPiezasGalaxia = 1000;

/// Con cuántas piezas se dibujó cada foto. Entre dos, se pasa de una a otra.
const List<int> marcosGalaxia = [1, 10, 20, 30, 50, 100, 400, 1000];

/// El primer marco que es una galaxia; los de antes son una nebulosa de cerca.
const int primerMarcoLejos = 5;

/// Lo que abarca la foto de cada marco de lejos.
const List<double> anchoFoto = [0, 0, 0, 0, 0, 5.9, 9.4, 13];

/// Lo que abarca lo que se enseña en cada marco de lejos.
const List<double> anchoVisto = [0, 0, 0, 0, 0, 5.9, 10, 14.6];

/// Píxeles de diseño por unidad en las vistas de cerca.
const double unidadCerca = 540 / .335 / 5;

/// Lo grande que es cada estrella de una figura (la 3 es la mayor).
const List<double> tallaEstrella = [
  .036, .074, .034, .150, .046, .098, .040, .070, .046, .080, //
];

/// En qué orden nacen las diez estrellas de una figura.
const List<int> ordenNacimiento = [3, 2, 1, 0, 4, 5, 6, 7, 8, 9];

/// Lo contrario: el turno en que nace cada estrella.
final List<int> turnoEstrella = List.unmodifiable([
  for (var j = 0; j < piezasPorConstelacion; j++) ordenNacimiento.indexOf(j),
]);

/// La cámara que mira la galaxia de lejos.
abstract final class CamaraGalaxia {
  static const double elevacion = 47 * _rad;
  static const double inclinacion = -38 * _rad;
  static const double foco = 1080 * 17 / 11.6;
  static const double distancia = 17 / 11.6;

  static final List<double> ojo = [
    0,
    -math.cos(elevacion) * distancia,
    math.sin(elevacion) * distancia,
  ];
  static final List<double> frente = [
    0,
    math.cos(elevacion),
    -math.sin(elevacion),
  ];
  static final List<double> derecha = [
    math.cos(inclinacion),
    math.sin(elevacion) * math.sin(inclinacion),
    math.cos(elevacion) * math.sin(inclinacion),
  ];
  static final List<double> arriba = [
    -math.sin(inclinacion),
    math.sin(elevacion) * math.cos(inclinacion),
    math.cos(elevacion) * math.cos(inclinacion),
  ];

  /// Un punto del espacio, en medidas de diseño, y los píxeles por unidad que
  /// hay allí.
  static ({double x, double y, double escala}) proyecta(
    double x,
    double y,
    double z,
  ) {
    final a = x - ojo[0];
    final b = y - ojo[1];
    final c = z - ojo[2];
    final fondo = a * frente[0] + b * frente[1] + c * frente[2];
    final k = foco / fondo;
    return (
      x: (a * derecha[0] + b * derecha[1] + c * derecha[2]) * k,
      y: -(a * arriba[0] + b * arriba[1] + c * arriba[2]) * k,
      escala: k,
    );
  }
}

/// En qué punto del crecimiento está la galaxia: entre el marco [de] y el [a],
/// y cuánto lleva ([t], de 0 a 1).
class FaseGalaxia {
  const FaseGalaxia(this.de, this.a, this.t);

  /// La fase con [v] piezas (con decimales mientras crece).
  factory FaseGalaxia.con(double v) {
    if (v < 2) return FaseGalaxia(0, 1, suaveMundo(v - 1));
    if (v < 10) return const FaseGalaxia(1, 1, 0);
    if (v < 20) return FaseGalaxia(1, 2, suaveMundo((v - 10) / 2.6));
    if (v < 30) return FaseGalaxia(2, 3, suaveMundo((v - 20) / 2.6));
    if (v < 50) return FaseGalaxia(3, 4, suaveMundo((v - 30) / 4));
    if (v < 100) return FaseGalaxia(4, 5, suaveMundo((v - 50) / 38));
    final r = math.sqrt(v);
    if (v < 400) return FaseGalaxia(5, 6, (r - 10) / 10);
    return FaseGalaxia(6, 7, math.min(1, (r - 20) / (math.sqrt(1000) - 20)));
  }

  final int de;
  final int a;
  final double t;

  /// Si se ve la galaxia entera (o ya se está pasando a ella).
  bool get lejos => a >= primerMarcoLejos;

  /// Si se ve solo la nebulosa.
  bool get deCerca => de < primerMarcoLejos;

  /// Lo que abarca la vista de lejos.
  double get ancho => deCerca
      ? anchoVisto[primerMarcoLejos]
      : mezclaMundo(anchoVisto[de], anchoVisto[a], t);
}

/// Una de las diez figuras: sus estrellas, los hilos que las unen y el dibujo.
/// En unidades de figura, con la y hacia arriba.
class FiguraGalaxia {
  const FiguraGalaxia({
    required this.nombre,
    required this.estrellas,
    required this.hilos,
    required this.dibujo,
  });

  factory FiguraGalaxia.deJson(Map<String, dynamic> j) => FiguraGalaxia(
    nombre: j['n'] as String,
    estrellas: [for (final e in j['e'] as List) _punto(e)],
    hilos: [
      for (final l in j['l'] as List) ((l as List)[0] as int, l[1] as int), //
    ],
    dibujo: [
      for (final c in j['a'] as List) [for (final p in c as List) _punto(p)],
    ],
  );

  /// El nombre en español, tal y como viene con el arte.
  final String nombre;
  final List<Offset> estrellas;
  final List<(int, int)> hilos;
  final List<List<Offset>> dibujo;

  static Offset _punto(dynamic p) => Offset(
    ((p as List)[0] as num).toDouble(),
    (p[1] as num).toDouble(), //
  );
}

/// Dónde está una constelación, en medidas de diseño: el centro, los píxeles
/// por unidad de figura, el giro y si va en espejo (`-1`).
class SitioConstelacion {
  const SitioConstelacion(this.x, this.y, this.unidad, this.giro, this.espejo);

  final double x;
  final double y;
  final double unidad;
  final double giro;
  final double espejo;

  /// Entre [a] y [b]; si falta uno, el otro.
  static SitioConstelacion? junta(
    SitioConstelacion? a,
    SitioConstelacion? b,
    double t,
  ) {
    if (a == null) return b;
    if (b == null) return a;
    return SitioConstelacion(
      mezclaMundo(a.x, b.x, t),
      mezclaMundo(a.y, b.y, t),
      mezclaMundo(a.unidad, b.unidad, t),
      mezclaMundo(a.giro, b.giro, t),
      b.espejo,
    );
  }

  /// Un punto de la figura (con la y hacia arriba), en medidas de diseño.
  Offset punto(Offset p) {
    final c = math.cos(giro);
    final s = math.sin(giro);
    final px = p.dx * espejo;
    final py = -p.dy;
    return Offset(
      x + (px * c - py * s) * unidad,
      y + (px * s + py * c) * unidad,
    );
  }
}

/// Lo que va con el arte y no es una imagen: las figuras y dónde se pone cada
/// constelación (`datos.json`).
class DatosGalaxia {
  const DatosGalaxia({
    required this.figuras,
    required this.grupos,
    required this.sitios,
  });

  factory DatosGalaxia.deJson(String texto) {
    final j = jsonDecode(texto) as Map<String, dynamic>;
    List<double> numeros(dynamic l) => [
      for (final n in l as List) (n as num).toDouble(),
    ];
    return DatosGalaxia(
      figuras: [
        for (final f in j['figuras'] as List)
          FiguraGalaxia.deJson(f as Map<String, dynamic>),
      ],
      grupos: {
        for (final e in (j['grupos'] as Map<String, dynamic>).entries)
          int.parse(e.key): [for (final g in e.value as List) numeros(g)],
      },
      sitios: [
        for (final marco in j['sitios'] as List)
          [for (final s in marco as List) numeros(s)],
      ],
    );
  }

  /// Las diez figuras.
  final List<FiguraGalaxia> figuras;

  /// De cerca, por marco: `[figura, x, y, tamaño, giro en grados]`.
  final Map<int, List<List<double>>> grupos;

  /// De lejos, en el plano de la galaxia: `[x, y, radio]`. La primera lista,
  /// para el marco de 100; la segunda, para los de 400 y 1.000.
  final List<List<List<double>>> sitios;

  /// Qué figura es la constelación [i]. Las diez primeras, cada una la suya;
  /// después se repiten sin seguir el mismo orden, y nunca dos seguidas.
  static int numeroFigura(int i) => i < 10 ? i : (i * 7 + i ~/ 10 * 4) % 10;

  FiguraGalaxia figura(int i) => figuras[numeroFigura(i)];

  /// Cómo se ve la nebulosa de un marco de cerca: `[_, x, y, escala]`.
  List<double> marcoCerca(int marco, {bool alEmpezar = false}) {
    if (marco == 0) return const [0, .06, .42, 1];
    // Al nacer, de la primera estrella a la primera figura.
    if (alEmpezar) return const [0, -.089, .099, .6];
    return grupos[marcosGalaxia[marco]]!.first;
  }

  /// Dónde está la constelación [i] en un [marco], con la galaxia girada
  /// [giro] radianes y abarcando [ancho]. `null` si en ese marco aún no está.
  SitioConstelacion? sitio(int marco, int i, double giro, double ancho) {
    if (marco < primerMarcoLejos) {
      final List<double> g;
      if (marco == 0) {
        g = const [0, .078, .40, 1.6, 0];
      } else {
        final grupo = grupos[marcosGalaxia[marco]]!;
        if (i >= grupo.length) return null;
        g = grupo[i];
      }
      return SitioConstelacion(
        unidadCerca * g[1],
        -unidadCerca * g[2],
        unidadCerca * g[3],
        -g[4] * _rad,
        1,
      );
    }
    final lejos = marco > primerMarcoLejos;
    final s = sitios[lejos ? 1 : 0][i];
    final c = math.cos(giro);
    final n = math.sin(giro);
    final p = CamaraGalaxia.proyecta(
      (s[0] * c - s[1] * n) / ancho,
      (s[0] * n + s[1] * c) / ancho,
      .2 / ancho,
    );
    final talla = switch (marco) {
      5 => .27,
      6 => .30,
      _ => .26,
    };
    // Las del centro, más pequeñas: allí están más juntas.
    final encoge = s[2] < 1.3 && lejos ? .78 : 1.0;
    return SitioConstelacion(
      p.x,
      p.y,
      talla * encoge * p.escala / ancho,
      (azarMundo(i * 3.3) - .5) * .5,
      (i ~/ 10).isOdd ? -1 : 1,
    );
  }

  /// Dónde está la constelación [i] en una fase.
  SitioConstelacion? sitioEn(FaseGalaxia f, int i, double giro) =>
      SitioConstelacion.junta(
        f.de == 0 && i > 0 ? null : sitio(f.de, i, giro, f.ancho),
        f.de == f.a ? null : sitio(f.a, i, giro, f.ancho),
        f.t,
      );
}

const List<List<double>> _colorPorEdad = [
  [.56, .74, 1.12],
  [.78, .83, .96],
  [1, .92, .80],
  [1, .72, .36],
  [1, .56, .24],
];

/// El color de una estrella según su edad, de 0 (recién nacida, azul) a 1 (la
/// más vieja, naranja): como las de verdad.
List<double> luzPorEdad(double edad) {
  final x = entreMundo(edad, 0, 1) * 4;
  final i = math.min(3, x.floor());
  return [
    for (var k = 0; k < 3; k++)
      mezclaMundo(_colorPorEdad[i][k], _colorPorEdad[i + 1][k], x - i),
  ];
}
