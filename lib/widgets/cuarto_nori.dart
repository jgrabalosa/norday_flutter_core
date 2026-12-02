import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import '../models/cuarto_nori.dart';
import '../models/geometria_cuarto.dart';
import 'depuracion_cuarto.dart';

/// Las capas del cuarto, de atrás adelante. Es el ÚNICO sitio donde está el
/// orden.
///
/// `cable` es la línea que sujeta la lámpara de techo (la pinta el widget).
/// Entre `lampara_techo` y `botones` irá el tinte del cuarto (T-111b). Las
/// sombras de contacto no son capas: van justo antes de cada pieza de pie.
const List<String> ordenCapasCuarto = [
  'exterior',
  'pared',
  'suelo',
  'techo',
  'ventana',
  'cortina',
  'libreria',
  'planta',
  'lampara_leer',
  'sillon',
  'cama',
  'mesilla',
  'despertador',
  'alfombra',
  'nori',
  'cable',
  'lampara_techo',
  'botones',
  'hoja',
];

/// Las capas que NO son una imagen decorativa: lo ponen quien monta el cuarto
/// (`nori`, `botones`, `hoja`) y conservan su semántica.
const Set<String> _capasConSemantica = {'nori', 'botones', 'hoja'};

// ── Colores provisionales (relleno de desarrollo, no son de la app) ──────
const Color _colorCielo = Color(0xFF9FD3F0);
const Color _colorPared = Color(0xFFF3E7CF);
const Color _colorSuelo = Color(0xFFD9B98A);
const Color _colorTecho = Color(0xFFF7EFE0);
const Color _colorViga = Color(0xFF9B6B3F);
const Color _colorMarco = Color(0xFFFFFFFF);
const Color _colorTextoProvisional = Color(0xFF4A4034);

/// Un color suave por casilla. Una casilla que no esté aquí sale en gris.
const Map<String, Color> _coloresProvisionales = {
  'ventana': _colorMarco,
  'cortina': Color(0x66E8A6B5),
  'libreria': Color(0xFFC9A27A),
  'planta': Color(0xFFA8D5A2),
  'lampara_leer': Color(0xFFF2D27C),
  'sillon': Color(0xFFE59F8C),
  'cama': Color(0xFF9CB9E0),
  'mesilla': Color(0xFFD8B896),
  'despertador': Color(0xFFF0A8A8),
  'alfombra': Color(0xFFB9A3D6),
  'nori': Color(0xFF8CD6B5),
  'lampara_techo': Color(0xFFF7E08E),
};
const Color _colorProvisionalGris = Color(0xFFD0D0D0);

/// Radio de las esquinas de una pieza provisional, en px de pantalla.
const double _radioProvisional = 12;

/// Tamaño del id escrito en una pieza provisional (relleno de desarrollo).
const double _textoProvisional = 10;

/// Las 3 vigas del techo provisional: fracción del alto del techo donde
/// empieza cada una y lo que mide.
const List<double> _vigasInicio = [0.10, 0.42, 0.74];
const double _vigaAlto = 0.16;

// ── Sombra de contacto (se ajustarán con Quim) ───────────────────────────
/// Ancho de la sombra respecto al ancho de la casilla.
const double sombraFactorAncho = 0.8;

/// Alto de la sombra en px de la pantalla de referencia (se escala por k).
const double sombraAltoRef = 28;

/// Opacidad de la sombra (0 a 1).
const double sombraOpacidad = 0.22;

/// Grosor del cable de la lámpara de techo en px de la referencia.
const double _cableGrosorRef = 3;
const Color _colorCable = Color(0xFF6B5B4B);

/// El cuarto de Nori: pared, suelo, techo, ventana y las piezas de cada casilla
/// del JSON (`casillas_nori_v1.json`), con Nori en su casilla, los botones
/// redondos y la hoja.
///
/// El core no sabe qué son los botones ni la hoja: los pone quien lo monta.
/// Una casilla sin pieza en [piezas] se pinta con su pieza PROVISIONAL (un
/// rectángulo del tamaño exacto de la casilla con su id). Todo el cuarto es una
/// imagen decorativa para el lector de pantalla, salvo [nori], [botones] y
/// [hoja].
///
/// Ver `docs/funcionamiento/cuarto-nori.md`. Aún no lo monta ninguna pantalla.
class CuartoNori extends StatelessWidget {
  /// Las casillas leídas del JSON.
  final CasillasCuarto casillas;

  /// Nori: se pone en la casilla «nori» (llena su rectángulo).
  final Widget? nori;

  /// Casilla o fondo → lo que se pinta. Si falta, la pieza provisional.
  final Map<String, Widget> piezas;

  /// Va en la zona de los botones (un rectángulo de ancho de pantalla).
  final Widget? botones;

  /// Va desde el borde de arriba de la hoja hasta abajo.
  final Widget? hoja;

  /// Maqueta encima y/o bordes. Solo en debug.
  final DepuracionCuarto? depuracion;

  const CuartoNori({
    super.key,
    required this.casillas,
    this.nori,
    this.piezas = const {},
    this.botones,
    this.hoja,
    this.depuracion,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final tamano = Size(
          constraints.hasBoundedWidth
              ? constraints.maxWidth
              : MediaQuery.sizeOf(context).width,
          constraints.hasBoundedHeight
              ? constraints.maxHeight
              : MediaQuery.sizeOf(context).height,
        );
        final g = GeometriaCuarto.calcular(casillas, tamano);
        final hijos = <Widget>[];
        for (final id in ordenCapasCuarto) {
          final capa = _capa(id, g);
          if (capa == null) continue;
          hijos.add(
            Positioned.fill(
              key: ValueKey('capa_$id'),
              child: _capasConSemantica.contains(id)
                  ? capa
                  : ExcludeSemantics(child: capa),
            ),
          );
        }
        final dep = depuracion;
        if (dep != null && dep.activa) {
          hijos.add(
            CapaDepuracionCuarto(
              depuracion: dep,
              casillas: casillas,
              geometria: g,
            ),
          );
        }
        return Stack(
          clipBehavior: Clip.hardEdge,
          fit: StackFit.expand,
          children: hijos,
        );
      },
    );
  }

  /// La capa [id] (con su sombra delante, si es de pie), o `null` si no hay.
  Widget? _capa(String id, GeometriaCuarto g) {
    switch (id) {
      case 'exterior':
        final r = g.exterior;
        if (r == null) return null;
        return _en(r, piezas[id] ?? const ColoredBox(color: _colorCielo));
      case 'pared':
        final r = g.fondos[id];
        if (r == null) return null;
        // El hueco del cristal se recorta SIEMPRE aquí, en cualquier pared
        // (la provisional o una de verdad): así una pared no tiene que traer
        // su agujero y se puede cambiar sin mirar dónde está la ventana.
        final hueco = g.exterior?.shift(-r.topLeft);
        final pared = piezas[id] ?? const ColoredBox(color: _colorPared);
        return _en(
          r,
          hueco == null
              ? pared
              : ClipPath(clipper: _RecorteCristal(hueco), child: pared),
        );
      case 'suelo':
        final r = g.fondos[id];
        if (r == null) return null;
        return _en(r, piezas[id] ?? const ColoredBox(color: _colorSuelo));
      case 'techo':
        final r = g.fondos[id];
        if (r == null) return null;
        return _en(
          r,
          piezas[id] ?? CustomPaint(painter: _PintorTecho(), size: r.size),
        );
      case 'cable':
        final r = g.casillas['lampara_techo'];
        if (r == null) return null;
        return CustomPaint(
          painter: _PintorCable(
            x: r.center.dx,
            hasta: r.top,
            grosor: _cableGrosorRef * g.k,
          ),
        );
      case 'botones':
        final b = botones;
        if (b == null) return null;
        return _en(g.botones, b);
      case 'hoja':
        final h = hoja;
        if (h == null) return null;
        return _en(g.hoja, h);
    }
    final casilla = casillas.casillas[id];
    final r = g.casillas[id];
    if (casilla == null || r == null) return null;
    final Widget pieza = id == 'nori'
        ? (nori ?? piezas[id] ?? _provisional(id, casilla, r, g))
        : (piezas[id] ?? _provisional(id, casilla, r, g));
    // Solo lo que se apoya abajo lleva sombra: ni ventana, ni cortina, ni
    // alfombra, ni lámpara de techo (su apoyo, en el JSON, es otro).
    final conSombra = casilla.apoyo == ApoyoCasilla.abajoCentro;
    return Stack(
      fit: StackFit.expand,
      clipBehavior: Clip.none,
      children: [
        if (conSombra) _sombra(id, r, g.k),
        Positioned.fromRect(rect: r, child: pieza),
      ],
    );
  }

  /// [hijo] en el rectángulo [r] de una capa que ocupa toda la pantalla.
  Widget _en(Rect r, Widget hijo) => Stack(
    fit: StackFit.expand,
    clipBehavior: Clip.none,
    children: [Positioned.fromRect(rect: r, child: hijo)],
  );

  Widget _provisional(
    String id,
    CasillaCuarto casilla,
    Rect r,
    GeometriaCuarto g,
  ) {
    if (id == 'ventana') {
      return CustomPaint(
        painter: _PintorMarco(
          cristal: casilla.cristalFraccion,
          radio: _radioProvisional,
        ),
        child: _EtiquetaProvisional(id: id),
      );
    }
    return DecoratedBox(
      decoration: BoxDecoration(
        color: _coloresProvisionales[id] ?? _colorProvisionalGris,
        borderRadius: BorderRadius.circular(_radioProvisional),
      ),
      child: _EtiquetaProvisional(id: id),
    );
  }

  Widget _sombra(String id, Rect r, double k) {
    final alto = sombraAltoRef * k;
    return Positioned.fromRect(
      key: ValueKey('sombra_$id'),
      rect: Rect.fromCenter(
        center: Offset(r.center.dx, r.bottom),
        width: r.width * sombraFactorAncho,
        height: alto,
      ),
      child: IgnorePointer(
        child: CustomPaint(painter: _PintorSombra(opacidad: sombraOpacidad)),
      ),
    );
  }
}

/// El id de la casilla, pequeño, en el centro (relleno de desarrollo).
class _EtiquetaProvisional extends StatelessWidget {
  final String id;
  const _EtiquetaProvisional({required this.id});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text(
        id,
        textAlign: TextAlign.center,
        textDirection: TextDirection.ltr,
        style: const TextStyle(
          fontSize: _textoProvisional,
          color: _colorTextoProvisional,
          decoration: TextDecoration.none,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}

/// Toda la pared menos el hueco del cristal (en coordenadas de la pared), para
/// que se vea el exterior que va detrás.
class _RecorteCristal extends CustomClipper<Path> {
  final Rect hueco;
  const _RecorteCristal(this.hueco);

  @override
  Path getClip(Size size) => Path.combine(
    PathOperation.difference,
    Path()..addRect(Offset.zero & size),
    Path()..addRect(hueco),
  );

  @override
  bool shouldReclip(_RecorteCristal old) => old.hueco != hueco;
}

/// El techo liso con 3 vigas de lado a lado.
class _PintorTecho extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = _colorTecho);
    final viga = Paint()..color = _colorViga;
    for (final inicio in _vigasInicio) {
      canvas.drawRect(
        Rect.fromLTWH(
          0,
          size.height * inicio,
          size.width,
          size.height * _vigaAlto,
        ),
        viga,
      );
    }
  }

  @override
  bool shouldRepaint(_PintorTecho old) => false;
}

/// El marco de la ventana: todo menos el hueco del cristal, que se queda
/// transparente.
class _PintorMarco extends CustomPainter {
  final Rect? cristal;
  final double radio;
  const _PintorMarco({required this.cristal, required this.radio});

  @override
  void paint(Canvas canvas, Size size) {
    final fuera = Path()
      ..addRRect(
        RRect.fromRectAndRadius(Offset.zero & size, Radius.circular(radio)),
      );
    final c = cristal;
    final path = c == null
        ? fuera
        : Path.combine(
            PathOperation.difference,
            fuera,
            Path()..addRect(
              Rect.fromLTRB(
                c.left * size.width,
                c.top * size.height,
                c.right * size.width,
                c.bottom * size.height,
              ),
            ),
          );
    canvas.drawPath(path, Paint()..color = _colorMarco);
  }

  @override
  bool shouldRepaint(_PintorMarco old) =>
      old.cristal != cristal || old.radio != radio;
}

/// El cable: una línea fina del borde de arriba de la pantalla a la lámpara.
class _PintorCable extends CustomPainter {
  final double x;
  final double hasta;
  final double grosor;
  const _PintorCable({
    required this.x,
    required this.hasta,
    required this.grosor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawLine(
      Offset(x, 0),
      Offset(x, hasta),
      Paint()
        ..color = _colorCable
        ..strokeWidth = grosor,
    );
  }

  @override
  bool shouldRepaint(_PintorCable old) =>
      old.x != x || old.hasta != hasta || old.grosor != grosor;
}

/// Una elipse difuminada.
class _PintorSombra extends CustomPainter {
  final double opacidad;
  const _PintorSombra({required this.opacidad});

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawOval(
      Offset.zero & size,
      Paint()
        ..color = const Color(0xFF000000).withValues(alpha: opacidad)
        ..maskFilter = ui.MaskFilter.blur(
          BlurStyle.normal,
          size.shortestSide / 3,
        ),
    );
  }

  @override
  bool shouldRepaint(_PintorSombra old) => old.opacidad != opacidad;
}
