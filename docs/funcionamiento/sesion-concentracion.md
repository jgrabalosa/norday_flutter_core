# La sesión de concentración con bloqueo suave

Movido del `CLAUDE.md` (punto de extensión 12). Código:
`services/sesion_concentracion.dart`, `services/motor_sesion.dart` y
`widgets/aro_cuenta_atras.dart`.

12. **La sesión con bloqueo suave** (`services/sesion_concentracion.dart`,
   `services/motor_sesion.dart`, `widgets/aro_cuenta_atras.dart`). El core
   lleva la lógica; la app pone lo que es de plataforma o de dominio:
   - `FuenteReloj` (`Future<int> monotonicoMs()`, `DateTime ahoraUtc()`):
     el monótono es `SystemClock.elapsedRealtime` por un canal nativo de la
     app. Un `Stopwatch` de Dart no sirve: muere con el proceso.
   - `FuentePantalla` (`Future<bool> encendidaYDesbloqueada()`):
     `PowerManager.isInteractive && !KeyguardManager.isKeyguardLocked`.
   - `AvisosSesion` (`avisarGracia`, `cancelarGracia`, `programarFin`,
     `cancelarFin`), idempotentes y sin alarmas exactas. Al salir: aviso de
     gracia (la app lo hace caducar a `quedan`, `timeoutAfter`) y fuera el
     de fin; al volver a tiempo, fuera el de gracia y otra vez el de fin.
     Sin implementación, `AvisosSesionNulos`.

   **Decisión (15-nov-2026): los avisos de la sesión van por `AvisosSesion`,
   que implementa cada app, y no por `NotificacionesService` ni por una
   dependencia del core.** `NotificacionesService` es el permiso y el token
   de push del backend, no notificaciones locales. Y
   `flutter_local_notifications` obliga a activar el desugaring en el Gradle
   de la app aunque no se programe nada («even if they don't use scheduled
   notifications», README de la 23.0.2): en el core rompería el build
   Android de Norday Habits, que no lo tiene. El permiso
   `POST_NOTIFICATIONS` sí se pide con `NotificacionesService`.
   - `datosApp` (`Map` serializable): lo que la app quiera guardar con la
     sesión (a qué va dedicada). El core no lo mira.

   Reglas: gracia de 10 s y mínimo de 10 min (`ReglasSesion`, con los bordes
   dentro); terminar antes del mínimo da `descartada` (no se envía);
   rendirse o volver tarde, `perdida`; minutos = enteros hacia abajo y solo
   si cuenta. Sale de la app solo un `paused` con dos consultas de pantalla
   (al llegar y a los 400 ms) que digan encendida y desbloqueada; `inactive`
   y `hidden` nunca. Tras la primera consulta positiva se guarda una marca
   provisional (`salidaPendienteMonoMs`): si el proceso muere antes de la
   segunda, al recomponer cuenta como salida desde la marca. `detached` con
   la pantalla encendida sale sin esperar a la segunda consulta.
   Bloquear, desbloquear y abrir otra app puede no pasar por `resumed`: en
   `paused` con la sesión corriendo se consulta la pantalla cada 2 s, y la
   app llama a `MotorSesion.avisarDesbloqueo()` desde un receptor nativo de
   `ACTION_USER_PRESENT`. **Limitación:** Android puede congelar o matar la
   app en segundo plano y entonces nada de eso corre; sin servicio en primer
   plano no hay garantía completa. La meta alcanzada dentro de la gracia da `completada`.
   Reinicio del móvil (monótono por debajo del inicio, o el instante de
   arranque desplazado más de 5 min, que también salta con un cambio manual
   de hora con el proceso muerto) → `perdida`. `inactive` cuenta como
   delante para la cuenta atrás. `SesionConcentracion.versionFormato` es la
   1: para cambiar el formato se sube y se añade la migración en `_migrar`,
   sin descartar sesiones acabadas sin enviar. Cada transición se guarda
   en `SharedPreferences` (`sesion_concentracion_actual`); una sesión
   acabada se queda guardada hasta que la app la recoge y llama a
   `MotorSesion.cerrar()`. Una sola sesión a la vez. El aviso fijo de la
   pantalla de la sesión es `sesionAvisoSalir(segundos)` («Si sales más de 10
   segundos, pierdes la sesión»): la app le pasa
   `sesion.reglas.gracia.inSeconds`, para que el texto diga siempre la gracia
   de verdad (T-270).

   **Alargar la sesión** (T-218a). La duración se fija al empezar, pero la app
   puede alargar la misma sesión (el «+5 min» de Focus; el core no sabe de eso):
   - `SesionConcentracion.alargar(extra, {required maximo})`: otra sesión con
     `duracionObjetivo + extra`; todo lo demás igual (clave, inicio, gracia).
     Solo `corriendo` o `enGracia` (si no, `StateError`); `extra` no positiva
     o un objetivo que pase de `maximo` → `ArgumentError`. No mira el reloj.
     Se guarda con el objetivo nuevo (`objetivoMs`), así que al recomponer
     tras reiniciar la app sigue alargada; el formato no cambia.
   - `MotorSesion.alargar(extra, {maximo = 120 min})`, en la cola como las
     demás. Primero aplica el tiempo (`actualizar`): si la meta acababa de
     llegar (o la gracia venció), esa sesión se completa o se pierde y
     devuelve `null`; gana completar. Sin sesión, o ya final, `null` sin
     lanzar. Si alarga: guarda, notifica `sesion`, `restante` al momento, y
     `cancelarFin` + `programarFin(fin nuevo)`; en la gracia solo
     `cancelarFin` (el fin se programa al volver, como siempre). El tope de
     120 min es el del backend (de 10 a 120, de 5 en 5); lo que sea múltiplo
     de 5 lo decide la app.
   - `AroCuentaAtras`: si cambia `total`, el aro recorre con
     `AppMovimiento.medio` (`AnilloIdentidad.duracion`); con «reducir
     movimiento», salta.

   **El cronómetro** (T-271). Una sesión que cuenta hacia arriba desde cero
   hasta que el usuario la termina. La pantalla es de la app; el aro,
   `AroCuentaAtras.haciaArriba` (T-279, abajo).
   - `ModoSesion` (`cuentaAtras`, la de siempre, y `cronometro`) y
     `SesionConcentracion.modo`. `SesionConcentracion.prepararCronometro({reglas,
     datosApp, clave})` prepara una con `duracionObjetivo` =
     `SesionConcentracion.topeCronometro` (120 min, el máximo del backend):
     el tope es la meta de siempre, así que llegar a él la da por
     `completada`, sola, como una que acaba a su hora (con su aviso de fin a
     los 120 min). Terminar antes: `terminada` con el mínimo (10 min) y
     `descartada` sin él, como siempre. La gracia, la pantalla apagada, la
     marca provisional y la recomposición, igual que en una de cuenta atrás.
   - No se alarga: `SesionConcentracion.alargar` y `MotorSesion.alargar`
     lanzan `StateError`.
   - `MotorSesion.empezarCronometro({reglas, datosApp})` y
     `MotorSesion.transcurrido` (lo que lleva, sin pasar de la meta: en el
     cronómetro, del tope), que se refresca como `restante`, cada segundo
     con la app delante. `transcurrido` vale también para la cuenta atrás.
   - Se guarda con `modo` en el JSON; una sesión guardada sin `modo` (las de
     antes) es `cuentaAtras`. El formato sigue en la versión 1.
   - **El aro hacia arriba** (T-279): `AroCuentaAtras.haciaArriba(transcurrido:
     …, marca: …)`, con `MotorSesion.transcurrido`. La cifra, `mm:ss` con los
     segundos enteros y, desde la hora, `h:mm:ss` (`1:05:12`); el aro, una
     vuelta entera por hora (`AroCuentaAtras.vuelta`) que al pasarla vuelve a
     empezar de golpe, sin recorrerla hacia atrás (a la hora justa y a las dos,
     entero); un punto en `points` en `marca` (por defecto el minuto 10; la app
     le pasa `reglas.minimoParaContar`), en el centro del trazo
     (`AnilloIdentidad.grosorTrazo`) y solo en la primera vuelta; TalkBack,
     «Llevas N minutos» (`aroHaciaArribaEtiqueta`). Con «reducir movimiento»,
     salta como el de la cuenta atrás. Si la cifra no cabe con la letra grande,
     se encoge (`FittedBox`). El constructor de siempre no cambia.
