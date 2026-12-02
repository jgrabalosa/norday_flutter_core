import 'dart:math';

import 'package:flutter/material.dart';

import '../l10n/norday_core_localizations.dart';
import '../models/manifiesto_arte.dart';
import '../services/manifiesto_compartido.dart';
import '../theme/app_theme.dart';
import '../theme/casa_nori.dart';
import '../theme/identidad_paleta.dart';
import '../theme/identidades_paleta.dart';
import 'lapiz.dart';
import 'mundo_casa.dart';
import 'terrario_identidad.dart';

/// La escena de Nori a pantalla completa: la casa donde vive.
///
/// Dos capas (ver `docs/funcionamiento/casa-nori.md`): el MUNDO es de la
/// identidad —lo pinta cada una a su manera, con el progreso del día dentro— y
/// las COSAS son de Nori —él, su ropa y sus objetos— y van encima, iguales en
/// las tres identidades.
///
/// El mundo llena TODA la pantalla. El suelo, Nori y los sitios se colocan en
/// el área que queda por encima de [huecoInferior] (lo que tapan un panel o
/// una hoja), de modo que con la hoja abierta suben y se siguen viendo.
///
/// Los sitios son datos ([zonaCasa]): esta escena recorre los de su [zona] y
/// no sabe cuáles son.
///
/// Necesita constraints acotadas del padre. Con «reducir movimiento» solo se
/// anima lo que ya anima Nori; la nieve queda quieta.
@Deprecated('Sin montar desde T-111c; se borra en la limpieza del cuarto')
class EscenaNori extends StatelessWidget {
  /// Nori: su ropa y su animación las pone quien lo monta.
  final Widget nori;

  /// Qué sitios tiene la escena.
  final ZonaNori zona;

  /// Lo que tapan por abajo el panel o la hoja, en píxeles. Se anima.
  final double huecoInferior;

  /// Lo que se pinta en cada sitio (id del sitio → widget).
  final Map<String, Widget> capas;

  /// Si se marcan los sitios marcables (Decorar).
  final bool marcarSitios;

  /// El sitio elegido: su contorno va continuo y con el color primario.
  final String? sitioElegido;

  /// Se llama con el id del sitio tocado.
  final ValueChanged<String>? alTocarSitio;

  /// El sitio donde se está probando algo: lleva la etiqueta «Probando».
  final String? sitioProbando;

  /// El fondo que se está probando (sin equiparlo); si no es null, el cielo lo
  /// pinta a él en lugar del puesto.
  final String? fondoProbando;

  const EscenaNori({
    super.key,
    required this.nori,
    this.zona = zonaCasa,
    this.huecoInferior = 0,
    this.capas = const {},
    this.marcarSitios = false,
    this.sitioElegido,
    this.alTocarSitio,
    this.sitioProbando,
    this.fondoProbando,
  });

  /// El mínimo de una zona táctil.
  static const double lado = 48;

  /// La caja de [sitio] en el [area] del escenario. `null` si es el fondo.
  static Rect? cajaEn(SitioZona sitio, Rect area) {
    final c = sitio.caja;
    if (c == null) return null;
    return Rect.fromLTRB(
      area.left + c.left * area.width,
      area.top + c.top * area.height,
      area.left + c.right * area.width,
      area.top + c.bottom * area.height,
    );
  }

  @override
  Widget build(BuildContext context) {
    final reducir = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    return LayoutBuilder(
      builder: (context, constraints) {
        final tamano = constraints.biggest;
        return TweenAnimationBuilder<double>(
          tween: Tween<double>(end: huecoInferior),
          duration: reducir ? Duration.zero : const Duration(milliseconds: 300),
          curve: Curves.easeOutCubic,
          builder: (context, hueco, _) {
            final area = Rect.fromLTWH(
              0,
              0,
              tamano.width,
              max(0.0, tamano.height - hueco),
            );
            return ValueListenableBuilder<IdentidadPaleta>(
              valueListenable: identidadEquipadaNotifier,
              builder: (context, id, _) => _cuerpo(context, id, area),
            );
          },
        );
      },
    );
  }

  Widget _cuerpo(BuildContext context, IdentidadPaleta id, Rect area) {
    return Stack(
      fit: StackFit.expand,
      clipBehavior: Clip.hardEdge,
      children: [
        // El mundo, a pantalla completa; el suelo, dentro del área.
        ValueListenableBuilder<Map<String, String>>(
          valueListenable: casaEquipadaNotifier,
          builder: (context, casa, _) => MundoCasa(
            momento: momentoDeFondo(fondoProbando ?? casa[sitioFondo]),
            sueloY: area.height * lineaSuelo,
          ),
        ),
        // Lo que hay en cada sitio, detrás de Nori.
        for (final sitio in zona.sitios)
          if (capas[sitio.id] != null) _capa(sitio, area, capas[sitio.id]!),
        Positioned.fromRect(
          rect: Rect.fromLTRB(
            area.left + cajaNori.left * area.width,
            area.top + cajaNori.top * area.height,
            area.left + cajaNori.right * area.width,
            area.top + cajaNori.bottom * area.height,
          ),
          child: SizedBox.expand(
            key: const ValueKey('escena_nori'),
            child: Align(alignment: Alignment.bottomCenter, child: nori),
          ),
        ),
        // La nieve, encima de cualquier fondo.
        ValueListenableBuilder<ManifiestoArte>(
          valueListenable: manifiestoArteNotifier,
          builder: (context, manifiesto, _) {
            if (!manifiesto.nieveActiva(DateTime.now())) {
              return const SizedBox.shrink();
            }
            return IgnorePointer(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  CustomPaint(
                    key: const ValueKey('escena_nieve_quieta'),
                    painter: _NieveSuelo(
                      forma: id.forma,
                      tokens: id.tokens,
                      sueloY: area.height * lineaSuelo,
                    ),
                    size: Size.infinite,
                  ),
                  KeyedSubtree(
                    key: const ValueKey('escena_nieve_copos'),
                    child: CoposCayendo(forma: id.forma, tokens: id.tokens),
                  ),
                ],
              ),
            );
          },
        ),
        if (marcarSitios)
          for (final sitio in zona.sitios)
            if (sitio.marcable) _marca(context, id, sitio, area),
        if (sitioProbando != null) _probando(context, id, area),
      ],
    );
  }

  Widget _capa(SitioZona sitio, Rect area, Widget hijo) {
    final caja = cajaEn(sitio, area);
    final contenido = IgnorePointer(
      child: SizedBox.expand(
        key: ValueKey('capa_${sitio.id}'),
        child: caja == null
            ? hijo
            : Align(
                alignment: sitio.apoyo == ApoyoSitio.abajo
                    ? Alignment.bottomCenter
                    : Alignment.topCenter,
                child: hijo,
              ),
      ),
    );
    return caja == null
        ? Positioned.fill(child: contenido)
        : Positioned.fromRect(rect: caja, child: contenido);
  }

  /// La caja táctil de un sitio: la suya, ampliada hasta [lado] por cada
  /// eje y sin salirse de la pantalla.
  Rect _cajaTactil(SitioZona sitio, Rect area, Size pantalla) {
    final base = cajaEn(sitio, area) ?? area;
    final ancho = max(base.width, lado);
    final alto = max(base.height, lado);
    final izq = (base.center.dx - ancho / 2)
        .clamp(0.0, max(0.0, pantalla.width - ancho))
        .toDouble();
    final arr = (base.center.dy - alto / 2)
        .clamp(0.0, max(0.0, pantalla.height - alto))
        .toDouble();
    return Rect.fromLTWH(izq, arr, ancho, alto);
  }

  Widget _marca(
    BuildContext context,
    IdentidadPaleta id,
    SitioZona sitio,
    Rect area,
  ) {
    final pantalla = MediaQuery.sizeOf(context);
    final rect = _cajaTactil(
      sitio,
      area,
      Size(max(pantalla.width, area.width), max(pantalla.height, area.height)),
    );
    final nombre = nombreSitioCasa(
      NordayCoreLocalizations.of(context)!,
      sitio.id,
    );
    final elegido = sitioElegido == sitio.id;
    final esFondo = sitio.caja == null;
    final estilo = Theme.of(context).textTheme.labelMedium;
    return Positioned.fromRect(
      rect: rect,
      child: Semantics(
        container: true,
        button: true,
        enabled: alTocarSitio != null,
        selected: elegido,
        label: nombre,
        onTap: alTocarSitio == null ? null : () => alTocarSitio!(sitio.id),
        child: ExcludeSemantics(
          child: GestureDetector(
            key: ValueKey('marca_${sitio.id}'),
            behavior: HitTestBehavior.opaque,
            onTap: alTocarSitio == null ? null : () => alTocarSitio!(sitio.id),
            child: CustomPaint(
              painter: _Contorno(
                color: elegido ? id.tokens.primary : id.tokens.text,
                continuo: elegido,
                radio: esFondo ? 0 : id.radioSecundario.clamp(0.0, 16.0),
              ),
              child: Align(
                alignment: Alignment.topLeft,
                child: Padding(
                  padding: EdgeInsets.fromLTRB(
                    8,
                    8 + (esFondo ? MediaQuery.paddingOf(context).top : 0),
                    8,
                    0,
                  ),
                  child: _Etiqueta(
                    texto: nombre,
                    fondo: id.tokens.bg.withValues(alpha: 0.8),
                    color: elegido ? id.tokens.primary : id.tokens.text,
                    estilo: estilo,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _probando(BuildContext context, IdentidadPaleta id, Rect area) {
    final sitio = zona.sitio(sitioProbando!);
    if (sitio == null) return const SizedBox.shrink();
    final caja = cajaEn(sitio, area) ?? area;
    final texto = NordayCoreLocalizations.of(context)!.casaProbando;
    final arriba = sitio.caja == null ? MediaQuery.paddingOf(context).top : 0.0;
    return Positioned.fromRect(
      rect: caja,
      child: IgnorePointer(
        child: Align(
          alignment: Alignment.topRight,
          child: Padding(
            padding: EdgeInsets.fromLTRB(8, 8 + arriba, 8, 0),
            child: Semantics(
              label: texto,
              child: ExcludeSemantics(
                child: Container(
                  key: const ValueKey('escena_probando'),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: id.tokens.primary,
                    borderRadius: BorderRadius.circular(
                      id.radioSecundario.clamp(0.0, 12.0),
                    ),
                  ),
                  child: Text(
                    texto,
                    style: Theme.of(
                      context,
                    ).textTheme.labelMedium?.copyWith(color: id.tokens.tinta),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// El nombre de un sitio de la casa, traducido. Un sitio nuevo añade aquí su
/// clave; hasta entonces se ve su id, nunca vacío.
@Deprecated('Sin montar desde T-111c; se borra en la limpieza del cuarto')
String nombreSitioCasa(NordayCoreLocalizations l, String id) {
  switch (id) {
    case 'Fondo':
      return l.casaSitioFondo;
    case 'Suelo':
      return l.casaSitioSuelo;
    case 'Izquierda':
      return l.casaSitioIzquierda;
    case 'Derecha':
      return l.casaSitioDerecha;
    case 'Arriba':
      return l.casaSitioArriba;
    default:
      return id;
  }
}

class _Etiqueta extends StatelessWidget {
  final String texto;
  final Color fondo;
  final Color color;
  final TextStyle? estilo;

  const _Etiqueta({
    required this.texto,
    required this.fondo,
    required this.color,
    required this.estilo,
  });

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: fondo,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        child: Text(texto, style: estilo?.copyWith(color: color)),
      ),
    );
  }
}

/// El contorno de un sitio: de puntos, o continuo si está elegido.
class _Contorno extends CustomPainter {
  final Color color;
  final bool continuo;
  final double radio;

  const _Contorno({
    required this.color,
    required this.continuo,
    required this.radio,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final rect = (Offset.zero & size).deflate(2);
    if (rect.width <= 0 || rect.height <= 0) return;
    final camino = Path()
      ..addRRect(RRect.fromRectAndRadius(rect, Radius.circular(radio)));
    final pintura = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = continuo ? 2.5 : 1.5
      ..strokeCap = StrokeCap.round
      ..color = color.withValues(alpha: continuo ? 1.0 : 0.7);
    if (continuo) {
      canvas.drawPath(camino, pintura);
      return;
    }
    for (final m in camino.computeMetrics()) {
      for (var d = 0.0; d < m.length; d += 8) {
        final p = m.getTangentForOffset(d)!.position;
        canvas.drawCircle(p, 1.1, pintura..style = PaintingStyle.fill);
      }
    }
  }

  @override
  bool shouldRepaint(_Contorno old) =>
      old.color != color || old.continuo != continuo || old.radio != radio;
}

/// La nieve quieta sobre el suelo, con el estilo de cada forma: en
/// Profundidad, sobre la isla; en Neotokyo+, con el filo del neón; en Dulce, a
/// lápiz.
class _NieveSuelo extends CustomPainter {
  final FormaIdentidad forma;
  final TokensContextuales tokens;
  final double sueloY;

  const _NieveSuelo({
    required this.forma,
    required this.tokens,
    required this.sueloY,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final glass = forma == FormaIdentidad.glass;
    final izq = glass ? size.width * 0.19 : 0.0;
    final der = glass ? size.width * 0.81 : size.width;
    final grosor = max(4.0, size.height * 0.022);
    final ancho = der - izq;
    const montones = 14;
    final manto = Path()..moveTo(izq, sueloY + grosor * 0.4);
    for (var i = 0; i < montones; i++) {
      final x0 = izq + ancho * i / montones;
      final x1 = izq + ancho * (i + 1) / montones;
      manto.quadraticBezierTo(
        (x0 + x1) / 2,
        sueloY - grosor * (i.isEven ? 0.5 : 0.1),
        x1,
        sueloY + grosor * 0.2,
      );
    }
    for (var i = montones; i > 0; i--) {
      final x0 = izq + ancho * i / montones;
      final x1 = izq + ancho * (i - 1) / montones;
      manto.quadraticBezierTo(
        (x0 + x1) / 2,
        sueloY + grosor * (i.isEven ? 1.5 : 1.0),
        x1,
        sueloY + grosor * 0.6,
      );
    }
    manto.close();
    canvas.drawPath(
      manto,
      Paint()..color = Colors.white.withValues(alpha: 0.92),
    );
    switch (forma) {
      case FormaIdentidad.glass:
        break;
      case FormaIdentidad.chamfer:
        canvas.drawPath(
          manto,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1
            ..color = tokens.primary.withValues(alpha: 0.6),
        );
      case FormaIdentidad.pill:
        final semilla = semillaDe(size);
        pintarTrazoLapiz(
          canvas,
          caminoTembloroso(manto, semilla: semilla),
          color: tokens.primary,
          grosor: 1.1,
          semilla: semilla + 3,
        );
    }
  }

  @override
  bool shouldRepaint(_NieveSuelo old) =>
      old.forma != forma || old.sueloY != sueloY || old.tokens != tokens;
}
