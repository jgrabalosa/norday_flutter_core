import 'dart:async';
import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../models/manifiesto_arte.dart';
import '../theme/app_theme.dart';
import '../theme/estado_comida.dart';
import '../theme/mascota_assets.dart';
import 'imagen_mascota.dart';
import 'nori_vestida.dart';

/// Motor: da vida a la ilustración de la mascota sin assets nuevos, sólo con
/// animación nativa. Tres capas continuas superpuestas —respiración (escala),
/// vaivén (traslación vertical) y balanceo (rotación)— cada una con su propio
/// controlador y su propia duración: si compartieran periodo el conjunto se
/// leería como un único movimiento mecánico en vez de como algo que respira.
///
/// La amplitud y la velocidad de las tres salen del estado, que es lo único
/// de dominio que entra aquí — y "estado de la mascota" es motor, igual que
/// `assetMascota`: este widget no sabe qué es un hábito ni por qué la mascota
/// está como está.
class MascotaAnimadaViva extends StatefulWidget {
  /// Fase y estado tal y como los manda el backend. La ruta se resuelve
  /// dentro con `assetMascota`, que ya garantiza un asset existente para
  /// cualquier combinación, incluida la desconocida.
  final String? fase;
  final String? estado;

  /// Lado del cuadrado donde se pinta la ilustración.
  final double tamano;

  /// Si acepta el toque directo. En falso el widget no instala ningún
  /// `GestureDetector`, para no competir con el de quien lo envuelva
  /// (la burbuja flotante, sin ir más lejos, ya gestiona toque y arrastre).
  final bool permiteToque;

  /// Aviso opcional de que la han tocado, por si quien la usa quiere añadir
  /// háptica o sonido. El widget no decide nada de eso.
  final VoidCallback? onToque;

  /// Aviso de que Nori ha reaccionado (p. ej. al comer): cada aviso lanza el
  /// mismo gesto que un toque. Es una reacción, no un toque del usuario: no
  /// llama a [onToque] ni exige [permiteToque]. Con «reducir movimiento», no
  /// hace nada, como el toque. El valor del aviso no importa; quien avisa
  /// suele usar un contador para que cada aviso sea un cambio.
  final Listenable? reaccion;

  /// Si se pinta con lo que lleva puesto (`NoriVestida`, Nori vestida N-9),
  /// dentro de la misma animación. En falso, el dibujo de siempre: el splash,
  /// el login y el avatar no se visten (decisión 16).
  final bool vestida;

  /// Solo con [vestida]: se pasan tal cual a [NoriVestida]. Con [prendas], Nori
  /// lleva eso y no lo equipado (el login lo usa: ahí puede haber otra cuenta).
  /// Sin ellos, lo de siempre. [manifiesto] e [imagen] son sobre todo para los
  /// tests.
  final ValueListenable<Map<String, String>>? prendas;
  final ValueListenable<ManifiestoArte>? manifiesto;
  final Future<File?> Function(String ruta)? imagen;

  /// La cara que se pinta, si no es la de [estado]: las caras de comer
  /// (`estadoComiendoBocado`, `estadoComiendoMastica`) o `feliz` justo después.
  /// Solo cambia el dibujo; cómo se mueve Nori lo sigue diciendo [estado].
  final String? estadoCara;

  /// El estado de juego que deja una comida (T-080): hipo o mimoso. Null, nada
  /// cambia. Es un juego encima: no toca el ánimo ni la cara de Nori.
  final EstadoComida? estadoComida;

  /// Solo la respiración desde los pies, sin vaivén ni balanceo (el cuarto de
  /// Nori, donde está de pie en el suelo). Las reacciones (el aplastón, la
  /// comida) siguen igual.
  final bool soloRespira;

  /// Nori quieta: ninguno de los tres bucles de reposo corre y la escala, el
  /// desplazamiento y el giro de reposo son los neutros (1, 0, 0). Las
  /// reacciones (el aplastón del toque y de [reaccion], la comida) siguen
  /// igual. Con [quieta], manda [quieta] sobre [soloRespira].
  final bool quieta;

  const MascotaAnimadaViva({
    super.key,
    this.fase,
    this.estado,
    this.estadoCara,
    required this.tamano,
    this.permiteToque = false,
    this.onToque,
    this.reaccion,
    this.vestida = false,
    this.prendas,
    this.manifiesto,
    this.imagen,
    this.estadoComida,
    this.soloRespira = false,
    this.quieta = false,
  });

  @override
  State<MascotaAnimadaViva> createState() => _MascotaAnimadaVivaState();
}

/// Cuánto y cómo de rápido se mueve cada capa. Un estado, un perfil.
class _PerfilVida {
  final Duration respiracion;
  final Duration vaiven;
  final Duration balanceo;

  /// Desviación máxima de la escala respecto a 1 (0.04 → 0.96–1.04).
  final double amplitudEscala;

  /// Desplazamiento vertical máximo, en píxeles lógicos.
  final double amplitudY;

  /// Giro máximo, en grados.
  final double amplitudGiro;

  const _PerfilVida({
    required this.respiracion,
    required this.vaiven,
    required this.balanceo,
    required this.amplitudEscala,
    required this.amplitudY,
    required this.amplitudGiro,
  });
}

/// Las tres duraciones de cada perfil son distintas entre sí a propósito.
const _PerfilVida _perfilFeliz = _PerfilVida(
  respiracion: Duration(milliseconds: 1100),
  vaiven: Duration(milliseconds: 1400),
  balanceo: Duration(milliseconds: 1900),
  amplitudEscala: 0.04,
  amplitudY: 5.0,
  amplitudGiro: 2.0,
);

const _PerfilVida _perfilTriste = _PerfilVida(
  respiracion: Duration(milliseconds: 2100),
  vaiven: Duration(milliseconds: 2600),
  balanceo: Duration(milliseconds: 3300),
  amplitudEscala: 0.018,
  amplitudY: 2.0,
  amplitudGiro: 0.8,
);

/// Casi quieta: lo justo para que no parezca una imagen congelada.
const _PerfilVida _perfilDormida = _PerfilVida(
  respiracion: Duration(milliseconds: 3400),
  vaiven: Duration(milliseconds: 4300),
  balanceo: Duration(milliseconds: 5700),
  amplitudEscala: 0.012,
  amplitudY: 1.2,
  amplitudGiro: 0.3,
);

/// Más que feliz: las tres capas más rápidas y más amplias. Provisional
/// hasta que se revisen las animaciones de Nori.
const _PerfilVida _perfilExultante = _PerfilVida(
  respiracion: Duration(milliseconds: 850),
  vaiven: Duration(milliseconds: 1100),
  balanceo: Duration(milliseconds: 1500),
  amplitudEscala: 0.055,
  amplitudY: 7.0,
  amplitudGiro: 3.0,
);

/// Un estado que este cliente aún no conozca cae al perfil sereno, mismo
/// criterio que `assetMascota`: ante la duda, no darla por contenta.
_PerfilVida _perfilDe(String? estado) => switch (estado) {
  'exultante' => _perfilExultante,
  'feliz' => _perfilFeliz,
  'dormida' => _perfilDormida,
  _ => _perfilTriste,
};

/// Lo más que se estira la ilustración: la respiración más amplia de los
/// perfiles (5,5 %) por el squish (18 %), 1,245, redondeado arriba. Público
/// para que la entrada del cuarto descomprima las prendas con el mismo ancho
/// que `NoriVestida` (`ImagenMascota.anchoDescodificado`).
const double margenAnimacionMascota = 1.25;
const double _margenAnimacion = margenAnimacionMascota;

class _MascotaAnimadaVivaState extends State<MascotaAnimadaViva>
    with TickerProviderStateMixin {
  late final AnimationController _respiracion;
  late final AnimationController _vaiven;
  late final AnimationController _balanceo;

  /// Reacción al toque, independiente de las tres capas de reposo: va de 1
  /// (aplastada) a 0 (en reposo) con rebote elástico, así que en reposo vale
  /// 0 y no deforma nada.
  late final AnimationController _squishController;
  late final Animation<double> _squish;

  /// El estado de comida (T-080). `_mecer` es el balanceo de la mimosa (ida y
  /// vuelta de 3 s); `_salto`, el saltito del hipo (300 ms); `_burbuja`, la del
  /// hipo (800 ms); `_corazon`, el corazoncito de la mimosa (1,8 s).
  late final AnimationController _mecer;
  late final AnimationController _salto;
  late final AnimationController _burbuja;
  late final AnimationController _corazon;
  Timer? _tHipo;
  Timer? _tCorazon;
  final math.Random _azar = math.Random();

  /// Última lectura de la preferencia del sistema de reducir animaciones.
  bool _animacionesDesactivadas = false;

  /// El [MascotaAnimadaViva.reaccion] al que estamos suscritos. Se guarda
  /// aparte porque, al cambiar el widget, el nuevo puede no ser el que se dio
  /// de alta: así se da de baja el bueno.
  Listenable? _suscrito;

  _PerfilVida get _perfil => _perfilDe(widget.estado);

  @override
  void initState() {
    super.initState();
    _suscribirReaccion(widget.reaccion);
    final p = _perfil;
    _respiracion = AnimationController(vsync: this, duration: p.respiracion);
    _vaiven = AnimationController(vsync: this, duration: p.vaiven);
    _balanceo = AnimationController(vsync: this, duration: p.balanceo);

    _squishController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
      value: 1.0, // 1 en el controlador = 0 de deformación
    );
    _squish = Tween<double>(begin: 1.0, end: 0.0).animate(
      CurvedAnimation(parent: _squishController, curve: Curves.elasticOut),
    );

    _mecer = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );
    _salto = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _burbuja = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _corazon = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Respetar "reducir movimiento" del sistema: una animación en bucle
    // permanente es justo lo que esa preferencia quiere apagar.
    _animacionesDesactivadas =
        MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    _sincronizarBucles();
    _sincronizarEstado();
  }

  @override
  void didUpdateWidget(covariant MascotaAnimadaViva anterior) {
    super.didUpdateWidget(anterior);
    if (anterior.estado != widget.estado ||
        anterior.soloRespira != widget.soloRespira ||
        anterior.quieta != widget.quieta) {
      _sincronizarBucles();
    }
    if (anterior.reaccion != widget.reaccion) {
      _suscribirReaccion(widget.reaccion);
    }
    if (anterior.estadoComida != widget.estadoComida) _sincronizarEstado();
  }

  void _suscribirReaccion(Listenable? nuevo) {
    _suscrito?.removeListener(_alReaccionar);
    _suscrito = nuevo;
    _suscrito?.addListener(_alReaccionar);
  }

  /// Deja los tres bucles en marcha con las duraciones del perfil actual, o
  /// parados y en su punto medio (sin deformación) si no toca animar.
  void _sincronizarBucles() {
    final p = _perfil;
    _respiracion.duration = p.respiracion;
    _vaiven.duration = p.vaiven;
    _balanceo.duration = p.balanceo;

    for (final c in [_respiracion, _vaiven, _balanceo]) {
      final apagado =
          _animacionesDesactivadas ||
          widget.quieta ||
          (widget.soloRespira && c != _respiracion);
      if (apagado) {
        c.stop();
        c.value = 0.5; // centro del recorrido: reposo exacto
      } else {
        c.repeat(reverse: true);
      }
    }
    if (_animacionesDesactivadas) _squishController.value = 1.0;
  }

  /// Pone en marcha lo del estado de comida (T-080), o lo para. Con «reducir
  /// movimiento» no hay nada: ni balanceo, ni saltitos, ni burbujas.
  void _sincronizarEstado() {
    _tHipo?.cancel();
    _tHipo = null;
    _tCorazon?.cancel();
    _tCorazon = null;
    _salto
      ..stop()
      ..value = 0;
    _burbuja.stop();
    _corazon.stop();
    _mecer
      ..stop()
      ..value = 0.5;

    final e = widget.estadoComida;
    if (_animacionesDesactivadas || e == null) return;
    if (e == EstadoComida.mimoso) {
      _mecer.repeat(reverse: true);
      _programarCorazon();
    } else {
      _programarHipo();
    }
  }

  /// Un saltito y una burbuja cada 3 a 5 s, al azar.
  void _programarHipo() {
    _tHipo = Timer(Duration(milliseconds: 3000 + _azar.nextInt(2001)), () {
      if (!mounted) return;
      _salto.forward(from: 0);
      _burbuja.forward(from: 0);
      _programarHipo();
    });
  }

  /// Un corazoncito cada 4 a 6 s, al azar.
  void _programarCorazon() {
    _tCorazon = Timer(Duration(milliseconds: 4000 + _azar.nextInt(2001)), () {
      if (!mounted) return;
      _corazon.forward(from: 0);
      _programarCorazon();
    });
  }

  @override
  void dispose() {
    _suscrito?.removeListener(_alReaccionar);
    _tHipo?.cancel();
    _tCorazon?.cancel();
    _respiracion.dispose();
    _vaiven.dispose();
    _balanceo.dispose();
    _squishController.dispose();
    _mecer.dispose();
    _salto.dispose();
    _burbuja.dispose();
    _corazon.dispose();
    super.dispose();
  }

  /// El gesto del toque y el de la reacción: el mismo aplastón, o nada si
  /// Nori no debe moverse.
  void _aplastar() {
    if (!_animacionesDesactivadas) _squishController.forward(from: 0);
  }

  void _alTocar() {
    _aplastar();
    widget.onToque?.call();
  }

  void _alReaccionar() => _aplastar();

  /// De [0,1] a [-1,1] con entrada y salida suaves, que es lo que convierte
  /// un vaivén lineal en algo que parece vivo.
  double _oscilacion(AnimationController c) =>
      Curves.easeInOut.transform(c.value) * 2 - 1;

  @override
  Widget build(BuildContext context) {
    final p = _perfil;
    final cara = widget.estadoCara ?? widget.estado;
    final imagen = assetMascota(fase: widget.fase, estado: cara);
    final e = widget.estadoComida;

    final cuerpo = AnimatedBuilder(
      animation: Listenable.merge([
        _respiracion,
        _vaiven,
        _balanceo,
        _squish,
        _salto,
        _mecer,
      ]),
      builder: (context, child) {
        final escala = widget.quieta
            ? 1.0
            : 1 + _oscilacion(_respiracion) * p.amplitudEscala;
        final desplazamientoY = (widget.soloRespira || widget.quieta)
            ? 0.0
            : _oscilacion(_vaiven) * p.amplitudY;
        final giro = (widget.soloRespira || widget.quieta)
            ? 0.0
            : _oscilacion(_balanceo) * p.amplitudGiro * math.pi / 180;

        // Estado de comida (T-080): el saltito del hipo y el balanceo de la
        // mimosa. Sin estado, son cero y el dibujo es el de siempre.
        final salto = e == EstadoComida.hipo
            ? math.sin(math.pi * _salto.value) * 0.06 * widget.tamano
            : 0.0;
        final mecido = e == EstadoComida.mimoso
            ? _oscilacion(_mecer) * 4 * math.pi / 180
            : 0.0;

        // El squish aplasta en Y y ensancha en X (y al rebotar, al revés).
        final squish = _squish.value;
        final escalaX = escala * (1 + squish * 0.18);
        final escalaY = escala * (1 - squish * 0.18);

        return Transform.translate(
          offset: Offset(0, desplazamientoY - salto),
          child: Transform.rotate(
            angle: giro + mecido,
            child: Transform(
              // Desde la base: aplastarse contra el suelo se lee como peso,
              // hacerlo desde el centro parece que flota.
              alignment: Alignment.bottomCenter,
              transform: Matrix4.diagonal3Values(escalaX, escalaY, 1),
              child: child,
            ),
          ),
        );
      },
      // Descodificada a su tamaño, con margen para el pico de la animación.
      // Va en el `child`: se construye una vez y la animación solo la
      // transforma. Vestida, igual (NoriVestida busca sus ficheros en su
      // estado, no en cada frame).
      child: widget.vestida
          ? NoriVestida(
              fase: widget.fase,
              estado: cara,
              tamano: widget.tamano,
              margen: _margenAnimacion,
              prendas: widget.prendas,
              manifiesto: widget.manifiesto,
              imagen: widget.imagen,
            )
          : ImagenMascota(
              asset: imagen,
              tamano: widget.tamano,
              margen: _margenAnimacion,
            ),
    );

    final conEstado = e == null
        ? cuerpo
        : Stack(
            clipBehavior: Clip.none,
            children: [
              cuerpo,
              Positioned.fill(
                child: IgnorePointer(
                  child: CustomPaint(
                    key: const ValueKey('estado_comida'),
                    painter: _PintorEstadoComida(
                      burbuja: _burbuja,
                      corazon: _corazon,
                      colorBurbuja: tokens(context).primary,
                      colorCorazon: tokens(context).primary,
                    ),
                  ),
                ),
              ),
            ],
          );

    if (!widget.permiteToque) return conEstado;

    return GestureDetector(
      onTap: _alTocar,
      behavior: HitTestBehavior.opaque,
      child: conEstado,
    );
  }
}

/// La burbuja del hipo (sube desde encima de Nori y se rompe) y el corazón de
/// la mimosa (sube y se desvanece). Solo pinta mientras su controlador corre.
class _PintorEstadoComida extends CustomPainter {
  final AnimationController burbuja;
  final AnimationController corazon;
  final Color colorBurbuja;
  final Color colorCorazon;

  _PintorEstadoComida({
    required this.burbuja,
    required this.corazon,
    required this.colorBurbuja,
    required this.colorCorazon,
  }) : super(repaint: Listenable.merge([burbuja, corazon]));

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final w = size.width;
    final h = size.height;

    if (burbuja.isAnimating) {
      final t = burbuja.value;
      final x = w * 0.74 + math.sin(t * 6) * w * 0.02;
      final y = h * 0.3 - t * h * 0.22;
      // Sube, y al final se rompe: el anillo se abre y se desvanece.
      final rompe = t >= 0.85;
      final radio = w * 0.035 * (rompe ? 1 + (t - 0.85) * 6 : 1);
      final alfa = rompe ? ((1 - t) / 0.15).clamp(0.0, 1.0) : 0.9;
      canvas.drawCircle(
        Offset(x, y),
        radio,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = w * 0.008
          ..color = colorBurbuja.withValues(alpha: alfa),
      );
    }

    if (corazon.isAnimating) {
      final t = corazon.value;
      final x = w * 0.5 + math.sin(t * 5) * w * 0.05;
      final y = h * 0.2 - t * h * 0.3;
      final s = w * 0.05;
      canvas.drawPath(
        _corazon(Offset(x, y), s),
        Paint()..color = colorCorazon.withValues(alpha: 1 - t),
      );
    }
  }

  /// Un corazón de [s] de lado, centrado en [c].
  Path _corazon(Offset c, double s) {
    final r = s * 0.5;
    return Path()
      ..moveTo(c.dx, c.dy + r)
      ..cubicTo(
        c.dx - r * 2,
        c.dy - r * 0.5,
        c.dx - r * 0.5,
        c.dy - r * 2,
        c.dx,
        c.dy - r * 0.5,
      )
      ..cubicTo(
        c.dx + r * 0.5,
        c.dy - r * 2,
        c.dx + r * 2,
        c.dy - r * 0.5,
        c.dx,
        c.dy + r,
      )
      ..close();
  }

  @override
  bool shouldRepaint(_PintorEstadoComida old) =>
      old.colorBurbuja != colorBurbuja || old.colorCorazon != colorCorazon;
}
