import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import '../l10n/norday_core_localizations.dart';
import '../theme/app_theme.dart';
import '../theme/identidad_paleta.dart';
import '../theme/identidades_paleta.dart';
import '../theme/progreso_dia.dart';
import 'constelacion_del_dia.dart';
import 'constelaciones.dart';
import 'letreros.dart';
import 'ramo_dulce.dart';
import 'superficie_identidad.dart';

/// El cierre del día: al completar el último hábito, todo se oscurece y
/// aparecen, en este orden, [titulo], el nombre de la figura del día y
/// [despedida]. La figura es la constelación en Profundidad, un ramo a lápiz
/// en Dulce (una flor por hábito) y el letrero de neón en Neotokyo+ (un tubo
/// por hábito, D-35). Un toque lo cierra, y el Future termina entonces.
///
/// Las tres figuras viven en la lista de Hoy (`ConstelacionDelDia`,
/// `RamoDelDia` y `LetreroDelDia`), debajo del velo, así que la ceremonia las
/// pinta en grande:
/// - **Profundidad:** las estrellas entran una a una como fugaces, se unen y
///   brillan más ([duracionConstelacionCierre]);
/// - **Dulce:** el ramo de todas las flores, a grafito como se veía en Hoy,
///   se colorea (900 ms) y se ata (500 ms);
/// - **Neotokyo+:** el letrero se enciende tubo a tubo, con su parpadeo y el
///   zumbido ([duracionEncendidoLetrero]).
///
/// En los tres, los textos esperan a que la figura esté hecha. Si no hay nada
/// que contar (ningún hábito del día), termina en el acto. Los textos los
/// pone la app, como el resto de textos que hablan de hábitos.
///
/// Al empezar marca el día como cerrado ([marcarDiaCerrado]), así que al
/// irse el velo queda ya el estado final: la figura realzada.
///
/// Para el lector de pantalla, la ceremonia es un solo nodo: oye los tres
/// textos de una vez y la acción «Cerrar», con el mismo bloqueo que el toque
/// (no cierra hasta que los textos han entrado). Lo de debajo no se oye
/// mientras dura. Y vibra una vez al salir el nombre de la constelación.
///
/// Necesita que la app tenga montada una [CapaCierreDelDia]; si no, no
/// espera a nadie y termina en el acto.
///
/// Con [textoCompartir] (ya traducido, p. ej. «Compartir»), la ceremonia acaba
/// con un botón centrado bajo la despedida. Entra con ella y no se puede
/// pulsar antes (el mismo bloqueo que el toque de cerrar). Pulsarlo (o la
/// acción «Compartir» del lector de pantalla) cierra la ceremonia y el Future
/// termina en [ResultadoCierreDelDia.compartir]; cualquier otro cierre, en
/// [ResultadoCierreDelDia.cerrado]. Sin [textoCompartir], no hay botón.
Future<ResultadoCierreDelDia> mostrarCierreDelDia({
  required String titulo,
  required String despedida,
  String? textoCompartir,
}) {
  if (progresoDiaNotifier.value.total <= 0) {
    return Future.value(ResultadoCierreDelDia.cerrado);
  }
  if (_Cierre.capas == 0) return Future.value(ResultadoCierreDelDia.cerrado);

  final enCurso = _Cierre.peticion.value;
  if (enCurso != null) return enCurso.hecho.future;

  final peticion = _Peticion(titulo, despedida, textoCompartir);
  _Cierre.peticion.value = peticion;
  marcarDiaCerrado(true);
  return peticion.hecho.future;
}

/// Cómo acabó la ceremonia del cierre del día.
enum ResultadoCierreDelDia {
  /// Se cerró con un toque (o no llegó a haber ceremonia).
  cerrado,

  /// Se pulsó «Compartir».
  compartir,
}

/// Lo que tarda en Dulce el ramo de la ceremonia: 500 ms de velo con el
/// boceto, 900 de coloreado y 500 de atado. No depende de cuántos hábitos
/// hay: las flores ya salieron durante el día (D-41).
const Duration duracionRamoCierre = Duration(milliseconds: 1900);

/// Lo que tarda en Profundidad la constelación de la ceremonia, para [total]
/// elementos: el velo, las estrellas una detrás de otra y el realce.
Duration duracionConstelacionCierre(int total) => Duration(
  milliseconds:
      _esperaEstrellas +
      _pasoEstrella * (total.clamp(1, 8) - 1) +
      _vueloEstrella +
      _realceEstrellas,
);

const int _esperaEstrellas = 350;
const int _pasoEstrella = 170;
const int _vueloEstrella = 900;
const int _realceEstrellas = 400;

/// Si hay una ceremonia del cierre en curso. El letrero y el ramo de la lista
/// lo miran al ver el día cerrado: con ceremonia, el letrero espera apagado y
/// se enciende al irse el velo, y el ramo cambia de golpe (debajo del velo);
/// sin ella (abrir la app
/// con el día ya cerrado, volver a hoy en la tira), aparecen con un
/// fundido. [mostrarCierreDelDia] pone la petición antes de
/// marcar el día como cerrado, así que quien escucha ese cambio ya la ve.
bool get hayCierreDelDiaEnCurso => _Cierre.peticion.value != null;

/// Avisa cuando la ceremonia empieza, se mueve su velo o termina. Lo escucha
/// el letrero de la lista, que espera apagado debajo del velo y se enciende
/// al irse (si no, se veía doble: 20-nov-2026). No se exporta.
final Listenable cambiosCierreDelDia = Listenable.merge([
  _Cierre.peticion,
  _Cierre.velo,
]);

/// El velo de la ceremonia, de 0 a 1. No se exporta.
double get veloCierreDelDia => _Cierre.velo.value;

/// Cierra la ceremonia: nadie la pinta ya y quien la esperaba sigue.
void _terminarCierre(
  _Peticion peticion, [
  ResultadoCierreDelDia resultado = ResultadoCierreDelDia.cerrado,
]) {
  if (_Cierre.peticion.value == peticion) _Cierre.peticion.value = null;
  _Cierre.velo.value = 0;
  if (!peticion.hecho.isCompleted) peticion.hecho.complete(resultado);
}

class _Peticion {
  final String titulo;
  final String despedida;
  final String? textoCompartir;
  final Completer<ResultadoCierreDelDia> hecho =
      Completer<ResultadoCierreDelDia>();

  _Peticion(this.titulo, this.despedida, this.textoCompartir);
}

/// El velo, con [v] de 0 a 1. Profundidad lo oscurece; Dulce, con su papel
/// crema (lo pidió Quim): un fondo oscuro no tiene sitio en Dulce.
Color _colorVelo(double v) {
  final id = identidadEquipadaNotifier.value;
  if (id.fondo == FondoIdentidadTipo.acumulacion) {
    return id.tokens.fondoNota.withValues(alpha: 0.94 * v);
  }
  return Colors.black.withValues(alpha: _CapaCierreDelDiaState._alfaVelo * v);
}

/// Estado compartido entre la capa del contenido y el velo de la barra.
abstract final class _Cierre {
  static final ValueNotifier<_Peticion?> peticion = ValueNotifier(null);

  /// El velo, de 0 a 1. Lo mueve la capa; el de la barra lo copia.
  static final ValueNotifier<double> velo = ValueNotifier(0);

  /// Lo que hace un toque en cualquiera de los dos velos.
  static VoidCallback? alTocar;

  /// Cuántas [CapaCierreDelDia] hay montadas.
  static int capas = 0;
}

/// La capa del cierre del día. Va en el `Stack` de la pantalla principal, por
/// encima de las páginas: el velo oscurece el contenido y la figura brilla
/// encima.
///
/// Mientras no hay cierre no pinta nada y no roba ningún toque.
class CapaCierreDelDia extends StatefulWidget {
  const CapaCierreDelDia({super.key});

  @override
  State<CapaCierreDelDia> createState() => _CapaCierreDelDiaState();
}

class _CapaCierreDelDiaState extends State<CapaCierreDelDia>
    with TickerProviderStateMixin {
  static const _duracionVelo = Duration(milliseconds: 500);

  /// Los tres textos. Cada uno entra en su tramo; el toque no cierra hasta
  /// que el último ha terminado de entrar, para que un toque reflejo tras
  /// marcar el hábito no se coma la ceremonia.
  static const _duracionTextos = Duration(milliseconds: 2900);
  static const _tramoTitulo = Interval(0.21, 0.38, curve: Curves.easeOut);
  static const _tramoNombre = Interval(0.48, 0.66, curve: Curves.easeOut);
  static const _tramoDespedida = Interval(0.83, 1.0, curve: Curves.easeOut);

  /// Lo oscuro que llega a ponerse el velo.
  static const _alfaVelo = 0.75;

  late final AnimationController _velo;
  late final AnimationController _textos;

  /// La figura: las estrellas que entran, el ramo que se colorea y se ata, o el
  /// letrero que se enciende. Su duración se fija al empezar.
  late final AnimationController _figura;
  bool _sinMovimiento = false;
  bool _cerrando = false;

  /// Si la ceremonia de esta vez es la de Dulce, con el ramo antes que los
  /// textos.
  bool _enDulce = false;

  /// Si es la de Neotokyo+: el letrero se enciende antes que los textos.
  bool _enNeotokyo = false;

  /// El ramo de Dulce en la ceremonia: 500 ms de velo, con el boceto ya
  /// dentro; se colorea en [_colorear] y se ata en [_atar]. Suman
  /// [duracionRamoCierre].
  static const _esperaRamo = Duration(milliseconds: 500);
  static const _colorear = Duration(milliseconds: 900);
  static const _atar = Duration(milliseconds: 500);

  /// Si ya ha vibrado en esta ceremonia: una sola vez, al salir el nombre.
  bool _vibro = false;

  @override
  void initState() {
    super.initState();
    _velo = AnimationController(vsync: this, duration: _duracionVelo)
      ..addListener(() => _Cierre.velo.value = _velo.value);
    _textos = AnimationController(vsync: this, duration: _duracionTextos)
      ..addListener(_alMoverTextos);
    _figura = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    )..addStatusListener(_alTerminarFigura);
    _Cierre.capas++;
    _Cierre.alTocar = _alTocar;
    _Cierre.peticion.addListener(_alCambiarPeticion);
    if (_Cierre.peticion.value != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _empezar());
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sinMovimiento = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
  }

  void _alCambiarPeticion() {
    if (_Cierre.peticion.value != null) _empezar();
  }

  void _alMoverTextos() {
    if (_vibro || _textos.value < _tramoNombre.begin) return;
    _vibro = true;
    HapticFeedback.heavyImpact();
  }

  /// Los textos esperan a que la figura esté hecha.
  void _alTerminarFigura(AnimationStatus estado) {
    if (estado == AnimationStatus.completed && !_sinMovimiento) {
      _textos.forward(from: 0);
    }
  }

  void _empezar() {
    if (!mounted || _Cierre.peticion.value == null) return;
    _cerrando = false;
    _vibro = false;
    final fondo = identidadEquipadaNotifier.value.fondo;
    _enDulce = fondo == FondoIdentidadTipo.acumulacion;
    _enNeotokyo = fondo == FondoIdentidadTipo.ciudad;
    // En Dulce, ya no depende de cuántos hábitos hay: las flores salieron
    // durante el día. En Neotokyo+, lo que tarda el letrero en encenderse,
    // que ya incluye el velo. En Profundidad, según cuántas estrellas entran.
    final total = progresoDiaNotifier.value.total;
    _figura.duration = _enNeotokyo
        ? duracionEncendidoLetrero(total)
        : _enDulce
        ? duracionRamoCierre
        : duracionConstelacionCierre(total);
    if (_sinMovimiento) {
      _vibro = true;
      HapticFeedback.heavyImpact();
      _velo.value = 1;
      _figura.value = 1;
      _textos.value = 1;
    } else {
      _velo.forward();
      _figura.forward(from: 0);
    }
  }

  /// El nombre de la figura del día, en el idioma activo.
  String _nombreFigura(NordayCoreLocalizations l) {
    final total = progresoDiaNotifier.value.total;
    if (_enDulce) return nombreRamo(l, total);
    if (_enNeotokyo) return nombreLetrero(l, total);
    return nombreConstelacion(l, total);
  }

  /// Las estrellas en el momento que toca: entran una detrás de otra, y con la
  /// última puesta la figura entera brilla más.
  PintorConstelacion _constelacionEnCurso(TokensContextuales t, double v) {
    final total = progresoDiaNotifier.value.total;
    final ms = _figura.value * duracionConstelacionCierre(total).inMilliseconds;
    final ultima = total.clamp(1, 8) - 1;
    final posadas = _esperaEstrellas + _pasoEstrella * ultima + _vueloEstrella;
    return PintorConstelacion(
      t,
      ProgresoDia(hechos: total, total: total, avance: 1),
      vuelos: {
        for (var i = 0; i <= ultima; i++)
          i: ((ms - _esperaEstrellas - _pasoEstrella * i) / _vueloEstrella)
              .clamp(0.0, 1.0),
      },
      apagados: const {},
      realce: ((ms - posadas) / _realceEstrellas).clamp(0.0, 1.0),
      alfa: v,
    );
  }

  /// El ramo en el momento que toca: todas las flores a grafito, como se
  /// veía en Hoy; después se colorea y, al final, se ata. Cada paso entra
  /// encima del anterior, así que lo que no cambia no parpadea.
  Widget _ramoEnCurso(double alto) {
    final total = progresoDiaNotifier.value.total;
    final ms = _figura.value * duracionRamoCierre.inMilliseconds;
    final inicioColor = _esperaRamo.inMilliseconds;
    final inicioAtado = inicioColor + _colorear.inMilliseconds;
    final color = ((ms - inicioColor) / _colorear.inMilliseconds).clamp(
      0.0,
      1.0,
    );
    final atado = ((ms - inicioAtado) / _atar.inMilliseconds).clamp(0.0, 1.0);
    Widget ramo({required bool boceto, required bool atado}) =>
        RamoDulce(total: total, alto: alto, atado: atado, boceto: boceto);
    return Stack(
      alignment: Alignment.center,
      children: [
        if (color < 1) ramo(boceto: true, atado: false),
        if (color > 0 && atado < 1)
          Opacity(
            opacity: color < 1 ? Curves.easeInOut.transform(color) : 1,
            child: ramo(boceto: false, atado: false),
          ),
        if (atado > 0)
          Opacity(
            opacity: Curves.easeOut.transform(atado),
            child: ramo(boceto: false, atado: true),
          ),
      ],
    );
  }

  Future<void> _alTocar([
    ResultadoCierreDelDia resultado = ResultadoCierreDelDia.cerrado,
  ]) async {
    final peticion = _Cierre.peticion.value;
    if (peticion == null || _cerrando || !_textos.isCompleted) return;
    _cerrando = true;
    if (_sinMovimiento) {
      _velo.value = 0;
    } else {
      await _velo.reverse();
    }
    _terminarCierre(peticion, resultado);
  }

  /// El botón «Compartir»: cierra igual que un toque, con otro resultado.
  Future<void> _alCompartir() => _alTocar(ResultadoCierreDelDia.compartir);

  @override
  void dispose() {
    _Cierre.peticion.removeListener(_alCambiarPeticion);
    _Cierre.capas--;
    _figura.dispose();
    if (_Cierre.alTocar == _alTocar) _Cierre.alTocar = null;
    // Si la pantalla se va a media ceremonia, quien espera no se queda
    // colgado. Tras el frame: avisar ahora a los que escuchan, con el árbol
    // desmontándose, no está permitido.
    final peticion = _Cierre.peticion.value;
    if (peticion != null) {
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => _terminarCierre(peticion),
      );
    }
    _velo.dispose();
    _textos.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([_velo, _textos, _figura, _Cierre.peticion]),
      builder: (context, _) {
        final peticion = _Cierre.peticion.value;
        if (peticion == null) return const SizedBox.shrink();
        final l = NordayCoreLocalizations.of(context)!;
        return Semantics(
          container: true,
          liveRegion: true,
          label:
              '${peticion.titulo}\n'
              '${_nombreFigura(l)}\n'
              '${peticion.despedida}',
          onTap: () => _alTocar(),
          onTapHint: l.comunCerrar,
          customSemanticsActions: peticion.textoCompartir == null
              ? null
              : {
                  CustomSemanticsAction(label: peticion.textoCompartir!):
                      _alCompartir,
                },
          child: ExcludeSemantics(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: _alTocar,
              child: LayoutBuilder(
                builder: (context, restricciones) =>
                    _pintar(context, peticion, restricciones.biggest),
              ),
            ),
          ),
        );
      },
    );
  }

  /// El botón de la identidad: a lápiz en Dulce, achaflanado en Neotokyo+ y
  /// redondeado en Profundidad. No hace nada hasta que los textos han entrado.
  Widget _botonCompartir(IdentidadPaleta id, String texto) {
    final t = id.tokens;
    final pill = id.forma == FormaIdentidad.pill;
    return ElevatedButton(
      onPressed: () {
        if (_textos.isCompleted) _alCompartir();
      },
      style: ElevatedButton.styleFrom(
        backgroundColor: t.primary,
        foregroundColor: t.tinta,
        // Las tres formas de la identidad son OutlinedBorder.
        shape:
            formaIdentidad(
                  id,
                  radio: pill ? 999 : AppRadius.sm,
                  lado: pill
                      ? BorderSide(color: t.primaryTrazo, width: 1.4)
                      : BorderSide.none,
                )
                as OutlinedBorder,
        textStyle: const TextStyle(fontWeight: FontWeight.w700),
      ),
      child: Text(texto),
    );
  }

  Widget _pintar(BuildContext context, _Peticion peticion, Size size) {
    final id = identidadEquipadaNotifier.value;
    final t = id.tokens;
    final l = NordayCoreLocalizations.of(context)!;
    final cuadro = cuadroConstelacion(size);
    final v = _velo.value;

    double alfa(Interval tramo) => v * tramo.transform(_textos.value);

    final estiloTitulo = GoogleFonts.getFont(
      id.fontDisplay,
      fontSize: 22,
      fontWeight: FontWeight.w600,
      color: t.text,
    );
    // En Dulce, el nombre del ramo va en su color de texto, sin brillo.
    final estiloNombre = GoogleFonts.getFont(
      id.fontDisplay,
      fontSize: 34,
      fontWeight: FontWeight.w700,
      color: _enDulce ? t.successText : t.streak,
      shadows: _enDulce
          ? null
          : [Shadow(color: t.streak.withValues(alpha: 0.6), blurRadius: 18)],
    );
    final estiloDespedida = GoogleFonts.getFont(
      id.fontBody,
      fontSize: 16,
      color: t.textMuted,
    );

    return Stack(
      children: [
        Positioned.fill(child: ColoredBox(color: _colorVelo(v))),
        // En Profundidad, la constelación en grande, en el mismo cuadro.
        if (!_enDulce && !_enNeotokyo)
          Positioned.fill(
            child: CustomPaint(painter: _constelacionEnCurso(t, v)),
          ),
        // En Dulce, el ramo ocupa el cuadro de la figura y entra con el velo.
        if (_enDulce)
          Positioned.fromRect(
            rect: cuadro,
            child: Opacity(
              opacity: v,
              child: Center(child: _ramoEnCurso(cuadro.height)),
            ),
          ),
        // En Neotokyo+, el letrero de todos los tubos, que se enciende. Entra
        // con el velo por el propio pintor, no con una Opacity: dentro de una
        // la luz se sumaría a su capa, no al velo, y al acabar el velo
        // daría un salto de brillo.
        if (_enNeotokyo)
          Positioned.fromRect(
            rect: cuadro,
            child: CustomPaint(
              size: cuadro.size,
              painter: PintorLetreroCeremonia(
                t,
                progresoDiaNotifier.value.total,
                _figura.value,
                alfa: v,
              ),
            ),
          ),
        // El título y el nombre, por encima del cuadro de la figura.
        Positioned(
          left: 24,
          right: 24,
          bottom: size.height - cuadro.top + 16,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Opacity(
                opacity: alfa(_tramoTitulo),
                child: Text(
                  peticion.titulo,
                  textAlign: TextAlign.center,
                  style: estiloTitulo,
                ),
              ),
              const SizedBox(height: 10),
              Opacity(
                opacity: alfa(_tramoNombre),
                child: Text(
                  _nombreFigura(l),
                  textAlign: TextAlign.center,
                  style: estiloNombre,
                ),
              ),
            ],
          ),
        ),
        // La despedida, por debajo, y con ella el botón de compartir.
        Positioned(
          left: 24,
          right: 24,
          top: cuadro.bottom + 16,
          child: Opacity(
            opacity: alfa(_tramoDespedida),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  peticion.despedida,
                  textAlign: TextAlign.center,
                  style: estiloDespedida,
                ),
                if (peticion.textoCompartir != null) ...[
                  const SizedBox(height: AppSpacing.md),
                  _botonCompartir(id, peticion.textoCompartir!),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// Oculta [child] al lector de pantalla mientras dura el cierre del día.
///
/// La app envuelve con él lo que queda debajo del velo: las páginas y la
/// barra de navegación. Sin él, con TalkBack se podría llegar a lo de
/// debajo y cambiar de pestaña a media ceremonia.
class OcultoAlLectorDuranteCierre extends StatelessWidget {
  final Widget child;

  const OcultoAlLectorDuranteCierre({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<_Peticion?>(
      valueListenable: _Cierre.peticion,
      builder: (context, peticion, child) =>
          ExcludeSemantics(excluding: peticion != null, child: child),
      child: child,
    );
  }
}

/// El mismo velo, para ponerlo encima de la barra de navegación, que va
/// fuera del `Stack` de la pantalla. Oscurece a la vez que la capa, y un
/// toque en él hace lo mismo que en la capa: así durante la ceremonia no se
/// cambia de pestaña.
///
/// La app lo pone encima de la barra, por ejemplo en un `Stack` con la
/// barra debajo y esto en un `Positioned.fill`.
class VeloBarraCierreDelDia extends StatelessWidget {
  const VeloBarraCierreDelDia({super.key});

  @override
  Widget build(BuildContext context) {
    // Escucha también la petición: al terminar, el velo ya está a 0 y no
    // avisaría, y sin petición esto no debe quedarse robando toques.
    return ListenableBuilder(
      listenable: Listenable.merge([_Cierre.velo, _Cierre.peticion]),
      builder: (context, _) {
        if (_Cierre.peticion.value == null) return const SizedBox.shrink();
        return ExcludeSemantics(
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => _Cierre.alTocar?.call(),
            child: ColoredBox(color: _colorVelo(_Cierre.velo.value)),
          ),
        );
      },
    );
  }
}

/// El letrero grande de la ceremonia en Neotokyo+: todos los tubos, que se
/// encienden uno a uno según [encendido] (de 0 a 1 sobre
/// [duracionEncendidoLetrero]), con el zumbido, y entran con el velo
/// ([alfa]). Público para los tests.
class PintorLetreroCeremonia extends CustomPainter {
  final TokensContextuales tokens;
  final int total;
  final double encendido;

  /// Lo que lleva el velo, de 0 a 1: el cristal y la luz entran con él.
  final double alfa;

  const PintorLetreroCeremonia(
    this.tokens,
    this.total,
    this.encendido, {
    this.alfa = 1,
  });

  /// Cuánto brilla el tubo [i], de 0 a 1.
  double luz(int i) => luzTuboEnEncendido(i, total, encendido) * alfa;

  @override
  void paint(Canvas canvas, Size size) {
    final letrero = letreroPara(total);
    if (letrero == null) return;
    // La capa, más grande que el cuadro: si no, el halo de los tubos de los
    // bordes se cortaría en recto.
    canvas.saveLayer(
      (Offset.zero & size).inflate(size.shortestSide * 0.2),
      Paint()..blendMode = BlendMode.plus,
    );
    pintarLetrero(
      canvas,
      Offset.zero & size,
      letrero,
      tokens,
      cristal: (_) => alfa,
      luz: luz,
      zumbido: zumbidoLetrero(total, encendido),
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant PintorLetreroCeremonia old) =>
      old.total != total ||
      old.encendido != encendido ||
      old.alfa != alfa ||
      old.tokens.primary != tokens.primary ||
      old.tokens.streak != tokens.streak ||
      old.tokens.points != tokens.points;
}
