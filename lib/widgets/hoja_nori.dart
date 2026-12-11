import 'dart:math';

import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../l10n/norday_core_localizations.dart';
import '../models/estado_objeto.dart';
import '../theme/app_theme.dart';
import 'objeto/pestanas_objeto.dart';
import 'objeto/tarjeta_objeto.dart';
import 'superficie_identidad.dart';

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

  /// Cuántas tiene (comida): con más de una, «Tienes {n}».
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

/// La tarjeta del final de una pestaña que lleva a la Tienda (T-155): en las
/// hojas del cuarto solo sale lo tuyo, y lo demás se compra en la Tienda.
@immutable
class TarjetaATienda {
  /// «Más en la tienda» o «Comprar comida».
  final String texto;
  final VoidCallback alTocar;

  /// Destacada: cuando la hoja se queda sin nada que usar (Comer sin comida).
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

  /// Si no es `null`, la última celda de la rejilla lleva a la Tienda (T-155).
  final TarjetaATienda? tienda;

  const PestanaHoja({
    required this.id,
    required this.nombre,
    required this.tarjetas,
    this.tienda,
    this.aviso,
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

/// La hoja común de Nori: Comer, Vestir y Decorar se hacen igual. Un panel
/// que sube desde abajo DENTRO de la pantalla (no es un `showModalBottomSheet`:
/// la escena de encima se sigue viendo y tocando), con pestañas por sitio y
/// tarjetas en tres columnas.
///
/// Se pone en un `Stack`, pegada abajo, y ocupa como mucho la mitad de la
/// pantalla; con más tarjetas, se desplazan dentro. Quien la monta lleva lo
/// que hay puesto. Solo enseña lo tuyo: para lo demás, cada pestaña puede
/// acabar en una tarjeta que lleva a la Tienda ([PestanaHoja.tienda], T-155).
///
/// Reglas: nunca una hoja encima de otra (al abrirse una, la anterior llama a
/// su [alCerrar]); Atrás cierra la hoja. Con «reducir movimiento» aparece sin
/// animar.
class HojaNori extends StatefulWidget {
  final String titulo;
  final String? subtitulo;

  /// Se llama al cerrar la hoja (botón, Atrás o al abrirse otra).
  final VoidCallback alCerrar;

  /// Encima de las pestañas (Vestir pondrá aquí las fases).
  final Widget? cabecera;

  final List<PestanaHoja> pestanas;

  /// La pestaña que se ve al abrir; la primera por defecto.
  final String? pestanaInicial;

  /// Debajo de las tarjetas.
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

  /// Las tarjetas en una sola fila que se desliza de lado (la bandeja de
  /// Comer), con la tarjeta a la tienda debajo, a todo el ancho.
  final bool enFila;

  /// Con él, el título va centrado y es tocable (con un `›` detrás).
  final VoidCallback? alTocarTitulo;

  /// La altura máxima de la hoja en una pantalla de [alto].
  static double alturaMaxima(double alto) => alto / 2;

  @override
  State<HojaNori> createState() => _HojaNoriState();
}

class _HojaNoriState extends State<HojaNori>
    with SingleTickerProviderStateMixin {
  /// La hoja abierta ahora: abrir otra cierra la de antes.
  static _HojaNoriState? _abierta;

  late final AnimationController _subida = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 280),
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
    final t = tokens(context);
    final alto = HojaNori.alturaMaxima(MediaQuery.sizeOf(context).height);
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
                CurvedAnimation(parent: _subida, curve: Curves.easeOutCubic),
              ),
          child: ConstrainedBox(
            constraints: BoxConstraints(maxHeight: max(0.0, alto)),
            child: SuperficieIdentidad(
              key: const ValueKey('hoja_nori'),
              protagonista: true,
              margen: EdgeInsets.zero,
              relleno: EdgeInsets.zero,
              child: Material(
                type: MaterialType.transparency,
                child: SafeArea(
                  top: false,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Center(
                        child: Container(
                          key: const ValueKey('hoja_asa'),
                          margin: const EdgeInsets.only(top: 8),
                          width: 40,
                          height: 4,
                          decoration: BoxDecoration(
                            color: t.textMuted.withValues(alpha: 0.5),
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                      ),
                      _titulo(context),
                      if (widget.cabecera != null) widget.cabecera!,
                      _pestanas(context),
                      if (pestana?.aviso != null)
                        _aviso(context, pestana!.aviso!),
                      if (widget.enFila)
                        ..._fila(context, pestana)
                      else
                        Flexible(child: _rejilla(context, pestana)),
                      if (widget.pie != null) widget.pie!,
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _titulo(BuildContext context) {
    final l = NordayCoreLocalizations.of(context)!;
    final estilo = Theme.of(context).textTheme;
    final t = tokens(context);
    final tocable = widget.alTocarTitulo != null;
    final texto = Text(
      widget.titulo,
      style: estilo.titleLarge,
      textAlign: tocable ? TextAlign.center : null,
    );
    return Padding(
      padding: EdgeInsets.only(left: tocable ? 48 : 16, top: 4),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: tocable
                  ? CrossAxisAlignment.center
                  : CrossAxisAlignment.start,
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
                            Flexible(child: texto),
                            const SizedBox(width: 4),
                            Icon(
                              LucideIcons.chevronRight,
                              size: 20,
                              color: t.textMuted,
                            ),
                          ],
                        ),
                      ),
                    ),
                  )
                else
                  texto,
                if (widget.subtitulo != null)
                  Text(
                    widget.subtitulo!,
                    style: estilo.bodyMedium?.copyWith(color: t.textMuted),
                    textAlign: tocable ? TextAlign.center : null,
                  ),
              ],
            ),
          ),
          IconButton(
            key: const ValueKey('hoja_cerrar'),
            tooltip: l.comunCerrar,
            constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
            icon: const Icon(Icons.close),
            onPressed: _cerrar,
          ),
        ],
      ),
    );
  }

  Widget _pestanas(BuildContext context) {
    if (widget.pestanas.length < 2) return const SizedBox.shrink();
    return PestanasObjeto(
      pestanas: [
        for (final p in widget.pestanas)
          PestanaObjeto(id: p.id, nombre: p.nombre, hayNuevas: p.hayNuevas),
      ],
      elegida: _pestana,
      alElegir: (id) {
        setState(() => _pestana = id);
        widget.alCambiarPestana?.call(id);
        WidgetsBinding.instance.addPostFrameCallback((_) => _avisarNuevas());
      },
    );
  }

  Widget _aviso(BuildContext context, AvisoPestana aviso) {
    final t = tokens(context);
    final estilo = Theme.of(context).textTheme;
    return Padding(
      key: const ValueKey('hoja_aviso'),
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
      child: Wrap(
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 12,
        children: [
          Text(
            aviso.texto,
            style: estilo.bodyMedium?.copyWith(color: t.textMuted),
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
                      style: estilo.labelLarge?.copyWith(color: t.successText),
                    ),
                    Icon(
                      LucideIcons.chevronRight,
                      size: 16,
                      color: t.successText,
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

  /// La bandeja: una fila que se desliza y, debajo, la tarjeta a la tienda.
  List<Widget> _fila(BuildContext context, PestanaHoja? pestana) {
    final tarjetas = pestana?.ordenadas ?? const <TarjetaHoja>[];
    final tienda = pestana?.tienda;
    return [
      if (tarjetas.isNotEmpty)
        SizedBox(
          height: 112 + 16,
          child: ListView.separated(
            key: const ValueKey('hoja_fila'),
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
            itemCount: tarjetas.length,
            separatorBuilder: (_, _) => const SizedBox(width: 8),
            itemBuilder: (context, i) {
              final tarjeta = tarjetas[i];
              return SizedBox(
                width: 96,
                child: TarjetaObjeto.compacta(
                  clave: tarjeta.codigo,
                  nombre: tarjeta.nombre,
                  dibujo: tarjeta.dibujo,
                  estado: estadoObjetoDeTarjeta(tarjeta),
                  detalle: tarjeta.detalle,
                  nueva: tarjeta.nueva,
                  ocupada: tarjeta.ocupada,
                  alTocar: tarjeta.alTocar,
                ),
              );
            },
          ),
        ),
      if (tienda != null)
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 4, 12, 8),
          child: _CeldaATienda(tienda: tienda, ancha: true),
        ),
    ];
  }

  Widget _rejilla(BuildContext context, PestanaHoja? pestana) {
    final tarjetas = pestana?.ordenadas ?? const <TarjetaHoja>[];
    final tienda = pestana?.tienda;
    return GridView.builder(
      key: const ValueKey('hoja_rejilla'),
      shrinkWrap: true,
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        mainAxisSpacing: 8,
        crossAxisSpacing: 8,
        mainAxisExtent: 112,
      ),
      itemCount: tarjetas.length + (tienda == null ? 0 : 1),
      itemBuilder: (context, i) {
        if (i == tarjetas.length) return _CeldaATienda(tienda: tienda!);
        final tarjeta = tarjetas[i];
        return TarjetaObjeto.compacta(
          clave: tarjeta.codigo,
          nombre: tarjeta.nombre,
          dibujo: tarjeta.dibujo,
          estado: estadoObjetoDeTarjeta(tarjeta),
          detalle: tarjeta.detalle,
          nueva: tarjeta.nueva,
          ocupada: tarjeta.ocupada,
          alTocar: tarjeta.alTocar,
        );
      },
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

/// La última celda de una pestaña que lleva a la Tienda (T-155): el icono del
/// botón Tienda del cuarto y su texto. Destacada, con el filo y la tinta de
/// `primary`.
class _CeldaATienda extends StatelessWidget {
  final TarjetaATienda tienda;

  /// A todo el ancho y en horizontal (la bandeja de Comer).
  final bool ancha;

  const _CeldaATienda({required this.tienda, this.ancha = false});

  @override
  Widget build(BuildContext context) {
    final t = tokens(context);
    final estilo = Theme.of(context).textTheme;
    final tinta = tienda.destacada ? t.primary : t.text;
    final icono = Image.asset(
      'assets/tienda/boton_tienda.png',
      package: 'norday_flutter_core',
      width: 32,
      height: 32,
      color: tinta,
      colorBlendMode: BlendMode.srcIn,
      excludeFromSemantics: true,
    );
    final texto = Text(
      tienda.texto,
      style: estilo.labelMedium?.copyWith(color: tinta),
      textAlign: TextAlign.center,
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
    );
    return Semantics(
      button: true,
      label: tienda.texto,
      onTap: tienda.alTocar,
      excludeSemantics: true,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
        child: SuperficieIdentidad(
          key: const ValueKey('hoja_ir_tienda'),
          onTap: tienda.alTocar,
          relleno: const EdgeInsets.all(6),
          filo: tienda.destacada
              ? BorderSide(color: t.primary, width: 2)
              : null,
          child: ancha
              ? Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    icono,
                    const SizedBox(width: 8),
                    Flexible(child: texto),
                  ],
                )
              : Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [icono, const SizedBox(height: 4), texto],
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
