import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'sesion_concentracion.dart';

/// El reloj que usa el motor. Lo implementa cada app; el core no lleva
/// código nativo.
///
/// [monotonicoMs] tiene que contar desde el arranque del móvil, seguir
/// contando con la CPU dormida y no saltar si el usuario cambia la hora. En
/// Android es `SystemClock.elapsedRealtime()`
/// (https://developer.android.com/reference/android/os/SystemClock#elapsedRealtime()):
/// «return the time since the system was booted, and include deep sleep.
/// This clock is guaranteed to be monotonic». Dart no lo expone, así que va
/// por un canal de la app. Un `Stopwatch` de Dart NO sirve: empieza de cero
/// con cada proceso, y una sesión recompuesta tras matar la app se daría por
/// perdida por reinicio.
///
/// [ahoraUtc] es la hora de pared. Solo se usa para el inicio de la sesión
/// (el día) y para reconocer un reinicio al recomponer.
abstract interface class FuenteReloj {
  Future<int> monotonicoMs();
  DateTime ahoraUtc();
}

/// Si la pantalla está encendida y desbloqueada. Lo implementa cada app.
///
/// En Android, `PowerManager.isInteractive()` y no
/// `KeyguardManager.isKeyguardLocked()`:
///
/// - https://developer.android.com/reference/android/os/PowerManager#isInteractive()
///   — falso cuando el móvil «is dozing or asleep» (pantalla apagada).
/// - https://developer.android.com/reference/android/app/KeyguardManager#isKeyguardLocked()
///   — cierto mientras se muestra la pantalla de bloqueo, aunque se quite
///   deslizando, y también si una llamada la tapa. Es lo que se quiere: con
///   el bloqueo delante el usuario no se ha ido a otra app.
///
/// Si la consulta falla, el motor lo trata como `false` (no ha salido): un
/// canal roto no debe hacer perder sesiones a nadie.
abstract interface class FuentePantalla {
  Future<bool> encendidaYDesbloqueada();
}

/// Las notificaciones locales de una sesión. Las implementa cada app (con
/// `flutter_local_notifications` u otro), porque el core no puede añadir esa
/// dependencia sin obligar a todas las apps a activar el desugaring de
/// Android. Sin implementación, [AvisosSesionNulos]: las reglas son las
/// mismas, solo que sin avisos.
///
/// Los textos pueden salir del core sin `BuildContext`:
/// `lookupNordayCoreLocalizations(IdiomaService.localeNotifier.value)` y
/// `sesionAvisoGraciaTitulo`, `sesionAvisoGraciaCuerpo(segundos)` (o, si
/// [SesionConcentracion.contaraSiNoVuelve],
/// `sesionAvisoGraciaCuerpoCuenta(segundos)`), `sesionAvisoFinTitulo` y
/// `sesionAvisoFinCuerpo`.
///
/// El permiso (`POST_NOTIFICATIONS`, Android 13+,
/// https://developer.android.com/develop/ui/views/notifications/notification-permission)
/// lo pide la app en contexto, con `NotificacionesService`, al empezar la
/// primera sesión. Sin permiso, los avisos no salen y nada más cambia.
///
/// Todas las llamadas deben ser idempotentes (un id fijo por tipo de aviso):
/// al recomponer, el motor vuelve a programar el fin.
abstract interface class AvisosSesion {
  /// Aviso inmediato: el usuario ha salido y le quedan [quedan] de gracia.
  /// `MotorSesion.sesion` ya es la que está en la gracia.
  /// Conviene que la notificación caduque sola a ese plazo (en Android,
  /// `setTimeoutAfter(quedan)` del `NotificationCompat.Builder`; en
  /// `flutter_local_notifications`, `timeoutAfter`): pasada la gracia ya no
  /// dice la verdad. Al salir, el motor también llama a [cancelarFin], y
  /// vuelve a [programarFin] si el usuario vuelve a tiempo.
  Future<void> avisarGracia(Duration quedan);

  /// Quita el aviso de gracia (ha vuelto, o la sesión ha terminado).
  Future<void> cancelarGracia();

  /// Programa el aviso de fin para [finUtc], sin alarma exacta: la
  /// programación inexacta basta y no pide permisos especiales.
  Future<void> programarFin(DateTime finUtc);

  /// Quita el aviso de fin, programado o ya mostrado.
  Future<void> cancelarFin();
}

/// Sin avisos.
class AvisosSesionNulos implements AvisosSesion {
  const AvisosSesionNulos();

  @override
  Future<void> avisarGracia(Duration quedan) async {}

  @override
  Future<void> cancelarGracia() async {}

  @override
  Future<void> programarFin(DateTime finUtc) async {}

  @override
  Future<void> cancelarFin() async {}
}

/// Lleva una [SesionConcentracion] con bloqueo suave en una app real: escucha
/// el ciclo de vida, consulta la pantalla, guarda cada transición, recompone
/// al reabrir y lanza los avisos.
///
/// Qué cuenta como salir (ver [AppLifecycleState],
/// https://api.flutter.dev/flutter/dart-ui/AppLifecycleState.html):
///
/// - `paused` («not currently visible to the user») con la pantalla
///   encendida y desbloqueada: otra app o el escritorio. Empieza la gracia.
/// - `paused` con la pantalla apagada o bloqueada: no es salir.
/// - `inactive` (cortinilla, diálogos del sistema, selector de apps, una
///   llamada entrante) y `hidden` (Flutter lo sintetiza en Android antes de
///   `paused`): no son salir.
/// - `detached` con la pantalla encendida y desbloqueada (una sola
///   consulta): salir, sin esperar.
///
/// Al llegar `paused` se consulta la pantalla y se repite la consulta a los
/// [esperaSegundaConsulta] (400 ms): sale solo si las DOS dicen encendida y
/// desbloqueada, para no confundir con una salida un `paused` que llega
/// mientras la pantalla se está apagando. La gracia se mide desde el
/// `paused`. Tras la primera consulta positiva queda guardada una marca
/// provisional, para que un proceso muerto en esos 400 ms cuente como salida
/// al recomponer. Si mientras tanto cambia el ciclo, la consulta se abandona.
///
/// Bloquear con la sesión delante, desbloquear y abrir otra app puede no
/// pasar nunca por `resumed`: la app sigue en `paused` y no llega ningún
/// evento. Para eso, mientras el ciclo esté en `paused` con la sesión
/// corriendo, se consulta la pantalla cada [intervaloVigilancia] (2 s), y la
/// app puede avisar del desbloqueo con [avisarDesbloqueo]. **Limitación:**
/// Android puede congelar o matar el proceso en segundo plano, y entonces ni
/// la vigilancia ni el aviso corren; sin un servicio en primer plano no hay
/// garantía completa. Lo que se escape se resuelve como mucho al volver: la
/// sesión sigue y se completa o se pierde por tiempo.
///
/// Android puede también destruir la actividad con la app detrás y dejar vivo
/// el proceso (su servicio en primer plano). Con ella se va el motor de
/// Flutter, y con él este, **salvo que la app lo conserve**
/// (`shouldDestroyEngineWithHost`); si lo conserva, llega `detached` y aquí
/// todo sigue: la vigilancia, la meta y los avisos.
///
/// `resumed` dentro de la gracia vuelve a corriendo; fuera, terminada si al
/// salir llevaba el mínimo hecho y perdida si no (D-155). El fin
/// por tiempo se detecta con un temporizador (cada segundo con la app
/// delante; con la app detrás, uno solo a la meta o al fin de la gracia) y,
/// si el proceso estaba dormido, en la primera vigilancia tras despertar o al
/// volver. Con el procesador dormido no corre nada de aquí: a la hora en punto
/// tiene que despertarlo la app, con una alarma suya.
///
/// Escucha con [AppLifecycleListener]
/// (https://api.flutter.dev/flutter/widgets/AppLifecycleListener-class.html),
/// que es un `WidgetsBindingObserver`
/// (https://api.flutter.dev/flutter/widgets/WidgetsBindingObserver-class.html)
/// con un callback por estado; se suelta en [dispose].
///
/// Una sola sesión a la vez. Una sesión acabada se queda guardada hasta que
/// la app la recoge y llama a [cerrar]: así no se pierde un resultado si el
/// proceso muere antes de enviarlo.
///
/// Uso típico:
///
/// ```dart
/// final motor = MotorSesion(reloj: miReloj, pantalla: miPantalla, avisos: misAvisos);
/// await motor.iniciar();                    // recompone si había una
/// await motor.empezar(duracionObjetivo: const Duration(minutes: 25));
/// motor.sesion.addListener(() { /* si es final: enviarla y motor.cerrar() */ });
/// ```
class MotorSesion {
  MotorSesion({
    required this.reloj,
    required this.pantalla,
    this.avisos = const AvisosSesionNulos(),
    this.esperaSegundaConsulta = const Duration(milliseconds: 400),
    this.intervaloVigilancia = const Duration(seconds: 2),
    this.clavePreferencias = 'sesion_concentracion_actual',
    this.binding,
  });

  final FuenteReloj reloj;
  final FuentePantalla pantalla;
  final AvisosSesion avisos;

  /// Cuánto se espera para repetir la consulta de pantalla tras `paused`.
  final Duration esperaSegundaConsulta;

  /// Cada cuánto se consulta la pantalla mientras la app está en `paused`
  /// con la sesión activa (ver la limitación en la clase).
  final Duration intervaloVigilancia;

  /// Dónde se guarda la sesión en `SharedPreferences`.
  final String clavePreferencias;

  /// El binding cuyo ciclo de vida se escucha. Por defecto,
  /// `WidgetsBinding.instance`.
  final WidgetsBinding? binding;

  /// Lo más que se espera a un aviso. Van dentro de la cola del motor: uno que
  /// no contestara dejaría la sesión sin acabar.
  static const Duration topeAviso = Duration(seconds: 3);

  final ValueNotifier<SesionConcentracion?> _sesion = ValueNotifier(null);
  final ValueNotifier<Duration> _restante = ValueNotifier(Duration.zero);
  final ValueNotifier<Duration> _transcurrido = ValueNotifier(Duration.zero);

  /// La sesión actual: activa, o acabada y aún sin [cerrar]. `null` si no
  /// hay ninguna.
  ValueListenable<SesionConcentracion?> get sesion => _sesion;

  /// Lo que falta para la meta. Se refresca cada segundo con la app delante.
  ValueListenable<Duration> get restante => _restante;

  /// Lo que lleva la sesión, sin pasar de la meta (en el cronómetro, del
  /// tope). Se refresca como [restante]: cada segundo con la app delante.
  ValueListenable<Duration> get transcurrido => _transcurrido;

  AppLifecycleListener? _oyente;
  AppLifecycleState? _ciclo;
  int _generacion = 0;
  Future<void> _cola = Future<void>.value();
  Timer? _tic;
  Timer? _vigia;
  int? _generacionComprobando;
  bool _iniciado = false;
  bool _desechado = false;

  /// Delante, para la cuenta atrás y los avisos: `resumed` e `inactive`
  /// (cortinilla, pantalla dividida, diálogo del sistema: la app se sigue
  /// viendo).
  bool get _enPrimerPlano =>
      _ciclo == null ||
      _ciclo == AppLifecycleState.resumed ||
      _ciclo == AppLifecycleState.inactive;

  /// Detrás del todo: `paused`, o `detached` con el proceso vivo (Android ha
  /// destruido la actividad y la app conserva el motor de Flutter mientras hay
  /// sesión). En los dos, la pantalla se vigila igual.
  bool get _detras =>
      _ciclo == AppLifecycleState.paused ||
      _ciclo == AppLifecycleState.detached;

  /// Engancha el ciclo de vida y recompone la sesión guardada, si la hay.
  /// Hay que llamarlo una vez, antes de [empezar].
  Future<SesionConcentracion?> iniciar() => _enCola(() async {
    if (_desechado) return null;
    if (_iniciado) return _sesion.value;
    _iniciado = true;
    final b = binding ?? WidgetsBinding.instance;
    _ciclo = b.lifecycleState;
    _oyente = AppLifecycleListener(binding: b, onStateChange: alCambiarCiclo);

    final guardada = await _leer();
    if (guardada == null) return null;
    final mono = await reloj.monotonicoMs();
    var s = guardada.recomponer(monoMs: mono, ahoraUtc: reloj.ahoraUtc());
    if (_enPrimerPlano) s = s.volver(mono);
    await _poner(s, anterior: guardada, mono: mono, recompuesta: true);
    _siSigueDetras();
    return s;
  });

  /// Empieza una sesión. Lanza [StateError] si no se ha llamado a
  /// [iniciar] o si ya hay una (activa, o acabada sin [cerrar]).
  Future<SesionConcentracion> empezar({
    required Duration duracionObjetivo,
    ReglasSesion reglas = const ReglasSesion(),
    Map<String, Object?>? datosApp,
  }) => _empezarPreparada(
    () => SesionConcentracion.preparar(
      duracionObjetivo: duracionObjetivo,
      reglas: reglas,
      datosApp: datosApp,
    ),
  );

  /// Empieza una sesión en modo cronómetro (T-271): cuenta hacia arriba desde
  /// cero hasta que se termina, con el tope de
  /// [SesionConcentracion.topeCronometro]. Lo demás, como [empezar].
  Future<SesionConcentracion> empezarCronometro({
    ReglasSesion reglas = const ReglasSesion(),
    Map<String, Object?>? datosApp,
  }) => _empezarPreparada(
    () => SesionConcentracion.prepararCronometro(
      reglas: reglas,
      datosApp: datosApp,
    ),
  );

  Future<SesionConcentracion> _empezarPreparada(
    SesionConcentracion Function() preparar,
  ) => _enCola(() async {
    if (!_iniciado) {
      throw StateError('MotorSesion.iniciar() antes de empezar');
    }
    if (_sesion.value != null) {
      throw StateError('Ya hay una sesión: ciérrala antes de empezar otra');
    }
    final preparada = preparar();
    final mono = await reloj.monotonicoMs();
    final s = preparada.empezar(monoMs: mono, ahoraUtc: reloj.ahoraUtc());
    await _poner(s, anterior: preparada, mono: mono);
    _siSigueDetras();
    return s;
  });

  /// Si la app ya está en `paused` cuando termina [iniciar] o [empezar] (el
  /// `paused` llegó antes de que hubiera sesión que vigilar), hace ahora la
  /// comprobación de salida. Fuera de la cola: se llama desde dentro.
  void _siSigueDetras() {
    if (_detras && _sesion.value?.estado == EstadoSesion.corriendo) {
      unawaited(_comprobarSalida(_generacion));
    }
  }

  /// Terminar antes: terminada si llega al mínimo, descartada si no.
  Future<SesionConcentracion?> terminar() => _aplicar((s, m) => s.terminar(m));

  /// Rendirse: perdida.
  Future<SesionConcentracion?> rendirse() => _aplicar((s, m) => s.rendirse(m));

  /// Alarga la sesión en curso en [extra]: la misma sesión, con el objetivo
  /// más grande. Guarda, notifica [sesion], pone al día [restante] y mueve el
  /// aviso de fin (en la gracia, el fin no se programa hasta que vuelva).
  ///
  /// Devuelve la sesión nueva, o `null` si no hay sesión activa que alargar,
  /// sin lanzar: sin sesión, o si la meta ya llegó (primero se aplica el
  /// tiempo, y gana completar) o la gracia venció. Lanza [ArgumentError] si
  /// [extra] no es positiva o si el objetivo pasaría de [maximo].
  /// Con un cronómetro, [StateError]: no se alarga.
  Future<SesionConcentracion?> alargar(
    Duration extra, {
    Duration maximo = const Duration(minutes: 120),
  }) => _enCola(() async {
    final s = _sesion.value;
    if (s == null || _desechado || !s.estado.activa) return null;
    final mono = await reloj.monotonicoMs();
    final al = s.actualizar(mono);
    if (!al.estado.activa) {
      await _poner(al, anterior: s, mono: mono);
      return null;
    }
    final nueva = al.alargar(extra, maximo: maximo);
    await _poner(nueva, anterior: s, mono: mono);
    await _seguro(avisos.cancelarFin);
    if (nueva.estado == EstadoSesion.corriendo) {
      final fin = reloj.ahoraUtc().add(nueva.restante(mono));
      await _seguro(() => avisos.programarFin(fin));
    }
    return nueva;
  });

  /// Deja salir de la app durante [margen], desde ahora, sin que la sesión se
  /// acabe: para algo que la app misma manda a hacer fuera. El aviso de la
  /// gracia dice lo que queda. Si estando fuera se bloquea el móvil, la sesión
  /// sigue; si no se vuelve ni se bloquea, se acaba como cualquier salida.
  /// `false` si no hay una sesión corriendo.
  Future<bool> darMargen(Duration margen) async {
    final s = await _aplicar((s, m) => s.actualizar(m).darMargen(m, margen));
    return s?.estado == EstadoSesion.corriendo;
  }

  /// Mira ahora lo que toque: si ha llegado la meta o el final de la gracia y,
  /// con la app detrás, la pantalla. Para una alarma de la app que despierta el
  /// móvil. Antes de hora no cambia nada.
  Future<void> comprobar() => _vigilar();

  /// Olvida la sesión acabada, cuando la app ya la ha recogido. Lanza
  /// [StateError] si sigue activa: una sesión en curso se termina o se
  /// rinde, no se borra.
  Future<void> cerrar() => _enCola(() async {
    final s = _sesion.value;
    if (s == null || _desechado) return;
    if (s.estado.activa) {
      throw StateError('La sesión sigue activa: termínala o ríndete');
    }
    _sesion.value = null;
    _reprogramar(0);
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(clavePreferencias);
    } catch (e) {
      debugPrint('MotorSesion: no se pudo borrar la sesión guardada: $e');
    }
  });

  /// El usuario acaba de desbloquear el móvil. La app lo llama desde un
  /// receptor nativo de `Intent.ACTION_USER_PRESENT`
  /// (https://developer.android.com/reference/android/content/Intent#ACTION_USER_PRESENT),
  /// para el caso de bloquear con la sesión delante, desbloquear y abrir
  /// otra app sin que la nuestra llegue a `resumed`. Si el ciclo sigue en
  /// `paused` (o `detached`), hace la misma doble consulta que un `paused`; si no, nada.
  Future<void> avisarDesbloqueo() {
    if (!_detras) return Future<void>.value();
    return _comprobarSalida(_generacion);
  }

  /// Suelta el ciclo de vida y los temporizadores. Llamarlo dos veces no
  /// hace nada.
  void dispose() {
    if (_desechado) return;
    _desechado = true;
    _tic?.cancel();
    _vigia?.cancel();
    _oyente?.dispose();
    _sesion.dispose();
    _restante.dispose();
    _transcurrido.dispose();
  }

  /// Lo que hace el motor con cada cambio del ciclo de vida. Lo llama el
  /// [AppLifecycleListener]; público solo para probarlo.
  @visibleForTesting
  Future<void> alCambiarCiclo(AppLifecycleState estado) {
    _ciclo = estado;
    final generacion = ++_generacion;
    switch (estado) {
      case AppLifecycleState.paused:
        return _alPausar(generacion);
      case AppLifecycleState.resumed:
        return _aplicar((s, m) => s.volver(m)).then((_) {});
      case AppLifecycleState.detached:
        return _alSoltar();
      case AppLifecycleState.inactive:
      case AppLifecycleState.hidden:
        return Future<void>.value();
    }
  }

  Future<void> _alPausar(int generacion) async {
    // El temporizador pasa al de segundo plano.
    await _enCola(() async => _reprogramar(await reloj.monotonicoMs()));
    await _comprobarSalida(generacion);
  }

  /// La doble consulta de pantalla. Si la primera dice encendida y
  /// desbloqueada, guarda ya una marca provisional (por si el proceso muere
  /// en los 400 ms); la segunda confirma la salida o quita la marca. Todo se
  /// abandona si el ciclo de vida cambia mientras tanto: quien llegue
  /// (`resumed`, `detached` u otro `paused`) se hace cargo de la marca.
  Future<void> _comprobarSalida(int generacion) async {
    // Una sola doble consulta a la vez por generación: el `paused`, la
    // vigilancia y el desbloqueo pueden coincidir.
    if (_generacionComprobando == generacion) return;
    _generacionComprobando = generacion;
    try {
      await _dobleConsulta(generacion);
    } finally {
      if (_generacionComprobando == generacion) _generacionComprobando = null;
    }
  }

  Future<void> _dobleConsulta(int generacion) async {
    if (_sesion.value?.estado != EstadoSesion.corriendo) return;
    final mono = await reloj.monotonicoMs();
    bool sigue() => generacion == _generacion && !_desechado;

    if (!await _consultarPantalla() || !sigue()) return;
    await _enCola(() async {
      final s = _sesion.value;
      if (s == null || !sigue()) return;
      await _poner(s.marcarSalidaPendiente(mono), anterior: s, mono: mono);
    });

    await Future<void>.delayed(esperaSegundaConsulta);
    if (!sigue()) return;
    final segunda = await _consultarPantalla();
    // La generación se mira dentro de la cola, justo antes de aplicar: un
    // `resumed` que llegue entre la consulta y este paso ya habrá encolado su
    // `volver` delante.
    await _enCola(() async {
      final s = _sesion.value;
      if (s == null || !sigue()) return;
      final nueva = segunda ? s.salir(mono) : s.quitarSalidaPendiente();
      await _poner(nueva, anterior: s, mono: await reloj.monotonicoMs());
    });
  }

  /// `detached`: la actividad se destruye (atrás en la raíz, o quitada desde
  /// Recientes cuando el sistema llega a avisar). No da tiempo a esperar la
  /// segunda consulta: con una sola que diga encendida y desbloqueada, sale,
  /// desde la marca provisional si la había.
  Future<void> _alSoltar() => _enCola(() async {
    final s = _sesion.value;
    if (s == null || s.estado != EstadoSesion.corriendo || _desechado) return;
    final mono = await reloj.monotonicoMs();
    final nueva = await _consultarPantalla()
        ? s.salir(s.salidaPendienteMonoMs ?? mono)
        : s.quitarSalidaPendiente();
    await _poner(nueva, anterior: s, mono: mono);
  });

  Future<bool> _consultarPantalla() async {
    try {
      return await pantalla.encendidaYDesbloqueada();
    } catch (e) {
      debugPrint('MotorSesion: no se pudo consultar la pantalla: $e');
      return false;
    }
  }

  Future<SesionConcentracion?> _aplicar(
    SesionConcentracion Function(SesionConcentracion s, int monoMs) paso,
  ) => _enCola(() async {
    final s = _sesion.value;
    if (s == null) return null;
    final mono = await reloj.monotonicoMs();
    final nueva = s.estado.activa ? paso(s, mono) : s;
    await _poner(nueva, anterior: s, mono: mono);
    return nueva;
  });

  Future<void> _tictac() => _aplicar((s, m) => s.actualizar(m));

  /// Cada [intervaloVigilancia] con la app detrás. Además de la pantalla, mira
  /// si ya ha llegado la meta o el final de la gracia: los temporizadores de
  /// Dart no cuentan lo que el procesador ha dormido, así que el de la meta
  /// llega tarde justo eso, y este, en cuanto el móvil despierta.
  Future<void> _vigilar() async {
    final s = _sesion.value;
    if (s == null || !s.estado.activa || _desechado) return;
    // Fuera con margen y con el móvil bloqueado: no se ha ido a otra cosa.
    // Antes que la hora: si dormía, el margen puede haber pasado de largo.
    if (_detras &&
        s.estado == EstadoSesion.enGracia &&
        s.margenHastaMonoMs != null &&
        !await _consultarPantalla()) {
      await _aplicar((s, m) => s.bloquearFuera(m));
      return;
    }
    try {
      final mono = await reloj.monotonicoMs();
      if (!s.actualizar(mono).estado.activa) {
        await _tictac();
        return;
      }
    } catch (e) {
      debugPrint('MotorSesion: no se pudo mirar la hora: $e');
    }
    await _comprobarSalida(_generacion);
  }

  /// Pone [nueva], la guarda si ha cambiado, lanza los avisos y reprograma
  /// el temporizador.
  Future<void> _poner(
    SesionConcentracion nueva, {
    required SesionConcentracion anterior,
    required int mono,
    bool recompuesta = false,
  }) async {
    if (_desechado) return;
    final cambia = nueva != anterior || recompuesta;
    _sesion.value = nueva;
    if (cambia) {
      await _guardar(nueva);
      await _avisar(anterior, nueva, mono, recompuesta: recompuesta);
    }
    _reprogramar(mono);
  }

  Future<void> _avisar(
    SesionConcentracion anterior,
    SesionConcentracion nueva,
    int mono, {
    required bool recompuesta,
  }) async {
    final a = anterior.estado;
    final n = nueva.estado;
    final programar = reloj.ahoraUtc().add(nueva.restante(mono));
    if (a != EstadoSesion.enGracia && n == EstadoSesion.enGracia) {
      // Fuera de la app: el aviso de gracia, y fuera el de fin, que solo
      // vuelve si vuelve el usuario.
      await _seguro(
        () => avisos.avisarGracia(
          Duration(milliseconds: math.max(0, nueva.finGraciaMonoMs! - mono)),
        ),
      );
      await _seguro(avisos.cancelarFin);
    }
    if (a == EstadoSesion.enGracia && n != EstadoSesion.enGracia) {
      await _seguro(avisos.cancelarGracia);
    }
    final empieza = a == EstadoSesion.preparada && n == EstadoSesion.corriendo;
    final vuelve = a == EstadoSesion.enGracia && n == EstadoSesion.corriendo;
    if (empieza || vuelve || (recompuesta && n == EstadoSesion.corriendo)) {
      await _seguro(() => avisos.programarFin(programar));
    }
    if (n.esFinal && !a.esFinal) {
      final completadaDetras = n == EstadoSesion.completada && !_enPrimerPlano;
      if (completadaDetras && a == EstadoSesion.enGracia) {
        // La meta llegó dentro de la gracia, con la app detrás: el aviso de
        // fin se había quitado al salir, así que se pone ahora.
        await _seguro(() => avisos.programarFin(reloj.ahoraUtc()));
      } else if (!completadaDetras) {
        // Completada con la app detrás (pantalla apagada): el aviso de fin
        // programado es justo el que tiene que salir. En cualquier otro
        // final, fuera.
        await _seguro(avisos.cancelarFin);
      }
    }
  }

  Future<void> _seguro(Future<void> Function() aviso) async {
    try {
      await aviso().timeout(topeAviso);
    } catch (e) {
      debugPrint('MotorSesion: aviso fallido: $e');
    }
  }

  void _reprogramar(int mono) {
    _tic?.cancel();
    _tic = null;
    final s = _sesion.value;
    final vigilar = !_desechado && _detras && (s?.estado.activa ?? false);
    if (!vigilar) {
      _vigia?.cancel();
      _vigia = null;
    } else {
      _vigia ??= Timer.periodic(
        intervaloVigilancia,
        (_) => unawaited(_vigilar()),
      );
    }
    if (_desechado) return;
    _restante.value = s == null ? Duration.zero : s.restante(mono);
    _transcurrido.value = s == null ? Duration.zero : s.transcurrido(mono);
    if (s == null || !s.estado.activa) return;
    if (_enPrimerPlano) {
      _tic = Timer(const Duration(seconds: 1), _tictac);
      return;
    }
    // Con la app detrás, un solo despertar: la meta o el fin de la gracia, lo
    // que llegue antes (+1 ms: la gracia vence pasado su borde, no en él).
    var objetivo = s.metaMonoMs!;
    final finGracia = s.finGraciaMonoMs;
    if (finGracia != null && finGracia + 1 < objetivo) objetivo = finGracia + 1;
    _tic = Timer(
      Duration(milliseconds: math.max(0, objetivo - mono)),
      _vigilar,
    );
  }

  /// La sesión guardada. Lo ilegible se borra, salvo lo escrito por una
  /// versión más nueva del formato (la app se ha vuelto atrás de versión):
  /// eso se deja donde está, por si vuelve a subir, aunque una sesión nueva
  /// lo sustituirá.
  Future<SesionConcentracion?> _leer() async {
    SharedPreferences prefs;
    try {
      prefs = await SharedPreferences.getInstance();
    } catch (e) {
      debugPrint('MotorSesion: no se pudo leer la sesión guardada: $e');
      return null;
    }
    final crudo = prefs.getString(clavePreferencias);
    if (crudo == null) return null;
    Object? json;
    try {
      json = jsonDecode(crudo);
    } catch (_) {
      json = null;
    }
    final mapa = json is Map ? json.cast<String, Object?>() : null;
    final s = mapa == null ? null : SesionConcentracion.fromJson(mapa);
    if (s != null) return s;
    final version = mapa?['version'];
    if (version is int && version > SesionConcentracion.versionFormato) {
      debugPrint('MotorSesion: sesión guardada con un formato más nuevo');
      return null;
    }
    debugPrint('MotorSesion: sesión guardada ilegible, se borra');
    try {
      await prefs.remove(clavePreferencias);
    } catch (e) {
      debugPrint('MotorSesion: no se pudo borrar la sesión ilegible: $e');
    }
    return null;
  }

  Future<void> _guardar(SesionConcentracion s) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(clavePreferencias, jsonEncode(s.toJson()));
    } catch (e) {
      debugPrint('MotorSesion: no se pudo guardar la sesión: $e');
    }
  }

  Future<T> _enCola<T>(Future<T> Function() op) {
    final r = _cola.then((_) => op());
    _cola = r.then<void>((_) {}, onError: (_) {});
    return r;
  }
}
