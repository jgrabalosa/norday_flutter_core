import 'dart:async';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../l10n/norday_core_localizations.dart';
import '../l10n/mensajes_error.dart';
import '../l10n/catalogos_core.dart';
import '../l10n/frases_comida.dart';
import '../l10n/mensajes_mascota.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../models/manifiesto_arte.dart';
import '../models/precio_tienda.dart';
import '../services/api_error.dart';
import '../services/analytics_service.dart';
import '../services/api_service_core.dart';
import '../services/celebracion_service.dart';
import '../services/manifiesto_compartido.dart';
import '../theme/app_theme.dart';
import '../theme/casa_nori.dart';
import '../theme/comidas.dart';
import '../theme/estado_comida.dart';
import '../theme/equipamiento.dart';
import '../theme/identidad_paleta.dart';
import '../theme/identidades_paleta.dart';
import '../theme/peticion_hoja_nori.dart';
import '../theme/prendas.dart';
import '../theme/mascota_assets.dart';
import '../theme/mascota_refresh.dart';
import '../theme/progreso_dia.dart';
import '../widgets/anillo_identidad.dart';
import '../widgets/animacion_puntos.dart';
import '../widgets/burbuja_contexto.dart';
import '../widgets/celebracion_nivel.dart';
import '../widgets/decorar_casa.dart';
import '../widgets/dibujo_comida.dart';
import '../widgets/particulas_comida.dart';
import '../widgets/escena_nori.dart';
import '../widgets/hoja_nori.dart';
import '../widgets/fondo_identidad.dart';
import '../widgets/halo_identidad.dart';
import '../widgets/mascota_animada_viva.dart';
import '../widgets/nori_vestida.dart';
import '../widgets/objeto_casa.dart';
import '../widgets/skeleton.dart';
import '../widgets/tarjeta_nori.dart';
import '../widgets/superficie_identidad.dart';
import '../widgets/terrario_identidad.dart';
import '../widgets/vestidor_nori.dart';
import 'recetario_screen.dart';
import 'tienda_screen.dart';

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

  /// «Ver mis hábitos» de la tarjeta del momento (modo zona). Sin él, el botón
  /// no sale.
  final VoidCallback? alVerHabitos;

  const MascotaScreen({
    super.key,
    required this.usuarioId,
    this.embebida = false,
    this.activa = true,
    this.anclaAlimentar,
    this.ayudaAnimo,
    this.ayudaXp,
    this.alCompartir,
    this.disenoZona = false,
    this.alVerHabitos,
  });

  @override
  State<MascotaScreen> createState() => _MascotaScreenState();
}

/// Lo medido de las piezas del modo zona, en píxeles. Se compara con 1 px de
/// margen: así una medida que no cambia nada no vuelve a pintar.
@immutable
class _Medidas {
  final double barra;
  final double panel;
  final double tarjeta;

  const _Medidas({this.barra = 0, this.panel = 0, this.tarjeta = 0});

  bool pareceA(_Medidas otra) =>
      (barra - otra.barra).abs() <= 1 &&
      (panel - otra.panel).abs() <= 1 &&
      (tarjeta - otra.tarjeta).abs() <= 1;
}

/// Qué hoja del modo zona está abierta. Nunca hay dos.
enum _Hoja { ninguna, comer, vestir, decorar }

/// Lo que se prueba en una hoja: una prenda, un fondo o la comida. Probar no
/// compra: la franja de abajo es la que compra.
enum _TipoPrueba { prenda, fondo, objeto, comida }

@immutable
class _Prueba {
  final _TipoPrueba tipo;
  final String codigo;

  /// El sitio de una prenda (Cabeza o Cuerpo). Vacío en la comida; en un
  /// fondo, `Fondo`.
  final String sitio;
  final int productoId;
  final int precio;
  final String nombre;

  const _Prueba({
    required this.tipo,
    required this.codigo,
    required this.sitio,
    required this.productoId,
    required this.precio,
    required this.nombre,
  });
}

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
      await alCompartir(DatosNori(fase: _fase, nombre: _nombre, nivel: _nivel));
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

  /// Modo zona (T-065a1). Las medidas de la barra, el panel y la tarjeta del
  /// momento, tomadas después de pintar: el hueco de Nori sale de ellas.
  final ValueNotifier<_Medidas> _medidas = ValueNotifier(const _Medidas());
  final GlobalKey _claveBarra = GlobalKey();
  final GlobalKey _clavePanel = GlobalKey();
  final GlobalKey _claveTarjeta = GlobalKey();

  /// Lo que hay debajo de Nori, en píxeles, antes de pintar la tarjeta del
  /// momento: si no sobran estos, la tarjeta no sale.
  static const double _holguraNori = 200;

  /// El progreso que se recogió con «Luego». Vuelve a salir cuando cambia.
  ProgresoDia? _aparcado;

  /// El saldo de puntos, para la barra del modo zona. `null` si no se pudo
  /// leer: entonces no se pinta el número.
  int? _saldo;

  /// Hojas del modo zona (T-065a2): cuál está abierta, la pestaña de Vestir y
  /// la de Decorar (el sitio), y lo que se prueba ahora mismo.
  _Hoja _hojaAbierta = _Hoja.ninguna;
  String _pestanaVestir = 'Cabeza';
  String _pestanaDecorar = sitioFondo;
  _Prueba? _prueba;

  /// La tienda entera (`/gamificacion/productos/catalogo`). Vacía si no llega:
  /// entonces las hojas salen sin lo que se vende.
  List<dynamic> _catalogo = const [];

  /// Mientras la compra de la prueba está en curso, la franja va ocupada.
  bool _comprando = false;

  /// Lo puesto, más la prenda que se prueba (la escena la pinta a ella). Se
  /// rehace cada vez que cambia lo puesto o lo que se prueba.
  final ValueNotifier<Map<String, String>> _prendasConPrueba = ValueNotifier(
    const {},
  );

  /// El inventario entero, tal cual llega: de él salen la comida y el
  /// vestidor (las prendas son tuyas aunque ya no se vendan, así que nunca se
  /// buscan en el catálogo).
  List<dynamic> _inventario = const [];

  @override
  void initState() {
    super.initState();
    prendasEquipadasNotifier.addListener(_alPrendasCambian);
    casaEquipadaNotifier.addListener(_alPrendasCambian);
    peticionHojaNoriNotifier.addListener(_atenderPeticion);
    _prendasConPrueba.value = _mapaConPrueba();
    _cargarDatos();
  }

  @override
  void didUpdateWidget(covariant MascotaScreen anterior) {
    super.didUpdateWidget(anterior);
    // Al volver a la pestaña, no al salir de ella.
    if (!anterior.activa && widget.activa) _cargarDatos();
  }

  @override
  void dispose() {
    prendasEquipadasNotifier.removeListener(_alPrendasCambian);
    casaEquipadaNotifier.removeListener(_alPrendasCambian);
    peticionHojaNoriNotifier.removeListener(_atenderPeticion);
    _reaccion.dispose();
    _disparoParticulas.dispose();
    _timerFrase?.cancel();
    _timerRecetario?.cancel();
    _medidas.dispose();
    _prendasConPrueba.dispose();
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
    ]).then((_) {
      if (widget.disenoZona) unawaited(_asegurarAlfombra());
      if (widget.disenoZona) unawaited(cargarEstadoComida(widget.usuarioId));
      _atenderPeticion();
    });
  }

  bool _alfombraEnMarcha = false;

  /// La alfombra de regalo (T-068b2): una vez por cuenta, al abrir la casa. Si
  /// el inventario ya la tiene, solo pone la marca. Si el catálogo no la trae
  /// a precio 0, no pone la marca y se intentará la próxima vez. Si la compra
  /// o el poner fallan, no hay marca ni aviso: se reintenta. Lo que la compra
  /// devuelve de logros se ignora.
  Future<void> _asegurarAlfombra() async {
    if (_alfombraEnMarcha) return;
    _alfombraEnMarcha = true;
    try {
      final prefs = await SharedPreferences.getInstance();
      final clave = 'casa_alfombra_regalo_${widget.usuarioId}';
      if (prefs.getBool(clave) ?? false) return;
      final tiene = _inventario.any(
        (up) =>
            up is Map &&
            up['producto'] is Map &&
            up['producto']['codigo'] == codigoAlfombraRegalo,
      );
      if (!tiene) {
        final producto = _enCatalogo(codigoAlfombraRegalo);
        if (producto == null) return;
        if (precioEnTienda(producto, DateTime.now())?.precio != 0) return;
        final productoId = producto['productoId'];
        if (productoId is! int) return;
        await ApiServiceCore.comprarProducto(widget.usuarioId, productoId);
        if (casaEquipadaNotifier.value['Suelo'] == null) {
          await Equipamiento.equiparCasa(
            widget.usuarioId,
            productoId,
            codigoAlfombraRegalo,
            'Suelo',
          );
        }
      }
      await prefs.setBool(clave, true);
      await _cargarInventario();
    } catch (_) {
      // Sin marca: se reintentará al abrir la casa otra vez.
    } finally {
      _alfombraEnMarcha = false;
    }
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

    setState(() => _alimentando = true);
    try {
      final resultado = await ApiServiceCore.usarProducto(
        widget.usuarioId,
        productoId,
      );
      if (!mounted) return;
      // Nori reacciona a lo que el backend dice que se comió (T-079b).
      _reaccionarA(resultado['codigoConsumido'] as String?);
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
            maxLength: 30,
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
  Widget _selectorFases(BuildContext context) {
    final t = tokens(context);
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: _fases.map((fase) {
        final desbloqueada = _desbloqueada(fase);
        final elegida = fase == _fase;
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6),
          child: GestureDetector(
            onTap: desbloqueada ? () => _elegirFase(fase) : null,
            child: Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: elegida ? t.primaryTrazo : Colors.transparent,
                  width: 2,
                ),
              ),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Opacity(
                    opacity: desbloqueada ? 1.0 : 0.35,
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
                    Icon(LucideIcons.lock, size: 18, color: t.textMuted),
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
            duration: const Duration(milliseconds: 300),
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

    final contenido = _loading
        ? _skeletonMascota(context)
        : widget.disenoZona
        ? _pantallaZona(context, pct)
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
                padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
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
                      const SizedBox(height: 8),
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
                              const SizedBox(width: 6),
                              Icon(
                                LucideIcons.pencil,
                                size: 16,
                                color: t.textMuted,
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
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
                      const SizedBox(height: 12),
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
                          const SizedBox(width: 12),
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
                      const SizedBox(height: 12),
                      _selectorFases(context),
                      // Sin prendas no pinta nada, ni el hueco de arriba.
                      VestidorNori(
                        usuarioId: widget.usuarioId,
                        inventario: _inventario,
                        fase: _fase,
                      ),
                      const SizedBox(height: 20),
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
      appBar: AppBar(
        title: Text(l.mascotaTitulo),
        // Transparente para que la nebulosa verde —centrada contra el borde
        // superior, en Alignment(0.44, -0.84)— se vea a través de la barra en
        // vez de quedar tapada por un AppBar opaco.
        backgroundColor: Colors.transparent,
        elevation: 0,
        // Imprescindible: sin esto, Material 3 tiñe el AppBar en cuanto hay
        // scroll debajo y vuelve a tapar la nebulosa.
        scrolledUnderElevation: 0,
      ),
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
          (widget.disenoZona && !_loading)
              ? contenido
              : SafeArea(child: contenido),
        ],
      ),
    );
  }

  // ---- Modo zona (T-065a1) -------------------------------------------------

  /// Mide la barra, el panel y la tarjeta después de pintar. Solo cambia la
  /// medida si se movió más de 1 px, así que no hay bucle: la segunda vuelta
  /// mide lo mismo y no hace nada.
  void _medirZona() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      double altoDe(GlobalKey clave) => clave.currentContext?.size?.height ?? 0;
      final nuevas = _Medidas(
        barra: altoDe(_claveBarra),
        panel: altoDe(_clavePanel),
        tarjeta: altoDe(_claveTarjeta),
      );
      if (!nuevas.pareceA(_medidas.value)) _medidas.value = nuevas;
    });
  }

  /// Los objetos puestos en la casa (T-068b1), por sitio, para la escena. El
  /// fondo no es un objeto: se pinta solo, en el cielo.
  Map<String, Widget> _capasCasa(Map<String, String> casa) {
    return {
      for (final sitio in zonaCasa.sitios)
        if (sitio.id != sitioFondo && casa[sitio.id] != null)
          sitio.id: ObjetoCasa(codigo: casa[sitio.id]!, sitio: sitio.id),
    };
  }

  /// La pantalla de Nori en modo zona: la escena a pantalla completa, y encima
  /// la barra (arriba), la tarjeta del momento y el panel (abajo). El hueco de
  /// Nori es lo que mide el panel. La tarjeta solo sale si cabe, con sus
  /// [_holguraNori] de Nori, y no mira si está vacía: el «Luego» la aparta.
  Widget _pantallaZona(BuildContext context, double pct) {
    final l = NordayCoreLocalizations.of(context)!;
    return LayoutBuilder(
      builder: (context, restricciones) {
        final alto = restricciones.maxHeight;
        return ValueListenableBuilder<_Medidas>(
          valueListenable: _medidas,
          builder: (context, m, _) => ValueListenableBuilder<ProgresoDia>(
            valueListenable: progresoDiaNotifier,
            builder: (context, progreso, _) {
              _medirZona();
              final aparcada = _aparcado == progreso;
              final cabe = alto - m.barra - m.panel >= m.tarjeta + _holguraNori;
              // Con una hoja abierta, la tarjeta y el panel no se pintan y la
              // escena sube hasta donde empieza la hoja.
              final hoja = _hojaAbierta != _Hoja.ninguna;
              final decorando = _hojaAbierta == _Hoja.decorar;
              final codigoFondoProbando = _prueba?.tipo == _TipoPrueba.fondo
                  ? _prueba!.codigo
                  : null;
              return Stack(
                fit: StackFit.expand,
                children: [
                  EscenaNori(
                    zona: zonaCasa,
                    huecoInferior: hoja ? HojaNori.alturaMaxima(alto) : m.panel,
                    capas: _capasCasa(_mapaCasaConPrueba()),
                    marcarSitios: decorando,
                    sitioElegido: decorando ? _pestanaDecorar : null,
                    alTocarSitio: decorando ? _tocarSitioDecorar : null,
                    sitioProbando: _sitioProbando(),
                    fondoProbando: codigoFondoProbando,
                    nori: LayoutBuilder(
                      builder: (context, caja) => Stack(
                        clipBehavior: Clip.none,
                        children: [
                          // El estado de la comida (T-080) se escucha aquí: al
                          // acabar a los 10 min, Nori vuelve a quieto.
                          ValueListenableBuilder<EstadoComida?>(
                            valueListenable: estadoComidaNotifier,
                            builder: (context, estadoComida, _) =>
                                MascotaAnimadaViva(
                                  // La ilustración manda la clave, como en la
                                  // pantalla de hoy: cruza cuando cambia lo que
                                  // se ve.
                                  key: ValueKey(_imagenMascota),
                                  fase: _fase,
                                  estado: _estado,
                                  tamano: caja.maxWidth < caja.maxHeight
                                      ? caja.maxWidth
                                      : caja.maxHeight,
                                  permiteToque: true,
                                  reaccion: _reaccion,
                                  vestida: true,
                                  prendas: _prendasConPrueba,
                                  estadoComida: estadoComida,
                                ),
                          ),
                          // Las partículas de la comida, sobre Nori (T-079b).
                          Positioned.fill(
                            child: ParticulasComida(
                              disparo: _disparoParticulas,
                            ),
                          ),
                          // La frase, en una burbuja encima de Nori, unos 4 s.
                          if (_fraseComida != null)
                            Positioned(
                              top: 0,
                              left: 0,
                              right: 0,
                              child: IgnorePointer(
                                child: Center(
                                  child: BurbujaContexto(texto: _fraseComida!),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                  Positioned(
                    top: 0,
                    left: 0,
                    right: 0,
                    child: KeyedSubtree(
                      key: _claveBarra,
                      child: SafeArea(
                        bottom: false,
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
                          child: _barraZona(context, l),
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    top: m.barra + 8,
                    left: 16,
                    right: 16,
                    child: Offstage(
                      // Offstage mide igual aunque no se vea: así la tarjeta
                      // sabe su alto cuando vuelve a caber.
                      offstage: hoja || !cabe || aparcada,
                      child: _tarjetaZona(context, l, progreso),
                    ),
                  ),
                  if (hoja)
                    Positioned(
                      left: 0,
                      right: 0,
                      bottom: 0,
                      child: _hojaZona(context, l),
                    )
                  else
                    Positioned(
                      left: 0,
                      right: 0,
                      bottom: 0,
                      child: SafeArea(
                        top: false,
                        child: KeyedSubtree(
                          key: _clavePanel,
                          child: _panelZona(context, l, pct),
                        ),
                      ),
                    ),
                  // La comida nueva en el recetario (T-108b), bajo la barra
                  // y encima de todo: la hoja Comer, abierta al comer, no la
                  // tapa.
                  if (_recetarioNuevo case final codigo?)
                    Positioned(
                      top: m.barra + 8,
                      left: 16,
                      right: 16,
                      child: _tarjetaRecetarioNuevo(context, l, codigo),
                    ),
                ],
              );
            },
          ),
        );
      },
    );
  }

  /// La barra: las dos zonas (Casa elegida, Jardín con candado), y a la
  /// derecha el saldo y, si lo hay, compartir.
  Widget _barraZona(BuildContext context, NordayCoreLocalizations l) {
    final t = tokens(context);
    final estilo = Theme.of(context).textTheme;
    return SuperficieIdentidad(
      relleno: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: Row(
        children: [
          // Las píldoras se encogen antes que desbordar la barra en un móvil
          // estrecho o con el texto grande.
          Flexible(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _pildoraZona(context, l.casaZonaCasa, elegida: true),
                  const SizedBox(width: 6),
                  _pildoraZona(
                    context,
                    l.casaZonaJardin,
                    candado: true,
                    alPulsar: () => ScaffoldMessenger.of(
                      context,
                    ).showSnackBar(SnackBar(content: Text(l.casaPronto))),
                  ),
                ],
              ),
            ),
          ),
          const Spacer(),
          if (_saldo != null)
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(LucideIcons.coins, size: 18, color: t.points),
                const SizedBox(width: 4),
                Text(
                  '$_saldo',
                  style: estilo.titleMedium?.copyWith(color: t.text),
                ),
              ],
            ),
          if (widget.alCompartir != null)
            IconButton(
              onPressed: _compartiendo ? null : _compartir,
              tooltip: l.mascotaCompartir,
              icon: Icon(LucideIcons.share2, color: t.textMuted),
            ),
        ],
      ),
    );
  }

  /// Una píldora de zona: 48 px como mínimo, la elegida en el color primario.
  Widget _pildoraZona(
    BuildContext context,
    String texto, {
    bool elegida = false,
    bool candado = false,
    VoidCallback? alPulsar,
  }) {
    final t = tokens(context);
    return Semantics(
      button: true,
      selected: elegida,
      label: texto,
      excludeSemantics: true,
      child: GestureDetector(
        onTap: alPulsar,
        child: Container(
          constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
          padding: const EdgeInsets.symmetric(horizontal: 12),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: elegida ? t.primary : null,
            border: Border.all(color: t.textMuted.withValues(alpha: 0.5)),
            borderRadius: BorderRadius.circular(24),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (candado) ...[
                Icon(LucideIcons.lock, size: 14, color: t.textMuted),
                const SizedBox(width: 4),
              ],
              Text(
                texto,
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  color: elegida ? t.tinta : t.text,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// La tarjeta del momento: lo que pasa hoy con la constelación, el ciudad o
  /// el ramo, según la identidad. Sin empezar o a medias, «Ver mis hábitos»;
  /// siempre, «Luego».
  Widget _tarjetaZona(
    BuildContext context,
    NordayCoreLocalizations l,
    ProgresoDia progreso,
  ) {
    return ValueListenableBuilder<IdentidadPaleta>(
      valueListenable: identidadEquipadaNotifier,
      builder: (context, id, _) {
        _medirZona();
        final t = tokens(context);
        final estilo = Theme.of(context).textTheme;
        final mostrarVer =
            widget.alVerHabitos != null &&
            progreso.total > 0 &&
            progreso.hechos < progreso.total;
        return KeyedSubtree(
          key: _claveTarjeta,
          child: SuperficieIdentidad(
            relleno: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  _textoMomento(l, progreso, id.fondo),
                  style: estilo.bodyLarge?.copyWith(color: t.text),
                ),
                const SizedBox(height: 8),
                // Wrap, no Row: con texto grande, los dos botones bajan a otra
                // línea antes que desbordar.
                Wrap(
                  alignment: WrapAlignment.end,
                  children: [
                    if (mostrarVer)
                      TextButton(
                        onPressed: widget.alVerHabitos,
                        style: TextButton.styleFrom(
                          minimumSize: const Size(48, 48),
                        ),
                        child: Text(l.momentoVerHabitos),
                      ),
                    TextButton(
                      onPressed: () => setState(() => _aparcado = progreso),
                      style: TextButton.styleFrom(
                        minimumSize: const Size(48, 48),
                      ),
                      child: Text(l.momentoLuego),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  /// La frase del momento: sin hábitos, o según el día (sin empezar, a medias
  /// con cuántos faltan, completa), con la voz de cada identidad.
  String _textoMomento(
    NordayCoreLocalizations l,
    ProgresoDia p,
    FondoIdentidadTipo fondo,
  ) {
    if (p.total == 0) return l.momentoSinHabitos;
    if (p.hechos >= p.total) {
      return switch (fondo) {
        FondoIdentidadTipo.cielo => l.momentoCieloCompleta,
        FondoIdentidadTipo.ciudad => l.momentoCiudadCompleta,
        FondoIdentidadTipo.acumulacion => l.momentoRamoCompleta,
      };
    }
    if (p.hechos == 0) {
      return switch (fondo) {
        FondoIdentidadTipo.cielo => l.momentoCieloSinEmpezar,
        FondoIdentidadTipo.ciudad => l.momentoCiudadSinEmpezar,
        FondoIdentidadTipo.acumulacion => l.momentoRamoSinEmpezar,
      };
    }
    final faltan = p.total - p.hechos;
    return switch (fondo) {
      FondoIdentidadTipo.cielo => l.momentoCieloMedias(faltan),
      FondoIdentidadTipo.ciudad => l.momentoCiudadMedias(faltan),
      FondoIdentidadTipo.acumulacion => l.momentoRamoMedias(faltan),
    };
  }

  /// El panel de abajo: el nombre, la frase, la XP, la casa y los cuatro
  /// botones. Comer, Vestir y Decorar aún no están encendidos.
  Widget _panelZona(
    BuildContext context,
    NordayCoreLocalizations l,
    double pct,
  ) {
    final t = tokens(context);
    final estilo = Theme.of(context).textTheme;
    return SuperficieIdentidad(
      protagonista: true,
      opacidadSuperficie: 0.75,
      margen: const EdgeInsets.fromLTRB(12, 0, 12, 12),
      relleno: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: GestureDetector(
              onTap: _editarNombre,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Flexible(
                    child: Text(
                      _nombreVisible(l),
                      style: estilo.displaySmall?.copyWith(color: t.text),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Icon(LucideIcons.pencil, size: 16, color: t.textMuted),
                ],
              ),
            ),
          ),
          // Mientras dura el estado de una comida (T-080), una línea bajo el
          // nombre. Sin estado, no sale nada.
          ValueListenableBuilder<EstadoComida?>(
            valueListenable: estadoComidaNotifier,
            builder: (context, estadoComida, _) => estadoComida == null
                ? const SizedBox.shrink()
                : Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      estadoComida == EstadoComida.hipo
                          ? l.estadoComidaHipo
                          : l.estadoComidaMimoso,
                      textAlign: TextAlign.center,
                      style: estilo.bodyMedium?.copyWith(color: t.textMuted),
                    ),
                  ),
          ),
          const SizedBox(height: 6),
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
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: LinearProgressIndicator(
                  value: pct,
                  minHeight: 6,
                  color: t.primary,
                  backgroundColor: t.textMuted.withValues(alpha: 0.2),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                l.mascotaXp(_xpEnNivelActual, _xpParaSiguienteNivel),
                style: estilo.bodyMedium?.copyWith(color: t.textMuted),
              ),
              ?widget.ayudaXp,
            ],
          ),
          const SizedBox(height: 6),
          ValueListenableBuilder<Map<String, String>>(
            valueListenable: casaEquipadaNotifier,
            builder: (context, casa, _) => Text(
              l.casaSitiosPuestos(casa.length, sitiosCasa.length),
              style: estilo.bodyMedium?.copyWith(color: t.textMuted),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              _botonZona(
                l.casaComer,
                clave: widget.anclaAlimentar,
                alPulsar: () => _abrirHoja(_Hoja.comer),
              ),
              const SizedBox(width: 6),
              _botonZona(
                l.casaVestir,
                alPulsar: () => _abrirHoja(_Hoja.vestir),
              ),
              const SizedBox(width: 6),
              _botonZona(
                l.casaDecorar,
                alPulsar: () => _abrirHoja(_Hoja.decorar),
              ),
              const SizedBox(width: 6),
              _botonZona(l.tiendaTitulo, alPulsar: _abrirTiendaZona),
            ],
          ),
        ],
      ),
    );
  }

  /// Un botón de la fila del panel: al menos 48 px de alto, y el texto se
  /// encoge antes que desbordar.
  Widget _botonZona(String texto, {VoidCallback? alPulsar, Key? clave}) {
    return Expanded(
      child: OutlinedButton(
        key: clave,
        onPressed: alPulsar,
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(0, 48),
          padding: const EdgeInsets.symmetric(horizontal: 4),
        ),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(texto, maxLines: 1),
        ),
      ),
    );
  }

  /// La tienda, y al volver se recargan los datos y el saldo. Con el escaparate,
  /// «Probar» de lo que no es tuyo vuelve aquí y la hoja se abre con la prueba
  /// (T-069a2).
  void _abrirTiendaZona() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (ctx) => TiendaScreen(
          usuarioId: widget.usuarioId,
          escaparate: true,
          alIrANori: () => Navigator.of(ctx).pop(),
        ),
      ),
    ).then((_) => _cargarDatos());
  }

  /// Atiende la petición de la tienda (T-069a2): abre la hoja pedida con su
  /// pestaña en el sitio y la prueba puesta. No compra: la franja, sí. Solo en
  /// el modo zona, con la pantalla activa y ya cargada; si no, se espera a que
  /// lo esté (la petición se queda puesta).
  void _atenderPeticion() {
    if (!widget.disenoZona || !widget.activa || _loading || !mounted) return;
    final peticion = peticionHojaNoriNotifier.value;
    if (peticion == null) return;
    peticionHojaNoriNotifier.value = null;
    final decorar = peticion.hoja == HojaPedida.decorar;
    final tipo = !decorar
        ? _TipoPrueba.prenda
        : peticion.sitio == sitioFondo
        ? _TipoPrueba.fondo
        : _TipoPrueba.objeto;
    setState(() {
      _hojaAbierta = decorar ? _Hoja.decorar : _Hoja.vestir;
      if (decorar) {
        _pestanaDecorar = peticion.sitio;
      } else {
        _pestanaVestir = peticion.sitio;
      }
      _prueba = _Prueba(
        tipo: tipo,
        codigo: peticion.codigo,
        sitio: peticion.sitio,
        productoId: peticion.productoId,
        precio: peticion.precio,
        nombre: peticion.nombre,
      );
    });
    _alPrendasCambian();
  }

  // ---- Hojas del modo zona (T-065a2) ---------------------------------------

  void _abrirHoja(_Hoja h) {
    setState(() {
      _hojaAbierta = h;
      _prueba = null;
    });
    _alPrendasCambian();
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
    final estilos = Theme.of(context).textTheme;
    final recuerdo = recuerdoDeComida(l, codigo);
    return Semantics(
      button: true,
      child: GestureDetector(
        key: const ValueKey('recetario_nuevo'),
        behavior: HitTestBehavior.opaque,
        onTap: _tocarRecetarioNuevo,
        child: SuperficieIdentidad(
          relleno: const EdgeInsets.all(12),
          child: Row(
            children: [
              DibujoComida(codigo: codigo, tamano: 40),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(l.recetarioNuevo, style: estilos.titleSmall),
                    if (recuerdo != null)
                      Text(recuerdo, style: estilos.bodySmall),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Solo cierra si la hoja que se cierra es la que está abierta. Al abrir
  /// otra, la anterior avisa de que se cierra, y eso no debe tirar la nueva.
  void _cerrarHoja(_Hoja h) {
    if (!mounted || _hojaAbierta != h) return;
    setState(() {
      _hojaAbierta = _Hoja.ninguna;
      _prueba = null;
    });
    _alPrendasCambian();
  }

  /// Lo que lleva Nori: lo puesto, con la prenda que se prueba encima.
  Map<String, String> _mapaConPrueba() {
    final mapa = {...prendasEquipadasNotifier.value};
    final p = _prueba;
    if (p != null && p.tipo == _TipoPrueba.prenda) mapa[p.sitio] = p.codigo;
    return mapa;
  }

  /// Lo puesto en la casa, con el objeto que se prueba en su sitio encima (la
  /// escena lo pinta en lugar del puesto). El fondo que se prueba no va aquí:
  /// lo pinta el cielo.
  Map<String, String> _mapaCasaConPrueba() {
    final mapa = {...casaEquipadaNotifier.value};
    final p = _prueba;
    if (p != null && p.tipo == _TipoPrueba.objeto) mapa[p.sitio] = p.codigo;
    return mapa;
  }

  /// El sitio donde se está probando algo: el fondo, o el objeto que se prueba.
  String? _sitioProbando() {
    final p = _prueba;
    if (p == null) return null;
    return switch (p.tipo) {
      _TipoPrueba.fondo => sitioFondo,
      _TipoPrueba.objeto => p.sitio,
      _ => null,
    };
  }

  /// Cambió lo puesto, o lo que se prueba: se rehace lo que pinta Nori y se
  /// repinta la pantalla (las tarjetas dicen si está puesta o no).
  void _alPrendasCambian() {
    _prendasConPrueba.value = _mapaConPrueba();
    if (mounted) setState(() {});
  }

  void _probar(_Prueba p) {
    setState(() => _prueba = p);
    _alPrendasCambian();
  }

  void _dejarPrueba() {
    if (_prueba == null) return;
    setState(() => _prueba = null);
    _alPrendasCambian();
  }

  void _tocarSitioDecorar(String sitio) {
    setState(() => _pestanaDecorar = sitio);
  }

  void _avisarZona(String texto) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(texto)));
  }

  void _mostrarErrorZona(Object e) {
    if (!mounted) return;
    MensajesError.enSnackBar(
      context,
      e,
      generico: NordayCoreLocalizations.of(context)!.tiendaError,
    );
  }

  /// Compra lo que se prueba y, si es una prenda o un fondo, lo pone. Como la
  /// tienda: un 409 avisa de que ya no se puede y deja la prueba; un 400 (el
  /// saldo cambió) y lo demás, el error de siempre. Luego recarga y celebra los
  /// logros de la compra y del equipar.
  Future<void> _comprarPrueba() async {
    final p = _prueba;
    if (p == null || _comprando) return;
    final l = NordayCoreLocalizations.of(context)!;
    setState(() => _comprando = true);
    final logros = <String>[];
    try {
      logros.addAll(
        await ApiServiceCore.comprarProducto(widget.usuarioId, p.productoId),
      );
      if (p.tipo == _TipoPrueba.prenda) {
        logros.addAll(
          await Equipamiento.equiparPrenda(
            widget.usuarioId,
            p.productoId,
            p.codigo,
            p.sitio,
          ),
        );
      } else if (p.tipo == _TipoPrueba.fondo) {
        logros.addAll(
          await Equipamiento.equiparCasa(
            widget.usuarioId,
            p.productoId,
            p.codigo,
            sitioFondo,
          ),
        );
      } else if (p.tipo == _TipoPrueba.objeto) {
        logros.addAll(
          await Equipamiento.equiparCasa(
            widget.usuarioId,
            p.productoId,
            p.codigo,
            p.sitio,
          ),
        );
      }
      _dejarPrueba();
    } on ApiException catch (e) {
      if (e.codigoEstado == 409) {
        _dejarPrueba();
        _avisarZona(l.tiendaCompraRechazada);
      } else {
        _mostrarErrorZona(e);
      }
    } catch (e) {
      _mostrarErrorZona(e);
    } finally {
      if (mounted) setState(() => _comprando = false);
    }
    await _cargarDatos();
    if (mounted) await CelebracionService.mostrar(logros);
  }

  /// Pone una prenda tuya. Lo que se probaba se quita: no se puede ver dos a la
  /// vez en el mismo sitio.
  Future<void> _equiparPrendaZona(
    int productoId,
    String codigo,
    String sitio,
  ) async {
    _dejarPrueba();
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
    _dejarPrueba();
    try {
      await Equipamiento.desequiparPrenda(widget.usuarioId, id, sitio);
    } catch (e) {
      _mostrarErrorZona(e);
    }
  }

  /// Pone un fondo tuyo.
  Future<void> _equiparFondoZona(int productoId, String codigo) async {
    _dejarPrueba();
    try {
      final logros = await Equipamiento.equiparCasa(
        widget.usuarioId,
        productoId,
        codigo,
        sitioFondo,
      );
      if (mounted) await CelebracionService.mostrar(logros);
    } catch (e) {
      _mostrarErrorZona(e);
    }
  }

  /// «Nada» en un sitio de objetos: quita lo que hay puesto en él.
  Future<void> _quitarCasaZona(String sitio) async {
    final id = _productoIdDe(casaEquipadaNotifier.value[sitio]);
    if (id == null) return;
    _dejarPrueba();
    try {
      await Equipamiento.desequiparCasa(widget.usuarioId, id, sitio);
    } catch (e) {
      _mostrarErrorZona(e);
    }
  }

  /// Pone un objeto tuyo en su sitio. Lo que se probaba se quita.
  Future<void> _equiparCasaZona(
    int productoId,
    String codigo,
    String sitio,
  ) async {
    _dejarPrueba();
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

  /// «Noche»: quita el fondo puesto.
  Future<void> _quitarFondoZona() async {
    final id = _productoIdDe(casaEquipadaNotifier.value[sitioFondo]);
    if (id == null) return;
    _dejarPrueba();
    try {
      await Equipamiento.desequiparCasa(widget.usuarioId, id, sitioFondo);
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

  /// Los códigos que el usuario ya tiene, de cualquier categoría.
  Set<String> get _codigosTenidos {
    final codigos = <String>{};
    for (final up in _inventario) {
      final producto = up is Map ? up['producto'] : null;
      final codigo = producto is Map ? producto['codigo'] : null;
      if (codigo is String) codigos.add(codigo);
    }
    return codigos;
  }

  /// El producto de la tienda con ese código, o null.
  Map? _enCatalogo(String codigo) {
    for (final p in _catalogo) {
      if (p is Map && p['codigo'] == codigo) return p;
    }
    return null;
  }

  /// La fecha corta en el idioma activo, como en la tienda: «6 ene», «Jan 6».
  String _fechaCorta(DateTime dia) => DateFormat.MMMd(
    Localizations.localeOf(context).toLanguageTag(),
  ).format(dia);

  String _nombreDe(Map producto) {
    final nombre = producto['nombre'];
    return nombre is String ? nombre : '';
  }

  /// Dibujos provisionales (iconos) hasta el arte de marketing.
  Widget _iconoZona(BuildContext context, IconData icono) =>
      Icon(icono, size: 32, color: tokens(context).text);

  IconData _iconoFondo(String? codigo) => switch (codigo) {
    null => LucideIcons.moon,
    codigoFondoAtardecer => LucideIcons.sunset,
    codigoFondoLluvia => LucideIcons.cloudRain,
    _ => LucideIcons.image,
  };

  /// La hoja abierta, con la franja de prueba si se prueba algo.
  Widget _hojaZona(BuildContext context, NordayCoreLocalizations l) {
    final prueba = _prueba;
    final franja = prueba == null
        ? null
        : FranjaPrueba(
            nombre: prueba.nombre,
            precio: prueba.precio,
            saldo: _saldo ?? 0,
            alDejar: _dejarPrueba,
            alComprar: _comprarPrueba,
            comprando: _comprando,
          );
    return switch (_hojaAbierta) {
      _Hoja.comer => _hojaComer(context, l, franja),
      _Hoja.vestir => _hojaVestir(context, l, franja),
      _Hoja.decorar => _hojaDecorar(context, l, franja),
      _Hoja.ninguna => const SizedBox.shrink(),
    };
  }

  /// La hoja Comer (T-079a): las comidas que tienes (con su cantidad) y las
  /// que están a la venta hoy, las seis en el orden de `codigosComida`. Arriba,
  /// el tope del día. Lo tuyo se da de comer; lo de la venta se prueba, y la
  /// franja compra.
  Widget _hojaComer(
    BuildContext context,
    NordayCoreLocalizations l,
    FranjaPrueba? franja,
  ) {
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
          dibujo: DibujoComida(codigo: codigo),
          estado: EstadoTarjeta.tuya,
          cantidad: (up['cantidad'] ?? 0) as int,
          ocupada: _alimentando,
          alTocar: () => _darComida(productoId),
        ),
      );
    }

    final ahora = DateTime.now();
    for (final p in _enOrdenDeComida([
      for (final p in _catalogo)
        if (p is Map && esComida(p)) p,
    ], (p) => p['codigo'] as String)) {
      final codigo = p['codigo'] as String;
      final id = p['productoId'];
      final precio = precioEnTienda(p, ahora);
      if (id is! int || precio == null) continue;
      final hasta = precio.hasta;
      final nombre = CatalogosCore.producto(
        context,
        codigo,
        p['nombre'] as String? ?? '',
      );
      tarjetas.add(
        TarjetaHoja(
          codigo: '$codigo#comprar',
          nombre: nombre,
          dibujo: DibujoComida(codigo: codigo),
          estado: EstadoTarjeta.enTienda,
          precio: precio.precio,
          detalle: hasta == null ? null : l.tiendaHastaEl(_fechaCorta(hasta)),
          alTocar: () => _probar(
            _Prueba(
              tipo: _TipoPrueba.comida,
              codigo: codigo,
              sitio: '',
              productoId: id,
              precio: precio.precio,
              nombre: nombre,
            ),
          ),
        ),
      );
    }

    final max = _comidasMaxDia;
    return HojaNori(
      key: const ValueKey('hoja_zona_comer'),
      titulo: l.casaComer,
      alCerrar: () => _cerrarHoja(_Hoja.comer),
      cabecera: max == null
          ? null
          : Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: Text(
                l.comerHoyDe(_comidasHoy, max),
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  color: tokens(context).textMuted,
                ),
              ),
            ),
      pie: TextButton.icon(
        key: const ValueKey('boton_recetario'),
        onPressed: _abrirRecetario,
        icon: const Icon(LucideIcons.bookOpen),
        label: Text(
          _recetarioProbadas == null || _recetarioTotal == null
              ? l.recetarioTitulo
              : l.recetarioEntrada(_recetarioProbadas!, _recetarioTotal!),
        ),
      ),
      pestanas: [
        PestanaHoja(id: 'comida', nombre: l.hojaComida, tarjetas: tarjetas),
      ],
      prueba: franja,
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

  Widget _hojaVestir(
    BuildContext context,
    NordayCoreLocalizations l,
    FranjaPrueba? franja,
  ) {
    return HojaNori(
      key: const ValueKey('hoja_zona_vestir'),
      titulo: l.casaVestir,
      alCerrar: () => _cerrarHoja(_Hoja.vestir),
      cabecera: _selectorFases(context),
      pestanas: [
        for (final sitio in sitiosPrenda)
          PestanaHoja(
            id: sitio,
            nombre: sitio == 'Cabeza'
                ? l.mascotaSitioCabeza
                : l.mascotaSitioCuerpo,
            tarjetas: _tarjetasPrendas(context, l, sitio),
          ),
      ],
      pestanaInicial: _pestanaVestir,
      alCambiarPestana: (id) {
        _pestanaVestir = id;
      },
      prueba: franja,
    );
  }

  /// Las tarjetas de un sitio de Vestir: «Nada», lo tuyo y lo de la tienda.
  List<TarjetaHoja> _tarjetasPrendas(
    BuildContext context,
    NordayCoreLocalizations l,
    String sitio,
  ) {
    final puesta = prendasEquipadasNotifier.value[sitio];
    final icono = sitio == 'Cabeza' ? LucideIcons.crown : LucideIcons.shirt;
    final tarjetas = <TarjetaHoja>[
      TarjetaHoja(
        codigo: '',
        nombre: l.hojaNada,
        dibujo: _iconoZona(context, LucideIcons.circleOff),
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
          dibujo: _iconoZona(context, icono),
          estado: esta ? EstadoTarjeta.puesta : EstadoTarjeta.tuya,
          alTocar: esta ? null : () => _equiparPrendaZona(id, codigo, sitio),
        ),
      );
    }
    final tenidos = _codigosTenidos;
    final ahora = DateTime.now();
    for (final p in _catalogo) {
      if (p is! Map || p['categoria'] != sitio) continue;
      final id = p['productoId'];
      final codigo = p['codigo'];
      if (id is! int || codigo is! String || tenidos.contains(codigo)) continue;
      final precio = precioEnTienda(p, ahora);
      if (precio == null) continue;
      final nombre = CatalogosCore.producto(context, codigo, _nombreDe(p));
      final probando =
          _prueba?.tipo == _TipoPrueba.prenda && _prueba?.codigo == codigo;
      tarjetas.add(
        TarjetaHoja(
          codigo: codigo,
          nombre: nombre,
          dibujo: _iconoZona(context, icono),
          estado: probando ? EstadoTarjeta.probando : EstadoTarjeta.enTienda,
          precio: probando ? null : precio.precio,
          alTocar: probando
              ? null
              : () => _probar(
                  _Prueba(
                    tipo: _TipoPrueba.prenda,
                    codigo: codigo,
                    sitio: sitio,
                    productoId: id,
                    precio: precio.precio,
                    nombre: nombre,
                  ),
                ),
        ),
      );
    }
    return tarjetas;
  }

  /// Decorar: una pestaña por sitio de la casa. Fondo es `pestanaFondo`; los
  /// cuatro sitios de objetos, `pestanaObjetosCasa` (T-068b2).
  Widget _hojaDecorar(
    BuildContext context,
    NordayCoreLocalizations l,
    FranjaPrueba? franja,
  ) {
    final prueba = _prueba;
    final fondoProbando = prueba?.tipo == _TipoPrueba.fondo
        ? prueba!.codigo
        : null;
    final fondo = pestanaFondo(
      inventario: _inventario,
      catalogo: _catalogo,
      puesto: casaEquipadaNotifier.value[sitioFondo],
      probando: fondoProbando,
      ahora: DateTime.now(),
      nombrePestana: l.casaSitioFondo,
      nombreNoche: l.casaFondoNoche,
      nombre: (codigo, nombreBackend) =>
          CatalogosCore.producto(context, codigo, nombreBackend),
      dibujo: (codigo) => _iconoZona(context, _iconoFondo(codigo)),
      alQuitar: _quitarFondoZona,
      alPoner: (productoId, codigo) => _equiparFondoZona(productoId, codigo),
      alProbar: (productoId, codigo, precio) => _probar(
        _Prueba(
          tipo: _TipoPrueba.fondo,
          codigo: codigo,
          sitio: sitioFondo,
          productoId: productoId,
          precio: precio,
          nombre: CatalogosCore.producto(context, codigo, ''),
        ),
      ),
    );
    final pestanas = [
      for (final sitio in zonaCasa.sitios)
        if (sitio.id == sitioFondo)
          fondo
        else
          pestanaObjetosCasa(
            sitio: sitio.id,
            inventario: _inventario,
            catalogo: _catalogo,
            puesto: casaEquipadaNotifier.value[sitio.id],
            probando:
                prueba?.tipo == _TipoPrueba.objeto && prueba?.sitio == sitio.id
                ? prueba!.codigo
                : null,
            ahora: DateTime.now(),
            nombrePestana: nombreSitioCasa(l, sitio.id),
            nombreNada: l.hojaNada,
            nombre: (codigo, nombreBackend) =>
                CatalogosCore.producto(context, codigo, nombreBackend),
            dibujo: (codigo) => codigo == null
                ? _iconoZona(context, LucideIcons.circleOff)
                : SizedBox(
                    width: 48,
                    height: 48,
                    child: ObjetoCasa(codigo: codigo, sitio: sitio.id),
                  ),
            alQuitar: () => _quitarCasaZona(sitio.id),
            alPoner: (productoId, codigo) =>
                _equiparCasaZona(productoId, codigo, sitio.id),
            alProbar: (productoId, codigo, precio) => _probar(
              _Prueba(
                tipo: _TipoPrueba.objeto,
                codigo: codigo,
                sitio: sitio.id,
                productoId: productoId,
                precio: precio,
                nombre: CatalogosCore.producto(context, codigo, ''),
              ),
            ),
          ),
    ];
    return HojaNori(
      key: const ValueKey('hoja_zona_decorar'),
      titulo: l.casaDecorar,
      alCerrar: () => _cerrarHoja(_Hoja.decorar),
      pestanas: pestanas,
      pestanaInicial: _pestanaDecorar,
      alCambiarPestana: _tocarSitioDecorar,
      prueba: franja,
    );
  }

  Widget _skeletonMascota(BuildContext context) {
    final lado = _tamanoMascota(context);
    return SkeletonPulso(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
        children: [
          Center(
            child: SkeletonBox(width: lado, height: lado, radius: lado / 2),
          ),
          const SizedBox(height: 16),
          const Center(child: SkeletonBox(width: 160, height: 26)),
          const SizedBox(height: 10),
          const Center(child: SkeletonBox(width: 110, height: 14)),
          const SizedBox(height: 24),
          // Sin barra de progreso: ahora el progreso es el aro, y el aro cae
          // dentro del hueco redondo de arriba.
          const SkeletonBox(height: 14),
          const SizedBox(height: 28),
          const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SkeletonBox(width: 130, height: 40, radius: 20),
              SizedBox(width: 12),
              SkeletonBox(width: 110, height: 40, radius: 20),
            ],
          ),
        ],
      ),
    );
  }
}
