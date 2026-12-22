import 'dart:async';
import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../l10n/norday_core_localizations.dart';
import '../l10n/mensajes_error.dart';
import '../l10n/catalogos_core.dart';
import '../l10n/frases_comida.dart';
import '../l10n/mensajes_mascota.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../models/cuarto_nori.dart';
import '../models/escaparate_tienda.dart';
import '../models/forma_pieza.dart';
import '../models/geometria_cuarto.dart';
import '../models/manifiesto_arte.dart';
import '../models/precio_tienda.dart';
import '../services/api_error.dart';
import '../services/analytics_service.dart';
import '../services/api_service_core.dart';
import '../services/arte_prendas_service.dart';
import '../services/celebracion_service.dart';
import '../services/manifiesto_compartido.dart';
import '../services/reloj_exterior.dart';
import '../theme/app_theme.dart';
import '../theme/casa_nori.dart';
import '../theme/comidas.dart';
import '../theme/estado_comida.dart';
import '../theme/exterior_cuarto.dart';
import '../theme/equipamiento.dart';
import '../theme/identidades_paleta.dart';
import '../theme/prendas.dart';
import '../theme/mascota_assets.dart';
import '../theme/mascota_refresh.dart';
import '../widgets/anillo_identidad.dart';
import '../widgets/animacion_puntos.dart';
import '../widgets/barra_progreso.dart';
import '../widgets/burbuja_contexto.dart';
import '../widgets/celebracion_nivel.dart';
import '../widgets/decorar_casa.dart';
import '../widgets/dibujo_comida.dart';
import '../widgets/particulas_comida.dart';
import '../widgets/cuarto_en_pequeno.dart';
import '../widgets/cuarto_nori.dart';
import '../widgets/precarga_cuarto.dart' show rutasDePrendasPuestas;
import '../widgets/esqueleto_cuarto.dart';
import '../widgets/hoja_nori.dart';
import '../widgets/fondo_identidad.dart';
import '../widgets/halo_identidad.dart';
import '../widgets/imagen_mascota.dart';
import '../widgets/mascota_animada_viva.dart';
import '../widgets/nori_vestida.dart';
import '../widgets/objeto/dibujo_objeto.dart';
import '../widgets/objeto/pastilla_saldo.dart';
import '../widgets/objeto_casa.dart';
import '../widgets/skeleton.dart';
import '../theme/paleta_cuarto.dart';
import '../widgets/tarjeta_nori.dart';
import '../widgets/tarjeta_novedad.dart';
import '../widgets/superficie_identidad.dart';
import '../widgets/terrario_identidad.dart';
import '../widgets/vestidor_nori.dart';
import 'recetario_screen.dart';
import 'tienda_screen.dart';

// La barra de arriba del cuarto (D-89): crema al 60 % que deja ver el cuarto
// por detrás, igual en las tres identidades. Colores FIJOS, no los tokens.
@Deprecated('Usa PaletaCuarto.barra')
const Color colorBarraCuarto = PaletaCuarto.barra;

@Deprecated('Usa PaletaCuarto.tinta')
const Color colorTextoBarraCuarto = PaletaCuarto.tinta;

@Deprecated('Usa PaletaCuarto.tintaSuave')
const Color colorTextoSuaveBarraCuarto = PaletaCuarto.tintaSuave;

@Deprecated('Usa PaletaCuarto.verde')
const Color colorXpBarraCuarto = PaletaCuarto.verde;

class MascotaScreen extends StatefulWidget {
  final int usuarioId;

  /// Dentro del shell la cabecera ya la pone el shell: un Scaffold propio aquí
  /// pintaría el título dos veces. Abierta como ruta (mini-mascota) sí necesita
  /// la suya, con su botón de volver.
  final bool embebida;

  /// Si la pantalla está a la vista. Dentro del PageView del shell el estado se
  /// mantiene vivo, así que `initState` sólo corre una vez: sin esto, una fase
  /// que cambia mientras el usuario está en otra pestaña no se vería hasta
  /// reiniciar. Abierta como ruta siempre está activa.
  final bool activa;

  /// Ancla del botón de alimentar, para el recorrido guiado de la app que la
  /// use. Entra por parámetro porque el core no conoce el recorrido ni puede
  /// importar nada de la app; null es lo normal y no cambia nada.
  final GlobalKey? anclaAlimentar;

  /// La ayuda del ánimo de la mascota, junto a su burbuja, y la de la XP.
  /// Entran ya construidas —normalmente un `AyudaCampo`— porque lo que
  /// explican depende de la app: el ánimo y la XP salen de lo que la app
  /// cuenta como cumplir, y el core no puede nombrarlo. Null es lo normal:
  /// sin ayuda no se pinta nada.
  final Widget? ayudaAnimo;
  final Widget? ayudaXp;

  /// Compartir a Nori. Con él, un botón de icono en la esquina superior
  /// derecha de la escena que lo llama con lo que se está viendo (fase
  /// elegida, nombre y nivel); qué se hace —capturar [TarjetaNori] y
  /// compartirla— lo decide la app. Mientras el futuro no termina el botón
  /// queda desactivado. Null es lo normal: la pantalla queda como siempre.
  final Future<void> Function(DatosNori datos)? alCompartir;

  /// El modo nuevo de la pantalla de Nori (T-065a1): la escena de la casa a
  /// pantalla completa, con la barra, la tarjeta del momento y el panel. Con
  /// `false` (lo normal) sale la pantalla de hoy, como siempre.
  final bool disenoZona;

  /// La última elección de la barra de arriba del cuarto (T-154b): `bool` en
  /// `SharedPreferences`; sin valor, plegada. Es del móvil, no de la cuenta.
  static const claveBarraDesplegada = 'cuarto_barra_desplegada';

  /// Seam para tests: cómo se pide el fichero de una imagen del arte (las
  /// piezas del cuarto y la máscara del cristal). Si es null,
  /// `ArtePrendasService().imagen`.
  final Future<File?> Function(String ruta)? imagenArte;

  /// Seam para tests: cómo se cargan las casillas del cuarto.
  @visibleForTesting
  static Future<CasillasCuarto> Function() cargarCasillas =
      CasillasCuarto.cargar;

  /// Descomprime [imagen] en la caché de imágenes, para la entrada del cuarto
  /// (T-241). Seam de los tests (leer el fichero es entrada/salida de verdad);
  /// por defecto, `precacheImage`.
  @visibleForTesting
  static Future<void> Function(ImageProvider imagen, BuildContext context)
  descomprimirImagen = (imagen, context) =>
      precacheImage(imagen, context, onError: (_, _) {});

  /// Avisa con `true` al abrir Comer, Vestir o Decorar y con `false` al
  /// cerrarla, para que la app esconda lo suyo, p. ej. sus pestañas. Solo avisa
  /// al pasar de «ninguna» a «alguna» hoja y al revés, y solo con `disenoZona`.
  /// Al dejar de estar `activa` con una hoja abierta, la cierra y avisa `false`.
  final ValueChanged<bool>? alCambiarHojaAbierta;

  /// Las pistas de la primera vez del cuarto (ver [PistasCuarto]). El core solo
  /// pregunta: la app decide si la pista [id] puede salir ahora (una vez por
  /// cuenta, como mucho una al día, nunca con la guía) y, si dice `true`, la
  /// apunta como vista. Sin él no sale ninguna pista.
  final Future<bool> Function(String id)? intentarPista;

  /// Avisa de que la pista [id] se ha ido (tocada, o por otra acción del
  /// usuario) para que la app lo apunte. Opcional.
  final void Function(String id)? cerrarPista;

  const MascotaScreen({
    super.key,
    this.alCambiarHojaAbierta,
    this.intentarPista,
    this.cerrarPista,
    required this.usuarioId,
    this.embebida = false,
    this.activa = true,
    this.anclaAlimentar,
    this.ayudaAnimo,
    this.ayudaXp,
    this.alCompartir,
    this.disenoZona = false,
    this.imagenArte,
  });

  @override
  State<MascotaScreen> createState() => _MascotaScreenState();
}

/// Los ids de las pistas de la primera vez del cuarto, los que `MascotaScreen`
/// pasa a `intentarPista` y `cerrarPista`.
abstract final class PistasCuarto {
  /// La primera vez que se ve el cuarto.
  static const cuarto = 'cuarto';

  /// Tras la primera comida, dentro de la hoja Comer, sobre el libro.
  static const primeraComida = 'primera_comida';
}

/// Qué hoja del modo zona está abierta. Nunca hay dos.
enum _Hoja { ninguna, comer, vestir, decorar }

class _MascotaScreenState extends State<MascotaScreen> {
  bool _loading = true;
  String _nombre = '';
  int _nivel = 1;
  int _xpEnNivelActual = 0;
  int _xpParaSiguienteNivel = 20;
  String _fase = 'HUEVO'; // código, no texto: se traduce al pintar
  /// La que le toca por nivel. `_fase` puede ser otra si el usuario la eligió:
  /// ésta es la que decide qué se puede elegir y cuál sale con candado.
  String _faseReal = 'HUEVO';
  String _estado = 'triste';

  /// Comida disponible. El id del producto sale del propio inventario: el
  /// cliente no cablea ningún identificador de la BD, sólo el código.
  static const _codigoComida = 'COMIDA_BASICA';
  int? _comidaProductoId;
  int _comidaCantidad = 0;
  bool _alimentando = false;

  /// Comidas de hoy y máximo al día, del backend. `null` si el backend es
  /// anterior a T-077a: entonces no se sabe si está lleno y todo va como antes.
  int _comidasHoy = 0;
  int? _comidasMaxDia;

  /// La cuenta del recetario (T-108b), que se pide al abrir la hoja Comer.
  /// `null` si no se ha podido saber: el botón sale sin la cuenta.
  int? _recetarioProbadas;
  int? _recetarioTotal;

  /// La comida que acaba de entrar en el recetario (T-108b): la tarjetita de
  /// arriba la enseña unos 4 s. `null` cuando no hay ninguna.
  String? _recetarioNuevo;
  Timer? _timerRecetario;

  /// Las pistas de la primera vez (T-207): si ya se preguntó por la del cuarto
  /// en esta pantalla y cuáles están a la vista.
  bool _pistaCuartoPedida = false;
  bool _pistaCuarto = false;
  bool _pistaPrimeraComida = false;

  void _pedirPistaCuarto() {
    if (_pistaCuartoPedida) return;
    final pedir = widget.intentarPista;
    if (pedir == null) return;
    _pistaCuartoPedida = true;
    unawaited(() async {
      final sale = await pedir(PistasCuarto.cuarto);
      if (!mounted || !sale) return;
      if (_hojaAbierta != _Hoja.ninguna) {
        widget.cerrarPista?.call(PistasCuarto.cuarto);
        return;
      }
      setState(() => _pistaCuarto = true);
    }());
  }

  /// Entrada suave de la pista; con «reducir movimiento», sin animación.
  Widget _conEntrada(BuildContext context, Widget hijo) {
    if (MediaQuery.maybeDisableAnimationsOf(context) ?? false) return hijo;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: AppMovimiento.corto,
      builder: (_, v, child) => Opacity(opacity: v, child: child),
      child: hijo,
    );
  }

  void _quitarPistaCuarto() {
    if (!_pistaCuarto) return;
    setState(() => _pistaCuarto = false);
    widget.cerrarPista?.call(PistasCuarto.cuarto);
  }

  Future<void> _pedirPistaPrimeraComida() async {
    final pedir = widget.intentarPista;
    if (pedir == null) return;
    final sale = await pedir(PistasCuarto.primeraComida);
    if (!mounted || !sale) return;
    if (_hojaAbierta != _Hoja.comer) {
      widget.cerrarPista?.call(PistasCuarto.primeraComida);
      return;
    }
    setState(() => _pistaPrimeraComida = true);
  }

  void _quitarPistaPrimeraComida() {
    if (!_pistaPrimeraComida) return;
    setState(() => _pistaPrimeraComida = false);
    widget.cerrarPista?.call(PistasCuarto.primeraComida);
  }

  /// La barra de arriba del cuarto (T-154b): `false` plegada (la pastilla del
  /// nombre y las monedas), `true` con el nivel y la experiencia.
  bool _barraDesplegada = false;

  bool get _lleno {
    final max = _comidasMaxDia;
    return max != null && _comidasHoy >= max;
  }

  void _avisarLleno(int n) {
    _reaccion.value++;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(NordayCoreLocalizations.of(context)!.mascotaLleno(n)),
      ),
    );
  }

  /// Mientras la app prepara la postal el botón de compartir está apagado.
  bool _compartiendo = false;

  Future<void> _compartir() async {
    final alCompartir = widget.alCompartir;
    if (alCompartir == null || _compartiendo) return;
    setState(() => _compartiendo = true);
    try {
      await alCompartir(
        DatosNori(
          fase: _fase,
          nombre: _nombre,
          nivel: _nivel,
          exterior: _reloj?.value,
        ),
      );
    } finally {
      if (mounted) setState(() => _compartiendo = false);
    }
  }

  /// Nori reacciona al comer: cada vez que se da de comer con XP se suma uno y
  /// `MascotaAnimadaViva` lanza su gesto. Contador, como `refrescoMascotaNotifier`,
  /// para que cada aviso sea un cambio.
  final ValueNotifier<int> _reaccion = ValueNotifier(0);

  /// La reacción a la última comida (T-079b): el tipo de partículas (con un
  /// contador, para que dos seguidas cuenten) y la frase, que se va a los 4 s.
  final ValueNotifier<({ParticulaComida tipo, int vez})?> _disparoParticulas =
      ValueNotifier(null);
  int _vezParticulas = 0;
  String? _fraseComida;
  Timer? _timerFrase;

  /// La cara de Nori mientras come (marketing, 10-dic): unos 2 s alternando
  /// `estadoComiendoBocado` y `estadoComiendoMastica` cada 0,3 s (con «reducir
  /// movimiento», fija la de masticar); después `feliz` mientras salen las
  /// partículas y la frase, y luego null (su ánimo de siempre).
  String? _caraComer;
  Timer? _timerComer;

  /// Cuánto dura cada cara de comer y cuántas veces cambia (7 × 0,3 ≈ 2 s).
  static const pasoCaraComer = Duration(milliseconds: 300);
  static const pasosCaraComer = 7;

  /// Modo zona (T-111c): las casillas del cuarto (null mientras no cargan o si
  /// fallan: entonces sale el esqueleto) y el reloj que da el exterior.
  CasillasCuarto? _casillas;

  /// T-179: el error de la última carga de la mascota o de las casillas (modo
  /// zona), y si la mascota llegó bien alguna vez.
  Object? _errorMascota;
  Object? _errorCasillas;
  bool _mascotaCargada = false;
  RelojExterior? _reloj;

  /// La burbuja de ánimo encima de Nori: sale 8 s al cargar la pantalla.
  bool _animoVisible = false;
  Timer? _timerAnimo;

  /// El saldo de puntos, para la barra del modo zona. `null` si no se pudo
  /// leer: entonces no se pinta el número.
  int? _saldo;

  /// Hojas del modo zona (T-065a2): cuál está abierta, la pestaña de Vestir y
  /// la de Decorar (el sitio), y lo que se prueba ahora mismo.
  _Hoja _hojaAbierta = _Hoja.ninguna;
  String _pestanaVestir = 'Cabeza';
  String? _pestanaDecorar; // null = la primera pestaña que salga

  /// La tienda entera (`/gamificacion/productos/catalogo`), para las básicas
  /// de la casa y para saber qué casillas de Decorar tienen algo a la venta.
  /// Vacía si no llega.
  List<dynamic> _catalogo = const [];

  /// El inventario entero, tal cual llega: de él salen la comida y el
  /// vestidor (las prendas son tuyas aunque ya no se vendan, así que nunca se
  /// buscan en el catálogo).
  List<dynamic> _inventario = const [];

  @override
  void initState() {
    super.initState();
    prendasEquipadasNotifier.addListener(_alPrendasCambian);
    casaEquipadaNotifier.addListener(_alPrendasCambian);
    manifiestoArteNotifier.addListener(_alCambiarManifiesto);
    if (widget.disenoZona) {
      _reloj = RelojExterior();
      unawaited(_leerBarraDesplegada());
    }
    _cargarDatos();
  }

  Future<void> _leerBarraDesplegada() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final valor = prefs.getBool(MascotaScreen.claveBarraDesplegada) ?? false;
      if (mounted && valor != _barraDesplegada) {
        setState(() => _barraDesplegada = valor);
      }
    } catch (_) {
      // Sin acceso a lo guardado: plegada.
    }
  }

  Future<void> _alternarBarra() async {
    final nuevo = !_barraDesplegada;
    setState(() => _barraDesplegada = nuevo);
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(MascotaScreen.claveBarraDesplegada, nuevo);
    } catch (_) {
      // Si no se guarda, la barra cambia igual.
    }
  }

  @override
  void didUpdateWidget(covariant MascotaScreen anterior) {
    super.didUpdateWidget(anterior);
    // Al volver a la pestaña, no al salir de ella.
    if (!anterior.activa && widget.activa) _cargarDatos();
    // Al dejar la pestaña con una hoja abierta, se cierra (y se avisa).
    if (anterior.activa && !widget.activa && _hojaAbierta != _Hoja.ninguna) {
      _ponerHoja(_Hoja.ninguna);
    }
  }

  @override
  void dispose() {
    if (_hojaAbierta != _Hoja.ninguna) _ponerHoja(_Hoja.ninguna);
    prendasEquipadasNotifier.removeListener(_alPrendasCambian);
    casaEquipadaNotifier.removeListener(_alPrendasCambian);
    manifiestoArteNotifier.removeListener(_alCambiarManifiesto);
    _reaccion.dispose();
    _disparoParticulas.dispose();
    _timerFrase?.cancel();
    _timerComer?.cancel();
    _timerAnimo?.cancel();
    _reloj?.dispose();
    _timerRecetario?.cancel();
    _timerEntrada?.cancel();
    super.dispose();
  }

  /// El manifiesto del arte (la nieve y las prendas) es uno para toda la app
  /// (`manifiestoArteNotifier`). Esta pantalla lo vuelve a pedir al cargar sus
  /// datos, aparte y sin esperarlo: puede tardar hasta 15 s y `_cargarDatos`
  /// (y «tirar para recargar») no puede esperar por él.
  Future<void> _cargarDatos() {
    unawaited(recargarManifiesto());
    return Future.wait([
      _cargarMascota(),
      _cargarInventario(),
      if (widget.disenoZona) _cargarSaldo(),
      if (widget.disenoZona) _cargarCatalogo(),
      if (widget.disenoZona) _cargarCasillas(),
    ]).then((_) {
      if (widget.disenoZona) unawaited(_asegurarBasicas());
      if (widget.disenoZona) unawaited(cargarEstadoComida(widget.usuarioId));
    });
  }

  /// Las casillas del cuarto. Si fallan, se queda null y la pantalla enseña el
  /// esqueleto.
  Future<void> _cargarCasillas() async {
    try {
      final casillas = await MascotaScreen.cargarCasillas();
      if (!mounted) return;
      setState(() {
        _casillas = casillas;
        _errorCasillas = null;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _casillas = null;
        _errorCasillas = e;
      });
    }
  }

  /// «Reintentar» del error del cuarto: vuelve a cargarlo todo.
  void _reintentar() {
    setState(() {
      _loading = true;
      _errorMascota = null;
      _errorCasillas = null;
    });
    _cargarDatos();
  }

  /// Se toca a Nori (T-157): si la burbuja de ánimo se ve, la esconde; si no,
  /// la enseña 8 s. Con una frase de la comida en pantalla, no hace nada.
  void _tocarNori() {
    if (!mounted || _fraseComida != null) return;
    if (_animoVisible) {
      _timerAnimo?.cancel();
      setState(() => _animoVisible = false);
    } else {
      _mostrarAnimo();
    }
  }

  /// La burbuja de ánimo sobre Nori, 8 s.
  void _mostrarAnimo() {
    if (!mounted) return;
    _timerAnimo?.cancel();
    setState(() => _animoVisible = true);
    _timerAnimo = Timer(const Duration(seconds: 8), () {
      if (mounted) setState(() => _animoVisible = false);
    });
  }

  bool _basicasEnMarcha = false;

  /// El aviso «¡Nori estrena cuarto!» (T-112e, T-154c): `_avisoPendiente` =
  /// toca enseñarlo; `_avisoMostrando` = el diálogo está abierto.
  bool _avisoPendiente = false;
  bool _avisoMostrando = false;

  /// El `productoId` de [codigo] en el inventario, o `null` si no lo tiene.
  int? _productoIdEnInventario(String codigo) {
    for (final up in _inventario) {
      if (up is Map && up['producto'] is Map) {
        final producto = up['producto'] as Map;
        if (producto['codigo'] == codigo && producto['productoId'] is int) {
          return producto['productoId'] as int;
        }
      }
    }
    return null;
  }

  /// La habitación básica de serie (T-112e): una vez por cuenta, al abrir el
  /// cuarto, consigue las piezas de [piezasBasicasCuarto], EN ORDEN y una
  /// detrás de otra. La que el inventario ya tiene no se compra; la que no, tiene
  /// que estar en el catálogo a precio 0 hoy (si no, se sigue con la siguiente
  /// y no habrá marca); y si su casilla está vacía, se pone. Solo si las nueve
  /// quedan en el inventario se pone la marca `cuarto_basicas_<usuarioId>`. Un
  /// fallo de red: sin marca y sin aviso, se reintenta al abrir otra vez. Lo que
  /// la compra devuelve de logros se ignora. Al acabar, mira si toca el aviso.
  Future<void> _asegurarBasicas() async {
    if (_basicasEnMarcha) return;
    // Con el error del cuarto en pantalla no se compra ni se avisa de nada.
    if (_errorMascota != null || _errorCasillas != null) return;
    _basicasEnMarcha = true;
    try {
      final prefs = await SharedPreferences.getInstance();
      final clave = 'cuarto_basicas_${widget.usuarioId}';
      if (!(prefs.getBool(clave) ?? false)) {
        var todas = true;
        for (final e in piezasBasicasCuarto.entries) {
          final casilla = e.key;
          final codigo = e.value;
          var productoId = _productoIdEnInventario(codigo);
          if (productoId == null) {
            final producto = _enCatalogo(codigo);
            final id = producto?['productoId'];
            if (producto == null ||
                id is! int ||
                precioEnTienda(producto, DateTime.now())?.precio != 0) {
              todas = false;
              continue;
            }
            await ApiServiceCore.comprarProducto(widget.usuarioId, id);
            productoId = id;
          }
          if (casaEquipadaNotifier.value[casilla] == null) {
            await Equipamiento.equiparCasa(
              widget.usuarioId,
              productoId,
              codigo,
              casilla,
            );
          }
        }
        if (todas) await prefs.setBool(clave, true);
        await _cargarInventario();
      }
      _revisarAviso(prefs);
    } catch (_) {
      // Sin marca ni aviso: se reintentará al abrir el cuarto otra vez.
    } finally {
      _basicasEnMarcha = false;
    }
  }

  /// Toca enseñar el aviso: modo zona, con la marca de las básicas y sin la del
  /// aviso. Si ahora no puede salir (hoja abierta, otra ruta encima…), queda
  /// pendiente y se reintenta.
  void _revisarAviso(SharedPreferences prefs) {
    if (!mounted || !widget.disenoZona || _avisoMostrando) return;
    final id = widget.usuarioId;
    if (!(prefs.getBool('cuarto_basicas_$id') ?? false)) return;
    if (prefs.getBool('cuarto_aviso_$id') ?? false) return;
    _avisoPendiente = true;
    _intentarAviso();
  }

  /// Enseña la tarjeta solo si está pendiente, la pantalla está activa, no hay
  /// hoja abierta y la ruta de la pantalla es la de arriba (no cae encima de la
  /// Tienda, de un diálogo ni de otra tarjeta).
  void _intentarAviso() {
    if (!_avisoPendiente || _avisoMostrando) return;
    if (_errorMascota != null || _errorCasillas != null) return;
    if (!mounted || !widget.activa || !widget.disenoZona) return;
    if (_hojaAbierta != _Hoja.ninguna) return;
    if (!(ModalRoute.of(context)?.isCurrent ?? true)) return;
    _mostrarAvisoCuarto();
  }

  /// La tarjeta de novedad «¡Nori estrena cuarto!» (T-154c), como la del gorro:
  /// un diálogo centrado sobre el fondo oscurecido. Solo se cierra con «¡A
  /// verlo!».
  void _mostrarAvisoCuarto() {
    _avisoMostrando = true;
    final casillas = _casillas;
    final casa = {...casaEquipadaNotifier.value};
    final fase = _fase;
    unawaited(
      TarjetaNovedad.mostrar<void>(
        context,
        constructor: (ctx) {
          final l = NordayCoreLocalizations.of(ctx)!;
          return TarjetaNovedad.enCuarto(
            claveSuperficie: const ValueKey('aviso_cuarto'),
            titulo: l.cuartoAvisoTitulo,
            texto: l.cuartoAvisoTexto,
            textoBoton: l.cuartoAvisoBoton,
            alPulsar: _cerrarAviso,
            conAhoraNo: false,
            bloqueante: true,
            dibujoASangre: true,
            dibujo: DibujoCuartoNuevo(
              casa: casa,
              casillas: casillas,
              fase: fase,
              imagen: widget.imagenArte,
            ),
          );
        },
      ).whenComplete(() => _avisoMostrando = false),
    );
  }

  /// «¡A verlo!»: cierra la tarjeta y deja la marca. Si guardar falla, se cierra
  /// igual (puede volver a salir otro día). Un segundo toque no hace nada.
  Future<void> _cerrarAviso() async {
    if (!_avisoPendiente) return;
    _avisoPendiente = false;
    Navigator.of(context).pop();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('cuarto_aviso_${widget.usuarioId}', true);
    } catch (_) {}
  }

  /// La tienda, para las hojas del modo zona. Si falla, las hojas salen sin
  /// lo que se vende; lo del inventario se sigue viendo igual.
  Future<void> _cargarCatalogo() async {
    try {
      final catalogo = await ApiServiceCore.getCatalogoProductos();
      if (!mounted) return;
      setState(() => _catalogo = catalogo);
    } catch (_) {
      if (!mounted) return;
      setState(() => _catalogo = const []);
    }
  }

  /// El saldo para la barra del modo zona. Si falla, no se pinta el número y
  /// la pantalla sigue como si nada: el saldo no es lo que la pantalla enseña.
  Future<void> _cargarSaldo() async {
    try {
      final saldo = await ApiServiceCore.getSaldoPuntos(widget.usuarioId);
      if (!mounted) return;
      setState(() => _saldo = saldo);
    } catch (_) {
      if (!mounted) return;
      setState(() => _saldo = null);
    }
  }

  Future<void> _cargarMascota() async {
    try {
      final data = await ApiServiceCore.getMascota(widget.usuarioId);
      // Para el avatar (T-032): la elegida, aunque la pantalla ya no esté.
      faseMascotaNotifier.value = data['fase'];
      if (!mounted) return;
      setState(() {
        _nombre = data['nombre'] ?? '';
        _nivel = data['nivel'] ?? 1;
        _xpEnNivelActual = data['xpEnNivelActual'] ?? 0;
        _xpParaSiguienteNivel = data['xpParaSiguienteNivel'] ?? 20;
        _fase = data['fase'] ?? 'HUEVO';
        _faseReal = data['faseReal'] ?? data['fase'] ?? 'HUEVO';
        _estado = animoDeMascota(data) ?? 'triste';
        _comidasHoy = (data['comidasHoy'] as num?)?.toInt() ?? 0;
        _comidasMaxDia = (data['comidasMaxDia'] as num?)?.toInt();
        _loading = false;
        _mascotaCargada = true;
        _errorMascota = null;
      });
    } catch (e) {
      if (!mounted) return;
      // Modo zona y nunca cargada: error del cuarto, sin datos de partida.
      final sinDatos = widget.disenoZona && !_mascotaCargada;
      setState(() {
        _loading = false;
        if (sinDatos) _errorMascota = e;
      });
      if (sinDatos) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(MensajesError.de(context, e))));
    }
  }

  /// El inventario es accesorio: si falla, la mascota se sigue viendo y el
  /// botón de alimentar se queda deshabilitado. No se avisa por separado
  /// porque un fallo de red ya lo canta la carga de la mascota. El vestidor
  /// se queda con el último inventario que llegó.
  Future<void> _cargarInventario() async {
    try {
      final inventario = await ApiServiceCore.getInventarioProductos(
        widget.usuarioId,
      );
      int? productoId;
      int cantidad = 0;
      for (final up in inventario) {
        if (up['producto']?['codigo'] == _codigoComida) {
          productoId = up['producto']['productoId'] as int?;
          cantidad = up['cantidad'] ?? 0;
          break;
        }
      }
      if (!mounted) return;
      setState(() {
        _comidaProductoId = productoId;
        _comidaCantidad = cantidad;
        _inventario = inventario;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _comidaCantidad = 0);
    }
  }

  /// Nori reacciona a la comida que acaba de dar (T-079b): las partículas de su
  /// tipo y la frase, de [codigoConsumido], que es el de la respuesta del
  /// backend. Un código desconocido no hace nada. Solo en el modo zona.
  void _reaccionarA(String? codigoConsumido) {
    if (!widget.disenoZona || !mounted) return;
    // El estado de la comida (T-080): un juego encima, con su propio reloj.
    unawaited(registrarComidaEnEstado(widget.usuarioId, codigoConsumido));
    final particula = particulaDe(codigoConsumido);
    if (particula != null) {
      _vezParticulas++;
      _disparoParticulas.value = (tipo: particula, vez: _vezParticulas);
    }
    final frase = fraseDeComida(
      NordayCoreLocalizations.of(context)!,
      codigoConsumido,
    );
    if (frase != null) {
      _timerFrase?.cancel();
      setState(() => _fraseComida = frase);
      _timerFrase = Timer(const Duration(seconds: 4), () {
        if (mounted) setState(() => _fraseComida = null);
      });
    }
  }

  /// Nori come: las dos caras de comer alternadas unos 2 s (con «reducir
  /// movimiento», fija la de masticar) y después `feliz` mientras salen las
  /// partículas y la frase ([_reaccionarA]); a los 4 s, su ánimo. Solo en el
  /// modo zona; en la pantalla de hoy, la reacción de siempre.
  void _comer(String? codigoConsumido) {
    if (!widget.disenoZona) {
      _reaccionarA(codigoConsumido);
      return;
    }
    _timerComer?.cancel();
    final fija = MediaQuery.disableAnimationsOf(context);
    var paso = 0;
    setState(
      () => _caraComer = fija ? estadoComiendoMastica : estadoComiendoBocado,
    );
    _timerComer = Timer.periodic(pasoCaraComer, (t) {
      if (!mounted) {
        t.cancel();
        return;
      }
      paso++;
      if (paso < pasosCaraComer) {
        if (!fija) {
          setState(
            () => _caraComer = paso.isOdd
                ? estadoComiendoMastica
                : estadoComiendoBocado,
          );
        }
        return;
      }
      t.cancel();
      setState(() => _caraComer = 'feliz');
      _reaccionarA(codigoConsumido);
      _timerComer = Timer(const Duration(seconds: 4), () {
        if (mounted) setState(() => _caraComer = null);
      });
    });
  }

  /// La comida de la pantalla de hoy (`disenoZona: false`): la de siempre.
  Future<void> _alimentar() async {
    final productoId = _comidaProductoId;
    if (productoId == null || _comidaCantidad <= 0) return;
    await _darComida(productoId);
  }

  /// Da de comer el producto [productoId]: el tope del día (sin llamar al
  /// backend si está lleno), el consumo, la XP, la reacción y el nivel. Lo usa
  /// la hoja Comer para cada comida (T-079a).
  Future<void> _darComida(int productoId) async {
    if (_alimentando) return;
    if (_lleno) {
      _avisarLleno(_comidasMaxDia!);
      return;
    }

    // El libro antes de esta comida: con 0 probadas, esta es la primera (T-207).
    final primeraComida = widget.disenoZona && _recetarioProbadas == 0;
    setState(() => _alimentando = true);
    try {
      final resultado = await ApiServiceCore.usarProducto(
        widget.usuarioId,
        productoId,
      );
      if (!mounted) return;
      if (primeraComida) unawaited(_pedirPistaPrimeraComida());
      // Nori come (unos 2 s) y después reacciona a lo que el backend dice que
      // se comió (T-079b).
      _comer(resultado['codigoConsumido'] as String?);
      // La primera vez que come esa comida: una tarjetita al recetario (T-108b).
      if (widget.disenoZona && resultado['primeraVez'] == true) {
        _avisarRecetarioNuevo(resultado['codigoConsumido'] as String?);
      }
      // La XP la manda el backend: aquí no se cablea. Y se anima sólo si hay
      // XP de verdad — no todos los consumibles la dan, aunque hoy la comida
      // sea el único que existe.
      final xp = resultado['xpGanada'] as int? ?? 0;
      if (xp > 0) {
        AnimacionPuntos.mostrar(context, xp, simbolo: 'XP');
        // Nori reacciona con el mismo gesto que al tocarla. Sólo con XP, como
        // el «+XP»: un consumible que no da XP no la anima.
        _reaccion.value++;
      }
      if (resultado['subioNivel'] == true) {
        // El nivel nuevo lo manda el backend en la misma respuesta. Se usa ése
        // y no `_nivel`, que hasta el `_cargarDatos` de abajo sigue siendo el
        // anterior; la caída sólo cubre que algún día deje de venir.
        final nivelNuevo = resultado['nivelNuevo'] as int? ?? 0;
        CelebracionNivel.mostrar(
          context,
          nivelNuevo > 0 ? nivelNuevo : _nivel + 1,
        );
      }
      await _cargarDatos();
    } catch (e) {
      if (!mounted) return;
      if (e is ApiException && e.esConflicto) {
        _avisarLleno(_comidasMaxDia ?? 3);
        await _cargarDatos();
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            MensajesError.de(
              context,
              e,
              generico: NordayCoreLocalizations.of(
                context,
              )!.mascotaErrorAlimentar,
            ),
          ),
        ),
      );
    } finally {
      if (mounted) setState(() => _alimentando = false);
    }
  }

  String get _imagenMascota => assetMascota(fase: _fase, estado: _estado);

  /// Sin nombre puesto, se muestra la fase localizada. Así el valor por
  /// defecto está traducido sin haber guardado nada en la BD.
  ///
  /// La traducción de fase y estado ya no vive aquí: la comparte
  /// [MensajesMascota] con la frase de contexto, para que las dos no puedan
  /// acabar diciendo cosas distintas de los mismos códigos.
  String _nombreVisible(NordayCoreLocalizations l) =>
      _nombre.isEmpty ? MensajesMascota.fase(l, _fase) : _nombre;

  Future<void> _editarNombre() async {
    final l = NordayCoreLocalizations.of(context)!;
    final controller = TextEditingController(text: _nombre);
    // El controller es local al dialogo: se destruye al cerrarse, pase lo que
    // pase. Si no, cada vez que se abre el dialogo se queda uno vivo.
    String? nuevoNombre;
    try {
      nuevoNombre = await showDialog<String>(
        context: context,
        builder: (ctx) => AlertDialog(
          shape: formaIdentidad(
            identidad(ctx),
            radio: identidad(ctx).radioHero,
          ),
          title: Text(l.mascotaPonleNombre),
          content: TextField(
            controller: controller,
            autofocus: true,
            maxLength: nombreMascotaMax,
            decoration: InputDecoration(hintText: l.mascotaHintNombre),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(l.cancelar),
            ),
            TextButton(
              onPressed: () => Navigator.pop(ctx, controller.text.trim()),
              child: Text(l.guardar),
            ),
          ],
        ),
      );
    } finally {
      controller.dispose();
    }

    final elegido = nuevoNombre;
    if (elegido != null && elegido.isNotEmpty && elegido != _nombre) {
      final anterior = _nombre;
      setState(() => _nombre = elegido);
      try {
        await ApiServiceCore.actualizarNombreMascota(widget.usuarioId, elegido);
      } catch (e) {
        if (mounted) {
          setState(() => _nombre = anterior);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                MensajesError.de(context, e, generico: l.mascotaErrorNombre),
              ),
            ),
          );
        }
      }
    }
  }

  /// Orden de evolución. Espeja el de MascotaService: el cliente no conoce
  /// los umbrales de nivel, sólo el orden, y compara contra la fase real que
  /// manda el servidor.
  static const _fases = ['HUEVO', 'CRIA', 'ADULTO'];

  bool _desbloqueada(String fase) =>
      _fases.indexOf(fase) <= _fases.indexOf(_faseReal);

  Future<void> _elegirFase(String fase) async {
    if (fase == _fase || !_desbloqueada(fase)) return;
    final anterior = _fase;
    // Optimista, como el nombre: la imagen cambia con el dedo y se revierte
    // si el servidor dice que no.
    setState(() => _fase = fase);
    faseMascotaNotifier.value = fase;
    try {
      await ApiServiceCore.elegirFaseMascota(widget.usuarioId, fase);
      // La mini vive fuera de esta pantalla y, al ser una pestaña y no una
      // pantalla empujada, no se entera de que hemos vuelto. Esta es la señal
      // que ya usa el dashboard al completar un hábito.
      solicitarRefrescoMascota();
    } catch (e) {
      // El avatar vuelve a la de antes aunque la pantalla ya no esté.
      faseMascotaNotifier.value = anterior;
      if (!mounted) return;
      setState(() => _fase = anterior);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(MensajesError.de(context, e))));
    }
  }

  /// Las tres fases en fila. Sin texto a propósito: son tres dibujos de Nori
  /// y se toca el que se quiere ver. Las no desbloqueadas van en gris oscuro
  /// con candado — enseñar que existen es parte del incentivo.
  Widget _selectorFases(BuildContext context, {bool enCuarto = false}) {
    final t = tokens(context);
    final colorAro = enCuarto ? PaletaCuarto.verdeTexto : t.primaryTrazo;
    final colorCandado = enCuarto ? PaletaCuarto.tintaSuave : t.textMuted;
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: _fases.map((fase) {
        final desbloqueada = _desbloqueada(fase);
        final elegida = fase == _fase;
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
          child: GestureDetector(
            onTap: desbloqueada ? () => _elegirFase(fase) : null,
            child: Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: elegida ? colorAro : Colors.transparent,
                  width: 2,
                ),
              ),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Opacity(
                    opacity: desbloqueada ? 1.0 : AppOpacidad.apagado,
                    child: ColorFiltered(
                      colorFilter: desbloqueada
                          ? const ColorFilter.mode(
                              Colors.transparent,
                              BlendMode.multiply,
                            )
                          : const ColorFilter.matrix(<double>[
                              0.2126,
                              0.7152,
                              0.0722,
                              0,
                              0,
                              0.2126,
                              0.7152,
                              0.0722,
                              0,
                              0,
                              0.2126,
                              0.7152,
                              0.0722,
                              0,
                              0,
                              0,
                              0,
                              0,
                              1,
                              0,
                            ]),
                      child: NoriVestida(
                        fase: fase,
                        estado: _estado,
                        tamano: 48,
                      ),
                    ),
                  ),
                  if (!desbloqueada)
                    Icon(LucideIcons.lock, size: 18, color: colorCandado),
                ],
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  /// Nori manda en la pantalla: ocupa casi tres cuartos del ancho. Los topes
  /// suben con el factor, pero el de arriba se queda algo por debajo de la
  /// proporción exacta (serían 372): en tablet el ancho crece mucho más que el
  /// alto, y pasado ese punto Nori empuja los botones fuera de la pantalla.
  double _tamanoMascota(BuildContext context) =>
      (MediaQuery.sizeOf(context).width * 0.72).clamp(185.0, 360.0);

  /// La escena entera: halo detrás, terrario bajo los pies, aro de XP
  /// alrededor y la mascota en medio. Cuatro capas que no se conocen entre
  /// sí — cada una lee de la identidad equipada por su cuenta.
  ///
  /// La caja es algo mayor que la ilustración para dejar sitio al aro por
  /// fuera; el halo desborda incluso eso, y por eso el `Stack` no clipa.
  Widget _escenario(BuildContext context, double pct) {
    final lado = _tamanoMascota(context);
    final caja = lado * 1.12;

    return SizedBox(
      width: caja,
      height: caja,
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.center,
        children: [
          HaloIdentidad(tamano: caja),
          Positioned(
            bottom: lado * 0.02,
            // La nieve se decide con la fecha del móvil en cada build: el
            // 7-ene se va sola al repintar, sin temporizador de medianoche.
            child: ValueListenableBuilder<ManifiestoArte>(
              valueListenable: manifiestoArteNotifier,
              builder: (context, manifiesto, _) => TerrarioIdentidad(
                ancho: lado * 0.68,
                nieve: manifiesto.nieveActiva(DateTime.now()),
              ),
            ),
          ),
          AnilloIdentidad(tamano: caja, pct: pct),
          AnimatedSwitcher(
            duration: AppMovimiento.medio,
            transitionBuilder: (child, animation) => FadeTransition(
              opacity: animation,
              child: ScaleTransition(scale: animation, child: child),
            ),
            child: MascotaAnimadaViva(
              // La clave es la ilustración, no el estado: el AnimatedSwitcher
              // tiene que cruzar cuando cambia lo que se ve.
              key: ValueKey(_imagenMascota),
              fase: _fase,
              estado: _estado,
              tamano: lado,
              permiteToque: true,
              reaccion: _reaccion,
              vestida: true,
            ),
          ),
          if (widget.alCompartir != null)
            Positioned(
              top: 0,
              right: 0,
              child: IconButton(
                onPressed: _compartiendo ? null : _compartir,
                tooltip: NordayCoreLocalizations.of(context)!.mascotaCompartir,
                icon: Icon(
                  LucideIcons.share2,
                  color: tokens(context).textMuted,
                ),
              ),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = tokens(context);
    final l = NordayCoreLocalizations.of(context)!;
    final pct = _xpParaSiguienteNivel > 0
        ? _xpEnNivelActual / _xpParaSiguienteNivel
        : 0.0;

    final contenido = widget.disenoZona
        ? ((_errorMascota != null || _errorCasillas != null)
              ? ErrorCuarto(
                  texto: MensajesError.de(
                    context,
                    _errorMascota ?? _errorCasillas!,
                    generico: l.cuartoError,
                  ),
                  alReintentar: _reintentar,
                )
              : (_loading || _casillas == null)
              ? _esqueletoZona()
              : _pantallaZona(context, pct))
        : _loading
        ? _skeletonMascota(context)
        : RefreshIndicator(
            onRefresh: _cargarDatos,
            // El scroll se conserva aunque el contenido quepa de sobra: es lo
            // que da el gesto de tirar para refrescar. Lo que añade el
            // LayoutBuilder es el `minHeight` del viewport, para que la
            // Column pueda centrarse verticalmente en ese hueco en vez de
            // apelotonarse arriba. Restamos el padding vertical (8 + 24)
            // porque el mínimo se aplica al contenido ya despadeado: sin eso
            // la pantalla scrollearía siempre 32px de más.
            child: LayoutBuilder(
              builder: (context, restricciones) => SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.lg,
                  AppSpacing.sm,
                  AppSpacing.lg,
                  AppSpacing.lg,
                ),
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    // El clamp cubre el viewport más bajo que el propio
                    // padding: un mínimo negativo revienta BoxConstraints.
                    minHeight: (restricciones.maxHeight - 32).clamp(
                      0.0,
                      double.infinity,
                    ),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    // Como hacía el ListView: los hijos ocupan todo el ancho,
                    // que es de lo que tiran la barra de XP y la fila de
                    // nivel.
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Center(child: _escenario(context, pct)),
                      const SizedBox(height: AppSpacing.sm),
                      Center(
                        child: GestureDetector(
                          onTap: _editarNombre,
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                _nombreVisible(l),
                                style: Theme.of(context).textTheme.displaySmall
                                    ?.copyWith(color: t.text),
                              ),
                              const SizedBox(width: AppSpacing.sm),
                              Icon(
                                LucideIcons.pencil,
                                size: 16,
                                color: t.textMuted,
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.ms),
                      Center(
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Flexible(
                              child: BurbujaContexto(
                                texto: MensajesMascota.contexto(
                                  l,
                                  codigoFase: _fase,
                                  codigoEstado: _estado,
                                  nivel: _nivel,
                                ),
                              ),
                            ),
                            ?widget.ayudaAnimo,
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.ms),
                      // Alimentar y la tienda van justo debajo de Nori, no al
                      // final: con el vestidor en medio, abajo quedaban fuera
                      // de la pantalla en un móvil normal.
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          OutlinedButton.icon(
                            key: widget.anclaAlimentar,
                            // Sin comida el botón sigue a la vista, apagado:
                            // es la pista de que hay algo que comprar en la
                            // tienda.
                            onPressed: _comidaCantidad > 0 && !_alimentando
                                ? _alimentar
                                : null,
                            icon: _alimentando
                                ? const SizedBox(
                                    width: 16,
                                    height: 16,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  )
                                : const Icon(LucideIcons.apple, size: 18),
                            label: Text(
                              '${l.mascotaAlimentar} ($_comidaCantidad)',
                            ),
                          ),
                          const SizedBox(width: AppSpacing.ms),
                          OutlinedButton.icon(
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) =>
                                      TiendaScreen(usuarioId: widget.usuarioId),
                                ),
                              ).then((_) => _cargarDatos());
                            },
                            icon: const Icon(LucideIcons.store, size: 18),
                            label: Text(l.tiendaTitulo),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.ms),
                      _selectorFases(context),
                      // Sin prendas no pinta nada, ni el hueco de arriba.
                      VestidorNori(
                        usuarioId: widget.usuarioId,
                        inventario: _inventario,
                        fase: _fase,
                      ),
                      const SizedBox(height: AppSpacing.md + AppSpacing.xs),
                      // Progreso desnudo, sin tarjeta: acompaña a Nori en vez
                      // de competir con ella por la atención. El progreso ya
                      // no va aquí: es el aro que rodea a la mascota. Lo que
                      // queda es la lectura exacta, que el aro no da.
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            l.mascotaNivel(_nivel),
                            style: Theme.of(
                              context,
                            ).textTheme.titleMedium?.copyWith(color: t.text),
                          ),
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                l.mascotaXp(
                                  _xpEnNivelActual,
                                  _xpParaSiguienteNivel,
                                ),
                                style: Theme.of(context).textTheme.bodyMedium
                                    ?.copyWith(color: t.textMuted),
                              ),
                              ?widget.ayudaXp,
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );

    if (widget.embebida) return contenido;

    return Scaffold(
      extendBodyBehindAppBar: true,
      // En el cuarto (`disenoZona`) la barra va sobre la pared crema: tinta
      // oscura fija de `PaletaCuarto`, no `t.text` (blanco en Profundidad y
      // Neotokyo+). Título «Nori», como la pastilla de la barra del cuarto.
      appBar: widget.disenoZona
          ? AppBar(
              // El techo es crema en las tres identidades: la hora, oscura.
              systemOverlayStyle: iconosBarraEstado(iconosOscuros: true),
              foregroundColor: PaletaCuarto.tinta,
              iconTheme: const IconThemeData(color: PaletaCuarto.tinta),
              title: Text(
                l.cuartoBarraNori,
                style: Theme.of(
                  context,
                ).textTheme.titleLarge?.copyWith(color: PaletaCuarto.tinta),
              ),
            )
          : AppBar(title: Text(l.mascotaTitulo)),
      body: Stack(
        // Un hijo no posicionado de Stack recibe constraints holgadas, no
        // ajustadas como las que daba `body:` directamente: sin esto
        // `contenido` se encoge a su tamaño minimo y el LayoutBuilder de más
        // abajo, que calcula minHeight a partir de restricciones.maxHeight,
        // pierde el viewport determinista que necesita.
        fit: StackFit.expand,
        children: [
          // Nivel 2: cielo tenue, como el resto de pantallas que se abren
          // encima del shell.
          const Positioned.fill(child: FondoIdentidad.habitacion()),
          // `extendBodyBehindAppBar` ya mete la altura del AppBar en el
          // padding del MediaQuery del body, y esa altura incluye la barra de
          // estado: el `_BodyBuilder` del Scaffold pone el `padding.top` en
          // `max(padding.top, altura del AppBar)`. Este SafeArea aparta las
          // dos cosas de una vez. El `Padding(top: kToolbarHeight)` que había
          // aquí reservaba el mismo espacio por segunda vez.
          // En el modo zona la escena llena la pantalla: sus piezas se apartan
          // del borde ellas mismas (la barra arriba, el panel abajo).
          widget.disenoZona ? contenido : SafeArea(child: contenido),
        ],
      ),
    );
  }

  // ---- Modo zona (T-065a1) -------------------------------------------------

  /// El esqueleto del cuarto (T-179). Con las casillas ya cargadas, la línea
  /// del suelo sale de la misma geometría que usa `_pantallaZona`.
  Widget _esqueletoZona() {
    final casillas = _casillas;
    final botones = widget.alCompartir != null ? 5 : 4;
    if (casillas == null) return EsqueletoCuarto(botones: botones);
    return LayoutBuilder(
      builder: (context, restricciones) {
        final g = GeometriaCuarto.calcular(
          casillas,
          Size(restricciones.maxWidth, restricciones.maxHeight),
          altoHojaFijo: MediaQuery.paddingOf(context).bottom + AppSpacing.ms,
        );
        return EsqueletoCuarto(lineaSuelo: g.lineaSuelo, botones: botones);
      },
    );
  }

  /// La pantalla de Nori en modo zona (T-111c): el cuarto de Nori a pantalla
  /// completa, una barra fina arriba, la frase sobre Nori y, abajo, los cinco
  /// botones, pegados abajo (T-173: sin hoja plegada). Con una hoja
  /// abierta, el cuarto se queda quieto a pantalla completa y la hoja flota
  /// encima (H34).
  Widget _pantallaZona(BuildContext context, double pct) {
    final l = NordayCoreLocalizations.of(context)!;
    final casillas = _casillas!;
    final reloj = _reloj!;
    _sincronizarCristal();
    final reducirMovimiento =
        MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final zona = LayoutBuilder(
      builder: (context, restricciones) {
        final ancho = restricciones.maxWidth;
        final alto = restricciones.maxHeight;
        // Sin hoja plegada (T-173): la zona de abajo es el margen del sistema
        // más el aire de los botones.
        final altoTira = MediaQuery.paddingOf(context).bottom + AppSpacing.ms;
        final g = GeometriaCuarto.calcular(
          casillas,
          Size(ancho, alto),
          altoHojaFijo: altoTira,
        );
        _evaluarEntrada(g, MediaQuery.devicePixelRatioOf(context));
        final nori = g.casillas['nori']!;
        final hoja = _hojaAbierta != _Hoja.ninguna;
        final decorando = _hojaAbierta == _Hoja.decorar;
        final pestanasDecorar = decorando
            ? _casillasDecorar(DateTime.now())
            : const <String>[];
        final elegida = decorando
            ? _pestanaDecorarActual(pestanasDecorar)
            : null;
        // La pista del cuarto (T-207) se pide la primera vez que se pinta el
        // cuarto ya cargado y sin hoja.
        if (!hoja && !_pistaCuartoPedida && widget.intentarPista != null) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted && _hojaAbierta == _Hoja.ninguna) _pedirPistaCuarto();
          });
        }
        return Listener(
          // Tocar en cualquier sitio (un botón, el cuarto) quita la pista.
          behavior: HitTestBehavior.translucent,
          onPointerDown: (_) => _quitarPistaCuarto(),
          child: Stack(
            fit: StackFit.expand,
            children: [
              Stack(
                fit: StackFit.expand,
                children: [
                  ValueListenableBuilder<EstadoExterior>(
                    valueListenable: reloj,
                    // Hasta que llega todo, el cuarto va velado (los botones
                    // no); luego aparece con un fundido (T-241).
                    builder: (context, exterior, _) =>
                        TweenAnimationBuilder<double>(
                          tween: Tween(end: _entradaResuelta ? 1.0 : 0.0),
                          duration: reducirMovimiento
                              ? Duration.zero
                              : _fundidoEntrada,
                          builder: (context, opacidad, _) => CuartoNori(
                            opacidadEscena: opacidad,
                            casillas: casillas,
                            exterior: exterior,
                            altoHojaFijo: altoTira,
                            nori: _noriCuarto(),
                            piezas: _piezasCuarto(),
                            formas: _formasCuarto(nori),
                            luzPorHora: false,
                            mascaraCristal: _mascaraCristal,
                            cajaCristal: _cajaCristal(),
                            casillaElegida: elegida,
                            casillasTocables: decorando
                                ? pestanasDecorar.toSet()
                                : hoja
                                ? const <String>{}
                                : const {'nori'},
                            alTocarCasilla: decorando
                                ? _tocarSitioDecorar
                                : (id) {
                                    if (id == 'nori') _tocarNori();
                                  },
                            nombreCasilla: (id) => id == 'nori'
                                ? l.cuartoTocarNori
                                : nombreCasilla(l, id),
                            // La zona acaba 4·k por encima de `hoja_desde`: se baja
                            // esa franja para que el aire de abajo sea exacto.
                            botones: hoja
                                ? null
                                : Align(
                                    alignment: Alignment.bottomCenter,
                                    child: Transform.translate(
                                      offset: Offset(0, 4 * g.k),
                                      child: _botonesCuarto(context, l),
                                    ),
                                  ),
                          ),
                        ),
                  ),
                  // La burbuja, fuera del cuarto y pegada a Nori.
                  Positioned(
                    left: 16,
                    right: 16,
                    bottom: alto - nori.top + 4,
                    child: _burbujaNori(context, l, hoja),
                  ),
                  // La pista de la primera vez, justo encima de los botones.
                  if (_pistaCuarto && !hoja)
                    Positioned(
                      left: AppSpacing.md,
                      right: AppSpacing.md,
                      bottom: alto - g.botones.top + AppSpacing.sm,
                      child: Center(
                        child: _conEntrada(
                          context,
                          GestureDetector(
                            key: const ValueKey('pista_cuarto'),
                            behavior: HitTestBehavior.opaque,
                            onTap: _quitarPistaCuarto,
                            child: BurbujaContexto(
                              enCuarto: true,
                              texto: l.pistaCuarto,
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              if (hoja)
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  child: _hojaZona(context, l),
                ),
              // La barra (plegable, T-154b) y, debajo en la misma columna, la
              // comida nueva en el recetario (T-108b, T-133): encima de todo,
              // también de la hoja Comer abierta, y sigue a la barra al
              // plegarla o desplegarla.
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                child: SafeArea(
                  bottom: false,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.ms,
                      AppSpacing.sm,
                      AppSpacing.ms,
                      0,
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _barraCuarto(context, l, pct),
                        if (_recetarioNuevo case final codigo?) ...[
                          const SizedBox(height: AppSpacing.sm),
                          Padding(
                            key: const ValueKey('tarjeta_recetario_nuevo'),
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.xs,
                            ),
                            child: _tarjetaRecetarioNuevo(context, l, codigo),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
    // La letra del cuarto, en un solo sitio (T-178a): lo de dentro lee el
    // `Theme` con el `context` del `builder`, que ya está bajo este envoltorio.
    return EnElCuarto(
      child: Theme(
        data: Theme.of(context).copyWith(textTheme: PaletaCuarto.textoCuarto()),
        child: zona,
      ),
    );
  }

  // ---- Entrada del cuarto entero (T-241) -----------------------------------

  /// Lo que espera la primera entrada a que lleguen las piezas y las prendas.
  static const Duration _esperaEntrada = Duration(milliseconds: 1500);

  /// El fundido con el que aparece el cuarto tras esperar.
  static const Duration _fundidoEntrada = AppMovimiento.entrada;

  /// `true` cuando ya no se espera más (nada que esperar, todo listo, o pasó
  /// el plazo). Una vez, para toda la vida de la pantalla.
  bool _entradaResuelta = false;
  Timer? _timerEntrada;

  /// Las imágenes (`ruta@ancho`) ya pedidas y las ya descomprimidas al ancho al
  /// que se pintan: las piezas de la casa, como `ObjetoCasa`; las prendas, como
  /// `NoriVestida`. Hasta entonces saldrían después que lo demás (se veían
  /// aparecer de una en una).
  final Set<String> _entradaPedidas = {};
  final Set<String> _entradaListas = {};

  /// Las rutas de las prendas puestas que el cuarto necesita para verse
  /// entero. `null` si hay algo puesto (casa o prendas) y el manifiesto aún no
  /// ha llegado: no se sabe qué hay que esperar.
  List<String>? _prendasDeEntrada() {
    final manifiesto = manifiestoArteNotifier.value;
    final casa = _casaPuesta();
    final prendas = prendasEquipadasNotifier.value;
    if (casa.isEmpty && prendas.isEmpty) return const [];
    if (manifiesto.objetos.isEmpty && manifiesto.prendas.isEmpty) return null;
    return rutasDePrendasPuestas(
      puestas: prendas,
      manifiesto: manifiesto,
      fase: _fase,
      estado: _estado,
    );
  }

  /// Las imágenes que el cuarto necesita para verse entero con la geometría
  /// [g], cada una con el ancho en píxeles al que se descomprime al pintarla:
  /// las piezas de la casa ([imagenesDelCuarto]) y las prendas de Nori (al
  /// lado de Nori en su casilla, con el margen de la animación, como
  /// `NoriVestida` dentro de `MascotaAnimadaViva`). `null` si aún no se sabe.
  List<({String ruta, int ancho})>? _imagenesDeEntrada(
    GeometriaCuarto g,
    double densidad,
  ) {
    final casillas = _casillas;
    final prendas = _prendasDeEntrada();
    if (prendas == null || casillas == null) return null;
    final rectNori = g.casillas['nori'];
    final ladoNori = rectNori == null
        ? 0.0
        : math.max(0.0, cajaNori(Offset.zero & rectNori.size, _fase).width);
    final anchoPrenda = ImagenMascota.anchoDescodificado(
      tamano: ladoNori,
      densidad: densidad,
      margen: margenAnimacionMascota,
    );
    return [
      ...imagenesDelCuarto(_casaPuesta(), casillas, g, densidad).values,
      for (final r in prendas) (ruta: r, ancho: anchoPrenda),
    ];
  }

  void _terminarEntrada() {
    _timerEntrada?.cancel();
    _timerEntrada = null;
    if (_entradaResuelta) return;
    if (mounted) setState(() => _entradaResuelta = true);
  }

  /// Se llama al pintar el cuarto, con su geometría [g], sin `setState`.
  /// Decide si ya se puede enseñar entero y, si no, pide lo que falta y
  /// arranca el plazo. Cada imagen cuenta cuando está descomprimida al ancho
  /// al que se pinta ([_imagenesDeEntrada]), con la misma clave de la caché de
  /// imágenes que `Image.file(cacheWidth:)`.
  void _evaluarEntrada(GeometriaCuarto g, double densidad) {
    if (_entradaResuelta) return;
    final imagenes = _imagenesDeEntrada(g, densidad);
    final faltan = imagenes == null
        ? null
        : [
            for (final i in imagenes)
              if (!_entradaListas.contains('${i.ruta}@${i.ancho}')) i,
          ];
    if (faltan != null && faltan.isEmpty) {
      _entradaResuelta = true;
      _timerEntrada?.cancel();
      _timerEntrada = null;
      return;
    }
    _timerEntrada ??= Timer(_esperaEntrada, _terminarEntrada);

    final servicio = ArtePrendasService();
    final pedir = widget.imagenArte ?? servicio.imagen;
    for (final i in faltan ?? const <({String ruta, int ancho})>[]) {
      final clave = '${i.ruta}@${i.ancho}';
      if (!_entradaPedidas.add(clave)) continue;
      unawaited(() async {
        File? fichero = servicio.imagenYaEncontrada(i.ruta);
        try {
          fichero ??= await pedir(i.ruta);
        } catch (_) {
          fichero = null;
        }
        // Si no llega, no cuenta: el plazo se encarga.
        if (fichero == null || !mounted) return;
        try {
          // La misma clave que `Image.file(cacheWidth:)` de `ObjetoCasa` y de
          // `NoriVestida`.
          await MascotaScreen.descomprimirImagen(
            ResizeImage(FileImage(fichero), width: i.ancho),
            context,
          );
        } catch (_) {
          // Una imagen rota no espera más: se pinta como siempre.
        }
        _entradaListas.add(clave);
        if (mounted && !_entradaResuelta) setState(() {});
      }());
    }
  }

  /// Lo que hay puesto en cada casilla de [casillasCasa].
  Map<String, String> _casaPuesta() => casaEquipadaNotifier.value;

  /// La máscara del cristal de la ventana puesta: su ruta en el manifiesto y,
  /// cuando llega, su imagen. `null` sin ruta o sin fichero.
  String? _rutaCristal;
  ImageProvider? _mascaraCristal;

  void _alCambiarManifiesto() {
    if (mounted) setState(() {});
  }

  /// La caja del cristal de la ventana puesta en fracciones de su lienzo, o
  /// `null` sin ventana, sin caja en el manifiesto o sin casilla en el JSON.
  Rect? _cajaCristal() => cajaCristalDelCuarto(_casaPuesta(), _casillas);

  /// Mira la ruta del cristal de la ventana puesta y, si cambió, pide el
  /// fichero (sin esperar). Nunca lanza.
  void _sincronizarCristal() {
    final ruta = rutaCristalDelCuarto(_casaPuesta());
    if (ruta == _rutaCristal) return;
    _rutaCristal = ruta;
    _mascaraCristal = null;
    if (ruta == null) return;
    final imagen = widget.imagenArte ?? ArtePrendasService().imagen;
    unawaited(() async {
      File? fichero;
      try {
        fichero = await imagen(ruta);
      } catch (_) {
        fichero = null;
      }
      if (fichero == null || !mounted || _rutaCristal != ruta) return;
      setState(() => _mascaraCristal = FileImage(fichero!));
    }());
  }

  /// Las piezas del cuarto: un [ObjetoCasa] por cada casilla con algo puesto,
  /// sin dibujo de reserva. Pared, suelo y techo van en una caja del tamaño de
  /// su fondo (`CuartoNori` los mete en un `FittedBox`); si el fondo no está en
  /// el JSON, esa pieza no entra.
  Map<String, Widget> _piezasCuarto() =>
      piezasDelCuarto(_casaPuesta(), _casillas, imagen: widget.imagenArte);

  /// La forma de cada pieza puesta (silueta, base y patas del manifiesto,
  /// entre el lienzo de su casilla) y la de Nori en [rectNori]. Una pieza a la
  /// que le falte la silueta o la base no lleva forma: sin sombra.
  Map<String, FormaPieza> _formasCuarto(Rect rectNori) => {
    ...formasDelCuarto(_casaPuesta(), _casillas),
    'nori': formaNori(rectNori, _fase),
  };

  /// Nori en su casilla del cuarto: la mascota viva con el estado de la comida
  /// y las partículas, en un cuadrado de lado T con los pies en el borde de
  /// abajo de la casilla ([cajaNori]; sin recortar). La frase de la comida no
  /// va aquí: sale en la burbuja de encima.
  Widget _noriCuarto() {
    return LayoutBuilder(
      builder: (context, caja) {
        final casilla = Offset.zero & Size(caja.maxWidth, caja.maxHeight);
        final cuadro = cajaNori(casilla, _fase);
        final lado = math.max(0.0, cuadro.width);
        return Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned.fromRect(
              rect: cuadro,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  // El estado de la comida (T-080) se escucha aquí: al acabar a
                  // los 10 min, Nori vuelve a quieto.
                  ValueListenableBuilder<EstadoComida?>(
                    valueListenable: estadoComidaNotifier,
                    builder: (context, estadoComida, _) => MascotaAnimadaViva(
                      // La ilustración manda la clave, como en la pantalla de
                      // hoy: cruza cuando cambia lo que se ve.
                      key: ValueKey(_imagenMascota),
                      fase: _fase,
                      estado: _estado,
                      tamano: lado,
                      permiteToque: true,
                      reaccion: _reaccion,
                      vestida: true,
                      prendas: prendasEquipadasNotifier,
                      estadoComida: estadoComida,
                      estadoCara: _caraComer,
                      // De pie en el suelo: quieta, sin respirar (H22, D-105).
                      quieta: true,
                    ),
                  ),
                  // Las partículas de la comida, sobre Nori (T-079b).
                  Positioned.fill(
                    child: ParticulasComida(disparo: _disparoParticulas),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  /// La burbuja encima de Nori: la frase de la comida (4 s; sale también con una
  /// hoja abierta, porque se come desde la hoja Comer) o, si no hay, la de ánimo
  /// (8 s al cargar; con una hoja abierta no sale). Sin ninguna, nada.
  Widget _burbujaNori(
    BuildContext context,
    NordayCoreLocalizations l,
    bool hojaAbierta,
  ) {
    final frase = _fraseComida;
    if (frase != null) {
      return Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Flexible(
            child: IgnorePointer(
              child: BurbujaContexto(texto: frase, enCuarto: true),
            ),
          ),
        ],
      );
    }
    if (!_animoVisible || hojaAbierta) return const SizedBox.shrink();
    // H41: forma de la identidad, a prueba en el móvil; la alternativa A
    // (cuarto en dos niveles con barra de XP) está en el ROADMAP.
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Flexible(
          child: BurbujaContexto(
            texto: MensajesMascota.contexto(
              l,
              codigoFase: _fase,
              codigoEstado: _estado,
              nivel: _nivel,
            ),
          ),
        ),
        ?widget.ayudaAnimo,
      ],
    );
  }

  /// Opción 1 de las tres (barra fina arriba). Las otras dos están en el
  /// encargo cuarto-integracion; si se cambia, solo cambia este método y la
  /// burbuja.
  ///
  /// Fila 1: nombre (con lápiz), estado de la comida y saldo. Fila 2: nivel,
  /// barra de XP y XP.
  Widget _barraCuarto(
    BuildContext context,
    NordayCoreLocalizations l,
    double pct,
  ) {
    final sinAnimar = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final barra = _barraDesplegada
        ? _barraCompleta(context, l, pct)
        : _barraPlegada(context, l);
    // Sin animaciones, el cambio es en el acto. (Un `AnimatedSize` con
    // `Duration.zero` se re-ensucia a sí mismo al maquetar.)
    if (sinAnimar) return barra;
    return AnimatedSize(
      duration: AppMovimiento.medio,
      curve: AppMovimiento.curva,
      alignment: Alignment.topCenter,
      child: barra,
    );
  }

  /// La barra plegada (T-154b): la pastilla del nombre, que la despliega, y
  /// las monedas.
  Widget _barraPlegada(BuildContext context, NordayCoreLocalizations l) {
    final estilo = Theme.of(context).textTheme;
    final nombre = _nombre.isEmpty ? l.cuartoBarraNori : _nombre;
    // `spaceBetween` y no un `Spacer`: el `Flexible` suelto se quedaba con la
    // mitad del hueco y lo que no usaba quedaba detrás de las monedas (H24).
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Flexible(
          child: Semantics(
            button: true,
            expanded: false,
            label: l.cuartoBarraMostrarNivel,
            excludeSemantics: true,
            onTap: _alternarBarra,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: _alternarBarra,
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 48, minWidth: 48),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: PaletaCuarto.barra,
                    borderRadius: BorderRadius.circular(PaletaCuarto.radio),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.ms,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Flexible(
                          child: Text(
                            nombre,
                            style: estilo.titleMedium?.copyWith(
                              color: PaletaCuarto.tinta,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.xs),
                        Icon(
                          LucideIcons.chevronDown,
                          size: 16,
                          color: PaletaCuarto.tintaSuave,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        if (_saldo != null) ...[
          const SizedBox(width: AppSpacing.sm),
          // Una cápsula igual que la del nombre: mismo alto y relleno.
          ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: PaletaCuarto.barra,
                borderRadius: BorderRadius.circular(PaletaCuarto.radio),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.ms),
                child: Center(
                  widthFactor: 1,
                  heightFactor: 1,
                  child: PastillaSaldo(saldo: _saldo!, enCuarto: true),
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }

  /// La barra desplegada: la de siempre, con «▴» para recogerla.
  Widget _barraCompleta(
    BuildContext context,
    NordayCoreLocalizations l,
    double pct,
  ) {
    final estilo = Theme.of(context).textTheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: PaletaCuarto.barra,
        borderRadius: BorderRadius.circular(PaletaCuarto.radio),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.ms,
          vertical: AppSpacing.xs,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: ValueListenableBuilder<EstadoComida?>(
                    valueListenable: estadoComidaNotifier,
                    builder: (context, estadoComida, _) => Row(
                      children: [
                        Flexible(
                          child: Semantics(
                            button: true,
                            label: l.mascotaPonleNombre,
                            child: GestureDetector(
                              behavior: HitTestBehavior.opaque,
                              onTap: _editarNombre,
                              child: ConstrainedBox(
                                constraints: const BoxConstraints(
                                  minHeight: 48,
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Flexible(
                                      child: Text(
                                        _nombreVisible(l),
                                        style: estilo.titleMedium?.copyWith(
                                          color: PaletaCuarto.tinta,
                                        ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                    const SizedBox(width: AppSpacing.sm),
                                    Icon(
                                      LucideIcons.pencil,
                                      size: 16,
                                      color: PaletaCuarto.tintaSuave,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                        Semantics(
                          button: true,
                          expanded: true,
                          label: l.cuartoBarraOcultarNivel,
                          excludeSemantics: true,
                          onTap: _alternarBarra,
                          child: GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: _alternarBarra,
                            child: SizedBox(
                              width: 48,
                              height: 48,
                              child: Center(
                                child: Icon(
                                  LucideIcons.chevronUp,
                                  size: 16,
                                  color: PaletaCuarto.tintaSuave,
                                ),
                              ),
                            ),
                          ),
                        ),
                        if (estadoComida != null)
                          Flexible(
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  ' · ',
                                  style: estilo.bodyMedium?.copyWith(
                                    color: PaletaCuarto.tintaSuave,
                                  ),
                                ),
                                Flexible(
                                  child: Text(
                                    estadoComida == EstadoComida.hipo
                                        ? l.estadoComidaHipo
                                        : l.estadoComidaMimoso,
                                    style: estilo.bodyMedium?.copyWith(
                                      color: PaletaCuarto.tintaSuave,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
                if (_saldo != null) ...[
                  const SizedBox(width: AppSpacing.sm),
                  PastillaSaldo(saldo: _saldo!, enCuarto: true),
                ],
              ],
            ),
            Row(
              children: [
                Flexible(
                  child: Text(
                    l.mascotaNivel(_nivel),
                    style: estilo.labelLarge?.copyWith(
                      color: PaletaCuarto.tintaSuave,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(child: BarraProgreso.cuarto(valor: pct)),
                const SizedBox(width: AppSpacing.sm),
                Flexible(
                  child: Text(
                    l.mascotaXp(_xpEnNivelActual, _xpParaSiguienteNivel),
                    style: estilo.bodyMedium?.copyWith(
                      color: PaletaCuarto.tintaSuave,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                ?widget.ayudaXp,
              ],
            ),
            const SizedBox(height: AppSpacing.xs),
          ],
        ),
      ),
    );
  }

  /// Los cinco botones redondos del cuarto, con su nombre debajo. Compartir
  /// solo sale si la app enchufa `alCompartir`.
  Widget _botonesCuarto(BuildContext context, NordayCoreLocalizations l) {
    // Con la cápsula del nombre (y más con letra grande, a dos líneas) la
    // fila es más alta que la zona de los botones: `CuartoNori` la apoya en el
    // borde de abajo y la deja crecer hacia arriba sin perder el toque.
    // Alineados por arriba (T-200): el cuadrado de cada botón queda a la misma
    // altura aunque una etiqueta mida más.
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [..._botonesCuartoHijos(context, l)],
    );
  }

  List<Widget> _botonesCuartoHijos(
    BuildContext context,
    NordayCoreLocalizations l,
  ) {
    return [
      _botonCuarto(
        context,
        'assets/tienda/boton_comer.png',
        l.casaComer,
        () => _abrirHoja(_Hoja.comer),
        clave: widget.anclaAlimentar,
      ),
      _botonCuarto(
        context,
        'assets/tienda/boton_vestir.png',
        l.casaVestir,
        () => _abrirHoja(_Hoja.vestir),
      ),
      _botonCuarto(
        context,
        'assets/tienda/boton_decorar.png',
        l.casaDecorar,
        () => _abrirHoja(_Hoja.decorar),
      ),
      _botonCuarto(
        context,
        'assets/tienda/boton_tienda.png',
        l.tiendaTitulo,
        _abrirTiendaZona,
      ),
      if (widget.alCompartir != null)
        _botonCuarto(
          context,
          'assets/tienda/boton_compartir.png',
          l.casaCompartir,
          _compartiendo ? null : _compartir,
        ),
    ];
  }

  /// Lado del botón del cuarto y de su icono (T-158; antes 56 y 26).
  static const double _ladoBotonCuarto = 60;
  static const double _ladoIconoBotonCuarto = 32;

  /// Un botón (60) con su nombre debajo. Se encoge antes que desbordar
  /// la zona de los botones.
  Widget _botonCuarto(
    BuildContext context,
    String ruta,
    String texto,
    VoidCallback? alPulsar, {
    Key? clave,
  }) {
    // Regla del cuarto (D-107, T-175): crema, tinta marrón y radio 20 en las
    // tres identidades.
    final forma = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(PaletaCuarto.radio),
      side: const BorderSide(color: PaletaCuarto.borde),
    );
    final tintaPulsar = PaletaCuarto.tinta.withValues(
      alpha: AppOpacidad.bordeSuave,
    );
    // `Flexible` suelto: con letra grande el botón se reparte la fila en vez
    // de desbordar; el nombre pasa a dos líneas.
    return Flexible(
      child: Semantics(
        key: clave,
        button: true,
        label: texto,
        excludeSemantics: true,
        // Tocar el nombre también cuenta: todo el botón es el área táctil.
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: alPulsar,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Material(
                color: PaletaCuarto.cremaOpaca,
                shape: forma,
                child: InkWell(
                  customBorder: forma,
                  splashColor: tintaPulsar,
                  highlightColor: tintaPulsar,
                  onTap: alPulsar,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(minWidth: 48),
                    child: SizedBox(
                      width: _ladoBotonCuarto,
                      height: _ladoBotonCuarto,
                      child: Center(
                        child: Image.asset(
                          ruta,
                          package: 'norday_flutter_core',
                          width: _ladoIconoBotonCuarto,
                          height: _ladoIconoBotonCuarto,
                          color: PaletaCuarto.tinta,
                          colorBlendMode: BlendMode.srcIn,
                          excludeFromSemantics: true,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              DecoratedBox(
                decoration: BoxDecoration(
                  color: PaletaCuarto.cremaOpaca,
                  borderRadius: BorderRadius.circular(AppRadius.capsula),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.sm,
                    vertical: AppSpacing.xs,
                  ),
                  child: _etiquetaBotonCuarto(context, texto),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// El nombre del botón (H31, T-200). Con letra normal o poca va en una sola
  /// línea y, si no cabe en su columna, encoge solo esa etiqueta (así ninguna
  /// palabra se parte y los cinco botones miden lo mismo). Con letra grande
  /// (más de 1,3), como antes: hasta dos líneas y sin encoger (T-186a).
  Widget _etiquetaBotonCuarto(BuildContext context, String texto) {
    final estilo = PaletaCuarto.textoCuarto().labelMedium?.copyWith(
      color: PaletaCuarto.tinta,
    );
    final letraGrande = MediaQuery.textScalerOf(context).scale(10) > 13;
    if (letraGrande) {
      return Text(
        texto,
        maxLines: 2,
        textAlign: TextAlign.center,
        style: estilo,
      );
    }
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Text(
        texto,
        maxLines: 1,
        softWrap: false,
        textAlign: TextAlign.center,
        style: estilo,
      ),
    );
  }

  /// La tienda (el escaparate), y al volver se recargan los datos y el saldo.
  /// Las hojas la abren en su pestaña (T-155): Comer en «Comida y pausas»,
  /// Vestir en Nori y Decorar en Casa filtrada en su casilla; la hoja se queda
  /// abierta, para usar enseguida lo comprado. «Ponérmelo ahora» vuelve aquí.
  void _abrirTiendaZona({PestanaTienda? pestana, String? casilla}) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (ctx) => TiendaScreen(
          usuarioId: widget.usuarioId,
          escaparate: true,
          alIrANori: () => Navigator.of(ctx).pop(),
          pestanaInicial: pestana,
          casillaInicial: casilla,
        ),
      ),
    ).then((_) => _cargarDatos());
  }

  // ---- Hojas del modo zona (T-065a2) ---------------------------------------

  /// Cambia la hoja abierta y avisa a la app solo al pasar de «ninguna» a
  /// «alguna» y al revés (y solo en el modo zona).
  void _ponerHoja(_Hoja h) {
    final habia = _hojaAbierta != _Hoja.ninguna;
    // Las pistas se van sin `setState`: quien llama ya repinta. La del cuarto,
    // al abrir cualquier hoja; la de la primera comida, al salir de Comer.
    if (_pistaCuarto && h != _Hoja.ninguna) {
      _pistaCuarto = false;
      widget.cerrarPista?.call(PistasCuarto.cuarto);
    }
    if (_pistaPrimeraComida && h != _Hoja.comer) {
      _pistaPrimeraComida = false;
      widget.cerrarPista?.call(PistasCuarto.primeraComida);
    }
    _hojaAbierta = h;
    final hay = h != _Hoja.ninguna;
    final aviso = widget.alCambiarHojaAbierta;
    if (habia != hay && widget.disenoZona && aviso != null) {
      // Al acabar el fotograma: se puede llamar en plena construcción
      // (`didUpdateWidget`) o al desmontar (`dispose`), y la app hará
      // `setState` con el aviso.
      WidgetsBinding.instance.addPostFrameCallback((_) => aviso(hay));
    }
  }

  void _abrirHoja(_Hoja h) {
    setState(() => _ponerHoja(h));
    if (h == _Hoja.comer && widget.disenoZona) unawaited(_cargarRecetario());
  }

  /// La cuenta del recetario para el botón de la hoja Comer. Si falla, el
  /// botón sale sin la cuenta.
  Future<void> _cargarRecetario() async {
    try {
      final entradas = await ApiServiceCore.getRecetario(widget.usuarioId);
      if (!mounted) return;
      setState(() {
        _recetarioTotal = entradas.length;
        _recetarioProbadas = entradas.where((e) => e['probada'] == true).length;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _recetarioTotal = null;
        _recetarioProbadas = null;
      });
    }
  }

  void _abrirRecetario() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => RecetarioScreen(usuarioId: widget.usuarioId),
      ),
    );
  }

  /// La tarjetita de la primera vez (T-108b): una comida nueva en el recetario.
  /// Sale arriba, bajo la barra, dura unos 4 s y al tocarla abre el recetario.
  /// No es un `SnackBar`: abajo la taparía la hoja Comer, y subirlo con el
  /// margen lo dejaba fuera de su caja, sin recibir toques.
  void _avisarRecetarioNuevo(String? codigo) {
    if (codigo == null || !mounted) return;
    unawaited(AnalyticsCore.recetarioNueva(codigo));
    _timerRecetario?.cancel();
    setState(() => _recetarioNuevo = codigo);
    _timerRecetario = Timer(const Duration(seconds: 4), () {
      if (mounted) setState(() => _recetarioNuevo = null);
    });
  }

  void _tocarRecetarioNuevo() {
    _timerRecetario?.cancel();
    setState(() => _recetarioNuevo = null);
    _abrirRecetario();
  }

  Widget _tarjetaRecetarioNuevo(
    BuildContext context,
    NordayCoreLocalizations l,
    String codigo,
  ) {
    // Dentro del cuarto (D-107): crema, tinta y radio 20 en las tres
    // identidades, no la superficie de la identidad.
    final estilos = PaletaCuarto.textoCuarto();
    final recuerdo = recuerdoDeComida(l, codigo);
    return Semantics(
      button: true,
      child: GestureDetector(
        key: const ValueKey('recetario_nuevo'),
        behavior: HitTestBehavior.opaque,
        onTap: _tocarRecetarioNuevo,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: PaletaCuarto.cremaOpaca,
            border: Border.all(color: PaletaCuarto.borde),
            borderRadius: BorderRadius.circular(PaletaCuarto.radio),
          ),
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.ms),
            child: Row(
              children: [
                DibujoComida(codigo: codigo, tamano: 40),
                const SizedBox(width: AppSpacing.ms),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        l.recetarioNuevo,
                        style: estilos.titleSmall?.copyWith(
                          color: PaletaCuarto.tinta,
                        ),
                      ),
                      if (recuerdo != null)
                        Text(
                          recuerdo,
                          style: estilos.bodySmall?.copyWith(
                            color: PaletaCuarto.tintaSuave,
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Solo cierra si la hoja que se cierra es la que está abierta. Al abrir
  /// otra, la anterior avisa de que se cierra, y eso no debe tirar la nueva.
  void _cerrarHoja(_Hoja h) {
    if (!mounted || _hojaAbierta != h) return;
    setState(() => _ponerHoja(_Hoja.ninguna));
    if (_avisoPendiente) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _intentarAviso());
    }
  }

  /// Cambió lo puesto: se repinta la pantalla (las tarjetas dicen si está
  /// puesta o no).
  void _alPrendasCambian() {
    if (mounted) setState(() {});
  }

  void _tocarSitioDecorar(String sitio) {
    setState(() => _pestanaDecorar = sitio);
  }

  void _mostrarErrorZona(Object e) {
    if (!mounted) return;
    MensajesError.enSnackBar(
      context,
      e,
      generico: NordayCoreLocalizations.of(context)!.tiendaError,
    );
  }

  /// Pone una prenda tuya.
  Future<void> _equiparPrendaZona(
    int productoId,
    String codigo,
    String sitio,
  ) async {
    try {
      final logros = await Equipamiento.equiparPrenda(
        widget.usuarioId,
        productoId,
        codigo,
        sitio,
      );
      if (mounted) await CelebracionService.mostrar(logros);
    } catch (e) {
      _mostrarErrorZona(e);
    }
  }

  /// «Nada» en un sitio: quita lo que hay puesto en él.
  Future<void> _quitarPrendaZona(String sitio) async {
    final id = _productoIdDe(prendasEquipadasNotifier.value[sitio]);
    if (id == null) return;
    try {
      await Equipamiento.desequiparPrenda(widget.usuarioId, id, sitio);
    } catch (e) {
      _mostrarErrorZona(e);
    }
  }

  /// «Nada» en un sitio de objetos: quita lo que hay puesto en él.
  Future<void> _quitarCasaZona(String sitio) async {
    // Red de seguridad: lo que forma el cuarto no se quita (H30).
    if (casillasEstructura.contains(sitio)) return;
    final id = _productoIdDe(casaEquipadaNotifier.value[sitio]);
    if (id == null) return;
    try {
      // Lo que necesitaba esta casilla se quita con ella (T-176), y la casa
      // se actualiza una sola vez al final.
      final piezas = <String, int>{sitio: id};
      for (final e in casillaNecesita.entries) {
        if (e.value != sitio) continue;
        final idDependiente = _productoIdDe(casaEquipadaNotifier.value[e.key]);
        if (idDependiente != null) piezas[e.key] = idDependiente;
      }
      await Equipamiento.desequiparCasaVarios(widget.usuarioId, piezas);
    } catch (e) {
      _mostrarErrorZona(e);
    }
  }

  /// Pone un objeto tuyo en su sitio.
  Future<void> _equiparCasaZona(
    int productoId,
    String codigo,
    String sitio,
  ) async {
    try {
      final logros = await Equipamiento.equiparCasa(
        widget.usuarioId,
        productoId,
        codigo,
        sitio,
      );
      if (mounted) await CelebracionService.mostrar(logros);
    } catch (e) {
      _mostrarErrorZona(e);
    }
  }

  /// El id de producto que el inventario tiene para ese código, o null.
  int? _productoIdDe(String? codigo) {
    if (codigo == null) return null;
    for (final up in _inventario) {
      final producto = up is Map ? up['producto'] : null;
      if (producto is Map &&
          producto['codigo'] == codigo &&
          producto['productoId'] is int) {
        return producto['productoId'] as int;
      }
    }
    return null;
  }

  /// El producto de la tienda con ese código, o null.
  Map? _enCatalogo(String codigo) {
    for (final p in _catalogo) {
      if (p is Map && p['codigo'] == codigo) return p;
    }
    return null;
  }

  String _nombreDe(Map producto) {
    final nombre = producto['nombre'];
    return nombre is String ? nombre : '';
  }

  /// La hoja abierta.
  Widget _hojaZona(BuildContext context, NordayCoreLocalizations l) {
    return switch (_hojaAbierta) {
      _Hoja.comer => _hojaComer(context, l),
      _Hoja.vestir => _hojaVestir(context, l),
      _Hoja.decorar => _hojaDecorar(context, l),
      _Hoja.ninguna => const SizedBox.shrink(),
    };
  }

  /// La hoja Comer (T-079a): las comidas que tienes (con su cantidad), en el
  /// orden de `codigosComida`, y al final «Comprar comida», que abre la Tienda
  /// en «Comida y pausas» (T-155). Arriba, el tope del día; sin comida, una
  /// frase lo dice y «Comprar comida» destaca.
  Widget _hojaComer(BuildContext context, NordayCoreLocalizations l) {
    final tarjetas = <TarjetaHoja>[];

    for (final up in _enOrdenDeComida([
      for (final up in _inventario)
        if (up is Map &&
            up['producto'] is Map &&
            esComida(up['producto'] as Map) &&
            (up['cantidad'] ?? 0) > 0)
          up,
    ], (up) => (up['producto'] as Map)['codigo'] as String)) {
      final producto = up['producto'] as Map;
      final productoId = producto['productoId'] as int;
      final codigo = producto['codigo'] as String;
      tarjetas.add(
        TarjetaHoja(
          codigo: codigo,
          nombre: CatalogosCore.producto(
            context,
            codigo,
            producto['nombre'] as String? ?? '',
          ),
          dibujo: DibujoObjeto(codigo: codigo, categoria: categoriaComida),
          estado: EstadoTarjeta.tuya,
          cantidad: (up['cantidad'] ?? 0) as int,
          ocupada: _alimentando,
          alTocar: () => _darComida(productoId),
        ),
      );
    }

    final max = _comidasMaxDia;
    final sinComida = tarjetas.isEmpty;
    final texto = PaletaCuarto.textoCuarto();
    const apagado = PaletaCuarto.tintaSuave;
    final probadas = _recetarioProbadas;
    final total = _recetarioTotal;
    final quedan = max == null ? 0 : math.max(0, max - _comidasHoy);
    final conTope = max != null && max > 0;
    return HojaNori(
      key: const ValueKey('hoja_zona_comer'),
      titulo: l.casaComer,
      enFila: false,
      alCerrar: () => _cerrarHoja(_Hoja.comer),
      pie: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_pistaPrimeraComida)
            Padding(
              padding: const EdgeInsets.only(top: AppSpacing.sm),
              child: GestureDetector(
                key: const ValueKey('pista_primera_comida'),
                behavior: HitTestBehavior.opaque,
                onTap: _quitarPistaPrimeraComida,
                child: BurbujaContexto(
                  enCuarto: true,
                  texto: l.pistaPrimeraComida,
                ),
              ),
            ),
          Padding(
            padding: const EdgeInsets.only(top: AppSpacing.sm),
            child: Semantics(
              button: true,
              child: Material(
                color: PaletaCuarto.hueco,
                borderRadius: BorderRadius.circular(AppRadius.md),
                child: InkWell(
                  key: const ValueKey('hoja_libro_comidas'),
                  borderRadius: BorderRadius.circular(AppRadius.md),
                  onTap: _abrirRecetario,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 48),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 12,
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            LucideIcons.bookOpen,
                            size: 20,
                            color: PaletaCuarto.tinta,
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          Expanded(
                            child: Text(
                              l.comerLibro,
                              style: texto.titleSmall?.copyWith(
                                color: PaletaCuarto.tinta,
                              ),
                            ),
                          ),
                          if (probadas != null && total != null) ...[
                            const SizedBox(width: AppSpacing.sm),
                            Text(
                              l.recetarioProgreso(probadas, total),
                              style: texto.bodyMedium?.copyWith(color: apagado),
                            ),
                          ],
                          const SizedBox(width: AppSpacing.xs),
                          const Text(
                            '›',
                            style: TextStyle(color: PaletaCuarto.tintaSuave),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      cabecera: !conTope && !sinComida
          ? null
          : Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.xs),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (conTope)
                    Semantics(
                      label: l.comerHoyDe(_comidasHoy, max),
                      excludeSemantics: true,
                      child: Wrap(
                        key: const ValueKey('hoja_comidas_hoy'),
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: AppSpacing.sm,
                        runSpacing: AppSpacing.xs,
                        children: [
                          if (quedan > 0)
                            Text(
                              l.comerHoyPuede,
                              style: texto.bodyMedium?.copyWith(color: apagado),
                            ),
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              for (var i = 0; i < max; i++)
                                Padding(
                                  padding: EdgeInsets.only(
                                    right: i < max - 1 ? 6 : 0,
                                  ),
                                  child: _puntoComida(i < _comidasHoy),
                                ),
                            ],
                          ),
                          if (quedan > 0)
                            Text(
                              l.comerQuedan(quedan),
                              style: texto.bodyMedium?.copyWith(color: apagado),
                            ),
                          if (quedan == 0)
                            Text(
                              l.comerHoyListo,
                              style: texto.bodyMedium?.copyWith(color: apagado),
                            ),
                        ],
                      ),
                    ),
                  if (sinComida)
                    Padding(
                      padding: const EdgeInsets.only(top: AppSpacing.xs),
                      child: Text(
                        l.hojaSinComida,
                        key: const ValueKey('hoja_sin_comida'),
                        style: texto.bodyMedium?.copyWith(color: apagado),
                      ),
                    ),
                ],
              ),
            ),
      pestanas: [
        PestanaHoja(
          id: 'comida',
          nombre: l.hojaComida,
          tarjetas: tarjetas,
          tienda: TarjetaATienda(
            texto: l.hojaTienda,
            alTocar: () => _abrirTiendaZona(pestana: PestanaTienda.comida),
          ),
        ),
      ],
    );
  }

  /// Un punto de la hoja Comer: lleno si la comida ya se dio hoy; vacío con
  /// borde discontinuo si aún queda.
  Widget _puntoComida(bool lleno) {
    return Container(
      key: ValueKey(lleno ? 'punto_comida_lleno' : 'punto_comida_vacio'),
      width: 18,
      height: 18,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: lleno ? PaletaCuarto.verde : null,
        border: lleno
            ? null
            : Border.all(color: PaletaCuarto.discontinuo, width: 2),
      ),
    );
  }

  /// [items], en el orden de `codigosComida` (las comidas que no se conocen, al
  /// final, en su orden de siempre).
  List<T> _enOrdenDeComida<T>(List<T> items, String Function(T) codigo) {
    int orden(T item) {
      final i = codigosComida.indexOf(codigo(item));
      return i < 0 ? codigosComida.length : i;
    }

    final con = [for (var i = 0; i < items.length; i++) (i, items[i])]
      ..sort((a, b) {
        final c = orden(a.$2).compareTo(orden(b.$2));
        return c != 0 ? c : a.$1.compareTo(b.$1);
      });
    return [for (final e in con) e.$2];
  }

  Widget _hojaVestir(BuildContext context, NordayCoreLocalizations l) {
    return HojaNori(
      key: const ValueKey('hoja_zona_vestir'),
      titulo: l.casaVestir,
      alCerrar: () => _cerrarHoja(_Hoja.vestir),
      pestanas: [
        for (final sitio in sitiosPrenda)
          PestanaHoja(
            id: sitio,
            nombre: sitio == 'Cabeza'
                ? l.mascotaSitioCabeza
                : l.mascotaSitioCuerpo,
            tarjetas: _tarjetasPrendas(context, l, sitio),
            tienda: TarjetaATienda(
              texto: l.hojaTienda,
              alTocar: () => _abrirTiendaZona(pestana: PestanaTienda.nori),
            ),
          ),
        // Las fases (T-253): antes una fila encima de las pestañas.
        PestanaHoja(
          id: 'fase',
          nombre: l.mascotaSitioFase,
          tarjetas: const [],
          contenido: _selectorFases(context, enCuarto: true),
        ),
      ],
      pestanaInicial: _pestanaVestir,
      alCambiarPestana: (id) {
        _pestanaVestir = id;
      },
    );
  }

  /// Las tarjetas de un sitio de Vestir: «Nada» y lo tuyo. Lo de la tienda,
  /// en la Tienda («Más en la tienda», T-155).
  List<TarjetaHoja> _tarjetasPrendas(
    BuildContext context,
    NordayCoreLocalizations l,
    String sitio,
  ) {
    final puesta = prendasEquipadasNotifier.value[sitio];
    final tarjetas = <TarjetaHoja>[
      TarjetaHoja(
        codigo: '',
        nombre: l.hojaNada,
        dibujo: DibujoObjeto(codigo: null, categoria: sitio),
        estado: EstadoTarjeta.nada,
        alTocar: puesta == null ? null : () => _quitarPrendaZona(sitio),
      ),
    ];
    for (final up in _inventario) {
      final producto = up is Map ? up['producto'] : null;
      if (producto is! Map || producto['categoria'] != sitio) continue;
      final id = producto['productoId'];
      final codigo = producto['codigo'];
      if (id is! int || codigo is! String) continue;
      final esta = codigo == puesta;
      tarjetas.add(
        TarjetaHoja(
          codigo: codigo,
          nombre: CatalogosCore.producto(context, codigo, _nombreDe(producto)),
          dibujo: DibujoObjeto(codigo: codigo, categoria: sitio),
          estado: esta ? EstadoTarjeta.puesta : EstadoTarjeta.tuya,
          alTocar: esta ? null : () => _equiparPrendaZona(id, codigo, sitio),
        ),
      );
    }
    return tarjetas;
  }

  /// Si la casilla tiene algo: algo tuyo en el inventario, algo a la venta
  /// hoy o algo puesto.
  bool _casillaConAlgo(String casilla, DateTime ahora) {
    if (casaEquipadaNotifier.value[casilla] != null) return true;
    for (final up in _inventario) {
      final producto = up is Map ? up['producto'] : null;
      if (producto is Map && producto['categoria'] == casilla) return true;
    }
    for (final p in _catalogo) {
      if (p is Map &&
          p['categoria'] == casilla &&
          precioEnTienda(p, ahora) != null) {
        return true;
      }
    }
    return false;
  }

  /// Las casillas con pestaña en Decorar: las de [casillasCasa] (en ese orden)
  /// que tienen algo; sin ninguna, solo alfombra (la hoja nunca va vacía).
  List<String> _casillasDecorar(DateTime ahora) {
    final casillas = [
      for (final c in casillasCasa)
        if (_casillaConAlgo(c, ahora) ||
            // La que otra necesita y aún falta: para que el enlace lleve a ella.
            casillaNecesita.entries.any(
              (e) =>
                  e.value == c &&
                  _casillaConAlgo(e.key, ahora) &&
                  !casillaDisponible(e.key, casaEquipadaNotifier.value),
            ))
          c,
    ];
    if (casillas.isEmpty) casillas.add('alfombra');
    return casillas;
  }

  /// La pestaña abierta de Decorar: la tocada, si sigue saliendo; si no, la
  /// primera.
  String _pestanaDecorarActual(List<String> casillas) =>
      casillas.contains(_pestanaDecorar) ? _pestanaDecorar! : casillas.first;

  /// Decorar: una pestaña por casilla de [casillasCasa] (en ese orden), solo
  /// las que tienen algo; sin ninguna, la de alfombra (la hoja nunca va vacía).
  Widget _hojaDecorar(BuildContext context, NordayCoreLocalizations l) {
    final ahora = DateTime.now();
    final casillas = _casillasDecorar(ahora);
    final pestanas = [
      for (final casilla in casillas)
        pestanaObjetosCasa(
          sitio: casilla,
          inventario: _inventario,
          puesto: casaEquipadaNotifier.value[casilla],
          nombrePestana: nombreCasilla(l, casilla),
          nombreNada: l.hojaNada,
          conNada: !casillasEstructura.contains(casilla),
          nombre: (codigo, nombreBackend) =>
              CatalogosCore.producto(context, codigo, nombreBackend),
          dibujo: (codigo) =>
              DibujoObjeto(codigo: codigo, categoria: casilla, lado: 48),
          alQuitar: () => _quitarCasaZona(casilla),
          alPoner: (productoId, codigo) =>
              _equiparCasaZona(productoId, codigo, casilla),
          aviso: casillaDisponible(casilla, casaEquipadaNotifier.value)
              ? null
              : AvisoPestana(
                  texto: l.casaNecesitaMesilla,
                  enlace: l.casaIrAMesilla,
                  alTocarEnlace: () =>
                      _tocarSitioDecorar(casillaNecesita[casilla]!),
                ),
          tienda: TarjetaATienda(
            texto: l.hojaTienda,
            alTocar: () =>
                _abrirTiendaZona(pestana: PestanaTienda.casa, casilla: casilla),
          ),
        ),
    ];
    return HojaNori(
      key: const ValueKey('hoja_zona_decorar'),
      titulo: l.casaDecorar,
      alCerrar: () => _cerrarHoja(_Hoja.decorar),
      pestanas: pestanas,
      pestanaInicial: _pestanaDecorarActual(casillas),
      alCambiarPestana: _tocarSitioDecorar,
    );
  }

  Widget _skeletonMascota(BuildContext context) {
    final lado = _tamanoMascota(context);
    return SkeletonPulso(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg,
          AppSpacing.sm,
          AppSpacing.lg,
          AppSpacing.lg,
        ),
        children: [
          Center(
            child: SkeletonBox(width: lado, height: lado, radius: lado / 2),
          ),
          const SizedBox(height: AppSpacing.md),
          const Center(child: SkeletonBox(width: 160, height: 26)),
          const SizedBox(height: AppSpacing.ms),
          const Center(child: SkeletonBox(width: 110, height: 14)),
          const SizedBox(height: AppSpacing.lg),
          // Sin barra de progreso: ahora el progreso es el aro, y el aro cae
          // dentro del hueco redondo de arriba.
          const SkeletonBox(height: 14),
          const SizedBox(height: AppSpacing.lg + AppSpacing.xs),
          const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SkeletonBox(width: 130, height: 40, radius: 20),
              SizedBox(width: AppSpacing.ms),
              SkeletonBox(width: 110, height: 40, radius: 20),
            ],
          ),
        ],
      ),
    );
  }
}

/// El dibujo de la tarjeta «¡Nori estrena cuarto!» (T-154c): una caja cuadrada
/// (1:1) con el cuarto en pequeño a sangre o, sin casillas, Nori sola sobre la
/// pared. Va como `dibujo` de una [TarjetaNovedad.enCuarto] a sangre.
@visibleForTesting
class DibujoCuartoNuevo extends StatelessWidget {
  final Map<String, String> casa;
  final CasillasCuarto? casillas;
  final String fase;
  final Future<File?> Function(String ruta)? imagen;

  const DibujoCuartoNuevo({
    super.key,
    required this.casa,
    required this.casillas,
    required this.fase,
    required this.imagen,
  });

  @override
  Widget build(BuildContext context) {
    final cas = casillas;
    // Cuadrada, como la postal (T-153a): a sangre, el cuarto empieza en la
    // ventana y Nori (con la alfombra) queda hacia abajo; en 4:3 se cortaba.
    return AspectRatio(
      aspectRatio: 1,
      child: cas == null
          ? ColoredBox(
              key: const ValueKey('aviso_cuarto_pared'),
              color: PaletaCuarto.pared,
              child: Center(
                child: NoriVestida(
                  fase: fase,
                  estado: 'feliz',
                  tamano: 128,
                  prendas: prendasEquipadasNotifier,
                ),
              ),
            )
          : CuartoEnPequeno(
              casa: casa,
              aSangre: true,
              cargarCasillas: () async => cas,
              imagen: imagen,
            ),
    );
  }
}
