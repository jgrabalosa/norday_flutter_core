import 'dart:math';

import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../l10n/norday_core_localizations.dart';
import '../models/estado_objeto.dart';
import '../theme/app_theme.dart';
import '../theme/paleta_cuarto.dart';
import 'objeto/tarjeta_objeto.dart';

/// En qué está una tarjeta de la hoja.
enum EstadoTarjeta {
  /// «Nada» (o lo de serie): quitar lo que hay en el sitio.
  nada,

  /// Lo que está puesto ahora.
  puesta,

  /// Lo tiene el usuario y no está puesto.
  tuya,
}

/// Una tarjeta de la hoja: un objeto, una prenda, un fondo, una comida.
@immutable
class TarjetaHoja {
  /// El código de producto; vacío en la tarjeta «Nada».
  final String codigo;
  final String nombre;

  /// El dibujo de la tarjeta, que pone quien monta la hoja.
  final Widget dibujo;

  final EstadoTarjeta estado;

  /// Un texto pequeño bajo el estado (T-079a).
  final String? detalle;

  /// Cuántas tiene (comida): con una o más, una cápsula con el número.
  final int cantidad;

  /// Si es nueva: lleva un punto.
  final bool nueva;

  /// Mientras el backend contesta: no se puede volver a tocar.
  final bool ocupada;

  final VoidCallback? alTocar;

  const TarjetaHoja({
    required this.codigo,
    required this.nombre,
    required this.dibujo,
    this.estado = EstadoTarjeta.tuya,
    this.cantidad = 0,
    this.detalle,
    this.nueva = false,
    this.ocupada = false,
    this.alTocar,
  });

  /// El lugar en la hoja: «Nada» y, después, lo tuyo.
  int get _rango => switch (estado) {
    EstadoTarjeta.nada => 0,
    EstadoTarjeta.puesta || EstadoTarjeta.tuya => 1,
  };
}

/// El enlace a la Tienda de una pestaña (T-155, T-177): en las hojas del cuarto
/// solo sale lo tuyo, y lo demás se compra en la Tienda. Va en la cabecera de
/// la hoja, a la derecha del título.
@immutable
class TarjetaATienda {
  /// «Comprar» o «Tienda» (el «›» lo pone el widget).
  final String texto;
  final VoidCallback alTocar;

  /// Destacada: cuando la hoja se queda sin nada que usar (Comer sin comida).
  /// El enlace pasa a cápsula rellena.
  final bool destacada;

  const TarjetaATienda({
    required this.texto,
    required this.alTocar,
    this.destacada = false,
  });
}

/// El aviso de una pestaña no disponible (T-176): un texto encima de la fila
/// y, a su lado, un enlace.
@immutable
class AvisoPestana {
  final String texto;
  final String enlace;
  final VoidCallback alTocarEnlace;

  const AvisoPestana({
    required this.texto,
    required this.enlace,
    required this.alTocarEnlace,
  });
}

/// Una pestaña de la hoja: un sitio y sus tarjetas.
@immutable
class PestanaHoja {
  final String id;
  final String nombre;
  final List<TarjetaHoja> tarjetas;

  /// Si no es `null`, sale encima de las tarjetas.
  final AvisoPestana? aviso;

  /// Si no es `null`, la cabecera lleva el enlace a la Tienda (T-155, T-177).
  final TarjetaATienda? tienda;

  /// Si no es `null`, la hoja enseña esto en lugar de la rejilla de tarjetas
  /// (T-253: la pestaña «Fase» de Vestir).
  final Widget? contenido;

  const PestanaHoja({
    required this.id,
    required this.nombre,
    required this.tarjetas,
    this.tienda,
    this.aviso,
    this.contenido,
  });

  /// Las tarjetas en el orden de la hoja (estable dentro de cada grupo).
  List<TarjetaHoja> get ordenadas {
    final con = [for (var i = 0; i < tarjetas.length; i++) (i, tarjetas[i])]
      ..sort((a, b) {
        final c = a.$2._rango.compareTo(b.$2._rango);
        return c != 0 ? c : a.$1.compareTo(b.$1);
      });
    return [for (final e in con) e.$2];
  }

  bool get hayNuevas => tarjetas.any((t) => t.nueva);
}

/// La hoja común de Nori (T-177, «tarjeta flotante»): Comer, Vestir y Decorar
/// se hacen igual. Una tarjeta crema que sube desde abajo DENTRO de la pantalla
/// (no es un `showModalBottomSheet`: la escena de encima se sigue viendo y
/// tocando), separada 12 dp de los lados y 12 dp por encima del margen del
/// sistema. Con la paleta del cuarto ([PaletaCuarto]), igual en las tres
/// identidades (D-107). Pestañas por sitio y los objetos en círculos.
///
/// Se pone en un `Stack`, pegada abajo, y ocupa como mucho la mitad de la
/// pantalla; con más objetos, se desplazan dentro. Quien la monta lleva lo que
/// hay puesto. Solo enseña lo tuyo: para lo demás, cada pestaña lleva en la
/// cabecera el enlace a la Tienda ([PestanaHoja.tienda]).
///
/// Reglas: nunca una hoja encima de otra (al abrirse una, la anterior llama a
/// su [alCerrar]); Atrás cierra la hoja. Con «reducir movimiento» aparece sin
/// animar. No tiene asa: no se arrastra.
class HojaNori extends StatefulWidget {
  final String titulo;
  final String? subtitulo;

  /// Se llama al cerrar la hoja (botón, Atrás o al abrirse otra).
  final VoidCallback alCerrar;

  /// Debajo del título (Comer pone aquí el progreso; Vestir, las fases).
  final Widget? cabecera;

  final List<PestanaHoja> pestanas;

  /// La pestaña que se ve al abrir; la primera por defecto.
  final String? pestanaInicial;

  /// Debajo de los objetos.
  final Widget? pie;

  /// Se llama con los códigos de las tarjetas nuevas que se acaban de
  /// enseñar (al abrir y al cambiar de pestaña), para darlas por vistas.
  final ValueChanged<List<String>>? alVerNuevas;

  /// Se llama con el id de la pestaña cuando el usuario toca otra. Quien monta
  /// la hoja lo usa para saber en qué pestaña está (T-065a2).
  final ValueChanged<String>? alCambiarPestana;

  const HojaNori({
    super.key,
    required this.titulo,
    this.subtitulo,
    required this.alCerrar,
    required this.pestanas,
    this.cabecera,
    this.pestanaInicial,
    this.pie,
    this.alVerNuevas,
    this.alCambiarPestana,
    this.enFila = false,
    this.alTocarTitulo,
  });

  /// Los objetos en una sola fila que se desliza de lado (la bandeja de Comer).
  final bool enFila;

  /// Con él, el título es tocable (con un `›` detrás).
  final VoidCallback? alTocarTitulo;

  /// La altura máxima de la tarjeta en una pantalla de [alto].
  static double alturaMaxima(double alto) => alto / 2;

  /// La separación de la tarjeta con los lados y con el margen de abajo.
  static const double margen = 12;

  /// El círculo de cada objeto y el dibujo de dentro.
  static const double lado = 64;
  static const double ladoDibujo = 44;

  /// El alto de la celda de un objeto: el círculo, el nombre (hasta dos líneas)
  /// y el estado; crece con la letra (patrón `extraLetra` de la Tienda).
  static double altoCelda(BuildContext context) {
    final extraLetra = 4 * (MediaQuery.textScalerOf(context).scale(14) - 14);
    return 124 + max(0.0, extraLetra);
  }

  /// El alto fijo de las tres hojas (T-253): el de Decorar con una fila de
  /// objetos, por piezas: padding 12 + 12, borde 1 + 1, la fila del título
  /// (48), las pestañas (48), el aire de la rejilla (8) y una fila de celdas.
  /// Crece con la letra (por [altoCelda]) y no pasa de [alturaMaxima].
  static double alto(BuildContext context) {
    final propio = 24 + 2 + 48 + 48 + AppSpacing.sm + altoCelda(context);
    final tope = alturaMaxima(MediaQuery.sizeOf(context).height);
    return max(0.0, min(propio, tope));
  }

  /// El ancho de una celda en la fila de Comer.
  static const double anchoCeldaFila = 88;

  @override
  State<HojaNori> createState() => _HojaNoriState();
}

class _HojaNoriState extends State<HojaNori>
    with SingleTickerProviderStateMixin {
  /// La hoja abierta ahora: abrir otra cierra la de antes.
  static _HojaNoriState? _abierta;

  late final AnimationController _subida = AnimationController(
    vsync: this,
    duration: AppMovimiento.medio,
  );
  late String _pestana;
  bool _arrancada = false;

  @override
  void initState() {
    super.initState();
    _pestana = widget.pestanaInicial ?? widget.pestanas.firstOrNull?.id ?? '';
    final anterior = _abierta;
    _abierta = this;
    if (anterior != null && anterior.mounted) {
      // Fuera del build: quien cierra suele hacer setState.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (anterior.mounted) anterior.widget.alCerrar();
      });
    }
    WidgetsBinding.instance.addPostFrameCallback((_) => _avisarNuevas());
  }

  @override
  void didUpdateWidget(covariant HojaNori anterior) {
    super.didUpdateWidget(anterior);
    // Quien monta la hoja puede cambiar de pestaña desde fuera (p. ej. al
    // tocar un sitio en la escena): se sigue a `pestanaInicial` si cambia.
    final nueva = widget.pestanaInicial;
    if (nueva != null &&
        nueva != anterior.pestanaInicial &&
        nueva != _pestana) {
      setState(() => _pestana = nueva);
      WidgetsBinding.instance.addPostFrameCallback((_) => _avisarNuevas());
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_arrancada) return;
    _arrancada = true;
    if (MediaQuery.maybeDisableAnimationsOf(context) ?? false) {
      _subida.value = 1;
    } else {
      _subida.forward();
    }
  }

  @override
  void dispose() {
    if (identical(_abierta, this)) _abierta = null;
    _subida.dispose();
    super.dispose();
  }

  PestanaHoja? get _actual {
    for (final p in widget.pestanas) {
      if (p.id == _pestana) return p;
    }
    return widget.pestanas.firstOrNull;
  }

  void _avisarNuevas() {
    if (!mounted) return;
    final nuevas = [
      for (final t in _actual?.tarjetas ?? const <TarjetaHoja>[])
        if (t.nueva) t.codigo,
    ];
    if (nuevas.isNotEmpty) widget.alVerNuevas?.call(nuevas);
  }

  void _cerrar() => widget.alCerrar();

  @override
  Widget build(BuildContext context) {
    final alto = HojaNori.alto(context);
    final abajo = MediaQuery.paddingOf(context).bottom;
    final texto = PaletaCuarto.textoCuarto();
    final pestana = _actual;
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _cerrar();
      },
      child: Align(
        alignment: Alignment.bottomCenter,
        child: SlideTransition(
          position: Tween<Offset>(begin: const Offset(0, 1), end: Offset.zero)
              .animate(
                CurvedAnimation(parent: _subida, curve: AppMovimiento.curva),
              ),
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              HojaNori.margen,
              0,
              HojaNori.margen,
              HojaNori.margen + abajo,
            ),
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: alto, maxHeight: alto),
              child: Theme(
                data: Theme.of(context).copyWith(textTheme: texto),
                child: Container(
                  key: const ValueKey('hoja_nori'),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  clipBehavior: Clip.antiAlias,
                  decoration: BoxDecoration(
                    color: PaletaCuarto.cremaOpaca,
                    borderRadius: BorderRadius.circular(PaletaCuarto.radio),
                    border: Border.all(color: PaletaCuarto.borde),
                  ),
                  child: Material(
                    type: MaterialType.transparency,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _titulo(context, texto, pestana?.tienda),
                        if (widget.enFila)
                          // En fila (Comer) todo mide fijo: con letra grande
                          // no cabía y se cortaba por abajo. Lo de debajo del
                          // título se desplaza si no cabe.
                          Expanded(
                            child: SingleChildScrollView(
                              key: const ValueKey('hoja_cuerpo'),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  if (widget.cabecera != null) widget.cabecera!,
                                  _pestanas(context, texto),
                                  if (pestana?.aviso != null)
                                    _aviso(context, texto, pestana!.aviso!),
                                  ..._fila(context, pestana),
                                ],
                              ),
                            ),
                          )
                        else if (widget.pie != null)
                          // Con pie (Comer, T-205) la cabecera, la rejilla y
                          // el pie no caben fijos con letra grande: todo lo de
                          // debajo del título se desplaza junto.
                          // El pie va pegado abajo si sobra sitio.
                          Expanded(
                            child: LayoutBuilder(
                              builder: (context, caja) => SingleChildScrollView(
                                key: const ValueKey('hoja_cuerpo'),
                                child: ConstrainedBox(
                                  constraints: BoxConstraints(
                                    minHeight: caja.maxHeight,
                                  ),
                                  child: Column(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    children: [
                                      Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.stretch,
                                        children: [
                                          if (widget.cabecera != null)
                                            widget.cabecera!,
                                          _pestanas(context, texto),
                                          if (pestana?.aviso != null)
                                            _aviso(
                                              context,
                                              texto,
                                              pestana!.aviso!,
                                            ),
                                          _rejilla(
                                            context,
                                            pestana,
                                            desplaza: false,
                                          ),
                                        ],
                                      ),
                                      widget.pie!,
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          )
                        else ...[
                          if (widget.cabecera != null) widget.cabecera!,
                          _pestanas(context, texto),
                          if (pestana?.aviso != null)
                            _aviso(context, texto, pestana!.aviso!),
                          Expanded(
                            child: pestana?.contenido != null
                                ? SingleChildScrollView(
                                    key: const ValueKey('hoja_contenido'),
                                    padding: const EdgeInsets.only(
                                      top: AppSpacing.sm,
                                    ),
                                    child: pestana!.contenido!,
                                  )
                                : _rejilla(context, pestana),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// La cabecera en una fila: el título, el enlace a la Tienda y la ✕.
  Widget _titulo(
    BuildContext context,
    TextTheme texto,
    TarjetaATienda? tienda,
  ) {
    final l = NordayCoreLocalizations.of(context)!;
    final tocable = widget.alTocarTitulo != null;
    final titulo = Text(widget.titulo, style: texto.titleLarge);
    // Si título, enlace y ✕ no caben en una fila (letra grande, un enlace
    // largo), el título se quedaba en una franja, se partía letra a letra y
    // empujaba la ✕ fuera de la hoja. Entonces el enlace baja a su línea,
    // bajo el título, y la ✕ se queda arriba a la derecha.
    final escala = MediaQuery.textScalerOf(context);
    final double anchoEnlace;
    if (tienda == null) {
      anchoEnlace = 0;
    } else {
      final medida = TextPainter(
        text: TextSpan(text: tienda.texto, style: texto.labelLarge),
        textDirection: Directionality.of(context),
        textScaler: escala,
        maxLines: 1,
      )..layout();
      anchoEnlace =
          medida.width +
          16 + // la flecha
          AppSpacing.sm +
          (tienda.destacada ? 2 * AppSpacing.md : 0);
      medida.dispose();
    }
    return LayoutBuilder(
      builder: (context, caja) {
        // Lo mínimo que se deja al título: unas diez letras de las suyas.
        final debajo =
            tienda != null &&
            caja.maxWidth - 48 - anchoEnlace < escala.scale(120);
        final enlace = tienda == null
            ? null
            : _enlaceTienda(texto, tienda, debajo: debajo);
        return Row(
          crossAxisAlignment: debajo
              ? CrossAxisAlignment.start
              : CrossAxisAlignment.center,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (tocable)
                    Semantics(
                      button: true,
                      excludeSemantics: true,
                      label: widget.titulo,
                      onTap: widget.alTocarTitulo,
                      child: InkWell(
                        key: const ValueKey('hoja_titulo'),
                        onTap: widget.alTocarTitulo,
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(minHeight: 48),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Flexible(child: titulo),
                              const SizedBox(width: AppSpacing.xs),
                              const Icon(
                                LucideIcons.chevronRight,
                                size: 20,
                                color: PaletaCuarto.tintaSuave,
                              ),
                            ],
                          ),
                        ),
                      ),
                    )
                  else
                    titulo,
                  if (widget.subtitulo != null)
                    Text(
                      widget.subtitulo!,
                      style: texto.bodyMedium?.copyWith(
                        color: PaletaCuarto.tintaSuave,
                      ),
                    ),
                  if (debajo && enlace != null)
                    Padding(
                      padding: const EdgeInsets.only(top: AppSpacing.xs),
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: enlace,
                      ),
                    ),
                ],
              ),
            ),
            if (!debajo && enlace != null) enlace,
            IconButton(
              key: const ValueKey('hoja_cerrar'),
              tooltip: l.comunCerrar,
              constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
              icon: const Icon(LucideIcons.x, color: PaletaCuarto.tintaSuave),
              onPressed: _cerrar,
            ),
          ],
        );
      },
    );
  }

  /// «Comprar ›» / «Tienda ›»: texto en `verdeTexto`; destacado, cápsula
  /// rellena con el texto en crema.
  /// Con [debajo] (letra grande) va en su línea, bajo el título, sin el aire
  /// de la izquierda.
  Widget _enlaceTienda(
    TextTheme texto,
    TarjetaATienda tienda, {
    bool debajo = false,
  }) {
    final color = tienda.destacada
        ? PaletaCuarto.crema
        : PaletaCuarto.verdeTexto;
    final contenido = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(tienda.texto, style: texto.labelLarge?.copyWith(color: color)),
        Icon(LucideIcons.chevronRight, size: 16, color: color),
      ],
    );
    return Semantics(
      button: true,
      label: tienda.texto,
      onTap: tienda.alTocar,
      excludeSemantics: true,
      child: Padding(
        padding: EdgeInsets.only(left: debajo ? 0 : AppSpacing.sm),
        child: tienda.destacada
            ? Material(
                color: PaletaCuarto.verdeTexto,
                shape: const StadiumBorder(),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  key: const ValueKey('hoja_ir_tienda'),
                  onTap: tienda.alTocar,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 48),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.md,
                      ),
                      child: Center(
                        widthFactor: 1,
                        heightFactor: 1,
                        child: contenido,
                      ),
                    ),
                  ),
                ),
              )
            : InkWell(
                key: const ValueKey('hoja_ir_tienda'),
                onTap: tienda.alTocar,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    minWidth: 48,
                    minHeight: 48,
                  ),
                  child: Center(widthFactor: 1, child: contenido),
                ),
              ),
      ),
    );
  }

  Widget _pestanas(BuildContext context, TextTheme texto) {
    if (widget.pestanas.length < 2) return const SizedBox.shrink();
    final l = NordayCoreLocalizations.of(context)!;
    return SizedBox(
      height: 48,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: [
          for (final p in widget.pestanas)
            Padding(
              padding: const EdgeInsets.only(right: AppSpacing.xs),
              child: Semantics(
                button: true,
                selected: p.id == _pestana,
                label: p.hayNuevas ? '${p.nombre}, ${l.hojaNuevo}' : p.nombre,
                child: ExcludeSemantics(
                  child: InkWell(
                    key: ValueKey('hoja_pestana_${p.id}'),
                    borderRadius: BorderRadius.circular(PaletaCuarto.radio),
                    onTap: () {
                      if (p.id == _pestana) return;
                      setState(() => _pestana = p.id);
                      widget.alCambiarPestana?.call(p.id);
                      WidgetsBinding.instance.addPostFrameCallback(
                        (_) => _avisarNuevas(),
                      );
                    },
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(
                        minWidth: 48,
                        minHeight: 48,
                      ),
                      child: Center(
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: p.id == _pestana
                                ? PaletaCuarto.hueco
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(
                              PaletaCuarto.radio,
                            ),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.md,
                              vertical: AppSpacing.sm,
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  p.nombre,
                                  style: texto.labelLarge?.copyWith(
                                    color: p.id == _pestana
                                        ? PaletaCuarto.tinta
                                        : PaletaCuarto.tintaSuave,
                                    fontWeight: p.id == _pestana
                                        ? FontWeight.w700
                                        : null,
                                  ),
                                ),
                                if (p.hayNuevas) ...[
                                  const SizedBox(width: 6),
                                  Container(
                                    key: ValueKey('hoja_punto_${p.id}'),
                                    width: 8,
                                    height: 8,
                                    decoration: const BoxDecoration(
                                      color: PaletaCuarto.verdeTexto,
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _aviso(BuildContext context, TextTheme texto, AvisoPestana aviso) {
    return Padding(
      key: const ValueKey('hoja_aviso'),
      padding: const EdgeInsets.only(top: AppSpacing.xs),
      child: Wrap(
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: AppSpacing.ms,
        children: [
          Text(
            aviso.texto,
            style: texto.bodyMedium?.copyWith(color: PaletaCuarto.tintaSuave),
          ),
          Semantics(
            button: true,
            excludeSemantics: true,
            label: aviso.enlace,
            onTap: aviso.alTocarEnlace,
            child: InkWell(
              key: const ValueKey('hoja_aviso_enlace'),
              onTap: aviso.alTocarEnlace,
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 48),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      aviso.enlace,
                      style: texto.labelLarge?.copyWith(
                        color: PaletaCuarto.verdeTexto,
                      ),
                    ),
                    const Icon(
                      LucideIcons.chevronRight,
                      size: 16,
                      color: PaletaCuarto.verdeTexto,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// [apagado]: la pestaña no está disponible (T-176) y los círculos van a
  /// `AppOpacidad.apagado`.
  Widget _celda(TarjetaHoja tarjeta, {required bool apagado}) =>
      _CeldaObjeto(tarjeta: tarjeta, apagado: apagado);

  /// La bandeja: una fila que se desliza.
  List<Widget> _fila(BuildContext context, PestanaHoja? pestana) {
    final tarjetas = pestana?.ordenadas ?? const <TarjetaHoja>[];
    final apagado = pestana?.aviso != null;
    return [
      if (tarjetas.isNotEmpty)
        SizedBox(
          height: HojaNori.altoCelda(context) + AppSpacing.sm,
          child: ListView.separated(
            key: const ValueKey('hoja_fila'),
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.only(top: AppSpacing.sm),
            itemCount: tarjetas.length,
            separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.ms),
            itemBuilder: (context, i) => SizedBox(
              width: HojaNori.anchoCeldaFila,
              child: _celda(tarjetas[i], apagado: apagado),
            ),
          ),
        ),
    ];
  }

  /// Con [desplaza] en `false` la rejilla no se desplaza sola: va dentro del
  /// cuerpo que se desplaza entero (las hojas con pie).
  Widget _rejilla(
    BuildContext context,
    PestanaHoja? pestana, {
    bool desplaza = true,
  }) {
    final tarjetas = pestana?.ordenadas ?? const <TarjetaHoja>[];
    final apagado = pestana?.aviso != null;
    return GridView.builder(
      key: const ValueKey('hoja_rejilla'),
      shrinkWrap: true,
      physics: desplaza ? null : const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.only(top: AppSpacing.sm),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        mainAxisSpacing: AppSpacing.ms,
        crossAxisSpacing: AppSpacing.ms,
        mainAxisExtent: HojaNori.altoCelda(context),
      ),
      itemCount: tarjetas.length,
      itemBuilder: (context, i) => _celda(tarjetas[i], apagado: apagado),
    );
  }
}

/// El [EstadoObjeto] de una tarjeta de la hoja.
EstadoObjeto estadoObjetoDeTarjeta(TarjetaHoja t) => switch (t.estado) {
  EstadoTarjeta.nada => const EstadoObjeto(TipoEstadoObjeto.nada),
  EstadoTarjeta.puesta => const EstadoObjeto(TipoEstadoObjeto.equipado),
  EstadoTarjeta.tuya => EstadoObjeto(
    TipoEstadoObjeto.tuyo,
    cantidad: t.cantidad,
  ),
};

/// Un objeto de la hoja: un círculo de 64 en `hueco` con el dibujo dentro y el
/// nombre debajo (hasta dos líneas). Puesta: anillo y texto en `verdeTexto`;
/// nada: borde discontinuo; con cantidad: una cápsula abajo a la derecha.
class _CeldaObjeto extends StatelessWidget {
  final TarjetaHoja tarjeta;
  final bool apagado;

  const _CeldaObjeto({required this.tarjeta, required this.apagado});

  @override
  Widget build(BuildContext context) {
    final l = NordayCoreLocalizations.of(context)!;
    final texto = Theme.of(context).textTheme;
    final estado = estadoObjetoDeTarjeta(tarjeta);
    final locale = Localizations.localeOf(context).toString();
    final puesta = tarjeta.estado == EstadoTarjeta.puesta;
    final nada = tarjeta.estado == EstadoTarjeta.nada;
    final toque = tarjeta.ocupada ? null : tarjeta.alTocar;
    final textoLector = estado.textoLector(l, locale);
    final etiqueta = [
      tarjeta.nombre,
      // «Nada» ya es el nombre: una sola vez.
      if (!(nada && textoLector == tarjeta.nombre)) textoLector,
      ?tarjeta.detalle,
      if (tarjeta.nueva) l.hojaNuevo,
    ].join(', ');
    final opacidad = tarjeta.ocupada
        ? AppOpacidad.deshabilitado
        : apagado
        ? AppOpacidad.apagado
        : 1.0;
    final circulo = Opacity(
      opacity: opacidad,
      child: Container(
        key: ValueKey('circulo_${tarjeta.codigo}'),
        width: HojaNori.lado,
        height: HojaNori.lado,
        decoration: const BoxDecoration(
          color: PaletaCuarto.hueco,
          shape: BoxShape.circle,
        ),
        foregroundDecoration: puesta
            ? const BoxDecoration(
                shape: BoxShape.circle,
                border: Border.fromBorderSide(
                  BorderSide(color: PaletaCuarto.verdeTexto, width: 2),
                ),
              )
            : null,
        child: Stack(
          fit: StackFit.expand,
          children: [
            Center(
              child: SizedBox(
                width: HojaNori.ladoDibujo,
                height: HojaNori.ladoDibujo,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: IconTheme(
                    data: const IconThemeData(color: PaletaCuarto.tintaSuave),
                    child: tarjeta.dibujo,
                  ),
                ),
              ),
            ),
            if (nada)
              const IgnorePointer(
                child: CustomPaint(
                  painter: PintorFiloDiscontinuo(
                    forma: CircleBorder(),
                    color: PaletaCuarto.discontinuo,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
    return Semantics(
      button: true,
      enabled: toque != null,
      selected: puesta,
      label: etiqueta,
      onTap: toque,
      child: ExcludeSemantics(
        child: ConstrainedBox(
          constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
          child: InkWell(
            key: ValueKey('tarjeta_${tarjeta.codigo}'),
            onTap: toque,
            borderRadius: BorderRadius.circular(PaletaCuarto.radio),
            child: Column(
              children: [
                SizedBox(
                  width: HojaNori.lado,
                  height: HojaNori.lado,
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      circulo,
                      if (tarjeta.estado == EstadoTarjeta.tuya &&
                          tarjeta.cantidad >= 1)
                        Positioned(
                          right: -4,
                          bottom: -2,
                          child: Container(
                            key: ValueKey('cantidad_${tarjeta.codigo}'),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: PaletaCuarto.tinta,
                              borderRadius: BorderRadius.circular(
                                PaletaCuarto.radio,
                              ),
                            ),
                            child: Text(
                              '${tarjeta.cantidad}',
                              style: texto.labelSmall?.copyWith(
                                color: PaletaCuarto.crema,
                              ),
                            ),
                          ),
                        ),
                      if (tarjeta.nueva)
                        Positioned(
                          top: 0,
                          right: 0,
                          child: Container(
                            key: ValueKey('punto_${tarjeta.codigo}'),
                            width: 8,
                            height: 8,
                            decoration: const BoxDecoration(
                              color: PaletaCuarto.verdeTexto,
                              shape: BoxShape.circle,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  tarjeta.nombre,
                  style: texto.labelMedium?.copyWith(color: PaletaCuarto.tinta),
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                if (puesta)
                  Text(
                    estado.texto(l, locale),
                    style: texto.labelSmall?.copyWith(
                      color: PaletaCuarto.verdeTexto,
                    ),
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                if (tarjeta.detalle != null)
                  Text(
                    tarjeta.detalle!,
                    style: texto.labelSmall?.copyWith(
                      color: PaletaCuarto.tintaSuave,
                    ),
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// El texto de estado de una tarjeta, en el idioma activo.
String textoEstadoTarjeta(
  NordayCoreLocalizations l,
  TarjetaHoja t,
  String locale,
) => estadoObjetoDeTarjeta(t).texto(l, locale);
