import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import '../models/cuarto_nori.dart';
import '../models/forma_pieza.dart';
import '../models/geometria_cuarto.dart';
import '../theme/app_theme.dart';
import '../theme/exterior_cuarto.dart';
import '../theme/paleta_cuarto.dart';
import 'depuracion_cuarto.dart';
import 'objeto/tarjeta_objeto.dart' show PintorFiloDiscontinuo;
import 'sombras_cuarto.dart';

/// Las capas del cuarto, de atrás adelante. Es el ÚNICO sitio donde está el
/// orden.
///
/// `cable` es la línea que sujeta la lámpara de techo (la pinta el widget).
/// `luz_casa` (la luz común de la casa, en modo multiplicar) va justo después
/// de `lampara_techo`: encima de todo el cuarto y de Nori, debajo de los
/// botones y la hoja. `tinte` (el color del cuarto según la hora) y `luces` (el
/// brillo de las lámparas) van después, solo con `luzPorHora`: los botones y la
/// hoja no se tiñen. `casillas_tocables` (la marca de la casilla elegida y las
/// áreas que se pueden tocar, solo en Decorar) va justo debajo de los botones.
/// Las sombras no son capas: van justo antes de cada pieza (la de la pared
/// primero, luego la de contacto o la de las patas).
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
  'mesilla',
  'despertador',
  'cama',
  'alfombra',
  'nori',
  'cable',
  'lampara_techo',
  'luz_casa',
  'tinte',
  'luces',
  'casillas_tocables',
  'botones',
  'hoja',
];

/// Las capas que NO son una imagen decorativa: lo ponen quien monta el cuarto
/// (`nori`, `botones`, `hoja`) y conservan su semántica.
const Set<String> _capasConSemantica = {
  'nori',
  'botones',
  'hoja',
  'casillas_tocables',
};

// ── Colores provisionales (relleno de desarrollo, no son de la app) ──────
const Color _colorPared = PaletaCuarto.pared;
const Color _colorSuelo = PaletaCuarto.suelo;
const Color _colorTecho = PaletaCuarto.techo;
const Color _colorViga = Color(0xFF9B6B3F);
const Color _colorMarco = Color(0xFFFFFFFF);
const Color _colorTextoProvisional = Color(0xFF4A4034);

// ── El exterior, el tinte y las luces por estado (se ajustan con Quim) ──────
/// Degradado del exterior provisional: color de arriba y de abajo.
const Map<EstadoExterior, List<Color>> _degradadosExterior = {
  EstadoExterior.amanecer: [Color(0xFFFFCBA4), Color(0xFFFFF3B0)],
  EstadoExterior.tarde: [Color(0xFF7EC3EE), Color(0xFFBDE4F7)],
  EstadoExterior.noche: [Color(0xFF0B1D3F), Color(0xFF1B3260)],
  EstadoExterior.lluvia: [Color(0xFF8593A3), Color(0xFFB5BFCA)],
  EstadoExterior.nieve: [Color(0xFFDCE6EE), Color(0xFFF4F7FA)],
};

/// El tinte translúcido que se pone sobre el cuarto (menos botones y hoja).
const Color tinteCuartoAmanecer = Color(0x30FFB27A);
const Color tinteCuartoTarde = Color(0x00000000);
const Color tinteCuartoNoche = Color(0x700B1E55);
const Color tinteCuartoLluvia = Color(0x30708090);

const Map<EstadoExterior, Color> _tintes = {
  EstadoExterior.amanecer: tinteCuartoAmanecer,
  EstadoExterior.tarde: tinteCuartoTarde,
  EstadoExterior.noche: tinteCuartoNoche,
  EstadoExterior.lluvia: tinteCuartoLluvia,
  EstadoExterior.nieve: tinteCuartoLluvia,
};

/// Cuánto brillan las lámparas en cada estado (0 a 1).
const Map<EstadoExterior, double> _intensidadLuces = {
  EstadoExterior.amanecer: 0.5,
  EstadoExterior.tarde: 0,
  EstadoExterior.noche: 1,
  EstadoExterior.lluvia: 1,
  EstadoExterior.nieve: 1,
};

/// Las casillas que encienden luz.
const List<String> _casillasConLuz = ['lampara_techo', 'lampara_leer'];

/// Color del brillo provisional, cuánto más grande que la casilla es y su
/// opacidad en el centro (a intensidad 1).
const Color _colorLuzProvisional = Color(0xFFFFD36B);
const double _luzProvisionalFactor = 2.0;
const double _luzProvisionalOpacidad = 0.75;

/// Lo que dura el fundido al cambiar de estado.
const Duration duracionFundidoExterior = Duration(seconds: 2);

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

/// La marca de la casilla elegida: borde redondeado.
const double _marcaRadio = 12;
const double _marcaGrosor = 2;

/// La marca aparece (150 ms), se queda (600 ms) y se desvanece (500 ms).
const Duration _marcaEntra = Duration(milliseconds: 150);
const Duration _marcaQueda = Duration(milliseconds: 600);
const Duration _marcaSale = Duration(milliseconds: 500);

/// Con «reducir movimiento»: opacidad fija mientras la casilla está elegida.
const double _marcaOpacidadFija = 0.6;

/// Las 3 vigas del techo provisional: fracción del alto del techo donde
/// empieza cada una y lo que mide.
const List<double> _vigasInicio = [0.10, 0.42, 0.74];
const double _vigaAlto = 0.16;

// ── Sombras del cuarto: las fórmulas de `escena.py` (docs/referencia) ─────
/// Color de la sombra de la pared (el de la referencia, (90, 60, 35); las de
/// contacto y patas usan `CasillasCuarto.colorSombra`).
const Color _colorSombraPared = Color(0xFF5A3C23);

/// Desplazamiento (+16, −6), desenfoque 16 (sigma) y opacidad 22 % de la
/// sombra de la pared; recorta 4 px por debajo de la línea pared-suelo. Todo
/// en px de referencia (se multiplica por k).
const double _paredDx = 16;
const double _paredDy = -6;
const double _paredSigma = 16;
const double _paredOpacidad = 0.22;
const double _paredCorteBajoSuelo = 4;

/// La fuerza de la sombra de contacto de Nori.
const double _fuerzaContactoNori = 1.2;

/// La luz común de la casa: un asset del core, en modo multiplicar.
const String rutaLuzCasa = 'assets/cuarto/luz_casa.png';
const AssetImage _luzCasaPorDefecto = AssetImage(
  rutaLuzCasa,
  package: 'norday_flutter_core',
);

/// Grosor del cable de la lámpara de techo en px de la referencia.
const double _cableGrosorRef = 3;
const Color _colorCable = Color(0xFF785F46); // (120, 95, 70)

/// Lo que baja el cable por debajo del borde de arriba de la lámpara, en px de
/// referencia.
const double _cableBajaRef = 2;

/// El cuarto de Nori: pared, suelo, techo, ventana y las piezas de cada casilla
/// del JSON (`casillas_nori_v1.json`), con Nori en su casilla, los botones
/// redondos y la hoja.
///
/// El core no sabe qué son los botones ni la hoja: los pone quien lo monta.
/// Una casilla sin pieza en [piezas] NO pinta nada (ni rectángulo, ni etiqueta,
/// ni sombra), salvo con [provisionales], que la pinta con su pieza PROVISIONAL
/// (un rectángulo del tamaño exacto de la casilla con su id). Pared, suelo y
/// techo sin pieza se pintan siempre con su dibujo provisional. Todo el cuarto
/// es una imagen decorativa para el lector de pantalla, salvo [nori], [botones]
/// y [hoja].
///
/// Pared, suelo y techo se pintan con su pieza al ANCHO de su rectángulo y
/// alineados arriba (conservando la proporción); las casillas, llenando el suyo.
///
/// Ver `docs/funcionamiento/cuarto-nori.md`. Lo monta `MascotaScreen` en modo zona.
class CuartoNori extends StatelessWidget {
  /// Las casillas leídas del JSON.
  final CasillasCuarto casillas;

  /// La forma de cada pieza (y de `nori`), por casilla: con ella se pintan sus
  /// sombras. Sin forma, esa casilla no lleva sombra (nunca se inventa).
  final Map<String, FormaPieza> formas;

  /// Con `true`, el cuarto se tiñe según la hora (`tinte`) y las lámparas
  /// brillan (`luces`). Con `false` (por defecto) esas dos capas no se añaden
  /// (marketing las ha aparcado). El exterior por la hora no cambia.
  final bool luzPorHora;

  /// La imagen de la luz de la casa. Por defecto, el asset del core; se pinta
  /// cuando llega y, si falla, no se pinta. Para los tests.
  final ImageProvider? luzCasaImagen;

  /// Nori: se pone en la casilla «nori» (llena su rectángulo).
  final Widget? nori;

  /// Casilla o fondo → lo que se pinta. Si falta, la pieza provisional.
  final Map<String, Widget> piezas;

  /// Va en la zona de los botones (un rectángulo de ancho de pantalla): la
  /// llena como mínimo y, si necesita más alto, crece hacia arriba desde su
  /// borde de abajo, sin perder el toque.
  final Widget? botones;

  /// Va desde el borde de arriba de la hoja hasta abajo.
  final Widget? hoja;

  /// Lo que se ve por la ventana, el tinte del cuarto y el brillo de las
  /// lámparas. Al cambiar, pasan al estado nuevo con un fundido de 2 s (de
  /// golpe con «reducir movimiento»). Si [piezas] trae `exterior_<estado>`, se
  /// pinta eso en lugar del exterior provisional; y `<casilla>_luz` en lugar
  /// del brillo provisional de `lampara_techo` y `lampara_leer`.
  final EstadoExterior exterior;

  /// La casilla (o fondo) elegida en Decorar: se marca con un borde
  /// (`ValueKey('marca_<id>')`) y una etiqueta con su nombre. `null`: nada.
  final String? casillaElegida;

  /// La casilla (o fondo) con una pieza a prueba que aún no es tuya (la ficha
  /// de la Tienda, D-98): su rectángulo lleva el filo discontinuo de
  /// «Probando» (`ValueKey('probando_<id>')`), sin etiqueta ni toques. `null`:
  /// nada.
  final String? casillaProbando;

  /// Las casillas que se pueden tocar: sobre cada una va un área transparente
  /// (`ValueKey('casilla_<id>')`) que llama a [alTocarCasilla]. Si dos se
  /// pisan, gana la de delante (la que va después en [ordenCapasCuarto]).
  final Set<String> casillasTocables;

  /// Se toca una casilla de [casillasTocables]: recibe su id.
  final ValueChanged<String>? alTocarCasilla;

  /// El nombre de una casilla, para la etiqueta de la marca y para el lector
  /// de pantalla. Sin él, el id.
  final String Function(String id)? nombreCasilla;

  /// Maqueta encima y/o bordes. Solo en debug.
  final DepuracionCuarto? depuracion;

  /// Lo mínimo que tiene que asomar la hoja, en píxeles de pantalla. Con 0 (lo
  /// normal) no cuenta; con más, el cuarto se encoge lo justo para que quepa.
  final double altoMinimoHoja;

  /// Lo que asoma la hoja plegada, exacto, en píxeles de pantalla. Con 0 (lo
  /// normal) no cuenta; con más, la hoja mide eso, los botones y el suelo bajan
  /// con ella y `k` se limita para que el cuarto quepa encima.
  final double altoHojaFijo;

  /// Con `true`, una casilla (también la ventana) sin pieza en [piezas] se
  /// pinta con su rectángulo provisional y su id (el ejemplo lo usa). Con
  /// `false` (por defecto), una casilla vacía no pinta nada: ni rectángulo, ni
  /// etiqueta, ni sombra de contacto; y sin pieza de ventana, tampoco hay
  /// exterior ni hueco en la pared. Nori no cambia. Pared, suelo y techo sin
  /// pieza se ven provisionales siempre.
  final bool provisionales;

  /// La máscara del cristal de la ventana puesta: opaca donde va el cristal,
  /// del tamaño del lienzo de la ventana. Ya resuelta, la pared se pinta con el
  /// hueco que da la máscara, estirada sobre el rectángulo de la casilla
  /// `ventana`, y el exterior se pinta en TODO ese rectángulo (la pared tapa lo
  /// que no es cristal). Sin máscara (`null`, aún sin decodificar o con error),
  /// el hueco es el rectángulo de `exterior` del JSON. Nunca lanza.
  final ImageProvider? mascaraCristal;

  /// La caja del cristal de la ventana puesta, en FRACCIONES de su lienzo
  /// (0-1). Con [mascaraCristal] y caja, el exterior va en esa caja dentro del
  /// rectángulo de la casilla `ventana`; sin caja, llena la casilla entera.
  /// Sin máscara no se usa.
  final Rect? cajaCristal;

  /// La opacidad del cuarto en sí (fondo, piezas, Nori, sombras y luz): con 0
  /// no se ve, pero los botones, la hoja y las áreas tocables quedan como
  /// siempre. La usa la pantalla de Nori en su fundido de entrada (T-241).
  final double opacidadEscena;

  const CuartoNori({
    super.key,
    required this.casillas,
    this.nori,
    this.piezas = const {},
    this.botones,
    this.hoja,
    this.exterior = EstadoExterior.tarde,
    this.casillaElegida,
    this.casillaProbando,
    this.casillasTocables = const {},
    this.alTocarCasilla,
    this.nombreCasilla,
    this.depuracion,
    this.altoMinimoHoja = 0,
    this.altoHojaFijo = 0,
    this.provisionales = false,
    this.mascaraCristal,
    this.cajaCristal,
    this.formas = const {},
    this.luzPorHora = false,
    this.luzCasaImagen,
    this.opacidadEscena = 1.0,
  });

  /// ¿Hay ventana que pintar (con pieza, o provisional)?
  bool get _hayVentana => provisionales || piezas['ventana'] != null;

  @override
  Widget build(BuildContext context) {
    return _ResolutorMascara(
      proveedor: mascaraCristal,
      builder: (context, mascara) => _ResolutorMascara(
        proveedor: luzCasaImagen ?? _luzCasaPorDefecto,
        builder: (context, luz) => _cuarto(context, mascara, luz),
      ),
    );
  }

  Widget _cuarto(BuildContext context, ui.Image? mascara, ui.Image? luz) {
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
        final g = GeometriaCuarto.calcular(
          casillas,
          tamano,
          altoMinimoHoja: altoMinimoHoja,
          altoHojaFijo: altoHojaFijo,
        );
        final reducir = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
        final hijos = <Widget>[];
        final escena = <Widget>[];
        final finEscena = ordenCapasCuarto.indexOf('casillas_tocables');
        for (var i = 0; i < ordenCapasCuarto.length; i++) {
          final id = ordenCapasCuarto[i];
          final capa = _capa(context, id, g, reducir, mascara, luz);
          if (capa == null) continue;
          // Hasta `casillas_tocables`, el cuarto en sí; va todo en una sola
          // capa para poder velarlo sin tocar botones ni hoja.
          (i < finEscena ? escena : hijos).add(
            Positioned.fill(
              key: ValueKey('capa_$id'),
              child: _capasConSemantica.contains(id)
                  ? capa
                  : ExcludeSemantics(child: capa),
            ),
          );
        }
        hijos.insert(
          0,
          Positioned.fill(
            key: const ValueKey('escena_cuarto'),
            child: Opacity(
              opacity: opacidadEscena.clamp(0.0, 1.0),
              child: Stack(
                clipBehavior: Clip.none,
                fit: StackFit.expand,
                children: escena,
              ),
            ),
          ),
        );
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
  Widget? _capa(
    BuildContext context,
    String id,
    GeometriaCuarto g,
    bool reducir,
    ui.Image? mascara,
    ui.Image? luz,
  ) {
    switch (id) {
      case 'luz_casa':
        return _luzCasa(g, luz);
      case 'casillas_tocables':
        return _casillasTocables(context, g);
      case 'exterior':
        if (!_hayVentana) return null;
        final v = g.casillas['ventana'];
        // Con máscara, el exterior llena la casilla ventana (la pared tapa lo
        // que no es cristal); sin ella, solo el hueco rectangular del JSON.
        Rect? r = (mascara != null && v != null) ? v : g.exterior;
        if (r == null) return null;
        final caja = cajaCristal;
        if (mascara != null && v != null && caja != null) {
          // El exterior solo en la caja del cristal (fracciones del lienzo).
          r = Rect.fromLTRB(
            v.left + caja.left * v.width,
            v.top + caja.top * v.height,
            v.left + caja.right * v.width,
            v.top + caja.bottom * v.height,
          );
        }
        // El cielo nuevo entra encima del viejo (no se transparenta el hueco).
        return _Fundido(
          estado: exterior,
          reducir: reducir,
          opaco: true,
          child: _en(r, _piezaExterior(exterior)),
        );
      case 'tinte':
        if (!luzPorHora) return null;
        return _Fundido(
          estado: exterior,
          reducir: reducir,
          child: _tinte(exterior),
        );
      case 'luces':
        if (!luzPorHora) return null;
        return _Fundido(estado: exterior, reducir: reducir, child: _luces(g));
      case 'pared':
        final r = g.fondos[id];
        if (r == null) return null;
        // El hueco del cristal se recorta SIEMPRE aquí, en cualquier pared
        // (la provisional o una de verdad): así una pared no tiene que traer
        // su agujero y se puede cambiar sin mirar dónde está la ventana.
        final pared = _fondo(id, const ColoredBox(color: _colorPared));
        final v = g.casillas['ventana'];
        final Widget conHueco;
        if (!_hayVentana) {
          conHueco = pared;
        } else if (mascara != null && v != null) {
          conHueco = _ParedConMascara(
            mascara: mascara,
            ventana: v.shift(-r.topLeft),
            child: pared,
          );
        } else {
          final hueco = g.exterior?.shift(-r.topLeft);
          conHueco = hueco == null
              ? pared
              : ClipPath(clipper: _RecorteCristal(hueco), child: pared);
        }
        return _en(r, conHueco);
      case 'suelo':
        final r = g.fondos[id];
        if (r == null) return null;
        return _en(r, _fondo(id, const ColoredBox(color: _colorSuelo)));
      case 'techo':
        final r = g.fondos[id];
        if (r == null) return null;
        return _en(
          r,
          _fondo(id, CustomPaint(painter: _PintorTecho(), size: r.size)),
        );
      case 'cable':
        final r = g.casillas['lampara_techo'];
        if (r == null) return null;
        // Hasta el borde de arriba de su silueta (+2·k); sin forma, hasta el
        // borde de arriba de la casilla.
        final forma = formas['lampara_techo'];
        final hasta = forma == null
            ? r.top
            : r.top + forma.silueta.top * r.height + _cableBajaRef * g.k;
        return CustomPaint(
          painter: _PintorCable(
            x: r.center.dx,
            hasta: hasta,
            grosor: _cableGrosorRef * g.k,
          ),
        );
      case 'botones':
        final b = botones;
        if (b == null) return null;
        return _enDesdeAbajo(g.botones, b);
      case 'hoja':
        final h = hoja;
        if (h == null) return null;
        return _en(g.hoja, h);
    }
    final casilla = casillas.casillas[id];
    final r = g.casillas[id];
    if (casilla == null || r == null) return null;
    // Nori siempre se pinta (como antes); el resto, solo con pieza o
    // provisionales.
    final Widget? real = id == 'nori' ? (nori ?? piezas[id]) : piezas[id];
    if (real == null && !provisionales && id != 'nori') return null;
    final Widget pieza = real ?? _provisional(id, casilla, r, g);
    // Las sombras van justo antes de la pieza: la de la pared y luego la de
    // contacto o la de las patas. Solo con pieza (Nori siempre cuenta) y con
    // su forma: sin forma no hay sombra.
    final forma = formas[id];
    final conPieza = real != null || id == 'nori';
    return Stack(
      fit: StackFit.expand,
      clipBehavior: Clip.none,
      children: [
        if (conPieza && forma != null)
          ..._sombras(id, casilla, pieza, forma, r, g),
        Positioned.fromRect(rect: r, child: pieza),
      ],
    );
  }

  /// Las sombras de una pieza, en el orden en que se pintan.
  List<Widget> _sombras(
    String id,
    CasillaCuarto casilla,
    Widget pieza,
    FormaPieza forma,
    Rect r,
    GeometriaCuarto g,
  ) {
    final k = g.k;
    final color = casillas.colorSombra;
    final res = <Widget>[];
    if (casilla.sombras.contains(TipoSombra.pared)) {
      res.add(_sombraPared(id, pieza, r, g));
    }
    if (casilla.sombras.contains(TipoSombra.patas)) {
      if (forma.patas.isNotEmpty) {
        final patas = [
          for (final p in forma.patas)
            PataPantalla(
              r.left + p.x * r.width,
              r.top + p.y * r.height,
              p.ancho * r.width,
            ),
        ];
        res.add(
          _sinToques(
            ValueKey('sombra_patas_$id'),
            PintorSombraPatas(
              patas: patas,
              h: forma.silueta.height * r.height,
              pw: r.width,
              k: k,
              color: color,
            ),
          ),
        );
      }
    } else if (casilla.sombras.contains(TipoSombra.contacto)) {
      res.add(
        _sinToques(
          ValueKey('sombra_contacto_$id'),
          PintorSombraContacto(
            xa: r.left + forma.baseXa * r.width,
            xb: r.left + forma.baseXb * r.width,
            yb: r.top + forma.baseYb * r.height,
            k: k,
            horizontePx: casillas.horizontePx,
            color: color,
            fuerza: id == 'nori' ? _fuerzaContactoNori : 1.0,
          ),
        ),
      );
    }
    return res;
  }

  Widget _sinToques(Key clave, CustomPainter pintor) => Positioned.fill(
    key: clave,
    child: IgnorePointer(child: CustomPaint(painter: pintor)),
  );

  /// `sombra_pared`: la silueta de la pieza (el mismo widget), desplazada
  /// (+16, −6)·k, desenfocada (sigma 16·k), en el color de la referencia, al
  /// 22 % y recortada a lo que queda por encima de la línea pared-suelo + 4·k.
  Widget _sombraPared(String id, Widget pieza, Rect r, GeometriaCuarto g) {
    final k = g.k;
    return Positioned.fill(
      key: ValueKey('sombra_pared_$id'),
      child: IgnorePointer(
        child: ClipRect(
          clipper: _RecorteHasta(g.lineaSuelo + _paredCorteBajoSuelo * k),
          child: Opacity(
            opacity: _paredOpacidad,
            child: Transform.translate(
              offset: Offset(_paredDx * k, _paredDy * k),
              child: ImageFiltered(
                imageFilter: ui.ImageFilter.blur(
                  sigmaX: _paredSigma * k,
                  sigmaY: _paredSigma * k,
                  tileMode: TileMode.decal,
                ),
                child: ColorFiltered(
                  colorFilter: const ColorFilter.mode(
                    _colorSombraPared,
                    BlendMode.srcIn,
                  ),
                  child: Stack(
                    fit: StackFit.expand,
                    clipBehavior: Clip.none,
                    children: [Positioned.fromRect(rect: r, child: pieza)],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// La luz de la casa: [luz] estirada sobre el recorte del cuarto, en modo
  /// multiplicar. La capa existe siempre; sin imagen no pinta nada.
  Widget _luzCasa(GeometriaCuarto g, ui.Image? luz) {
    final rect = Rect.fromLTRB(
      g.cuarto.left,
      casillas.recorteCuartoDesde * g.k,
      g.cuarto.right,
      casillas.recorteCuartoHasta * g.k,
    );
    return IgnorePointer(child: CustomPaint(painter: PintorLuzCasa(luz, rect)));
  }

  /// El fondo [id]: su pieza al ANCHO del rectángulo y alineada arriba
  /// (conservando la proporción; lo que sobra por abajo se corta), o
  /// [provisional] llenando el rectángulo.
  Widget _fondo(String id, Widget provisional) {
    final pieza = piezas[id];
    if (pieza == null) return provisional;
    return FittedBox(
      fit: BoxFit.fitWidth,
      alignment: Alignment.topCenter,
      clipBehavior: Clip.hardEdge,
      child: pieza,
    );
  }

  /// El rectángulo de una casilla o de un fondo (pared, suelo, techo).
  Rect? _rectDe(GeometriaCuarto g, String id) => g.casillas[id] ?? g.fondos[id];

  /// La marca de la casilla elegida y las áreas táctiles, o `null` si no hay
  /// ni una cosa ni otra. Las áreas van de atrás adelante según
  /// [ordenCapasCuarto]: la de delante gana.
  Widget? _casillasTocables(BuildContext context, GeometriaCuarto g) {
    final elegida = casillaElegida;
    final rectElegida = elegida == null ? null : _rectDe(g, elegida);
    final probando = casillaProbando;
    final rectProbando = probando == null ? null : _rectDe(g, probando);
    final areas = <Widget>[];
    for (final id in ordenCapasCuarto) {
      if (!casillasTocables.contains(id)) continue;
      final r = _rectDe(g, id);
      if (r == null) continue;
      final nombre = nombreCasilla?.call(id) ?? id;
      areas.add(
        Positioned.fromRect(
          key: ValueKey('casilla_$id'),
          rect: r,
          child: Semantics(
            button: true,
            label: nombre,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => alTocarCasilla?.call(id),
            ),
          ),
        ),
      );
    }
    if (rectElegida == null && rectProbando == null && areas.isEmpty) {
      return null;
    }
    return Stack(
      fit: StackFit.expand,
      clipBehavior: Clip.none,
      children: [
        ...areas,
        if (rectProbando != null)
          Positioned.fromRect(
            rect: rectProbando,
            child: ExcludeSemantics(
              child: IgnorePointer(
                child: CustomPaint(
                  key: ValueKey('probando_$probando'),
                  painter: PintorFiloDiscontinuo(
                    forma: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(_marcaRadio),
                    ),
                    color: tokens(context).primary,
                  ),
                ),
              ),
            ),
          ),
        if (rectElegida != null)
          Positioned.fromRect(
            rect: rectElegida,
            child: ExcludeSemantics(
              child: IgnorePointer(
                child: _MarcaCasilla(key: ValueKey('marca_$elegida')),
              ),
            ),
          ),
      ],
    );
  }

  /// El exterior de [e]: la pieza `exterior_<estado>`, el asset del core de ese
  /// estado (cubriendo la caja, centrado) o, si falla, el degradado liso.
  Widget _piezaExterior(EstadoExterior e) {
    final clave = ValueKey('exterior_${e.name}');
    // `exterior` a secas (T-111a) sirve de pieza para todos los estados.
    final pieza = piezas[clave.value] ?? piezas['exterior'];
    if (pieza != null) return KeyedSubtree(key: clave, child: pieza);
    final degradado = DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: _degradadosExterior[e]!,
        ),
      ),
    );
    return KeyedSubtree(
      key: clave,
      child: Image(
        image: AssetImage(
          'assets/cuarto/exterior_${e.name}.webp',
          package: 'norday_flutter_core',
        ),
        fit: BoxFit.cover,
        alignment: Alignment.center,
        gaplessPlayback: true,
        errorBuilder: (_, _, _) => degradado,
      ),
    );
  }

  Widget _tinte(EstadoExterior e) {
    final clave = ValueKey('tinte_${e.name}');
    final color = _tintes[e]!;
    if (color.a == 0) return SizedBox.shrink(key: clave);
    return ColoredBox(key: clave, color: color);
  }

  /// El brillo de las lámparas en el estado actual (nada de tarde).
  Widget _luces(GeometriaCuarto g) {
    final intensidad = _intensidadLuces[exterior]!;
    final clave = ValueKey('luces_${exterior.name}');
    if (intensidad <= 0) return SizedBox.shrink(key: clave);
    final hijos = <Widget>[];
    for (final id in _casillasConLuz) {
      final r = g.casillas[id];
      if (r == null) continue;
      final pieza = piezas['${id}_luz'];
      if (pieza != null) {
        hijos.add(
          Positioned.fromRect(
            key: ValueKey('luz_$id'),
            rect: r,
            child: _Mezcla(opacidad: intensidad, child: pieza),
          ),
        );
      } else {
        final lado = math.max(r.width, r.height) * _luzProvisionalFactor;
        final alfa = _luzProvisionalOpacidad * intensidad;
        hijos.add(
          Positioned.fromRect(
            key: ValueKey('luz_$id'),
            rect: Rect.fromCenter(center: r.center, width: lado, height: lado),
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  colors: [
                    _colorLuzProvisional.withValues(alpha: alfa),
                    _colorLuzProvisional.withValues(alpha: 0),
                  ],
                ),
              ),
            ),
          ),
        );
      }
    }
    return Stack(
      key: clave,
      fit: StackFit.expand,
      clipBehavior: Clip.none,
      children: hijos,
    );
  }

  /// Como [_en], pero sin tope arriba: [hijo] mide al menos [r] y, si
  /// necesita más alto (los botones con su nombre, y más con letra grande),
  /// crece hacia arriba desde el borde de abajo de [r] sin salirse de su zona
  /// táctil (antes se salía con un `OverflowBox` y lo de arriba no se podía
  /// tocar). Lo que no ocupa deja pasar los toques.
  Widget _enDesdeAbajo(Rect r, Widget hijo) => Stack(
    fit: StackFit.expand,
    clipBehavior: Clip.none,
    children: [
      Positioned(
        left: r.left,
        top: 0,
        width: r.width,
        height: r.bottom,
        child: Align(
          alignment: Alignment.bottomCenter,
          child: ConstrainedBox(
            constraints: BoxConstraints(minWidth: r.width, minHeight: r.height),
            child: hijo,
          ),
        ),
      ),
    ],
  );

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
}

/// Resuelve el [ImageProvider] de la máscara y da su imagen ya decodificada
/// (o `null`: sin proveedor, aún cargando o con error). Nunca lanza.
class _ResolutorMascara extends StatefulWidget {
  final ImageProvider? proveedor;
  final Widget Function(BuildContext context, ui.Image? mascara) builder;
  const _ResolutorMascara({required this.proveedor, required this.builder});

  @override
  State<_ResolutorMascara> createState() => _ResolutorMascaraState();
}

class _ResolutorMascaraState extends State<_ResolutorMascara> {
  late final ImageStreamListener _escucha = ImageStreamListener(
    _alImagen,
    onError: _alError,
  );
  ImageStream? _stream;
  ImageProvider? _resuelto;
  ImageInfo? _info;
  bool _resolviendo = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _resolver();
  }

  @override
  void didUpdateWidget(_ResolutorMascara old) {
    super.didUpdateWidget(old);
    _resolver();
  }

  void _resolver() {
    final nuevo = widget.proveedor;
    if (nuevo == _resuelto && (nuevo == null || _stream != null)) return;
    _soltar();
    _resuelto = nuevo;
    if (nuevo == null) return;
    _resolviendo = true;
    try {
      _stream = nuevo.resolve(createLocalImageConfiguration(context));
      _stream!.addListener(_escucha);
    } catch (_) {
      // Un proveedor roto se queda en «sin máscara».
      _stream = null;
    } finally {
      _resolviendo = false;
    }
  }

  void _soltar() {
    _stream?.removeListener(_escucha);
    _stream = null;
    _info?.dispose();
    _info = null;
  }

  void _alImagen(ImageInfo info, bool sincrona) {
    if (!mounted) {
      info.dispose();
      return;
    }
    final vieja = _info;
    _info = info;
    vieja?.dispose();
    if (!_resolviendo) setState(() {});
  }

  void _alError(Object error, StackTrace? pila) {
    if (!mounted) return;
    _info?.dispose();
    _info = null;
    if (!_resolviendo) setState(() {});
  }

  @override
  void dispose() {
    _soltar();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.builder(context, _info?.image);
}

/// La pared con el hueco que da la máscara: la máscara (opaca donde va el
/// cristal) se estira sobre [ventana] (en coordenadas de la pared) y borra lo
/// que cubre (`dstOut`).
class _ParedConMascara extends StatelessWidget {
  final ui.Image mascara;
  final Rect ventana;
  final Widget child;
  const _ParedConMascara({
    required this.mascara,
    required this.ventana,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return ShaderMask(
      blendMode: BlendMode.dstOut,
      shaderCallback: (bounds) {
        final w = mascara.width;
        final h = mascara.height;
        final sx = w > 0 ? ventana.width / w : 0.0;
        final sy = h > 0 ? ventana.height / h : 0.0;
        final m = Float64List(16)
          ..[0] = sx
          ..[5] = sy
          ..[10] = 1
          ..[12] = ventana.left
          ..[13] = ventana.top
          ..[15] = 1;
        return ui.ImageShader(
          mascara,
          TileMode.decal,
          TileMode.decal,
          m,
          filterQuality: FilterQuality.medium,
        );
      },
      child: child,
    );
  }
}

/// El borde fino en verde de la casilla elegida: aparece, se queda y se
/// desvanece (~1,25 s). Con «reducir movimiento», fijo y suave.
class _MarcaCasilla extends StatefulWidget {
  const _MarcaCasilla({super.key});

  @override
  State<_MarcaCasilla> createState() => _MarcaCasillaState();
}

class _MarcaCasillaState extends State<_MarcaCasilla>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c;
  late final Animation<double> _opacidad;

  @override
  void initState() {
    super.initState();
    _c = AnimationController(
      vsync: this,
      duration: _marcaEntra + _marcaQueda + _marcaSale,
    );
    _opacidad = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween(begin: 0.0, end: 1.0),
        weight: _marcaEntra.inMilliseconds.toDouble(),
      ),
      TweenSequenceItem(
        tween: ConstantTween(1.0),
        weight: _marcaQueda.inMilliseconds.toDouble(),
      ),
      TweenSequenceItem(
        tween: Tween(begin: 1.0, end: 0.0),
        weight: _marcaSale.inMilliseconds.toDouble(),
      ),
    ]).animate(_c);
    _c.forward();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final borde = DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(_marcaRadio),
        border: Border.all(color: PaletaCuarto.verdeTexto, width: _marcaGrosor),
      ),
    );
    if (MediaQuery.maybeDisableAnimationsOf(context) ?? false) {
      return Opacity(opacity: _marcaOpacidadFija, child: borde);
    }
    return FadeTransition(opacity: _opacidad, child: borde);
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

/// Recorta a lo que queda por encima de [hasta] (el resto, nada).
class _RecorteHasta extends CustomClipper<Rect> {
  final double hasta;
  const _RecorteHasta(this.hasta);

  @override
  Rect getClip(Size size) => Rect.fromLTRB(
    -size.width,
    -size.height,
    size.width * 2,
    math.max(-size.height, hasta),
  );

  @override
  bool shouldReclip(_RecorteHasta old) => old.hasta != hasta;
}

/// La luz de la casa: la imagen entera en [rect], multiplicando. Por debajo de
/// [rect] (desde [rect].bottom hasta el borde de abajo de la capa) sigue con la
/// última fila de la imagen estirada, para que el suelo detrás de los botones
/// se oscurezca igual que el resto del cuarto.
@visibleForTesting
class PintorLuzCasa extends CustomPainter {
  final ui.Image? imagen;
  final Rect rect;
  const PintorLuzCasa(this.imagen, this.rect);

  @override
  void paint(Canvas canvas, Size size) {
    final img = imagen;
    if (img == null || rect.isEmpty) return;
    final w = img.width.toDouble();
    final h = img.height.toDouble();
    final paint = Paint()
      ..blendMode = BlendMode.multiply
      ..filterQuality = FilterQuality.medium;
    canvas.drawImageRect(img, Rect.fromLTWH(0, 0, w, h), rect, paint);
    if (size.height > rect.bottom) {
      canvas.drawImageRect(
        img,
        Rect.fromLTWH(0, h - 1, w, 1),
        Rect.fromLTRB(rect.left, rect.bottom, rect.right, size.height),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(PintorLuzCasa old) =>
      old.imagen != imagen || old.rect != rect;
}

/// Cambia de [child] al cambiar [estado] con un fundido de
/// [duracionFundidoExterior]: el viejo se queda debajo mientras el nuevo entra.
/// Si [opaco], el viejo no se desvanece (el hueco no se transparenta); si no,
/// los dos se mezclan. Con [reducir] el cambio es de golpe.
class _Fundido extends StatefulWidget {
  final EstadoExterior estado;
  final bool reducir;
  final bool opaco;
  final Widget child;

  const _Fundido({
    required this.estado,
    required this.reducir,
    required this.child,
    this.opaco = false,
  });

  @override
  State<_Fundido> createState() => _FundidoState();
}

class _FundidoState extends State<_Fundido>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: duracionFundidoExterior,
    value: 1,
  )..addStatusListener(_alTerminar);
  Widget? _anterior;

  void _alTerminar(AnimationStatus s) {
    if (s == AnimationStatus.completed && _anterior != null && mounted) {
      setState(() => _anterior = null);
    }
  }

  @override
  void didUpdateWidget(_Fundido old) {
    super.didUpdateWidget(old);
    if (old.estado == widget.estado) return;
    if (widget.reducir) {
      _controller.stop();
      _anterior = null;
      _controller.value = 1;
    } else {
      _anterior = old.child;
      _controller.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final anterior = _anterior;
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) => Stack(
        fit: StackFit.expand,
        clipBehavior: Clip.none,
        children: [
          if (anterior != null)
            KeyedSubtree(
              key: const ValueKey('fundido_anterior'),
              child: widget.opaco
                  ? anterior
                  : FadeTransition(
                      opacity: ReverseAnimation(_controller),
                      child: anterior,
                    ),
            ),
          FadeTransition(
            key: const ValueKey('fundido_actual'),
            opacity: _controller,
            child: widget.child,
          ),
        ],
      ),
    );
  }
}

/// Pinta [child] SUMANDO su color al de detrás (`BlendMode.plus`), con
/// [opacidad]: así brilla una luz.
class _Mezcla extends SingleChildRenderObjectWidget {
  final double opacidad;
  const _Mezcla({required this.opacidad, super.child});

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderMezcla(opacidad);

  @override
  void updateRenderObject(BuildContext context, _RenderMezcla renderObject) {
    renderObject.opacidad = opacidad;
  }
}

class _RenderMezcla extends RenderProxyBox {
  double _opacidad;
  _RenderMezcla(this._opacidad);

  set opacidad(double v) {
    if (v == _opacidad) return;
    _opacidad = v;
    markNeedsPaint();
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    final hijo = child;
    if (hijo == null) return;
    context.canvas.saveLayer(
      offset & size,
      Paint()
        ..blendMode = BlendMode.plus
        ..color = Color.fromRGBO(0, 0, 0, _opacidad.clamp(0.0, 1.0)),
    );
    context.paintChild(hijo, offset);
    context.canvas.restore();
  }
}
