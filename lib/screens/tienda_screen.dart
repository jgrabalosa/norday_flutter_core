import 'dart:async';
import 'dart:math' show max;

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../l10n/norday_core_localizations.dart';
import '../l10n/catalogos_core.dart';
import '../l10n/mensajes_error.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../models/escaparate_tienda.dart';
import '../models/estado_objeto.dart';
import '../models/precio_tienda.dart';
import '../services/api_error.dart';
import '../services/analytics_service.dart';
import '../services/api_service_core.dart';
import '../services/celebracion_service.dart';
import '../theme/app_theme.dart';
import '../theme/comidas.dart';
import '../theme/casa_nori.dart';
import '../theme/identidad_paleta.dart';
import '../theme/identidades_paleta.dart';
import '../theme/avatares.dart';
import '../theme/equipamiento.dart';
import '../theme/prendas.dart';
import '../widgets/ayuda_campo.dart';
import '../widgets/burbuja_contexto.dart';
import '../widgets/cuarto_en_pequeno.dart';
import '../widgets/fondo_identidad.dart';
import '../widgets/nori_vestida.dart';
import '../widgets/objeto/boton_precio.dart';
import '../widgets/objeto/cabecera_coleccion.dart';
import '../widgets/objeto/dibujo_objeto.dart';
import '../widgets/objeto/icono_moneda.dart';
import '../widgets/objeto/insignia_tienda.dart';
import '../widgets/objeto/pastilla_saldo.dart';
import '../widgets/objeto/pestanas_objeto.dart';
import '../widgets/objeto/titulo_plegable.dart';
import '../widgets/objeto/tarjeta_objeto.dart';
import '../widgets/objeto_casa.dart';
import '../widgets/preview_identidad_tienda.dart';
import '../widgets/skeleton.dart';
import '../widgets/superficie_identidad.dart';
import '../widgets/dibujo_comida.dart';
import '../widgets/estado_error.dart';

class TiendaScreen extends StatefulWidget {
  final int usuarioId;

  /// El escaparate (T-069a1): el saldo pequeño en la cabecera, la franja
  /// «Temporada» y cuatro pestañas (Nori, Casa, Identidades y
  /// Comida y pausas). Por defecto, `false`: la tienda de siempre, con el
  /// saldo grande y el «Catálogo» de una lista. Focus usa la tienda de siempre
  /// y no tiene casa, así que el catálogo de siempre no enseña fondos ni objetos
  /// (van al escaparate y a Decorar).
  final bool escaparate;

  /// Cómo volver a la pantalla de Nori: «Ponérmelo ahora» de una prenda o de
  /// una pieza de la casa vuelve con esto al cuarto; quien abre la tienda lo
  /// cierra (p. ej. hace `pop`).
  final VoidCallback? alIrANori;

  /// La pestaña en la que se abre el escaparate (T-070a). Solo cuenta con
  /// `escaparate: true`; sin ella, Nori.
  final PestanaTienda? pestanaInicial;

  /// La casilla del filtro de Casa con la que se abre el escaparate (T-155:
  /// «Más en la tienda» de Decorar). Solo cuenta con `escaparate: true`; si esa
  /// casilla no tiene nada, «Todas». Las colecciones con algo de esa casilla
  /// salen abiertas, sin guardarlo, hasta que se toque su cabecera.
  final String? casillaInicial;

  const TiendaScreen({
    super.key,
    required this.usuarioId,
    this.escaparate = false,
    this.alIrANori,
    this.pestanaInicial,
    this.casillaInicial,
  });

  /// Seams de test: todo lo que la tienda pide al backend pasa por aquí (y por
  /// los de `Equipamiento` al equipar). En producción, `ApiServiceCore`.
  @visibleForTesting
  static Future<int> Function(int) obtenerSaldo = ApiServiceCore.getSaldoPuntos;

  @visibleForTesting
  static Future<List<dynamic>> Function() obtenerCatalogo =
      ApiServiceCore.getCatalogoProductos;

  @visibleForTesting
  static Future<List<dynamic>> Function(int) obtenerInventario =
      ApiServiceCore.getInventarioProductos;

  @visibleForTesting
  static Future<List<String>> Function(int, int) comprar =
      ApiServiceCore.comprarProducto;

  /// La marca en `SharedPreferences` de la pista de la primera vez. Los tests
  /// la preparan con `SharedPreferences.setMockInitialValues`.
  static const clavePistaVista = 'pista_vista_tienda';

  /// La clave en `SharedPreferences` de si la franja está abierta (T-156).
  static const claveFranjaAbierta = 'tienda_abierta_franja';

  /// La clave de si la colección [codigo] está abierta en la pestaña Casa.
  static String claveColeccionAbierta(String codigo) =>
      'tienda_abierta_coleccion_$codigo';

  /// Al abrir la Tienda por primera vez (H6, Quim, 9-dic): Brote y Básica,
  /// plegadas; la franja y lo demás (la temporada), abiertos.
  static const coleccionesPlegadasDeEntrada = {'CASA', 'BROTE'};

  /// Seam de test: la fecha del móvil, con la que se elige la oferta vigente.
  @visibleForTesting
  static DateTime Function() ahora = DateTime.now;

  @visibleForTesting
  static void reiniciarParaTest() {
    obtenerSaldo = ApiServiceCore.getSaldoPuntos;
    obtenerCatalogo = ApiServiceCore.getCatalogoProductos;
    obtenerInventario = ApiServiceCore.getInventarioProductos;
    comprar = ApiServiceCore.comprarProducto;
    ahora = DateTime.now;
  }

  @override
  State<TiendaScreen> createState() => _TiendaScreenState();
}

class _TiendaScreenState extends State<TiendaScreen>
    with SingleTickerProviderStateMixin {
  bool _loading = true;

  /// Ya cargó bien alguna vez; solo si no, un fallo sale como pantalla de error.
  bool _cargada = false;

  /// El fallo de la primera carga (T-180a).
  Object? _errorCarga;

  /// Las pestañas del escaparate. Solo existen con `escaparate: true`.
  TabController? _pestanas;
  int _saldo = 0;
  List<dynamic> _catalogo = [];
  // productoId -> {cantidad, equipado}
  Map<int, Map<String, dynamic>> _inventario = {};
  int? _procesando;

  /// La Nori pequeña de cada prenda la lleva puesta ella sola: un notifier
  /// fijo por prenda, para que `NoriVestida` no vuelva a pedir sus ficheros
  /// en cada repintado.
  final Map<String, ValueNotifier<Map<String, String>>> _soloPrenda = {};

  /// La pista de la primera vez está a la vista.
  bool _pistaVisible = false;

  /// Ya se decidió si sale (una sola vez por apertura de la pantalla): las
  /// recargas tras comprar o equipar no vuelven a preguntar.
  bool _pistaDecidida = false;

  /// La casilla elegida en el filtro de la pestaña Casa; `null`, todas.
  String? _filtroCasilla;

  /// El filtro que se aplica de verdad (el elegido, si esa casilla tiene algo);
  /// lo apunta `_contenidoCasa` al pintar.
  String? _filtroEfectivo;

  /// Las cabeceras de Casa que se han tocado en esta apertura (T-155): ya no
  /// las abre la casilla inicial.
  final Set<String> _tocadas = {};

  /// Qué cabeceras plegables están abiertas (T-156): la franja y cada colección
  /// de la pestaña Casa, por su clave de `SharedPreferences`. Lo que no está,
  /// lleva lo de entrada.
  final Map<String, bool> _abiertas = {};
  bool _abiertasLeidas = false;

  /// Avisa a la ficha abierta de que algo cambió (saldo, inventario o una
  /// compra en curso): la hoja no se reconstruye con el `setState` de la
  /// pantalla.
  final ValueNotifier<int> _cambios = ValueNotifier(0);

  @override
  void dispose() {
    for (final n in _soloPrenda.values) {
      n.dispose();
    }
    _cambios.dispose();
    _pestanas?.dispose();
    super.dispose();
  }

  /// Iconografía por categoría, en Lucide como todo el resto de la app. Antes
  /// eran emoji, que los pinta la fuente del sistema: cambian de dibujo, de
  /// color y de peso entre Android, iOS y versión, así que no se pueden alinear
  /// con ninguna identidad ni con el resto de iconos.
  static const iconosCategoria = {
    'Tema': LucideIcons.palette,
    'Protección': LucideIcons.shield,
    'Avatar': LucideIcons.userRound,
    // Sin esta entrada, la comida caía en iconoCategoriaDesconocida y se
    // dibujaba con la caja genérica. La categoría la manda el backend con
    // la C mayúscula: 'Consumible', no 'CONSUMIBLE' (eso es el `tipo`).
    'Consumible': LucideIcons.apple,
  };

  /// Una categoría que este cliente aún no conozca — el catálogo lo manda el
  /// backend y puede crecer sin que la app se entere.
  static const iconoCategoriaDesconocida = LucideIcons.package;

  @override
  void initState() {
    super.initState();
    if (widget.escaparate) {
      _pestanas = TabController(
        length: PestanaTienda.values.length,
        vsync: this,
        initialIndex: widget.pestanaInicial?.index ?? 0,
      );
      _filtroCasilla = widget.casillaInicial;
    }
    _cargarDatos();
  }

  Future<void> _cargarDatos() async {
    try {
      final saldo = await TiendaScreen.obtenerSaldo(widget.usuarioId);
      final catalogo = await TiendaScreen.obtenerCatalogo();
      final inventario = await TiendaScreen.obtenerInventario(widget.usuarioId);

      final mapaInventario = <int, Map<String, dynamic>>{};
      for (final up in inventario) {
        final productoId = up['producto']['productoId'] as int;
        mapaInventario[productoId] = {
          'cantidad': up['cantidad'],
          'equipado': up['equipado'],
        };
      }

      // Antes de pintar: el primer fotograma ya sale como lo dejó el usuario.
      await _leerAbiertas();

      if (!mounted) return;
      setState(() {
        _saldo = saldo;
        _catalogo = catalogo;
        _inventario = mapaInventario;
        _loading = false;
        _cargada = true;
        _errorCarga = null;
      });
      _cambios.value++;
      await _decidirPista();
    } catch (e) {
      if (!mounted) return;
      if (_cargada) {
        // Ya había datos (p. ej. la recarga tras comprar): se quedan y se avisa.
        setState(() => _loading = false);
        _mostrarError(e);
      } else {
        setState(() {
          _loading = false;
          _errorCarga = e;
        });
      }
    }
  }

  /// «Reintentar» del error de carga.
  void _reintentar() {
    setState(() {
      _loading = true;
      _errorCarga = null;
    });
    _cargarDatos();
  }

  /// Sale si es la primera vez (no hay marca en `SharedPreferences`), y sólo
  /// con la tienda cargada: con error no se llama. La marca se guarda al
  /// mostrarla, no al cerrarla: si se sale sin tocarla, no se repite.
  Future<void> _decidirPista() async {
    if (_pistaDecidida) return;
    _pistaDecidida = true;
    try {
      final prefs = await SharedPreferences.getInstance();
      if (prefs.getBool(TiendaScreen.clavePistaVista) ?? false) return;
      await prefs.setBool(TiendaScreen.clavePistaVista, true);
      if (!mounted) return;
      setState(() => _pistaVisible = true);
      // Sin `await`: `pistaVista` no lanza y la tienda no espera a nadie.
      unawaited(AnalyticsCore.pistaVista('tienda'));
    } catch (e) {
      debugPrint('Tienda: no se pudo decidir la pista: $e');
    }
  }

  Future<void> _comprar(int productoId) async {
    setState(() => _procesando = productoId);
    _cambios.value++;
    List<String> logros = const [];
    try {
      logros = await TiendaScreen.comprar(widget.usuarioId, productoId);
      await _cargarDatos();
    } on ApiException catch (e) {
      if (e.codigoEstado == 409) {
        // Fuera de temporada, hay que actualizar la app o ya es tuyo (otro
        // móvil, un doble toque). No es un fallo de red: se dice con un texto
        // propio (el del backend va en un solo idioma) y la tienda se pone al
        // día. Cerca de medianoche el catálogo (UTC) y la compra (zona del
        // usuario) pueden no coincidir.
        if (mounted) {
          _avisar(NordayCoreLocalizations.of(context)!.tiendaCompraRechazada);
        }
        await _cargarDatos();
      } else if (e.codigoEstado == 400) {
        // Saldo insuficiente (el saldo cambió en otro móvil). No se mira el
        // texto del mensaje: se recarga para que el botón pase a «Te faltan N
        // puntos» y se sigue diciendo el error genérico.
        _mostrarError(e);
        await _cargarDatos();
      } else {
        _mostrarError(e);
      }
    } catch (e) {
      _mostrarError(e);
    } finally {
      if (mounted) {
        setState(() => _procesando = null);
        _cambios.value++;
      }
    }
    // Después de recargar, para que al cerrar el diálogo la tienda ya muestre
    // el producto como poseído. Y fuera del try: si falla la recarga, la
    // compra sí ocurrió y su logro se celebra igual.
    if (mounted) await CelebracionService.mostrar(logros);
  }

  /// Pone [productoId]. Devuelve si el backend lo aceptó (un fallo ya se ha
  /// dicho en pantalla).
  Future<bool> _equipar(
    int productoId,
    String? codigo,
    String categoria,
  ) async {
    // Sin la casilla que necesita (el despertador sin mesilla) no se pone.
    if (codigo != null &&
        casillasCasa.contains(categoria) &&
        !casillaDisponible(categoria, casaEquipadaNotifier.value)) {
      _avisar(NordayCoreLocalizations.of(context)!.casaNecesitaMesilla);
      return false;
    }
    setState(() => _procesando = productoId);
    _cambios.value++;
    List<String> logros = const [];
    var puesto = false;
    try {
      if (categoria == 'Tema') {
        logros = await Equipamiento.equiparTema(
          widget.usuarioId,
          productoId,
          codigo,
        );
      } else if (categoria == 'Avatar') {
        await Equipamiento.equiparAvatar(widget.usuarioId, productoId, codigo);
      } else if (sitiosPrenda.contains(categoria) && codigo != null) {
        logros = await Equipamiento.equiparPrenda(
          widget.usuarioId,
          productoId,
          codigo,
          categoria,
        );
      } else if (casillasCasa.contains(categoria) && codigo != null) {
        logros = await Equipamiento.equiparCasa(
          widget.usuarioId,
          productoId,
          codigo,
          categoria,
        );
      }
      puesto = true;
      await _cargarDatos();
    } catch (e) {
      _mostrarError(e);
    } finally {
      if (mounted) {
        setState(() => _procesando = null);
        _cambios.value++;
      }
    }
    // Fuera del try y tras recargar, igual que en _comprar: si falla la
    // recarga, el equipado sí ocurrió y su logro se celebra igual.
    if (mounted) await CelebracionService.mostrar(logros);
    return puesto;
  }

  /// «Ponérmelo ahora» (D-98): lo pone, cierra la ficha y, si es de la casa o
  /// una prenda y quien abrió la tienda sabe volver a Nori (`alIrANori`), lleva
  /// al cuarto, donde ya se ve puesto. Una identidad o un avatar se quedan en
  /// la tienda, ya puestos.
  Future<void> _ponermeloAhora(BuildContext hoja, Map producto) async {
    final categoria = producto['categoria'] as String;
    final puesto = await _equipar(
      producto['productoId'] as int,
      producto['codigo'] as String?,
      categoria,
    );
    if (!puesto || !mounted) return;
    if (hoja.mounted) Navigator.pop(hoja);
    final alCuarto =
        casillasCasa.contains(categoria) || sitiosPrenda.contains(categoria);
    if (alCuarto) widget.alIrANori?.call();
  }

  void _avisar(String texto) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(texto)));
  }

  void _mostrarError(Object e) {
    if (mounted) {
      MensajesError.enSnackBar(
        context,
        e,
        generico: NordayCoreLocalizations.of(context)!.tiendaError,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = tokens(context);
    final l = NordayCoreLocalizations.of(context)!;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        actions: widget.escaparate ? [_saldoCabecera(t)] : null,
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(l.tiendaTitulo),
            AyudaCampo(
              id: 'tienda',
              texto: l.tiendaAyuda,
              etiquetaSemantica: l.tiendaAyudaEtiqueta,
              superindice: true,
            ),
          ],
        ),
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
                ? _esqueletoTienda()
                : _errorCarga != null
                ? EstadoError(
                    texto: MensajesError.de(
                      context,
                      _errorCarga!,
                      generico: l.tiendaError,
                    ),
                    alReintentar: _reintentar,
                  )
                : widget.escaparate
                ? _cuerpoEscaparate(l, t)
                : RefreshIndicator(
                    onRefresh: _cargarDatos,
                    child: ListView(
                      padding: const EdgeInsets.all(16),
                      children: [
                        SuperficieIdentidad(
                          protagonista: true,
                          opacidadSuperficie: 0.75,
                          relleno: const EdgeInsets.all(20),
                          child: Column(
                            children: [
                              const IconoMoneda(lado: 40),
                              const SizedBox(height: 8),
                              Text(
                                '$_saldo',
                                style: Theme.of(context).textTheme.displaySmall
                                    ?.copyWith(color: t.text),
                              ),
                              Text(
                                l.puntos,
                                style: Theme.of(context).textTheme.bodySmall
                                    ?.copyWith(color: t.textMuted),
                              ),
                            ],
                          ),
                        ),
                        if (_pistaVisible) ...[
                          const SizedBox(height: 8),
                          GestureDetector(
                            onTap: () => setState(() => _pistaVisible = false),
                            child: BurbujaContexto(texto: l.tiendaPista),
                          ),
                        ],
                        ..._seccionNori(l, t),
                        const SizedBox(height: 16),
                        Text(
                          l.tiendaCatalogo,
                          style: Theme.of(
                            context,
                          ).textTheme.headlineSmall?.copyWith(color: t.text),
                        ),
                        const SizedBox(height: 8),
                        // Los fondos y los objetos no salen aquí: se ven en el
                        // escaparate y en Decorar (Focus usa esta tienda y no
                        // tiene casa).
                        for (final producto in _catalogo)
                          if (!esPrenda(producto as Map) &&
                              !esDeCasa(producto) &&
                              _precioHoy(producto) != null)
                            _productoCard(l, producto, t),
                      ],
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  /// El saldo pequeño de la cabecera del escaparate.
  Widget _saldoCabecera(TokensContextuales t) => Padding(
    padding: const EdgeInsets.only(right: 16),
    child: Center(child: PastillaSaldo(saldo: _saldo)),
  );

  /// El escaparate (T-069a1): la pista, la franja «Temporada» y las cuatro
  /// pestañas. La compra se hace en la pestaña, no en la franja.
  /// Esqueleto de la carga inicial: imita el escaparate (franja, pestañas y
  /// rejilla de 3 columnas) o la tienda antigua (saldo y lista).
  Widget _esqueletoTienda() {
    if (!widget.escaparate) {
      return const SkeletonPulso(
        key: Key('esqueleto_tienda'),
        child: SingleChildScrollView(
          physics: NeverScrollableScrollPhysics(),
          padding: EdgeInsets.all(16),
          child: Column(
            children: [
              SkeletonBox(height: 120, radius: AppRadius.lg),
              SizedBox(height: 8),
              SkeletonCard(),
              SkeletonCard(),
              SkeletonCard(),
              SkeletonCard(),
            ],
          ),
        ),
      );
    }
    Widget fila() => const Row(
      children: [
        Expanded(child: SkeletonBox(height: 112, radius: AppRadius.lg)),
        SizedBox(width: 8),
        Expanded(child: SkeletonBox(height: 112, radius: AppRadius.lg)),
        SizedBox(width: 8),
        Expanded(child: SkeletonBox(height: 112, radius: AppRadius.lg)),
      ],
    );
    return SkeletonPulso(
      key: const Key('esqueleto_tienda'),
      child: SingleChildScrollView(
        physics: const NeverScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        child: Column(
          children: [
            const SkeletonBox(height: 168, radius: AppRadius.lg),
            const SizedBox(height: 8),
            // Las pestañas reales se desplazan en horizontal; en 360 de ancho
            // las cuatro no caben (344 > 328), así que esta fila también.
            const SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              physics: NeverScrollableScrollPhysics(),
              child: Row(
                children: [
                  SkeletonBox(width: 80, height: 32, radius: AppRadius.capsula),
                  SizedBox(width: 8),
                  SkeletonBox(width: 80, height: 32, radius: AppRadius.capsula),
                  SizedBox(width: 8),
                  SkeletonBox(width: 80, height: 32, radius: AppRadius.capsula),
                  SizedBox(width: 8),
                  SkeletonBox(width: 80, height: 32, radius: AppRadius.capsula),
                ],
              ),
            ),
            const SizedBox(height: 8),
            fila(),
            const SizedBox(height: 8),
            fila(),
          ],
        ),
      ),
    );
  }

  Widget _cuerpoEscaparate(NordayCoreLocalizations l, TokensContextuales t) {
    final pestanas = _pestanas!;
    final franja = franjaEscaparate(_catalogo, TiendaScreen.ahora());
    // Las novedades no se enseñan por ahora (H5, Quim, 9-dic): todo sale junto
    // en la 2.0. `franjaEscaparate` las sigue calculando.
    final hayFranja = franja.deTemporada.isNotEmpty;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (_pistaVisible)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: GestureDetector(
              onTap: () => setState(() => _pistaVisible = false),
              child: BurbujaContexto(texto: l.tiendaPista),
            ),
          ),
        if (hayFranja)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: _franja(l, t, franja),
          ),
        // La elegida sigue al controlador (también al deslizar el
        // `TabBarView`); tocar una llama a `animateTo`.
        AnimatedBuilder(
          animation: pestanas,
          builder: (context, _) => PestanasObjeto(
            prefijoClave: 'tienda_',
            pestanas: [
              PestanaObjeto(
                id: PestanaTienda.nori.name,
                nombre: l.tiendaPestanaNori,
              ),
              PestanaObjeto(
                id: PestanaTienda.casa.name,
                nombre: l.tiendaPestanaCasa,
              ),
              PestanaObjeto(
                id: PestanaTienda.identidades.name,
                nombre: l.tiendaPestanaIdentidades,
              ),
              PestanaObjeto(
                id: PestanaTienda.comida.name,
                nombre: l.tiendaPestanaComida,
              ),
            ],
            elegida: PestanaTienda.values[pestanas.index].name,
            alElegir: (id) => pestanas.animateTo(
              PestanaTienda.values.indexWhere((p) => p.name == id),
            ),
          ),
        ),
        Expanded(
          child: TabBarView(
            controller: pestanas,
            children: [
              for (final pestana in PestanaTienda.values)
                _pestanaEscaparate(l, t, pestana),
            ],
          ),
        ),
      ],
    );
  }

  /// Una pestaña del escaparate: lo que está a la venta hoy de esa pestaña.
  /// Sin nada, un texto corto.
  Widget _pestanaEscaparate(
    NordayCoreLocalizations l,
    TokensContextuales t,
    PestanaTienda pestana,
  ) {
    final productos = [
      for (final p in _catalogo)
        if (p is Map && pestanaDe(p) == pestana && _precioHoy(p) != null) p,
    ];
    final List<Widget> contenido = switch (pestana) {
      PestanaTienda.nori => _contenidoNori(t, productos),
      PestanaTienda.casa => _contenidoCasa(l, t, productos),
      _ => productos.isEmpty ? const [] : [_rejilla(productos)],
    };
    return RefreshIndicator(
      onRefresh: _cargarDatos,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: contenido.isEmpty
            ? [
                Padding(
                  padding: const EdgeInsets.only(top: 24),
                  child: Column(
                    children: [
                      Image.asset(
                        'assets/tienda/tienda_vacia.png',
                        package: 'norday_flutter_core',
                        height: 160,
                        excludeFromSemantics: true,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        l.tiendaPestanaVacia,
                        textAlign: TextAlign.center,
                        style: Theme.of(
                          context,
                        ).textTheme.bodyMedium?.copyWith(color: t.textMuted),
                      ),
                    ],
                  ),
                ),
              ]
            : contenido,
      ),
    );
  }

  /// El código de la colección básica de la casa: las piezas del primer día.
  static const coleccionBasica = 'CASA';

  /// Los productos por colección, en el orden en que llegan; los que no tienen
  /// colección, con la clave `null`.
  Map<String?, List<Map>> _porColeccion(List<Map> productos) {
    final grupos = <String?, List<Map>>{};
    for (final p in productos) {
      final c = p['coleccion'];
      grupos.putIfAbsent(c is String ? c : null, () => []).add(p);
    }
    return grupos;
  }

  /// El título de un grupo de la rejilla.
  Widget _tituloGrupo(TokensContextuales t, String texto, {Key? key}) =>
      Padding(
        key: key,
        padding: const EdgeInsets.only(top: 8, bottom: 8),
        child: Text(
          texto,
          style: Theme.of(
            context,
          ).textTheme.titleSmall?.copyWith(color: t.textMuted),
        ),
      );

  /// La pestaña Nori (D-98): las prendas en rejilla, por colección en el orden
  /// del catálogo y las que no tienen colección al final. Una colección que
  /// este cliente no sabe nombrar va sin título, nunca con el código crudo.
  List<Widget> _contenidoNori(TokensContextuales t, List<Map> productos) {
    final grupos = _porColeccion(productos);
    final sinColeccion = grupos.remove(null);
    return [
      for (final MapEntry(key: codigo, value: lista) in grupos.entries) ...[
        if (CatalogosCore.coleccion(context, codigo, '') case final nombre
            when nombre.isNotEmpty)
          _tituloGrupo(t, nombre),
        _rejilla(lista),
      ],
      if (sinColeccion != null) ...[
        const SizedBox(height: 8),
        _rejilla(sinColeccion),
      ],
    ];
  }

  /// La pestaña Casa (D-98): arriba, el filtro por casilla (solo las casillas
  /// con algo); debajo, una rejilla por colección con «N de M tuyas» o «tuya
  /// entera», las que no tienen colección después y la básica plegada al
  /// final («Ver las N»).
  List<Widget> _contenidoCasa(
    NordayCoreLocalizations l,
    TokensContextuales t,
    List<Map> productos,
  ) {
    if (productos.isEmpty) return const [];
    final casillas = [
      for (final sitio in casillasCasa)
        if (productos.any((p) => p['categoria'] == sitio)) sitio,
    ];
    final filtro = casillas.contains(_filtroCasilla) ? _filtroCasilla : null;
    _filtroEfectivo = filtro;
    bool pasa(Map p) => filtro == null || p['categoria'] == filtro;
    final grupos = _porColeccion(productos);
    final basica = grupos.remove(coleccionBasica);
    final sinColeccion = grupos.remove(null);
    return [
      if (casillas.length > 1) _filtroCasillas(l, casillas, filtro),
      for (final MapEntry(key: codigo, value: lista) in grupos.entries)
        ..._grupoCasa(l, t, codigo, lista, pasa),
      if (sinColeccion != null) ..._grupoCasa(l, t, null, sinColeccion, pasa),
      if (basica != null) ..._grupoCasa(l, t, coleccionBasica, basica, pasa),
    ];
  }

  /// Las fichas del filtro por casilla: «Todas» y una por casilla con algo.
  Widget _filtroCasillas(
    NordayCoreLocalizations l,
    List<String> casillas,
    String? filtro,
  ) {
    return SingleChildScrollView(
      key: const ValueKey('tienda_filtro_casillas'),
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        children: [
          for (final sitio in <String?>[null, ...casillas])
            Padding(
              padding: const EdgeInsetsDirectional.only(end: 8),
              child: ChoiceChip(
                key: ValueKey('tienda_filtro_${sitio ?? 'todas'}'),
                label: Text(
                  sitio == null ? l.tiendaFiltroTodas : nombreCasilla(l, sitio),
                ),
                selected: filtro == sitio,
                onSelected: (_) => setState(() => _filtroCasilla = sitio),
              ),
            ),
        ],
      ),
    );
  }

  /// Una colección de la pestaña Casa: su título con lo que ya es tuyo (sobre
  /// la colección entera, no solo lo filtrado) y su rejilla con lo que pasa
  /// el filtro. Sin nada que pase el filtro, no sale. Con nombre, se pliega
  /// desde su cabecera (T-156); el filtro no abre ni pliega nada.
  List<Widget> _grupoCasa(
    NordayCoreLocalizations l,
    TokensContextuales t,
    String? codigo,
    List<Map> lista,
    bool Function(Map) pasa,
  ) {
    final visibles = [
      for (final p in lista)
        if (pasa(p)) p,
    ];
    if (visibles.isEmpty) return const [];
    final tuyas = lista
        .where((p) => _inventario.containsKey(p['productoId']))
        .length;
    final nombre = codigo == null
        ? ''
        : CatalogosCore.coleccion(context, codigo, '');
    final cuenta = tuyas == lista.length
        ? l.tiendaColeccionEntera
        : l.tiendaColeccionTuyas(tuyas, lista.length);
    final imagen = switch (codigo) {
      coleccionBasica => 'coleccion_basica.png',
      'BROTE' => 'coleccion_brote.png',
      _ => null,
    };
    final lineaCuenta = cuenta.isEmpty
        ? cuenta
        : cuenta[0].toUpperCase() + cuenta.substring(1);
    // Sin nombre no hay cabecera que toque: ni se pliega.
    if (codigo == null || nombre.isEmpty) return [_rejilla(visibles)];
    final clave = TiendaScreen.claveColeccionAbierta(codigo);
    final deEntrada = !TiendaScreen.coleccionesPlegadasDeEntrada.contains(
      codigo,
    );
    final abierta = _abiertaColeccion(clave, deEntrada: deEntrada);
    void alternar() => _alternarColeccion(clave, deEntrada);
    return [
      if (imagen != null)
        Padding(
          padding: const EdgeInsets.only(
            top: AppSpacing.sm,
            bottom: AppSpacing.sm,
          ),
          child: CabeceraColeccion(
            key: ValueKey('tienda_coleccion_$codigo'),
            imagen: imagen,
            nombre: nombre,
            linea: lineaCuenta,
            abierta: abierta,
            pistaAbrir: l.tiendaDesplegar,
            pistaPlegar: l.tiendaPlegar,
            alTocar: alternar,
          ),
        )
      else
        TituloPlegable(
          key: ValueKey('tienda_coleccion_$codigo'),
          texto: '$nombre · $cuenta',
          abierta: abierta,
          alTocar: alternar,
          pistaAbrir: l.tiendaDesplegar,
          pistaPlegar: l.tiendaPlegar,
          estilo: Theme.of(context).textTheme.titleSmall,
          color: t.textMuted,
        ),
      _plegable(abierta, _rejilla(visibles)),
    ];
  }

  /// Lo que se pliega (T-156): su altura se anima hacia arriba; plegado, no
  /// queda nada. Con «reducir movimiento», sin animar. `easeOutCubic` y no la
  /// curva de la identidad: en Dulce rebota y una altura que rebota hace saltar
  /// la lista.
  Widget _plegable(bool abierta, Widget hijo, {Key? key}) {
    final duracion = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : identidad(context).duracionTransicion;
    final contenido = abierta ? hijo : const SizedBox(width: double.infinity);
    // Con «reducir movimiento», sin `AnimatedSize`: con duración cero su
    // controlador avisa durante el `performLayout` y salta una aserción.
    if (duracion == Duration.zero) {
      return KeyedSubtree(key: key, child: contenido);
    }
    return ClipRect(
      child: AnimatedSize(
        key: key,
        alignment: Alignment.topCenter,
        duration: duracion,
        curve: Curves.easeOutCubic,
        child: contenido,
      ),
    );
  }

  /// Si la cabecera [clave] está abierta: lo que dejó el usuario o, sin nada,
  /// lo de entrada.
  bool _abierta(String clave, {required bool deEntrada}) =>
      _abiertas[clave] ?? deEntrada;

  /// Pliega o despliega [clave] y lo recuerda. Si no se puede guardar, en la
  /// pantalla cambia igual.
  /// Una colección de Casa: con la casilla inicial (T-155) puesta en el filtro,
  /// abierta mientras no se toque su cabecera; si no, como [_abierta]. Al
  /// grupo solo se llega si tiene algo que pasa el filtro.
  bool _abiertaColeccion(String clave, {required bool deEntrada}) {
    final porCasilla =
        widget.casillaInicial != null &&
        _filtroEfectivo == widget.casillaInicial &&
        !_tocadas.contains(clave);
    return porCasilla || _abierta(clave, deEntrada: deEntrada);
  }

  void _alternarColeccion(String clave, bool deEntrada) {
    final nuevo = !_abiertaColeccion(clave, deEntrada: deEntrada);
    _tocadas.add(clave);
    setState(() => _abiertas[clave] = nuevo);
    unawaited(_guardarAbierta(clave, nuevo));
  }

  void _alternar(String clave, bool deEntrada) {
    final nuevo = !_abierta(clave, deEntrada: deEntrada);
    setState(() => _abiertas[clave] = nuevo);
    unawaited(_guardarAbierta(clave, nuevo));
  }

  Future<void> _guardarAbierta(String clave, bool valor) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(clave, valor);
    } catch (e) {
      debugPrint('Tienda: no se pudo guardar $clave: $e');
    }
  }

  /// Lee lo que dejó el usuario (una sola vez por apertura). Un fallo deja lo
  /// de entrada.
  Future<void> _leerAbiertas() async {
    if (_abiertasLeidas) return;
    _abiertasLeidas = true;
    try {
      final prefs = await SharedPreferences.getInstance();
      for (final k in prefs.getKeys()) {
        if (!k.startsWith('tienda_abierta_')) continue;
        final v = prefs.getBool(k);
        if (v != null) _abiertas[k] = v;
      }
    } catch (e) {
      debugPrint('Tienda: no se pudo leer lo plegado: $e');
    }
  }

  /// La rejilla de 3 columnas del escaparate (D-98), con las mismas tarjetas
  /// que las hojas del cuarto. Va dentro de la lista de la pestaña: no
  /// desplaza por su cuenta.
  Widget _rejilla(List<Map> productos) => GridView.builder(
    shrinkWrap: true,
    physics: const NeverScrollableScrollPhysics(),
    padding: const EdgeInsets.only(bottom: 8),
    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
      crossAxisCount: 3,
      mainAxisSpacing: 8,
      crossAxisSpacing: 8,
      mainAxisExtent: 112,
    ),
    itemCount: productos.length,
    itemBuilder: (_, i) => _tarjetaRejilla(productos[i]),
  );

  bool _esConsumible(Map producto) => producto['tipo'] == 'CONSUMIBLE';

  /// El estado de un producto en el escaparate. Lo consumible nunca es
  /// «Tuyo»: se puede volver a comprar (cuántos tienes va en el detalle).
  EstadoObjeto _estadoDe(Map producto) {
    final info = _inventario[producto['productoId']];
    final precio = _precioHoy(producto)!;
    final consumible = _esConsumible(producto);
    return EstadoObjeto.de(
      precio: precio.precio,
      saldo: _saldo,
      tuyo: !consumible && info != null,
      equipado: !consumible && info?['equipado'] == true,
      hasta: precio.hasta,
    );
  }

  /// «×N» de lo consumible que ya tienes; `null` en lo demás.
  String? _detalleDe(NordayCoreLocalizations l, Map producto) {
    final cantidad = _cantidadDe(producto);
    return cantidad == null ? null : l.objetoPor(cantidad);
  }

  /// Lo mismo para TalkBack: «Tienes N».
  String? _detalleLectorDe(NordayCoreLocalizations l, Map producto) {
    final cantidad = _cantidadDe(producto);
    return cantidad == null ? null : l.objetoTienes(cantidad);
  }

  int? _cantidadDe(Map producto) {
    if (!_esConsumible(producto)) return null;
    final cantidad = _inventario[producto['productoId']]?['cantidad'];
    return cantidad is int && cantidad > 0 ? cantidad : null;
  }

  String _nombreDe(Map producto) => CatalogosCore.producto(
    context,
    producto['codigo'] as String?,
    producto['nombre'] as String? ?? '',
  );

  /// Una tarjeta de la rejilla: no compra; al tocarla, la ficha.
  Widget _tarjetaRejilla(Map producto) {
    final l = NordayCoreLocalizations.of(context)!;
    final productoId = producto['productoId'] as int;
    return TarjetaObjeto.compacta(
      key: ValueKey('tienda_objeto_$productoId'),
      clave: 'tienda_$productoId',
      nombre: _nombreDe(producto),
      dibujo: DibujoObjeto(
        codigo: producto['codigo'] as String?,
        categoria: producto['categoria'] as String,
      ),
      estado: _estadoDe(producto),
      detalle: _detalleDe(l, producto),
      detalleLector: _detalleLectorDe(l, producto),
      ocupada: _procesando == productoId,
      alTocar: () => _abrirFicha(producto),
    );
  }

  /// La ficha de un producto (D-98): una hoja desde abajo con su vista, su
  /// estado y una sola acción, `BotonPrecio` (sin «Probar»: la ficha ya lo
  /// enseña). Sigue abierta tras comprar y pasa a «Tuyo» con el saldo nuevo;
  /// «Seguir mirando» la cierra.
  void _abrirFicha(Map producto) {
    final productoId = producto['productoId'] as int;
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (hoja) => ValueListenableBuilder<int>(
        valueListenable: _cambios,
        builder: (context, _, _) {
          // Tras recargar, el producto es otro objeto: se busca de nuevo.
          final actual = _catalogo.firstWhere(
            (p) => p is Map && p['productoId'] == productoId,
            orElse: () => producto,
          );
          return _FichaTienda(
            key: ValueKey('tienda_ficha_$productoId'),
            clave: 'tienda_ficha_$productoId',
            nombre: _nombreDe(actual as Map),
            subtitulo: _subtituloFicha(actual),
            descripcion: CatalogosCore.productoDescripcion(
              context,
              actual['codigo'],
              actual['descripcion'],
            ),
            vista: _vistaFicha(actual),
            estado: _estadoDe(actual),
            detalle: _detalleDe(NordayCoreLocalizations.of(context)!, actual),
            saldo: _saldo,
            comprando: _procesando == productoId,
            alComprar: _sePuedeComprar(actual)
                ? () => _comprar(productoId)
                : null,
            alPonermelo: _sePuedePoner(actual)
                ? () => _ponermeloAhora(hoja, actual)
                : null,
            precio: _precioHoy(actual)?.precio ?? 0,
            alSeguirMirando: () => Navigator.pop(hoja),
          );
        },
      ),
    );
  }

  /// «Ponérmelo ahora»: lo tuyo que no es consumible y no llevas puesto.
  bool _sePuedePoner(Map producto) {
    if (_esConsumible(producto)) return false;
    final info = _inventario[producto['productoId']];
    return info != null && info['equipado'] != true;
  }

  /// Se compra lo que no es tuyo y lo consumible.
  bool _sePuedeComprar(Map producto) =>
      _esConsumible(producto) ||
      !_inventario.containsKey(producto['productoId']);

  /// Debajo del nombre: la colección y, en la casa, la casilla.
  String? _subtituloFicha(Map producto) {
    final l = NordayCoreLocalizations.of(context)!;
    final coleccion = CatalogosCore.coleccion(
      context,
      producto['coleccion'] as String?,
      '',
    );
    final categoria = producto['categoria'] as String;
    final casilla = casillasCasa.contains(categoria)
        ? nombreCasilla(l, categoria)
        : '';
    final partes = [
      if (coleccion.isNotEmpty) coleccion,
      if (casilla.isNotEmpty) casilla,
    ];
    return partes.isEmpty ? null : partes.join(' · ');
  }

  /// Lo que enseña la ficha: una identidad, su vista previa; una pieza de la
  /// casa, tu cuarto en pequeño con ella puesta; una prenda, Nori llevándola
  /// con lo demás que lleva; lo demás, su dibujo en grande.
  Widget _vistaFicha(Map producto) {
    final codigo = producto['codigo'] as String?;
    final categoria = producto['categoria'] as String;
    final identidad = codigo != null ? catalogoIdentidades[codigo] : null;
    if (identidad != null) return MaquetaPreviewIdentidad(identidad: identidad);
    if (codigo != null && casillasCasa.contains(categoria)) {
      // Tu cuarto con esta pieza en su casilla; si aún no la llevas, con el
      // filo discontinuo de «Probando».
      final casa = casaEquipadaNotifier.value;
      return CuartoEnPequeno(
        casa: {...casa, categoria: codigo},
        casillaProbando: casa[categoria] == codigo ? null : categoria,
      );
    }
    if (codigo != null && sitiosPrenda.contains(categoria)) {
      return _NoriConPrenda(sitio: categoria, codigo: codigo);
    }
    return Center(
      child: DibujoObjeto(codigo: codigo, categoria: categoria, lado: 120),
    );
  }

  /// La franja «Temporada»: una fila con scroll de tarjetas pequeñas de lo de
  /// temporada (las novedades no se enseñan por ahora, H5), plegable desde su
  /// cabecera (T-156).
  Widget _franja(
    NordayCoreLocalizations l,
    TokensContextuales t,
    FranjaEscaparate franja,
  ) {
    final texto = Theme.of(context).textTheme;
    final tarjetas = franja.deTemporada;
    final abierta = _abierta(TiendaScreen.claveFranjaAbierta, deEntrada: true);
    void alternar() => _alternar(TiendaScreen.claveFranjaAbierta, true);
    final coleccion = franja.coleccion == null
        ? ''
        : CatalogosCore.coleccion(context, franja.coleccion, '');
    final hasta = franja.hasta;
    final subtitulo = [
      if (coleccion.isNotEmpty) coleccion,
      if (hasta != null) l.tiendaHastaEl(_fechaCorta(hasta)),
    ].join(' · ');
    final conCabecera = franja.coleccion != null && _cabeceraTemporadaVigente();
    // 168 dp con la letra normal; con letra grande, la tarjeta (nombre, precio
    // e insignia) necesita unos 4 renglones más de alto (T-156).
    final extraLetra = 4 * (MediaQuery.textScalerOf(context).scale(14) - 14);
    final fila = SizedBox(
      height: 168 + max(0.0, extraLetra),
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: tarjetas.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (_, i) => _tarjetaFranja(
          l,
          t,
          tarjetas[i],
          nueva: franja.novedades.contains(tarjetas[i]),
          deTemporada: franja.deTemporada.contains(tarjetas[i]),
        ),
      ),
    );
    if (!conCabecera) {
      // El título pliega; el «colección · Hasta el…» y las tarjetas se pliegan
      // con él.
      return SuperficieIdentidad(
        key: const ValueKey('escaparate_franja'),
        relleno: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TituloPlegable(
              key: const ValueKey('escaparate_titulo_franja'),
              texto: l.tiendaTemporada,
              abierta: abierta,
              alTocar: alternar,
              pistaAbrir: l.tiendaDesplegar,
              pistaPlegar: l.tiendaPlegar,
              estilo: texto.titleMedium,
              color: t.text,
            ),
            _plegable(
              abierta,
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (subtitulo.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      subtitulo,
                      style: texto.labelMedium?.copyWith(color: t.textMuted),
                    ),
                  ],
                  const SizedBox(height: 12),
                  fila,
                ],
              ),
            ),
          ],
        ),
      );
    }
    // Con cabecera, el título y la línea ya van en ella, y plegada solo queda
    // la cabecera.
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        CabeceraColeccion(
          key: const ValueKey('escaparate_cabecera_temporada'),
          imagen: 'coleccion_temporada.png',
          nombre: l.tiendaTemporada,
          linea: subtitulo,
          abierta: abierta,
          pistaAbrir: l.tiendaDesplegar,
          pistaPlegar: l.tiendaPlegar,
          alTocar: alternar,
        ),
        _plegable(
          abierta,
          Padding(
            padding: const EdgeInsets.only(top: AppSpacing.sm),
            child: SuperficieIdentidad(
              key: const ValueKey('escaparate_franja'),
              relleno: const EdgeInsets.all(16),
              child: fila,
            ),
          ),
        ),
      ],
    );
  }

  /// El último día (incluido) en que se enseña la cabecera de temporada: el
  /// 7-ene-2027. Es de Navidad (árbol y regalos); después, la franja sigue
  /// como siempre, sin cabecera.
  static final DateTime cabeceraTemporadaHasta = DateTime(2027, 1, 7);

  bool _cabeceraTemporadaVigente() {
    final hoy = TiendaScreen.ahora();
    return !DateTime(
      hoy.year,
      hoy.month,
      hoy.day,
    ).isAfter(cabeceraTemporadaHasta);
  }

  /// Una tarjeta pequeña de la franja: su dibujo, el nombre, la insignia de
  /// temporada (o «Nuevo» si fuera una novedad), y su precio de hoy o «Tuyo». Tocarla cambia a su pestaña.
  Widget _tarjetaFranja(
    NordayCoreLocalizations l,
    TokensContextuales t,
    Map producto, {
    required bool nueva,
    bool deTemporada = false,
  }) {
    final productoId = producto['productoId'] as int;
    final codigo = producto['codigo'] as String?;
    final categoria = producto['categoria'] as String;
    final texto = Theme.of(context).textTheme;
    final nombre = CatalogosCore.producto(
      context,
      codigo,
      producto['nombre'] as String? ?? '',
    );
    final precio = _precioHoy(producto)!;
    final poseido = _inventario.containsKey(productoId);
    final Widget dibujo = esPrenda(producto) && codigo != null
        ? SizedBox(
            width: 40,
            height: 40,
            child: NoriVestida(
              fase: 'CRIA',
              estado: 'feliz',
              tamano: 40,
              prendas: _notifierSolo(categoria, codigo),
            ),
          )
        : _iconoProducto(
            categoria,
            codigo,
            iconosCategoria[categoria] ?? iconoCategoriaDesconocida,
          );
    final detalle = poseido
        ? l.tiendaTuyo
        : precio.gratis
        ? l.tiendaGratis
        : l.tiendaPrecio(precio.precio);
    return SizedBox(
      width: 144,
      child: SuperficieIdentidad(
        key: ValueKey('franja_$productoId'),
        relleno: const EdgeInsets.all(12),
        onTap: () => _pestanas?.animateTo(pestanaDe(producto).index),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                dibujo,
                Expanded(
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: (deTemporada || nueva)
                        ? FittedBox(
                            fit: BoxFit.scaleDown,
                            child: InsigniaTienda(
                              tipo: deTemporada
                                  ? TipoInsigniaTienda.temporada
                                  : TipoInsigniaTienda.nuevo,
                            ),
                          )
                        : null,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              nombre,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: texto.titleSmall?.copyWith(color: t.text),
            ),
            const SizedBox(height: 4),
            Text(
              detalle,
              style: texto.labelMedium?.copyWith(color: t.textMuted),
            ),
          ],
        ),
      ),
    );
  }

  Widget _productoCard(
    NordayCoreLocalizations l,
    dynamic producto,
    TokensContextuales t,
  ) {
    final productoId = producto['productoId'] as int;
    final codigo = producto['codigo'] as String?;
    final tipo = producto['tipo'] as String;
    final categoria = producto['categoria'] as String;
    final icono = iconosCategoria[categoria] ?? iconoCategoriaDesconocida;
    final info = _inventario[productoId];
    final poseido = info != null;
    final equipado = info?['equipado'] == true;
    final cantidad = info?['cantidad'] ?? 0;
    final procesandoEste = _procesando == productoId;
    final identidad = codigo != null ? catalogoIdentidades[codigo] : null;

    final precioHoy = _precioHoy(producto)!.precio;
    return SuperficieIdentidad(
      // Es un elemento de lista, no el protagonista de la pantalla: radio
      // secundario.
      margen: const EdgeInsets.only(bottom: 8),
      relleno: const EdgeInsets.all(16),
      // Sólo los temas se pueden previsualizar: del resto no hay nada que
      // enseñar que no esté ya en la propia tarjeta.
      //
      // El `clipBehavior: Clip.antiAlias` que había aquí ya no hace falta:
      // `SuperficieIdentidad` pasa `customBorder: forma` al InkWell, así que
      // el ripple respeta la figura de la identidad, chaflán incluido.
      onTap: identidad != null
          ? () => _abrirPrevisualizacion(l, producto, identidad)
          : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              // Las comidas se dibujan como en la hoja Comer (T-079a).
              codigo != null && esComida(producto)
                  ? DibujoComida(codigo: codigo, tamano: 24)
                  : _iconoProducto(categoria, codigo, icono),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  CatalogosCore.producto(
                    context,
                    producto['codigo'],
                    producto['nombre'],
                  ),
                  style: Theme.of(
                    context,
                  ).textTheme.titleMedium?.copyWith(color: t.text),
                ),
              ),
              if (equipado)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: t.primary.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    l.tiendaEquipado,
                    style: Theme.of(
                      context,
                    ).textTheme.labelMedium?.copyWith(color: t.successText),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            CatalogosCore.productoDescripcion(
              context,
              producto['codigo'],
              producto['descripcion'],
            ),
            style: Theme.of(
              context,
            ).textTheme.bodyMedium?.copyWith(color: t.textMuted),
          ),
          if (identidad != null) ...[
            const SizedBox(height: 10),
            Row(
              children: [
                ChipIdentidad(identidad: identidad),
                const Spacer(),
                // Pista de que la tarjeta se puede tocar para verlo.
                Icon(LucideIcons.eye, size: 16, color: t.textMuted),
              ],
            ),
          ],
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Flexible: con «Te faltan N puntos» el botón es más ancho y el
              // precio cede en vez de desbordar la fila.
              Flexible(
                child: Text(
                  tipo == 'CONSUMIBLE' && cantidad > 0
                      ? l.tiendaPrecioConCantidad(precioHoy, cantidad)
                      : l.tiendaPrecio(precioHoy),
                  style: Theme.of(
                    context,
                  ).textTheme.labelMedium?.copyWith(color: t.textMuted),
                ),
              ),
              const SizedBox(width: 8),
              // Lo de la casa que ya es tuyo se pone desde Decorar, no aquí.
              if (esDeCasa(producto) && poseido)
                Text(
                  l.tiendaTuyo,
                  style: Theme.of(
                    context,
                  ).textTheme.labelMedium?.copyWith(color: t.textMuted),
                )
              else
                // Flexible: «Te faltan N monedas» es largo; el botón cede en
                // vez de desbordar la fila.
                Flexible(
                  child: _botonAccion(
                    l,
                    productoId,
                    tipo,
                    poseido,
                    equipado,
                    codigo,
                    categoria,
                    procesandoEste,
                    precioHoy,
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  /// Los avatares se ven, no se describen: si el código está en el catálogo se
  /// pinta el PNG real. Cualquier otra cosa —incluido un avatar que este
  /// cliente aún no conozca— cae al icono de su categoría.
  ///
  /// Una pieza de la casa (su categoría es una casilla de `casillasCasa`) se ve
  /// con su tarjeta, en el mismo hueco del icono.
  Widget _iconoProducto(String categoria, String? codigo, IconData icono) {
    if (codigo != null && casillasCasa.contains(categoria)) {
      return SizedBox(
        width: 24,
        height: 24,
        child: ObjetoCasa(codigo: codigo, sitio: categoria, tarjeta: true),
      );
    }
    final avatar = categoria == 'Avatar' && codigo != null
        ? catalogoAvatares[codigo]
        : null;
    if (categoria == 'Protección') {
      return Image.asset(
        'assets/tienda/pausa.png',
        package: 'norday_flutter_core',
        width: 24,
        height: 24,
        filterQuality: FilterQuality.medium,
        excludeFromSemantics: true,
      );
    }
    if (avatar == null) {
      return Icon(icono, size: 24, color: tokens(context).text);
    }
    return CircleAvatar(
      radius: 16,
      backgroundColor: fondoAvatar,
      // El PNG cuadrado no llena el círculo: se deja aire alrededor, igual
      // que en AvatarUsuario.
      child: Image.asset(
        avatar.asset,
        package: 'norday_flutter_core',
        width: 24,
        height: 24,
      ),
    );
  }

  /// Enseña el tema antes de pagarlo. Las acciones cierran la hoja y delegan
  /// en los mismos métodos de la tarjeta: la hoja no duplica nada del estado
  /// de compra, sólo evita el viaje de vuelta.
  void _abrirPrevisualizacion(
    NordayCoreLocalizations l,
    dynamic producto,
    IdentidadPaleta identidad,
  ) {
    final productoId = producto['productoId'] as int;
    final codigo = producto['codigo'] as String?;
    final categoria = producto['categoria'] as String;
    final info = _inventario[productoId];
    final poseido = info != null;
    final equipado = info?['equipado'] == true;
    final precio = _precioHoy(producto as Map)?.precio ?? 0;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (hoja) => DraggableScrollableSheet(
        initialChildSize: 0.85,
        minChildSize: 0.5,
        maxChildSize: 0.95,
        expand: false,
        builder: (_, controlador) => SafeArea(
          child: ListView(
            controller: controlador,
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            children: [
              Text(
                CatalogosCore.producto(context, codigo, producto['nombre']),
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 16),
              MaquetaPreviewIdentidad(identidad: identidad),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(hoja),
                      child: Text(l.comunCerrar),
                    ),
                  ),
                  // Ya equipado no hay nada que ofrecer: sólo mirarlo.
                  if (!equipado) ...[
                    const SizedBox(width: 12),
                    Expanded(
                      child: poseido
                          ? ElevatedButton(
                              onPressed: () {
                                Navigator.pop(hoja);
                                _equipar(productoId, codigo, categoria);
                              },
                              child: Text(l.tiendaEquipar),
                            )
                          : BotonPrecio(
                              precio: precio,
                              saldo: _saldo,
                              alComprar: () {
                                Navigator.pop(hoja);
                                _comprar(productoId);
                              },
                            ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _botonAccion(
    NordayCoreLocalizations l,
    int productoId,
    String tipo,
    bool poseido,
    bool equipado,
    String? codigo,
    String categoria,
    bool procesando,
    int precio,
  ) {
    if (procesando) {
      return const SizedBox(
        width: 20,
        height: 20,
        child: CircularProgressIndicator(strokeWidth: 2),
      );
    }

    if (tipo == 'EQUIPABLE') {
      if (!poseido) {
        return _botonComprar(l, productoId, precio);
      }
      if (equipado) {
        return const SizedBox.shrink();
      }
      return OutlinedButton(
        onPressed: () => _equipar(productoId, codigo, categoria),
        child: Text(l.tiendaEquipar),
      );
    }

    // CONSUMIBLE. Se compra aquí y se gasta en Mascota, que es donde está la
    // mascota a la que alimenta. La cantidad que ya tienes se lee en el
    // precio, no en el botón: el botón siempre hace lo mismo.
    return _botonComprar(l, productoId, precio);
  }

  /// El botón de precio: solo el precio; apagado, con lo que falta.
  Widget _botonComprar(NordayCoreLocalizations l, int productoId, int precio) {
    return BotonPrecio(
      precio: precio,
      saldo: _saldo,
      alComprar: () => _comprar(productoId),
    );
  }

  /// El precio de hoy, con la fecha del móvil; `null` si hoy no se vende
  /// (todas sus ofertas son de otros días).
  PrecioTienda? _precioHoy(Map producto) =>
      precioEnTienda(producto, TiendaScreen.ahora());

  /// La sección «Nori» (Nori vestida, N-10): las prendas que se venden hoy,
  /// agrupadas por colección en el orden del catálogo, y al final las que no
  /// tienen. Una colección que este cliente no sabe nombrar va sin título,
  /// nunca con el código crudo. Sin prendas a la venta, no sale.
  List<Widget> _seccionNori(
    NordayCoreLocalizations l,
    TokensContextuales t, {
    bool conTitulo = true,
  }) {
    final grupos = <String?, List<Map>>{};
    for (final producto in _catalogo) {
      if (producto is! Map || !esPrenda(producto)) continue;
      if (_precioHoy(producto) == null) continue;
      final coleccion = producto['coleccion'];
      grupos
          .putIfAbsent(coleccion is String ? coleccion : null, () => [])
          .add(producto);
    }
    if (grupos.isEmpty) return const [];
    final sinColeccion = grupos.remove(null);
    final texto = Theme.of(context).textTheme;
    return [
      if (conTitulo) ...[
        const SizedBox(height: 16),
        Text(
          l.tiendaSeccionNori,
          style: texto.headlineSmall?.copyWith(color: t.text),
        ),
      ],
      for (final MapEntry(key: codigo, value: prendas) in grupos.entries) ...[
        const SizedBox(height: 8),
        if (CatalogosCore.coleccion(context, codigo, '') case final nombre
            when nombre.isNotEmpty) ...[
          Text(nombre, style: texto.titleSmall?.copyWith(color: t.textMuted)),
          const SizedBox(height: 8),
        ],
        for (final p in prendas) _prendaCard(l, p, t),
      ],
      if (sinColeccion != null) ...[
        const SizedBox(height: 8),
        for (final p in sinColeccion) _prendaCard(l, p, t),
      ],
    ];
  }

  ValueNotifier<Map<String, String>> _notifierSolo(
    String sitio,
    String codigo,
  ) => _soloPrenda.putIfAbsent(
    '$sitio|$codigo',
    () => ValueNotifier(Map.unmodifiable({sitio: codigo})),
  );

  /// Una prenda: Nori pequeña que la lleva puesta, el nombre, el precio de hoy
  /// («Gratis», «Hasta el…») o «Tuyo», y los botones «Probar» y comprar o
  /// equipar.
  Widget _prendaCard(
    NordayCoreLocalizations l,
    Map producto,
    TokensContextuales t,
  ) {
    final productoId = producto['productoId'] as int;
    final codigo = producto['codigo'] as String?;
    final sitio = producto['categoria'] as String;
    final nombre = CatalogosCore.producto(
      context,
      codigo,
      producto['nombre'] as String? ?? '',
    );
    final info = _inventario[productoId];
    final poseido = info != null;
    final equipado = info?['equipado'] == true;
    final precio = _precioHoy(producto)!;
    final texto = Theme.of(context).textTheme;

    final String detalle;
    if (poseido) {
      detalle = l.tiendaTuyo;
    } else {
      final cifra = precio.gratis
          ? l.tiendaGratis
          : l.tiendaPrecio(precio.precio);
      final hasta = precio.hasta;
      detalle = hasta == null
          ? cifra
          : '$cifra · ${l.tiendaHastaEl(_fechaCorta(hasta))}';
    }

    return SuperficieIdentidad(
      key: ValueKey('tienda_prenda_$productoId'),
      margen: const EdgeInsets.only(bottom: 8),
      relleno: const EdgeInsets.all(16),
      child: Row(
        children: [
          SizedBox(
            width: 64,
            height: 64,
            child: codigo == null
                ? null
                : NoriVestida(
                    fase: 'CRIA',
                    estado: 'feliz',
                    tamano: 64,
                    prendas: _notifierSolo(sitio, codigo),
                  ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(nombre, style: texto.titleMedium?.copyWith(color: t.text)),
                const SizedBox(height: 4),
                Text(
                  detalle,
                  style: texto.labelMedium?.copyWith(color: t.textMuted),
                ),
                const SizedBox(height: 8),
                // Wrap: «Te faltan N puntos» es un botón ancho y en una tarjeta
                // estrecha baja de línea en vez de desbordar.
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    if (codigo != null)
                      TextButton(
                        onPressed: () => _abrirProbar(nombre, sitio, codigo),
                        child: Text(l.tiendaProbar),
                      ),
                    if (equipado)
                      Text(
                        l.tiendaEquipado,
                        style: texto.labelMedium?.copyWith(
                          color: t.successText,
                        ),
                      )
                    else
                      _botonAccion(
                        l,
                        productoId,
                        'EQUIPABLE',
                        poseido,
                        equipado,
                        codigo,
                        sitio,
                        _procesando == productoId,
                        precio.precio,
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// La fecha corta en el idioma activo: «6 ene», «Jan 6», «6 de jan.».
  String _fechaCorta(DateTime dia) => DateFormat.MMMd(
    Localizations.localeOf(context).toLanguageTag(),
  ).format(dia);

  /// «Probar» (decisión 13): Nori en grande con la prenda puesta en su sitio y
  /// el resto de lo que lleva. Ni equipa ni compra: no llama al backend (la
  /// imagen de la prenda sí puede bajarse del servidor del arte).
  void _abrirProbar(String nombre, String sitio, String codigo) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => _HojaProbar(nombre: nombre, sitio: sitio, codigo: codigo),
    );
  }
}

class _HojaProbar extends StatefulWidget {
  final String nombre;
  final String sitio;
  final String codigo;

  const _HojaProbar({
    required this.nombre,
    required this.sitio,
    required this.codigo,
  });

  @override
  State<_HojaProbar> createState() => _HojaProbarState();
}

class _HojaProbarState extends State<_HojaProbar> {
  /// Lo que lleva ahora, con esta prenda en su sitio. Fijo mientras la hoja
  /// está abierta.
  late final ValueNotifier<Map<String, String>> _puesta = ValueNotifier(
    Map.unmodifiable({
      ...prendasEquipadasNotifier.value,
      widget.sitio: widget.codigo,
    }),
  );

  @override
  void dispose() {
    _puesta.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = NordayCoreLocalizations.of(context)!;
    final lado = (MediaQuery.sizeOf(context).width * 0.6).clamp(120.0, 280.0);
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              widget.nombre,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 16),
            Center(
              child: SizedBox(
                width: lado,
                height: lado,
                child: NoriVestida(
                  fase: 'CRIA',
                  estado: 'feliz',
                  tamano: lado,
                  prendas: _puesta,
                ),
              ),
            ),
            const SizedBox(height: 16),
            OutlinedButton(
              onPressed: () => Navigator.pop(context),
              child: Text(l.comunCerrar),
            ),
          ],
        ),
      ),
    );
  }
}

/// Nori, en la ficha de una prenda: con lo que ya lleva y esta prenda en su
/// sitio. Fijo mientras la ficha está abierta.
class _NoriConPrenda extends StatefulWidget {
  final String sitio;
  final String codigo;

  const _NoriConPrenda({required this.sitio, required this.codigo});

  @override
  State<_NoriConPrenda> createState() => _NoriConPrendaState();
}

class _NoriConPrendaState extends State<_NoriConPrenda> {
  late final ValueNotifier<Map<String, String>> _puesta = ValueNotifier(
    Map.unmodifiable({
      ...prendasEquipadasNotifier.value,
      widget.sitio: widget.codigo,
    }),
  );

  @override
  void dispose() {
    _puesta.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final lado = (MediaQuery.sizeOf(context).width * 0.5).clamp(120.0, 240.0);
    return Center(
      child: SizedBox(
        width: lado,
        height: lado,
        child: NoriVestida(
          fase: 'CRIA',
          estado: 'feliz',
          tamano: lado,
          prendas: _puesta,
        ),
      ),
    );
  }
}

/// La ficha de un producto del escaparate (D-98): el nombre y la colección,
/// el saldo, la vista, el estado y la descripción. Mientras se puede comprar,
/// solo `BotonPrecio`; lo tuyo sin poner, «Ponérmelo ahora» y «Seguir
/// mirando»; lo puesto, solo «Seguir mirando».
class _FichaTienda extends StatelessWidget {
  final String clave;
  final String nombre;
  final String? subtitulo;
  final String descripcion;
  final Widget vista;
  final EstadoObjeto estado;
  final String? detalle;
  final int saldo;
  final int precio;
  final bool comprando;

  /// `null`: ya es tuyo y no se vuelve a comprar.
  final VoidCallback? alComprar;

  /// «Ponérmelo ahora»; `null` si no hay nada que poner (no es tuyo, ya está
  /// puesto o es consumible).
  final VoidCallback? alPonermelo;
  final VoidCallback alSeguirMirando;

  const _FichaTienda({
    super.key,
    required this.clave,
    required this.nombre,
    required this.subtitulo,
    required this.descripcion,
    required this.vista,
    required this.estado,
    required this.detalle,
    required this.saldo,
    required this.precio,
    required this.comprando,
    required this.alComprar,
    required this.alPonermelo,
    required this.alSeguirMirando,
  });

  @override
  Widget build(BuildContext context) {
    final l = NordayCoreLocalizations.of(context)!;
    final t = tokens(context);
    final texto = Theme.of(context).textTheme;
    final locale = Localizations.localeOf(context).toString();
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        nombre,
                        style: texto.headlineSmall?.copyWith(color: t.text),
                      ),
                      if (subtitulo != null)
                        Text(
                          subtitulo!,
                          style: texto.labelMedium?.copyWith(
                            color: t.textMuted,
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                PastillaSaldo(saldo: saldo),
              ],
            ),
            const SizedBox(height: 16),
            vista,
            const SizedBox(height: 12),
            Text(
              estado.texto(l, locale),
              key: ValueKey('${clave}_estado'),
              style: texto.titleSmall?.copyWith(color: estado.color(t)),
            ),
            if (detalle != null)
              Text(
                detalle!,
                style: texto.labelMedium?.copyWith(color: t.textMuted),
              ),
            if (descripcion.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(
                descripcion,
                style: texto.bodyMedium?.copyWith(color: t.textMuted),
              ),
            ],
            const SizedBox(height: 16),
            if (alComprar != null)
              BotonPrecio(
                key: ValueKey('${clave}_comprar'),
                precio: precio,
                saldo: saldo,
                comprando: comprando,
                alto: 48,
                alComprar: alComprar,
              )
            else ...[
              if (alPonermelo != null)
                FilledButton(
                  key: ValueKey('${clave}_ponermelo'),
                  onPressed: comprando ? null : alPonermelo,
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(48),
                  ),
                  child: comprando
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Text(l.tiendaPonermeloAhora),
                ),
              TextButton(
                key: ValueKey('${clave}_seguir'),
                onPressed: alSeguirMirando,
                child: Text(l.tiendaSeguirMirando),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
