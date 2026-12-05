import 'dart:math';

import 'package:flutter/material.dart';

import '../l10n/norday_core_localizations.dart';
import '../models/estado_objeto.dart';
import '../theme/app_theme.dart';
import 'objeto/pastilla_saldo.dart';
import 'superficie_identidad.dart';

/// En qué está una tarjeta de la hoja.
enum EstadoTarjeta {
  /// «Nada» (o lo de serie): quitar lo que hay en el sitio.
  nada,

  /// Lo que está puesto ahora.
  puesta,

  /// Lo tiene el usuario y no está puesto.
  tuya,

  /// Está en la tienda y no es suyo: lleva el precio.
  enTienda,

  /// Lo que se está probando (sin tenerlo).
  probando,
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

  /// El precio, con [EstadoTarjeta.enTienda].
  final int? precio;

  /// Un texto pequeño bajo el precio, por ejemplo «Hasta el…» (T-079a).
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
    this.precio,
    this.cantidad = 0,
    this.detalle,
    this.nueva = false,
    this.ocupada = false,
    this.alTocar,
  });

  /// El lugar en la hoja: «Nada», lo tuyo y, al final, lo de la tienda.
  int get _rango => switch (estado) {
    EstadoTarjeta.nada => 0,
    EstadoTarjeta.puesta || EstadoTarjeta.tuya || EstadoTarjeta.probando => 1,
    EstadoTarjeta.enTienda => 2,
  };
}

/// Una pestaña de la hoja: un sitio y sus tarjetas.
@immutable
class PestanaHoja {
  final String id;
  final String nombre;
  final List<TarjetaHoja> tarjetas;

  const PestanaHoja({
    required this.id,
    required this.nombre,
    required this.tarjetas,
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

/// La franja de prueba: lo que cuesta lo que se está probando y qué te
/// quedaría. La compra es ahí mismo, sin otra hoja.
class FranjaPrueba extends StatelessWidget {
  final String nombre;
  final int precio;
  final int saldo;
  final VoidCallback alDejar;

  /// Con saldo suficiente y sin compra en curso, el botón lo llama.
  final VoidCallback alComprar;

  /// Mientras la compra está en curso: el botón, ocupado.
  final bool comprando;

  const FranjaPrueba({
    super.key,
    required this.nombre,
    required this.precio,
    required this.saldo,
    required this.alDejar,
    required this.alComprar,
    this.comprando = false,
  });

  bool get alcanza => saldo >= precio;

  @override
  Widget build(BuildContext context) {
    final l = NordayCoreLocalizations.of(context)!;
    final t = tokens(context);
    final estilo = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  l.hojaPruebaPrecio(nombre, precio),
                  style: estilo.titleMedium,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              PastillaSaldo(saldo: saldo),
            ],
          ),
          Text(
            alcanza
                ? l.hojaPruebaQuedarian(saldo - precio)
                : l.tiendaTeFaltan(precio - saldo),
            style: estilo.bodyMedium?.copyWith(
              color: alcanza ? t.textMuted : t.streakText,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(48, 48),
                  ),
                  onPressed: comprando ? null : alDejar,
                  child: Text(l.hojaDejar),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                flex: 2,
                child: FilledButton(
                  key: const ValueKey('hoja_comprar'),
                  style: FilledButton.styleFrom(
                    minimumSize: const Size(48, 48),
                    backgroundColor: t.primary,
                    foregroundColor: t.tinta,
                  ),
                  onPressed: alcanza && !comprando ? alComprar : null,
                  child: comprando
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Text(l.hojaComprarPoner),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// La hoja común de Nori: Comer, Vestir y Decorar se hacen igual. Un panel
/// que sube desde abajo DENTRO de la pantalla (no es un `showModalBottomSheet`:
/// la escena de encima se sigue viendo y tocando), con pestañas por sitio y
/// tarjetas en tres columnas.
///
/// Se pone en un `Stack`, pegada abajo, y ocupa como mucho la mitad de la
/// pantalla; con más tarjetas, se desplazan dentro. Quien la monta lleva lo
/// que hay puesto y lo que se prueba, y le pasa [prueba] cuando hay algo que
/// comprar.
///
/// Reglas: nunca una hoja encima de otra (al abrirse una, la anterior llama a
/// su [alCerrar]); Atrás cierra la hoja; cerrarla quita la prueba
/// ([FranjaPrueba.alDejar]). Con «reducir movimiento» aparece sin animar.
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

  /// Debajo de las tarjetas, encima de la franja.
  final Widget? pie;

  /// La franja de prueba, o null si no se prueba nada.
  final FranjaPrueba? prueba;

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
    this.prueba,
    this.alVerNuevas,
    this.alCambiarPestana,
  });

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

  void _cerrar() {
    widget.prueba?.alDejar();
    widget.alCerrar();
  }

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
                      Flexible(child: _rejilla(context, pestana)),
                      if (widget.pie != null) widget.pie!,
                      if (widget.prueba != null) widget.prueba!,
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
    return Padding(
      padding: const EdgeInsets.only(left: 16, top: 4),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(widget.titulo, style: estilo.titleLarge),
                if (widget.subtitulo != null)
                  Text(
                    widget.subtitulo!,
                    style: estilo.bodyMedium?.copyWith(color: t.textMuted),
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
    final t = tokens(context);
    final l = NordayCoreLocalizations.of(context)!;
    return SizedBox(
      height: 48,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        children: [
          for (final p in widget.pestanas)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Semantics(
                button: true,
                selected: p.id == _pestana,
                label: p.hayNuevas ? '${p.nombre}, ${l.hojaNuevo}' : p.nombre,
                child: ExcludeSemantics(
                  child: InkWell(
                    key: ValueKey('hoja_pestana_${p.id}'),
                    borderRadius: BorderRadius.circular(16),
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
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                p.nombre,
                                style: Theme.of(context).textTheme.labelLarge
                                    ?.copyWith(
                                      color: p.id == _pestana
                                          ? t.primary
                                          : t.textMuted,
                                      fontWeight: p.id == _pestana
                                          ? FontWeight.w700
                                          : null,
                                    ),
                              ),
                              if (p.hayNuevas) ...[
                                const SizedBox(width: 6),
                                _Punto(
                                  key: ValueKey('hoja_punto_${p.id}'),
                                  color: t.primary,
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
        ],
      ),
    );
  }

  Widget _rejilla(BuildContext context, PestanaHoja? pestana) {
    final tarjetas = pestana?.ordenadas ?? const <TarjetaHoja>[];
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
      itemCount: tarjetas.length,
      itemBuilder: (context, i) => _TarjetaVista(tarjeta: tarjetas[i]),
    );
  }
}

class _Punto extends StatelessWidget {
  final Color color;
  const _Punto({super.key, required this.color});

  @override
  Widget build(BuildContext context) => Container(
    width: 8,
    height: 8,
    decoration: BoxDecoration(color: color, shape: BoxShape.circle),
  );
}

/// El [EstadoObjeto] de una tarjeta de la hoja.
EstadoObjeto estadoObjetoDeTarjeta(TarjetaHoja t) => switch (t.estado) {
  EstadoTarjeta.nada => const EstadoObjeto(TipoEstadoObjeto.nada),
  EstadoTarjeta.puesta => const EstadoObjeto(TipoEstadoObjeto.equipado),
  EstadoTarjeta.tuya => EstadoObjeto(
    TipoEstadoObjeto.tuyo,
    cantidad: t.cantidad,
  ),
  EstadoTarjeta.enTienda => EstadoObjeto(
    TipoEstadoObjeto.aLaVenta,
    precio: t.precio ?? 0,
  ),
  EstadoTarjeta.probando => const EstadoObjeto(TipoEstadoObjeto.probando),
};

/// El texto de estado de una tarjeta, en el idioma activo.
String textoEstadoTarjeta(
  NordayCoreLocalizations l,
  TarjetaHoja t,
  String locale,
) => estadoObjetoDeTarjeta(t).texto(l, locale);

class _TarjetaVista extends StatelessWidget {
  final TarjetaHoja tarjeta;
  const _TarjetaVista({required this.tarjeta});

  @override
  Widget build(BuildContext context) {
    final l = NordayCoreLocalizations.of(context)!;
    final t = tokens(context);
    final estilo = Theme.of(context).textTheme;
    final objeto = estadoObjetoDeTarjeta(tarjeta);
    final estado = objeto.texto(l, Localizations.localeOf(context).toString());
    final destacada = objeto.destacado;
    final toque = tarjeta.ocupada ? null : tarjeta.alTocar;
    final etiqueta = [
      tarjeta.nombre,
      estado,
      if (tarjeta.detalle != null) tarjeta.detalle!,
      if (tarjeta.nueva) l.hojaNuevo,
    ].join(', ');
    return Semantics(
      button: true,
      enabled: toque != null,
      selected: destacada,
      label: etiqueta,
      onTap: toque,
      child: ExcludeSemantics(
        child: ConstrainedBox(
          constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
          child: Stack(
            fit: StackFit.expand,
            children: [
              SuperficieIdentidad(
                key: ValueKey('tarjeta_${tarjeta.codigo}'),
                onTap: toque,
                relleno: const EdgeInsets.all(6),
                filo: destacada ? BorderSide(color: t.primary, width: 2) : null,
                child: Column(
                  children: [
                    Expanded(child: Center(child: tarjeta.dibujo)),
                    Text(
                      tarjeta.nombre,
                      style: estilo.labelMedium,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      estado,
                      style: estilo.labelSmall?.copyWith(
                        color: objeto.color(t),
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (tarjeta.detalle != null)
                      Text(
                        tarjeta.detalle!,
                        style: estilo.labelSmall?.copyWith(color: t.textMuted),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                  ],
                ),
              ),
              if (tarjeta.nueva)
                Positioned(
                  top: 6,
                  right: 6,
                  child: _Punto(
                    key: ValueKey('punto_${tarjeta.codigo}'),
                    color: t.primary,
                  ),
                ),
              if (tarjeta.ocupada)
                const Positioned.fill(
                  child: Center(
                    child: SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
