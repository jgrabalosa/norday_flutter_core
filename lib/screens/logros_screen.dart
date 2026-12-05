import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../l10n/norday_core_localizations.dart';
import '../l10n/catalogos_core.dart';
import '../l10n/mensajes_error.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../models/logros_progreso.dart';
import '../services/fuente_logros.dart';
import '../theme/app_theme.dart';
import '../theme/identidad_paleta.dart';
import '../theme/identidades_paleta.dart';
import '../theme/mascota_refresh.dart';
import '../theme/medallas.dart';
import '../widgets/fondo_identidad.dart';
import '../widgets/nori_vestida.dart';
import '../widgets/skeleton.dart';
import '../widgets/superficie_identidad.dart';

class LogrosScreen extends StatefulWidget {
  final int usuarioId;

  /// De dónde salen los datos; se sustituye en los tests.
  final FuenteLogros fuente;

  /// El reloj, para los tests.
  final DateTime Function()? ahora;

  const LogrosScreen({
    super.key,
    required this.usuarioId,
    this.fuente = FuenteLogros.api,
    this.ahora,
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
        _loading = false;
      });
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
              child: Center(child: _chipSaldo(l, id, t)),
            ),
        ],
        // Transparente para que la nebulosa verde —centrada contra el borde
        // superior— se vea a través de la barra en vez de quedar tapada.
        backgroundColor: Colors.transparent,
        elevation: 0,
        // Imprescindible: sin esto Material 3 tiñe el AppBar en cuanto hay
        // scroll debajo y vuelve a tapar la nebulosa.
        scrolledUnderElevation: 0,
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
                      children: _contenido(l, id, t),
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  /// El saldo en pequeño, en la barra de arriba.
  Widget _chipSaldo(
    NordayCoreLocalizations l,
    IdentidadPaleta id,
    TokensContextuales t,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xs,
      ),
      decoration: ShapeDecoration(
        color: t.points.withValues(alpha: 0.14),
        shape: formaIdentidad(id, radio: id.radioSecundario),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(LucideIcons.coins, size: 16, color: t.points),
          const SizedBox(width: AppSpacing.xs),
          Text(
            l.tiendaPrecio(_saldo),
            style: Theme.of(
              context,
            ).textTheme.labelMedium?.copyWith(color: t.pointsText),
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
      child: Text(
        texto,
        style: estilos.titleSmall?.copyWith(color: t.textMuted),
      ),
    );

    Widget grupo(String titulo, List<dynamic> filas) => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.xs),
          child: Text(
            titulo,
            style: estilos.labelMedium?.copyWith(color: t.textMuted),
          ),
        ),
        ...filas.map((c) => _filaConseguida(l, id, t, c, ahora)),
      ],
    );

    // Las series que se conocen; una desconocida no sale.
    final series = [
      for (final p in _progreso ?? const <ProgresoSerie>[])
        if (_nombreSerie(l, p.serie) != null) p,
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
        ...series.map((p) => _filaSerie(l, t, p, _nombreSerie(l, p.serie)!)),
      ],
      if (porConseguir.isNotEmpty) ...[
        seccion(l.logrosSeccionPorConseguir),
        ...porConseguir.map((logro) => _logroCard(l, logro, t)),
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
          builder: (context, fase, _) => NoriVestida(fase: fase, tamano: 48),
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
    final etiqueta = CatalogosCore.etiquetaOrigenLogro(
      context,
      CatalogosCore.origenDeLogro(logro),
    );
    final categoria = CatalogosCore.logroCategoria(context, logro['categoria']);
    final fecha = _fecha(fechaConseguido(logroUsuario), ahora, l);
    final linea = fecha == null
        ? categoria
        : l.logrosFechaCategoria(fecha, categoria);

    return SuperficieIdentidad(
      margen: const EdgeInsets.only(bottom: AppSpacing.sm),
      relleno: const EdgeInsets.all(AppSpacing.ms),
      filo: BorderSide(color: t.points.withValues(alpha: 0.55), width: 1.2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _insignia(id, t, true),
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
                if (etiqueta != null) ...[
                  const SizedBox(height: AppSpacing.xs),
                  _etiquetaOrigen(id, t, etiqueta),
                ],
                const SizedBox(height: AppSpacing.xs),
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
        _ => null,
      };

  String _metal(NordayCoreLocalizations l, Medalla m) => switch (m) {
    Medalla.bronce => l.medallaBronce,
    Medalla.plata => l.medallaPlata,
    Medalla.oro => l.medallaOro,
    Medalla.diamante => l.medallaDiamante,
  };

  String _articulo(NordayCoreLocalizations l, Medalla? m) => switch (m) {
    Medalla.plata => l.medallaConArticuloPlata,
    Medalla.oro => l.medallaConArticuloOro,
    Medalla.diamante => l.medallaConArticuloDiamante,
    Medalla.bronce || null => l.medallaConArticuloBronce,
  };

  /// La medalla de una serie: un círculo de 44.
  Widget _medallaSerie(
    NordayCoreLocalizations l,
    TokensContextuales t,
    ProgresoSerie p,
  ) {
    final estilos = Theme.of(context).textTheme;
    final m = p.medalla;
    final colores = m == null ? null : ColoresMedalla.de(m);
    final color = colores?.texto ?? t.textMuted;
    final Widget contenido = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (p.serie == 'RITMO')
          Icon(LucideIcons.activity, size: 18, color: color)
        else
          Text('${p.valor}', style: estilos.labelLarge?.copyWith(color: color)),
        if (m != null)
          Text(_metal(l, m), style: estilos.labelSmall?.copyWith(color: color)),
      ],
    );

    return Container(
      width: 44,
      height: 44,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: colores?.fondo ?? t.textMuted.withValues(alpha: 0.08),
        border: colores == null
            ? Border.all(color: t.textMuted.withValues(alpha: 0.35))
            : null,
      ),
      child: FittedBox(fit: BoxFit.scaleDown, child: contenido),
    );
  }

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
            _medallaSerie(l, t, p),
            const SizedBox(width: AppSpacing.ms),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    nombre,
                    style: estilos.titleSmall?.copyWith(color: t.text),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    texto,
                    style: estilos.bodySmall?.copyWith(color: t.textMuted),
                  ),
                  if (faltan != null) ...[
                    const SizedBox(height: AppSpacing.sm),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(AppSpacing.xs),
                      child: LinearProgressIndicator(
                        minHeight: 6,
                        value: sig!.escalon > 0
                            ? (p.valor / sig.escalon).clamp(0.0, 1.0)
                            : 1.0,
                        color: ColoresMedalla.barra(
                          sig.medalla ?? Medalla.bronce,
                        ),
                        backgroundColor: t.inactivo,
                      ),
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
    // Etiqueta de origen (T-088): «Habits», «Focus» o «Las dos». Un origen que
    // el core no conoce no lleva etiqueta.
    final etiqueta = CatalogosCore.etiquetaOrigenLogro(
      context,
      CatalogosCore.origenDeLogro(logro),
    );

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
                  if (etiqueta != null) ...[
                    const SizedBox(height: AppSpacing.xs),
                    _etiquetaOrigen(id, t, etiqueta),
                  ],
                  const SizedBox(height: 4),
                  Text(
                    l.logrosSubtitulo(
                      CatalogosCore.logroDescripcion(
                        context,
                        logro['codigo'],
                        logro['descripcion'],
                      ),
                      CatalogosCore.logroCategoria(context, logro['categoria']),
                      CatalogosCore.logroNivel(context, logro['nivel']),
                    ),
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

  /// La etiqueta pequeña de origen, en la forma de la identidad (como la
  /// insignia): sin colores ni radios a mano.
  Widget _etiquetaOrigen(
    IdentidadPaleta id,
    TokensContextuales t,
    String texto,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xs,
      ),
      decoration: ShapeDecoration(
        color: t.textMuted.withValues(alpha: 0.12),
        shape: formaIdentidad(
          id,
          radio: id.radioSecundario,
          lado: BorderSide(color: t.textMuted.withValues(alpha: 0.35)),
        ),
      ),
      child: Text(
        texto,
        style: Theme.of(
          context,
        ).textTheme.labelSmall?.copyWith(color: t.textMuted),
      ),
    );
  }

  /// El trofeo (o el candado) en la figura de la identidad. Conseguido lleva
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
      child: Icon(
        conseguido ? LucideIcons.trophy : LucideIcons.lock,
        size: 22,
        color: color,
      ),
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
