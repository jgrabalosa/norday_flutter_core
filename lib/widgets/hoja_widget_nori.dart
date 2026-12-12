import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../l10n/norday_core_localizations.dart';
import '../l10n/textos_app.dart';
import '../services/analytics_service.dart';
import '../services/widget_nori.dart';
import '../theme/app_theme.dart';
import '../theme/identidad_paleta.dart';
import '../theme/identidades_paleta.dart';
import '../theme/mascota_refresh.dart';
import '../theme/progreso_dia.dart';
import 'nori_vestida.dart';
import 'superficie_identidad.dart';

/// Cómo se cerró la hoja que ofrece el widget de Nori.
enum ResultadoHojaWidget {
  /// Pulsó «Añadir a la pantalla de inicio» y el sistema recibió la petición.
  anadir,

  /// Pulsó «Ahora no».
  ahoraNo,

  /// Cerró sin decidir: deslizar, tocar fuera, atrás o «Entendido».
  cerrada,
}

/// La hoja inferior que ofrece el widget de Nori para la pantalla de inicio.
///
/// Si la app pasó `receptoresPorTamano` a [WidgetNori.iniciar], enseña los tres
/// tamaños en una lista (pequeño 2×1, mediano 2×2 y grande 4×2) y ancla el que
/// se elija; si no, un solo dibujo y el primer receptor, como siempre.
///
/// Dónde y cuándo se ofrece lo decide la app; [origen] (`menu`, `cierre_dia`,
/// `semana`...) solo viaja a los eventos de analítica. Motor: no conoce
/// hábitos, solo la cuenta del día de [progresoDiaNotifier] y la lista de
/// [ProgresoDia.habitos]. La línea del grande la puede poner la app con
/// `TextosApp.widgetGrande`.
class HojaWidgetNori {
  HojaWidgetNori._();

  static Future<ResultadoHojaWidget> mostrar(
    BuildContext context, {
    required String origen,
    bool conAhoraNo = false,
  }) async {
    final puede = await WidgetNori.puedeAnclar();
    if (!context.mounted) return ResultadoHojaWidget.cerrada;
    final t = tokens(context);
    AnalyticsCore.widgetOfrecido(origen);
    final r = await showModalBottomSheet<ResultadoHojaWidget>(
      context: context,
      isScrollControlled: true,
      backgroundColor: t.surface,
      builder: (_) => _ContenidoHoja(
        origen: origen,
        conAhoraNo: conAhoraNo,
        puedeAnclar: puede,
      ),
    );
    return r ?? ResultadoHojaWidget.cerrada;
  }
}

/// Lo que mide cada widget en casillas de la pantalla de inicio.
String _medida(TamanoWidgetNori t) => switch (t) {
  TamanoWidgetNori.pequeno => '2×1',
  TamanoWidgetNori.mediano => '2×2',
  TamanoWidgetNori.grande => '4×2',
};

/// El tamaño de cada dibujo a escala 1: proporcional al widget real.
Size _tamanoBase(TamanoWidgetNori t) => switch (t) {
  TamanoWidgetNori.pequeno => const Size(110, 40),
  TamanoWidgetNori.mediano => const Size(110, 110),
  TamanoWidgetNori.grande => const Size(250, 110),
};

class _ContenidoHoja extends StatefulWidget {
  final String origen;
  final bool conAhoraNo;
  final bool puedeAnclar;

  const _ContenidoHoja({
    required this.origen,
    required this.conAhoraNo,
    required this.puedeAnclar,
  });

  @override
  State<_ContenidoHoja> createState() => _ContenidoHojaState();
}

class _ContenidoHojaState extends State<_ContenidoHoja> {
  late bool _mostrarPasos = !widget.puedeAnclar;
  bool _ocupado = false;

  /// Los tamaños que ofrece la app; vacío: un solo dibujo, como siempre.
  final List<TamanoWidgetNori> _tamanos = WidgetNori.tamanosDisponibles;

  /// El elegido al abrir: el grande (el que se toca desde fuera de la app);
  /// si la app no lo ofrece, el mediano (el de siempre); si no, el primero.
  late TamanoWidgetNori? _elegido = _tamanos.isEmpty
      ? null
      : (_tamanos.contains(TamanoWidgetNori.grande)
            ? TamanoWidgetNori.grande
            : _tamanos.contains(TamanoWidgetNori.mediano)
            ? TamanoWidgetNori.mediano
            : _tamanos.first);

  Future<void> _anadir() async {
    if (_ocupado) return;
    setState(() => _ocupado = true);
    AnalyticsCore.widgetAnadirPulsado(widget.origen, tamano: _elegido?.name);
    final ok = await WidgetNori.anclar(tamano: _elegido);
    if (!mounted) return;
    if (ok) {
      Navigator.pop(context, ResultadoHojaWidget.anadir);
    } else {
      setState(() {
        _ocupado = false;
        _mostrarPasos = true;
      });
    }
  }

  void _ahoraNo() {
    AnalyticsCore.widgetAhoraNo(widget.origen);
    Navigator.pop(context, ResultadoHojaWidget.ahoraNo);
  }

  @override
  Widget build(BuildContext context) {
    final t = tokens(context);
    final l = NordayCoreLocalizations.of(context)!;
    final texto = Theme.of(context).textTheme;
    final conLista = _tamanos.isNotEmpty;
    final elegido = _elegido;

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg,
          AppSpacing.lg,
          AppSpacing.lg,
          AppSpacing.md,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (!conLista) ...[
              Center(
                child: _DibujoWidget(
                  tamano: TamanoWidgetNori.mediano,
                  escala: 1,
                  conCifra: true,
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
            ],
            Text(
              l.hojaWidgetTitulo,
              textAlign: TextAlign.center,
              style: texto.headlineSmall?.copyWith(color: t.text),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              conLista ? l.hojaWidgetSubtitulo : l.hojaWidgetTexto,
              textAlign: TextAlign.center,
              style: TextStyle(color: t.textMuted),
            ),
            const SizedBox(height: AppSpacing.lg),
            if (conLista) ...[
              for (final tam in _tamanos)
                Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.ms),
                  child: _OpcionTamano(
                    key: ValueKey('opcion_widget_${tam.name}'),
                    tamano: tam,
                    elegido: tam == elegido,
                    onTap: () => setState(() => _elegido = tam),
                  ),
                ),
              const SizedBox(height: AppSpacing.ms),
            ],
            if (_mostrarPasos) ...[
              _Paso(numero: 1, texto: l.hojaWidgetPaso1),
              const SizedBox(height: AppSpacing.ms),
              _Paso(numero: 2, texto: l.hojaWidgetPaso2),
              const SizedBox(height: AppSpacing.ms),
              _Paso(
                numero: 3,
                texto: elegido == null
                    ? l.hojaWidgetPaso3
                    : l.hojaWidgetPaso3Tamano(_medida(elegido)),
              ),
              const SizedBox(height: AppSpacing.lg),
              FilledButton(
                onPressed: () =>
                    Navigator.pop(context, ResultadoHojaWidget.cerrada),
                child: Text(l.hojaWidgetEntendido),
              ),
            ] else
              FilledButton(
                onPressed: _ocupado ? null : _anadir,
                child: Text(l.hojaWidgetAnadirInicio),
              ),
            if (widget.conAhoraNo) ...[
              const SizedBox(height: AppSpacing.sm),
              TextButton(
                onPressed: _ahoraNo,
                style: TextButton.styleFrom(foregroundColor: t.textMuted),
                child: Text(l.hojaWidgetAhoraNo),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Una opción de la lista: un radio accesible con su dibujo a escala, el nombre,
/// la medida y una línea. Toda la tarjeta se toca.
class _OpcionTamano extends StatelessWidget {
  final TamanoWidgetNori tamano;
  final bool elegido;
  final VoidCallback onTap;

  const _OpcionTamano({
    super.key,
    required this.tamano,
    required this.elegido,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final t = tokens(context);
    final id = identidad(context);
    final l = NordayCoreLocalizations.of(context)!;
    final texto = Theme.of(context).textTheme;

    final nombre = switch (tamano) {
      TamanoWidgetNori.pequeno => l.hojaWidgetTamanoPequeno,
      TamanoWidgetNori.mediano => l.hojaWidgetTamanoMediano,
      TamanoWidgetNori.grande => l.hojaWidgetTamanoGrande,
    };
    final linea = switch (tamano) {
      TamanoWidgetNori.pequeno => l.hojaWidgetLineaPequeno,
      TamanoWidgetNori.mediano => l.hojaWidgetLineaMediano,
      TamanoWidgetNori.grande => TextosApp.widgetGrandeDe(context),
    };
    final titulo = l.hojaWidgetNombreTamano(nombre, _medida(tamano));
    final etiqueta = tamano == TamanoWidgetNori.grande
        ? l.hojaWidgetMarcaDesdeAqui
        : null;

    final apilado = MediaQuery.textScalerOf(context).scale(10) / 10 >= 1.3;

    // La elegida: filo y radio en `primary` (con el resplandor de Neotokyo+,
    // que sólo da la superficie sin filo propio). Las otras, el filo apagado.
    final apagado = BorderSide(color: t.textMuted.withValues(alpha: 0.3));
    final BorderSide? filo = elegido
        ? (id.forma == FormaIdentidad.chamfer
              ? null
              : BorderSide(color: t.primary, width: 2))
        : apagado;

    final radio = _Radio(elegido: elegido);
    final textos = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.xs,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(titulo, style: texto.titleSmall?.copyWith(color: t.text)),
            if (etiqueta != null) _Etiqueta(texto: etiqueta),
          ],
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(linea, style: texto.bodySmall?.copyWith(color: t.textMuted)),
      ],
    );

    return Semantics(
      container: true,
      inMutuallyExclusiveGroup: true,
      checked: elegido,
      button: true,
      excludeSemantics: true,
      label: [titulo, ?etiqueta, linea].join('. '),
      onTap: onTap,
      child: SuperficieIdentidad(
        onTap: onTap,
        filo: filo,
        filoNeon: FiloNeon.encendido,
        relleno: const EdgeInsets.all(AppSpacing.ms),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: LayoutBuilder(
            builder: (context, c) {
              // A escala común para las tres: junto al texto, 0,6; encima, la
              // que deje al grande caber en el ancho.
              final ancho = c.maxWidth - 20 - AppSpacing.ms;
              final junto = !apilado && ancho >= 260;
              final escala = junto
                  ? 0.6
                  : math.min(0.8, math.max(0.1, ancho / 250));
              final dibujo = _DibujoWidget(tamano: tamano, escala: escala);
              if (junto) {
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    radio,
                    const SizedBox(width: AppSpacing.ms),
                    Expanded(child: textos),
                    const SizedBox(width: AppSpacing.ms),
                    dibujo,
                  ],
                );
              }
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  radio,
                  const SizedBox(width: AppSpacing.ms),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        dibujo,
                        const SizedBox(height: AppSpacing.sm),
                        textos,
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

/// El círculo del radio: aro en `primary` y, si está elegido, el punto dentro.
class _Radio extends StatelessWidget {
  final bool elegido;

  const _Radio({required this.elegido});

  @override
  Widget build(BuildContext context) {
    final t = tokens(context);
    return ExcludeSemantics(
      child: Container(
        width: 20,
        height: 20,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(
            color: elegido ? t.primary : t.textMuted,
            width: 2,
          ),
        ),
        child: elegido
            ? Container(
                width: 10,
                height: 10,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: t.primary,
                ),
              )
            : null,
      ),
    );
  }
}

/// La etiqueta «Marca desde aquí»: la insignia que la identidad da a «Nuevo».
class _Etiqueta extends StatelessWidget {
  final String texto;

  const _Etiqueta({required this.texto});

  @override
  Widget build(BuildContext context) {
    final id = identidad(context);
    return DecoratedBox(
      decoration: ShapeDecoration(
        color: id.insigniaNuevoFondo,
        shape: formaIdentidad(id, radio: id.radioSecundario),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.sm,
          vertical: AppSpacing.xs,
        ),
        child: Text(
          texto,
          style: Theme.of(
            context,
          ).textTheme.labelSmall?.copyWith(color: id.insigniaNuevoTexto),
        ),
      ),
    );
  }
}

/// Un dibujo del widget a escala. En Flutter, porque el nativo no se puede
/// pintar aquí: el fondo es el cuarto compuesto que el servicio guarda para el
/// widget (o `surface2`), Nori lleva su ropa de verdad y las cifras y los
/// hábitos son los de [progresoDiaNotifier]. Es una ilustración: sin
/// semántica, y su texto no crece con la letra del sistema.
class _DibujoWidget extends StatelessWidget {
  final TamanoWidgetNori tamano;

  /// Respecto a 110×40, 110×110 y 250×110.
  final double escala;

  /// Si el mediano lleva la cifra («1 de 3») debajo del anillo: el dibujo
  /// único de la hoja sin lista.
  final bool conCifra;

  const _DibujoWidget({
    required this.tamano,
    required this.escala,
    this.conCifra = false,
  });

  @override
  Widget build(BuildContext context) {
    final t = tokens(context);
    final id = identidad(context);
    final base = _tamanoBase(tamano);
    final ancho = base.width * escala;
    final alto = base.height * escala;
    final ruta = WidgetNori.rutaCuartoCompuesto;
    final fondo = ColoredBox(color: t.surface2);

    return ExcludeSemantics(
      child: MediaQuery.withNoTextScaling(
        child: SizedBox(
          width: ancho,
          height: alto,
          child: DecoratedBox(
            decoration: ShapeDecoration(
              color: t.surface2,
              shape: formaIdentidad(
                id,
                radio: 12 * escala + 4,
                lado: BorderSide(color: t.textMuted.withValues(alpha: 0.3)),
              ),
            ),
            child: ClipPath(
              clipper: ShapeBorderClipper(
                shape: formaIdentidad(id, radio: 12 * escala + 4),
              ),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  if (ruta != null)
                    Image.file(
                      File(ruta),
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => fondo,
                    ),
                  Padding(
                    padding: EdgeInsets.all(math.max(0.0, 6 * escala)),
                    child: ValueListenableBuilder<ProgresoDia>(
                      valueListenable: progresoDiaNotifier,
                      builder: (context, p, _) =>
                          _contenido(context, t, p, alto - 12 * escala),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _nori(double lado) => ValueListenableBuilder<String?>(
    valueListenable: faseMascotaNotifier,
    builder: (context, fase, _) => NoriVestida(
      fase: fase ?? 'CRIA',
      estado: 'feliz',
      tamano: math.max(0.0, lado),
    ),
  );

  Widget _contenido(
    BuildContext context,
    TokensContextuales t,
    ProgresoDia p,
    double altoUtil,
  ) {
    final l = NordayCoreLocalizations.of(context)!;
    final estilo = Theme.of(context).textTheme.labelSmall?.copyWith(
      color: t.text,
      fontWeight: FontWeight.w700,
    );
    switch (tamano) {
      case TamanoWidgetNori.pequeno:
        return Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _nori(altoUtil),
            const SizedBox(width: 4),
            Flexible(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  l.widgetNoriProgresoCorto('${p.hechos}', '${p.total}'),
                  style: estilo,
                ),
              ),
            ),
          ],
        );
      case TamanoWidgetNori.mediano:
        // Con la cifra debajo («1 de 3») se reserva su renglón.
        final lado = math.max(0.0, conCifra ? altoUtil - 24 : altoUtil);
        final anillo = SizedBox(
          width: lado,
          height: lado,
          child: CustomPaint(
            painter: _AnilloPainter(
              avance: p.avance,
              pista: t.textMuted.withValues(alpha: 0.35),
              color: t.primary,
              grosor: math.max(2.0, 5 * escala),
            ),
            child: Center(child: _nori(lado * 0.66)),
          ),
        );
        if (!conCifra) return Center(child: anillo);
        return Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            anillo,
            const SizedBox(height: 2),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                l.widgetNoriProgresoCorto('${p.hechos}', '${p.total}'),
                style: estilo,
              ),
            ),
          ],
        );
      case TamanoWidgetNori.grande:
        final filas = p.habitos.take(3).toList();
        return Row(
          children: [
            _nori(altoUtil),
            const SizedBox(width: 4),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (var i = 0; i < 3; i++)
                    _fila(t, i < filas.length ? filas[i] : null, estilo),
                ],
              ),
            ),
          ],
        );
    }
  }

  Widget _fila(TokensContextuales t, HabitoDelDia? h, TextStyle? estilo) {
    const aro = 10.0;
    if (h == null) {
      return Row(
        children: [
          Container(
            width: aro,
            height: aro,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: t.textMuted.withValues(alpha: 0.25),
            ),
          ),
          const SizedBox(width: 4),
          Expanded(
            child: Container(
              height: 4,
              decoration: BoxDecoration(
                color: t.textMuted.withValues(alpha: 0.25),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
        ],
      );
    }
    return Row(
      children: [
        h.hecho
            ? Icon(LucideIcons.circleCheck, size: aro, color: t.success)
            : Container(
                width: aro,
                height: aro,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: t.textMuted, width: 1.5),
                ),
              ),
        const SizedBox(width: 4),
        Expanded(
          child: Text(
            h.nombre,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: estilo?.copyWith(
              fontWeight: FontWeight.w400,
              decoration: h.hecho ? TextDecoration.lineThrough : null,
              color: h.hecho ? t.textMuted : t.text,
            ),
          ),
        ),
      ],
    );
  }
}

/// El anillo del día del widget mediano: la pista y el avance en arco.
class _AnilloPainter extends CustomPainter {
  final double avance;
  final Color pista;
  final Color color;
  final double grosor;

  const _AnilloPainter({
    required this.avance,
    required this.pista,
    required this.color,
    required this.grosor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final lado = math.max(0.0, math.min(size.width, size.height) - grosor);
    final rect = Rect.fromCenter(
      center: size.center(Offset.zero),
      width: lado,
      height: lado,
    );
    final trazo = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = grosor
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(rect, 0, math.pi * 2, false, trazo..color = pista);
    if (avance > 0) {
      canvas.drawArc(
        rect,
        -math.pi / 2,
        math.pi * 2 * avance.clamp(0.0, 1.0),
        false,
        trazo..color = color,
      );
    }
  }

  @override
  bool shouldRepaint(_AnilloPainter o) =>
      o.avance != avance ||
      o.pista != pista ||
      o.color != color ||
      o.grosor != grosor;
}

class _Paso extends StatelessWidget {
  final int numero;
  final String texto;

  const _Paso({required this.numero, required this.texto});

  @override
  Widget build(BuildContext context) {
    final t = tokens(context);
    return Row(
      children: [
        CircleAvatar(
          radius: 14,
          backgroundColor: t.primary,
          child: Text(
            '$numero',
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(texto, style: TextStyle(color: t.text)),
        ),
      ],
    );
  }
}
