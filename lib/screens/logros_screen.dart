import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show ScrollCacheExtent;
import 'package:intl/intl.dart';
import '../l10n/norday_core_localizations.dart';
import '../l10n/catalogos_core.dart';
import '../l10n/mensajes_error.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../models/logros_progreso.dart';
import '../services/fuente_logros.dart';
import '../theme/app_theme.dart';
import '../theme/colores_app.dart';
import '../theme/identidad_paleta.dart';
import '../theme/identidades_paleta.dart';
import '../theme/mascota_refresh.dart';
import '../widgets/barra_progreso.dart';
import '../widgets/fondo_identidad.dart';
import '../widgets/medalla_logro.dart';
import '../widgets/nori_logro.dart';
import '../widgets/nori_vestida.dart';
import '../widgets/objeto/pastilla_saldo.dart';
import '../widgets/skeleton.dart';
import '../widgets/superficie_identidad.dart';
import '../widgets/titulo_con_firma.dart';

class LogrosScreen extends StatefulWidget {
  final int usuarioId;

  /// De dónde salen los datos; se sustituye en los tests.
  final FuenteLogros fuente;

  /// El reloj, para los tests.
  final DateTime Function()? ahora;

  /// El código de un logro: la pantalla se abre desplazada hasta él y lo resalta
  /// un momento. Si no está conseguido, va a su serie o a «Por conseguir». Con
  /// un código que no está, se abre arriba, como siempre.
  final String? irA;

  const LogrosScreen({
    super.key,
    required this.usuarioId,
    this.fuente = FuenteLogros.api,
    this.ahora,
    this.irA,
  });

  @override
  State<LogrosScreen> createState() => _LogrosScreenState();
}

class _LogrosScreenState extends State<LogrosScreen> {
  bool _loading = true;
  int _saldo = 0;
  List<dynamic> _catalogo = [];
  List<dynamic> _conseguidos = [];
  Set<int> _idsConseguidos = {};
  List<ProgresoSerie>? _progreso;
  bool _antesDesplegado = false;

  /// La fila de [LogrosScreen.irA].
  final GlobalKey _claveDestino = GlobalKey();

  /// Mismo criterio que la tienda: Lucide, no emoji. Los emoji los pinta la
  /// fuente del sistema y cambian de dibujo, color y peso entre plataformas,
  /// así que no se alinean con el resto de la iconografía ni con la identidad
  /// equipada.
  static const iconosCategoria = {
    'Inicio': LucideIcons.sprout,
    'Constancia': LucideIcons.flame,
    'Volumen': LucideIcons.chartColumn,
    'Variedad': LucideIcons.palette,
    'Exploración': LucideIcons.compass,
    'Memoria': LucideIcons.brain,
  };

  /// El catálogo lo manda el backend y puede crecer sin que la app se entere.
  static const iconoCategoriaDesconocida = LucideIcons.star;

  @override
  void initState() {
    super.initState();
    _cargarDatos();
  }

  Future<void> _cargarDatos() async {
    try {
      final f = widget.fuente;
      final id = widget.usuarioId;
      final r = await Future.wait<Object?>([
        f.saldo(id),
        f.catalogo(id),
        f.conseguidos(id),
        f.progreso(id),
      ]);
      final saldo = r[0] as int;
      final catalogo = r[1] as List<dynamic>;
      final conseguidos = r[2] as List<dynamic>;
      final progreso = r[3] as List<ProgresoSerie>?;

      final ids = conseguidos
          .map<int>((ul) => ul['logro']['logroId'] as int)
          .toSet();

      if (!mounted) return;
      setState(() {
        _saldo = saldo;
        _catalogo = catalogo;
        _conseguidos = conseguidos;
        _idsConseguidos = ids;
        _progreso = progreso;
        _antesDesplegado = _antesDesplegado || _destinoPlegado();
        _loading = false;
      });
      if (!_irAHecho) _irAlDestino();
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
      });
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(MensajesError.de(context, e))));
    }
  }

  bool _irAHecho = false;

  bool get _destinoConseguido =>
      _conseguidos.any((c) => c['logro']['codigo'] == widget.irA);

  /// La serie del logro al que se va, si aún no lo tiene.
  String? get _serieDelDestino {
    if (widget.irA == null || _destinoConseguido) return null;
    for (final logro in _catalogo) {
      if (logro['codigo'] == widget.irA) return logro['serie'] as String?;
    }
    return null;
  }

  /// El destino está en «Antes», que puede salir plegado.
  bool _destinoPlegado() {
    if (widget.irA == null) return false;
    final ahora = (widget.ahora ?? DateTime.now)();
    return agruparConseguidos(
      _conseguidos,
      ahora,
    ).antes.any((c) => c['logro']['codigo'] == widget.irA);
  }

  /// Baja hasta la fila, con lo de arriba ya pintado.
  void _irAlDestino() {
    if (widget.irA == null) return;
    _irAHecho = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final fila = _claveDestino.currentContext;
      if (!mounted || fila == null) return;
      final quieta = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
      unawaited(
        Scrollable.ensureVisible(
          fila,
          alignment: 0.3,
          duration: quieta ? Duration.zero : AppMovimiento.medio,
          curve: AppMovimiento.curva,
        ),
      );
    });
  }

  /// [fila], resaltada si es la del logro al que se va.
  Widget _siEsDestino(String? codigo, Widget fila) =>
      codigo == null || codigo != widget.irA
      ? fila
      : _Destino(key: _claveDestino, child: fila);

  @override
  Widget build(BuildContext context) {
    final t = tokens(context);
    final l = NordayCoreLocalizations.of(context)!;
    final id = identidad(context);

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: Text(l.logrosTitulo),
        actions: [
          if (!_loading)
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: Center(child: PastillaSaldo(saldo: _saldo)),
            ),
        ],
      ),
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Nivel 2: esta pantalla se abre ENCIMA del shell, así que tiene
          // cielo pero no constelación —la monta el shell—. El cielo tenue
          // dice «sigues dentro» sin fingir un progreso que aquí no se
          // muestra.
          const Positioned.fill(child: FondoIdentidad.habitacion()),
          SafeArea(
            child: _loading
                ? _skeletonLogros()
                : RefreshIndicator(
                    onRefresh: _cargarDatos,
                    child: ListView(
                      padding: const EdgeInsets.all(16),
                      physics: const AlwaysScrollableScrollPhysics(),
                      // Con destino, todas las filas montadas: a una que no lo
                      // está no se puede ir.
                      scrollCacheExtent: widget.irA == null
                          ? null
                          : const ScrollCacheExtent.pixels(100000),
                      children: _contenido(l, id, t),
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  List<Widget> _contenido(
    NordayCoreLocalizations l,
    IdentidadPaleta id,
    TokensContextuales t,
  ) {
    final estilos = Theme.of(context).textTheme;
    final ahora = (widget.ahora ?? DateTime.now)();
    final grupos = agruparConseguidos(_conseguidos, ahora);
    final hayReciente = grupos.semana.isNotEmpty || grupos.mes.isNotEmpty;
    final plegarAntes = hayReciente && !_antesDesplegado;

    Widget seccion(String texto) => Padding(
      padding: const EdgeInsets.only(top: AppSpacing.md, bottom: AppSpacing.sm),
      child: TituloConFirma(
        titulo: Text(
          texto,
          style: estiloTituloFirma(
            context,
            estilos.titleSmall?.copyWith(color: t.textMuted),
          ),
        ),
      ),
    );

    Widget grupo(String titulo, List<dynamic> filas) => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.md),
          child: TituloConFirma(
            titulo: Text(
              titulo,
              style: estiloTituloFirma(
                context,
                estilos.labelLarge?.copyWith(color: t.textMuted),
              ),
            ),
          ),
        ),
        for (final c in filas)
          _siEsDestino(
            '${c['logro']['codigo']}',
            _filaConseguida(l, id, t, c, ahora),
          ),
      ],
    );

    // Las series que se conocen; una desconocida no sale.
    final series = [
      for (final p in _progreso ?? const <ProgresoSerie>[])
        if (_nombreDe(l, p) != null) p,
    ];
    // Fuera de «Por conseguir» solo los de una serie que sale en «Tus series»:
    // los de una serie desconocida (un backend más nuevo que la app) se quedan
    // aquí, para que no desaparezcan de la pantalla.
    final seriesEnPantalla = {for (final p in series) p.serie};
    final porConseguir = _catalogo.where((logro) {
      if (_idsConseguidos.contains(logro['logroId'])) return false;
      if (seriesEnPantalla.contains(logro['serie'])) return false;
      return true;
    }).toList();

    return [
      _cabecera(l, t),
      if (_conseguidos.isNotEmpty) ...[
        seccion(l.logrosSeccionConseguido),
        if (grupos.semana.isNotEmpty) grupo(l.logrosGrupoSemana, grupos.semana),
        if (grupos.mes.isNotEmpty) grupo(l.logrosGrupoMes, grupos.mes),
        if (grupos.antes.isNotEmpty)
          if (plegarAntes)
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: TextButton.icon(
                onPressed: () => setState(() => _antesDesplegado = true),
                icon: const Icon(LucideIcons.chevronDown, size: 16),
                label: Text(l.logrosVerAnteriores(grupos.antes.length)),
              ),
            )
          else
            grupo(l.logrosGrupoAntes, grupos.antes),
      ],
      if (series.isNotEmpty) ...[
        seccion(l.logrosSeccionSeries),
        for (final p in series)
          _siEsDestino(
            _serieDelDestino == p.serie ? widget.irA : null,
            _filaSerie(l, t, p, _nombreDe(l, p)!),
          ),
      ],
      if (porConseguir.isNotEmpty) ...[
        seccion(l.logrosSeccionPorConseguir),
        for (final logro in porConseguir)
          _siEsDestino('${logro['codigo']}', _logroCard(l, logro, t)),
      ],
    ];
  }

  /// Nori pequeña y una frase en un bocadillo.
  Widget _cabecera(NordayCoreLocalizations l, TokensContextuales t) {
    final n = _conseguidos.length;
    String frase;
    if (n == 0) {
      frase = l.logrosNoriPrimero;
    } else {
      frase = l.logrosNoriLlevas(n);
      int? minimo;
      for (final s in _progreso ?? const <ProgresoSerie>[]) {
        final f = s.siguiente?.faltan;
        if (f != null && f > 0 && (minimo == null || f < minimo)) minimo = f;
      }
      frase +=
          ' ${minimo != null ? l.logrosNoriTeFaltan(minimo) : l.logrosNoriSigue}';
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        ValueListenableBuilder<String?>(
          valueListenable: faseMascotaNotifier,
          builder: (context, fase, _) =>
              NoriVestida(fase: fase ?? 'CRIA', estado: 'feliz', tamano: 48),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: SuperficieIdentidad(
            relleno: const EdgeInsets.all(AppSpacing.ms),
            child: Text(
              frase,
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: t.text),
            ),
          ),
        ),
      ],
    );
  }

  /// La fecha: hoy, ayer, el día de la semana o «18 nov».
  String? _fecha(DateTime? fecha, DateTime ahora, NordayCoreLocalizations l) {
    if (fecha == null) return null;
    final f = fecha.toLocal();
    final locale = Localizations.localeOf(context).toString();
    final hoy = DateTime(ahora.year, ahora.month, ahora.day);
    final dia = DateTime(f.year, f.month, f.day);
    final dias = diasNaturales(f, ahora);
    if (dias == 0) return l.logrosHoy;
    if (dias == 1) return l.logrosAyer;
    final lunes = DateTime(hoy.year, hoy.month, hoy.day - (hoy.weekday - 1));
    if (!dia.isBefore(lunes) && dias > 0) {
      final texto = DateFormat.EEEE(locale).format(f);
      return texto.isEmpty
          ? texto
          : texto[0].toUpperCase() + texto.substring(1);
    }
    return DateFormat.MMMd(locale).format(f);
  }

  /// Una fila de «Conseguido».
  Widget _filaConseguida(
    NordayCoreLocalizations l,
    IdentidadPaleta id,
    TokensContextuales t,
    dynamic logroUsuario,
    DateTime ahora,
  ) {
    final logro = logroUsuario['logro'];
    final estilos = Theme.of(context).textTheme;
    final categoria = CatalogosCore.logroCategoria(context, logro['categoria']);
    final fecha = _fecha(fechaConseguido(logroUsuario), ahora, l);
    final linea = fecha == null
        ? categoria
        : categoria.isEmpty
        ? fecha
        : l.logrosFechaCategoria(fecha, categoria);

    return SuperficieIdentidad(
      margen: const EdgeInsets.only(bottom: AppSpacing.sm),
      relleno: const EdgeInsets.all(AppSpacing.ms),
      filo: BorderSide(color: t.points.withValues(alpha: 0.55), width: 1.2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // El de una serie, con su medalla, como en «Tus series».
          switch (Medalla.deCodigo(logro['medalla'] as String?)) {
            final medalla? => MedallaLogro(medalla: medalla, lado: 44),
            null => _insignia(id, t, true),
          },
          const SizedBox(width: AppSpacing.ms),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  CatalogosCore.logro(
                    context,
                    logro['codigo'],
                    logro['nombre'],
                  ),
                  style: estilos.titleMedium?.copyWith(color: t.text),
                ),
                ..._etiquetasOrigen(id, t, logro),
                const SizedBox(height: AppSpacing.xs),
                if (linea.isNotEmpty)
                  Text(
                    linea,
                    style: estilos.bodySmall?.copyWith(color: t.textMuted),
                  ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Text(
            l.logrosPuntos(logro['puntos'] as int),
            style: estilos.labelMedium?.copyWith(color: t.pointsText),
          ),
        ],
      ),
    );
  }

  /// El de aquí, traducido; si no se conoce, el que mande el servidor.
  String? _nombreDe(NordayCoreLocalizations l, ProgresoSerie p) =>
      _nombreSerie(l, p.serie) ?? p.nombre;

  /// El nombre de una serie por su código; null si no se conoce.
  String? _nombreSerie(NordayCoreLocalizations l, String codigo) =>
      switch (codigo) {
        'DIAS_HABITO' => l.logrosSerieDiasHabito,
        'REGISTROS' => l.logrosSerieRegistros,
        'HABITOS_ACTIVOS' => l.logrosSerieHabitosActivos,
        'CATEGORIAS' => l.logrosSerieCategorias,
        'RITMO' => l.logrosSerieRitmo,
        'ENFOQUE_DIAS' => l.logrosSerieEnfoqueDias,
        'ENFOQUE_SEGUIDOS' => l.logrosSerieEnfoqueSeguidos,
        'ENFOQUE_HORAS' => l.logrosSerieEnfoqueHoras,
        'ENFOQUE_SESION' => l.logrosSerieEnfoqueSesion,
        'CONO_MEMORIA' => l.logrosSerieConoMemoria,
        'CONO_ACIERTOS' => l.logrosSerieConoAciertos,
        'CONO_RACHA' => l.logrosSerieConoRacha,
        'CONO_DIAS' => l.logrosSerieConoDias,
        'CONO_PILDORAS' => l.logrosSerieConoPildoras,
        'CONO_RUTAS' => l.logrosSerieConoRutas,
        _ => null,
      };

  String _metal(NordayCoreLocalizations l, Medalla m) => switch (m) {
    Medalla.bronce => l.medallaBronce,
    Medalla.plata => l.medallaPlata,
    Medalla.oro => l.medallaOro,
    Medalla.diamante => l.medallaDiamante,
  };

  String _conMayuscula(String s) =>
      s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);

  String _articulo(NordayCoreLocalizations l, Medalla? m) => switch (m) {
    Medalla.plata => l.medallaConArticuloPlata,
    Medalla.oro => l.medallaConArticuloOro,
    Medalla.diamante => l.medallaConArticuloDiamante,
    Medalla.bronce || null => l.medallaConArticuloBronce,
  };

  /// Una fila de «Tus series»: medalla, nombre, lo que falta y la barra.
  Widget _filaSerie(
    NordayCoreLocalizations l,
    TokensContextuales t,
    ProgresoSerie p,
    String nombre,
  ) {
    final estilos = Theme.of(context).textTheme;
    final sig = p.siguiente;
    final faltan = sig?.faltan;
    final medalla = p.medalla;

    String texto;
    if (sig == null) {
      texto = l.logrosSerieCompleta;
    } else if (faltan != null) {
      texto = sig.medalla != null && sig.medalla == p.medalla
          ? l.logrosTeFaltanSiguiente(faltan)
          : l.logrosTeFaltanMedalla(faltan, _articulo(l, sig.medalla));
    } else {
      var nombreSig = sig.codigo;
      for (final logro in _catalogo) {
        if (logro is Map && logro['codigo'] == sig.codigo) {
          nombreSig = '${logro['nombre']}';
          break;
        }
      }
      texto = l.logrosSiguienteEs(
        CatalogosCore.logro(context, sig.codigo, nombreSig),
        _articulo(l, sig.medalla),
      );
    }

    return MergeSemantics(
      child: SuperficieIdentidad(
        margen: const EdgeInsets.only(bottom: AppSpacing.sm),
        relleno: const EdgeInsets.all(AppSpacing.ms),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            MedallaLogro(
              medalla: p.medalla,
              iconoSinMedalla: p.serie == 'RITMO' ? LucideIcons.activity : null,
            ),
            const SizedBox(width: AppSpacing.ms),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    p.serie == 'RITMO' ? nombre : '$nombre · ${p.valor}',
                    style: estilos.titleMedium?.copyWith(
                      color: t.text,
                      letterSpacing: 0,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    medalla == null
                        ? texto
                        : l.logrosMetalYResto(
                            _conMayuscula(_metal(l, medalla)),
                            texto,
                          ),
                    style: estilos.bodySmall?.copyWith(color: t.textMuted),
                  ),
                  if (faltan != null) ...[
                    const SizedBox(height: AppSpacing.sm),
                    Row(
                      children: [
                        Expanded(
                          child: BarraProgreso(
                            valor: sig!.escalon > 0
                                ? (p.valor / sig.escalon).clamp(0.0, 1.0)
                                : 1.0,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        MedallaLogro(medalla: sig.medalla, lado: 16),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Una fila del catálogo. Conseguido y pendiente ya no se distinguían más
  /// que por la opacidad: ahora el conseguido lleva además la insignia
  /// encendida y el filo del color de puntos, que es lo que lo convierte en
  /// algo que se ha ganado y no en una fila más de la lista.
  Widget _logroCard(
    NordayCoreLocalizations l,
    dynamic logro,
    TokensContextuales t,
  ) {
    final id = identidad(context);
    final conseguido = _idsConseguidos.contains(logro['logroId']);
    final icono =
        iconosCategoria[logro['categoria']] ?? iconoCategoriaDesconocida;

    return Opacity(
      opacity: conseguido ? 1.0 : 0.55,
      child: SuperficieIdentidad(
        margen: const EdgeInsets.only(bottom: 8),
        relleno: const EdgeInsets.all(14),
        filo: conseguido
            ? BorderSide(color: t.points.withValues(alpha: 0.55), width: 1.2)
            : null,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _insignia(id, t, conseguido),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(icono, size: 16, color: t.textMuted),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          CatalogosCore.logro(
                            context,
                            logro['codigo'],
                            logro['nombre'],
                          ),
                          style: Theme.of(
                            context,
                          ).textTheme.titleMedium?.copyWith(color: t.text),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        l.logrosPuntos(logro['puntos'] as int),
                        style: Theme.of(context).textTheme.labelMedium
                            ?.copyWith(
                              color: conseguido ? t.pointsText : t.textMuted,
                            ),
                      ),
                    ],
                  ),
                  ..._etiquetasOrigen(id, t, logro),
                  const SizedBox(height: 4),
                  Text(
                    _subtitulo(l, logro),
                    style: Theme.of(
                      context,
                    ).textTheme.bodySmall?.copyWith(color: t.textMuted),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Descripción y, debajo, categoría y/o nivel según cuáles haya.
  String _subtitulo(NordayCoreLocalizations l, dynamic logro) {
    final descripcion = CatalogosCore.logroDescripcion(
      context,
      logro['codigo'],
      logro['descripcion'],
    );
    final categoria = CatalogosCore.logroCategoria(context, logro['categoria']);
    final nivel = CatalogosCore.logroNivel(context, logro['nivel']);
    if (categoria.isNotEmpty && nivel.isNotEmpty) {
      return l.logrosSubtitulo(descripcion, categoria, nivel);
    }
    final resto = categoria.isNotEmpty ? categoria : nivel;
    return resto.isEmpty ? descripcion : '$descripcion\n$resto';
  }

  /// La etiqueta pequeña de origen, en la forma de la identidad (como la
  /// insignia): sin colores ni radios a mano.
  Widget _etiquetaOrigen(
    IdentidadPaleta id,
    TokensContextuales t,
    String texto,
    Color? color,
  ) {
    final fondo = color == null
        ? t.textMuted.withValues(alpha: 0.12)
        : color.withValues(alpha: 0.16);
    final borde = color == null
        ? t.textMuted.withValues(alpha: 0.35)
        : color.withValues(alpha: 0.55);
    return Container(
      key: ValueKey('etiquetaOrigen_$texto'),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xs,
      ),
      decoration: ShapeDecoration(
        color: fondo,
        shape: formaIdentidad(
          id,
          radio: id.radioSecundario,
          lado: BorderSide(color: borde),
        ),
      ),
      child: Text(
        texto,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
          color: color == null ? t.textMuted : t.text,
        ),
      ),
    );
  }

  /// Una etiqueta por cada app del origen del logro, juntas en un `Wrap`.
  /// Vacío si el origen no se conoce.
  List<Widget> _etiquetasOrigen(
    IdentidadPaleta id,
    TokensContextuales t,
    dynamic logro,
  ) {
    final etiquetas = <Widget>[];
    for (final app in CatalogosCore.origenesDeLogro(logro)) {
      final texto = CatalogosCore.etiquetaApp(context, app);
      if (texto == null) continue;
      etiquetas.add(_etiquetaOrigen(id, t, texto, colorDeApp(app)));
    }
    if (etiquetas.isEmpty) return const [];
    return [
      const SizedBox(height: AppSpacing.xs),
      Wrap(
        spacing: AppSpacing.xs,
        runSpacing: AppSpacing.xs,
        children: etiquetas,
      ),
    ];
  }

  /// Nori (o el candado) en la figura de la identidad. Conseguido lleva
  /// resplandor; pendiente, ni relleno ni luz.
  Widget _insignia(IdentidadPaleta id, TokensContextuales t, bool conseguido) {
    final color = conseguido ? t.points : t.textMuted;

    return Container(
      width: 44,
      height: 44,
      alignment: Alignment.center,
      decoration: ShapeDecoration(
        color: color.withValues(alpha: conseguido ? 0.16 : 0.08),
        shape: formaIdentidad(
          id,
          radio: id.radioSecundario,
          lado: BorderSide(
            color: color.withValues(alpha: conseguido ? 0.55 : 0.25),
          ),
        ),
        shadows: conseguido
            ? [
                BoxShadow(
                  color: t.points.withValues(alpha: 0.28),
                  blurRadius: 14,
                ),
              ]
            : const [],
      ),
      child: conseguido
          ? const NoriLogro(tamano: 34)
          : Icon(LucideIcons.lock, size: 22, color: color),
    );
  }

  Widget _skeletonLogros() {
    return SkeletonPulso(
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Cabecera: Nori y su bocadillo.
          Row(
            children: const [
              SkeletonBox(width: 48, height: 48, radius: 24),
              SizedBox(width: AppSpacing.sm),
              Expanded(child: SkeletonBox(height: 48)),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          const SkeletonBox(width: 80, height: 18),
          const SizedBox(height: AppSpacing.sm),
          ...List.generate(5, (_) => const SkeletonCard(height: 76)),
        ],
      ),
    );
  }
}

/// La fila a la que se ha venido: un filo en el color de las monedas que se va
/// solo. Con «reducir movimiento» no parpadea: se queda.
class _Destino extends StatefulWidget {
  const _Destino({super.key, required this.child});

  final Widget child;

  @override
  State<_Destino> createState() => _DestinoState();
}

class _DestinoState extends State<_Destino>
    with SingleTickerProviderStateMixin {
  static const Duration _dura = Duration(milliseconds: 2400);

  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: _dura,
  );

  /// Entra, se queda un momento y se va.
  late final Animation<double> _brillo = TweenSequence<double>([
    TweenSequenceItem(tween: Tween(begin: 0, end: 1), weight: 1),
    TweenSequenceItem(tween: ConstantTween(1), weight: 4),
    TweenSequenceItem(tween: Tween(begin: 1, end: 0), weight: 3),
  ]).animate(_c);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final quieta = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (!quieta && _c.isDismissed) unawaited(_c.forward());
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = tokens(context);
    final id = identidad(context);
    final quieta = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    return Semantics(
      container: true,
      // TalkBack la lee al llegar.
      liveRegion: true,
      child: AnimatedBuilder(
        animation: _brillo,
        builder: (context, hijo) => Stack(
          children: [
            hijo!,
            Positioned.fill(
              // Las filas llevan su hueco debajo: el filo, no.
              bottom: AppSpacing.sm,
              child: IgnorePointer(
                child: DecoratedBox(
                  key: const ValueKey('logro_destino'),
                  decoration: ShapeDecoration(
                    shape: formaIdentidad(
                      id,
                      radio: id.radioSecundario,
                      lado: BorderSide(
                        color: t.points.withValues(
                          alpha: quieta ? 1 : _brillo.value,
                        ),
                        width: 3,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
        child: widget.child,
      ),
    );
  }
}
