# Changelog

Las versiones anteriores a la 0.55.0 no tienen entrada aquí: su historia
está en `git log`.

## Sin publicar

### Arreglado

- **Los logros de un mismo hábito dicen días, no veces:** «Completa un mismo hábito 7 días» (es, en y pt). El servidor cuenta días hechos, y con un hábito de varias veces al día no es lo mismo; su serie ya se llamaba «Días con un mismo hábito».
- **La ayuda de la tienda dice «identidades»,** como el resto de la app, y no «temas».

### Cambiado

- **Los textos, con una sola forma de decir cada cosa** (D-170): los errores, «No se ha podido…»; «correo» y nunca «email» (en castellano); «Nori» en vez de «tu mascota» (es, en y pt); y la última confirmación de borrar la cuenta, «¿Seguro que quieres borrarla?». Los nombres de las claves no cambian.

## 0.78.0 — 30-dic-2026

### Cambiado

- **La constelación de Profundidad tiene su sitio en la lista de Hoy** (D-166), como el letrero y el ramo: `ConstelacionDelDia(alto:)`, que monta la app. Fuera `CapaProgresoIdentidad` y su capa por encima de la pantalla. En la ceremonia del cierre, las estrellas entran una a una en grande (`duracionConstelacionCierre`) y los textos esperan a que estén todas, como en las otras dos identidades. Solo la usa Norday Habits.

### Arreglado

- **Un error al guardar en una hoja se ve en la hoja** (T-396): el nombre, el correo y la contraseña del Perfil, y comprar o ponerse algo en la ficha de la Tienda. Salía en un aviso de la pantalla de debajo, tapado por la propia hoja: con la contraseña mal parecía que no pasaba nada. La pieza es `AvisoError`; si la hoja ya se ha cerrado, el aviso de siempre.

## 0.77.0 — 29-dic-2026

### Cambiado

- **Salir más de 10 s con 10 minutos hechos ya no pierde la sesión** (D-155): `SesionConcentracion` acaba `terminada`, con el fin en la salida, y `acabadaAlSalir` lo dice. Con menos de 10, `perdida`, como antes. Solo se nota en Norday Focus, la única que usa la sesión del core.
- **El aviso fijo de la sesión** (`sesionAvisoSalir`) dice que la sesión se acaba, no que se pierde (es, en y pt).
- **Elegir la primera identidad entra directo** (D-157): su logro se da igual, pero sin la ventana de celebración. La identidad elegida se guarda ya en el móvil (`Equipamiento.recordarElegida`).
- **«¿Cómo nos conociste?», con «Saltar» siempre a la vista**, fuera de lo que se desliza (D-157).
- **Un logro suelto sale con Nori** (`NoriLogro`) y no con un trofeo, en «Conseguido» y en su celebración (D-157). Los de una serie siguen con su medalla.
- **Una contraseña nueva pide 8 caracteres** (antes 6): crear la cuenta, «Guarda a Nori», cambiarla y recuperarla, con la ayuda bajo el campo (D-157). Entrar con una más corta de antes sigue valiendo. El texto es `perfilMinimo8`; `perfilMinimo6` ya no existe.
- **Dulce se lee en letra redonda** (D-158): los párrafos, los datos y las etiquetas van en Quicksand; en Caveat quedan los nombres y los botones. `IdentidadPaleta` y `FuentesIdentidad` cambian `escalaLectura` y `nombresEnLectura` por `pesoLectura`, `fontNombres` (`nombres`) y `escalaNombres`, y `tamanoLectura()` por `tamanoNombres()`.
- **El cielo de Profundidad, sin estrellas grandes en las pantallas de nivel 2** ni donde se use `FondoIdentidad.conTexto()` (D-158).
- **`MiniMascota` ya no flota** (D-158): es una Nori de 56 que va en una fila de la app, con `alTocar`. Fuera `areaSize` y `margenDerecho`, y fuera `BurbujaFlotante`, que solo usaba ella.
- **`FilaCuenta` con un interruptor** da a su nombre todo el sitio que queda: «Recordatorio diario» salía cortado en un móvil de 360.
- **La muestra de una identidad**: sin la pastilla de monedas, y una pestaña de nombre largo se encoge en vez de cortarse (D-157).
- **Una cuenta borrada se cierra en todas las apps** (28-dic): el backend contesta 401 a sus sesiones y cada app hace lo de siempre con una caducada. Mientras se borra desde esta, un 401 de otra petición ya no saca «Tu sesión ha caducado»; si ya se había borrado desde otra, la sesión se cierra en vez de dar error.
- **Al cambiar la contraseña, este móvil vuelve a apuntarse para los avisos:** el backend quita los de los móviles que se quedan fuera.
- **La sesión de concentración se vigila también con la actividad destruida** (`detached`, si la app conserva el motor de Flutter), y un aviso que no contesta en 3 s ya no la deja sin acabar (`MotorSesion.topeAviso`). Solo se nota en Norday Focus.
- **Con el móvil dormido más allá de la meta, la sesión acaba en cuanto despierta** (2 s como mucho), sin esperar a volver a la app: los temporizadores de Dart no cuentan lo que duerme el procesador.
- **Los apartados de «Cómo funciona» van en su tarjeta también en Profundidad** (`ApartadoDesplegable`, con `elegible`): salían sueltos sobre el cielo. En Neotokyo+ y en Dulce, igual.

### Arreglado

- **Neotokyo+: las líneas de neón de las azoteas ya no tachan el texto.** Con texto encima (`FondoIdentidad.conTexto()` y `FondoIdentidad.habitacion()`) la ciudad va sin ellas; la abierta (`FondoIdentidad()`) las conserva. Es `FondoCiudad.conCantos`.
- **Los nombres de Ajustes y del Perfil salen enteros con la letra grande** (`FilaCuenta`): pasan de línea en vez de acabar en «…». Con la letra por encima de 1,3, un valor que no cabe a su lado va debajo; un interruptor, solo si a su lado se partiría una palabra. Con la letra de siempre no cambia nada, salvo un nombre muy largo, que ya no se corta.
- **El error del cuarto de Nori se desplaza si no cabe** (`ErrorCuarto`): se desbordaba en un móvil pequeño con la letra al doble.

### Añadido

- **`MotorSesion.darMargen(Duration)`**: salir de la app con permiso durante un rato sin que la sesión se acabe, para algo que la app misma manda a hacer fuera («Mi música» de Norday Focus). Si estando fuera se bloquea el móvil, la sesión sigue. Y `MotorSesion.comprobar()`, para la alarma de la app que despierta el móvil.
- `estiloDato(context)`: la letra de un dato (una cuenta, unos minutos, un saldo), para que en Dulce no salga con la manuscrita de los botones (D-158).
- `barraNavegacionIdentidad`: el tema de la barra de abajo, con la pestaña elegida en una pastilla, el mismo en las tres apps (D-158).
- `FondoIdentidad.conTexto()`: el fondo de las pestañas y las pantallas que se leen (D-158).
- `SesionConcentracion.contaraSiNoVuelve`, para saber en la gracia si lo hecho cuenta, y su texto del aviso, `sesionAvisoGraciaCuerpoCuenta` (es, en y pt).
- **Arrancar sin esperar a la red** (D-157), para el splash de cada app. Nada cambia hasta que la app los llame:
  - `VersionMinimaService.hayQueActualizarAlArrancar()` decide con la última versión mínima guardada en el móvil y pregunta por detrás; solo espera si esa ya no llega.
  - `Equipamiento.cargarAlArrancar(usuarioId)` pone la identidad, las prendas y la casa guardadas y pide el inventario por detrás; sin copia, espera 5 s como mucho.
- `ComoNosConociste.preguntarDesdeElSegundoDia(context)`: la pregunta, pero nunca el primer día (D-157).
- `TextosApp.muestraIdentidad`: lo que enseña la muestra de una identidad lo pone cada app, con `MaquetaPreviewIdentidad.decoracionTarjeta` para sus tarjetas (D-157). Sin registrar, «Hoy» con dos hábitos.

## 0.76.0 — 25-dic-2026

### Añadido

- **Cambiar el correo pide la contraseña actual**, en la misma hoja, y la manda al backend (`ApiServiceCore.actualizarUsuario(…, contrasena:)`). Uno anterior la ignora.
- **Apariencia, para quien aún no tiene ninguna identidad**, las enseña todas, y tocar una es su elección gratuita. Antes salía vacía; se nota en Norday Conocimiento, que la ofrece a partir del segundo día.
- **Nombre para TalkBack** en el ojo de las contraseñas y en las estrellas de «¿Cómo te ha ido?».

### Cambiado

- **Cambiar la contraseña no te echa.** El backend nuevo (V55) cierra todas las sesiones de la cuenta y contesta con una; `ApiServiceCore.cambiarContrasena` la guarda. Con uno anterior, nada cambia.

## 0.75.0 — 23-dic-2026

### Añadido

- **Logros se puede abrir en un logro**: `LogrosScreen(irA: codigo)` baja hasta él, despliega «Antes» si estaba plegado y lo resalta un momento (con «reducir movimiento», sin parpadeo; TalkBack lo lee). Si no está conseguido, va a la fila de su serie o a «Por conseguir». Sin `irA`, la pantalla es la de siempre.
- **«Ver mis logros» puede llevar al logro que se celebra**: `CelebracionService.alVerLogro`, con su código. Si la app lo pone, manda sobre `alVerLogros`; si no, nada cambia.
- **Series con el nombre que manda el servidor** (`ProgresoSerie.nombre`): una serie que el core no conoce sale en «Tus series» si trae nombre. Las que ya conocía siguen con su texto traducido.

### Cambiado

- **Un logro que es medalla de una serie sale con su medalla** (bronce, plata, oro o diamante) y no con el trofeo, en «Conseguido» y en su celebración. Los sueltos siguen con el trofeo. Se nota en Habits y en Focus al subir de core.
- **Dos series de Norday Conocimiento cambian de nombre**: «Píldoras hechas» es «Píldoras leídas» y «Rutas completas», «Colecciones completas» (es, en y pt).

## 0.74.0 — 22-dic-2026

### Añadido

- **Logros de Norday Conocimiento**: «Tus series» sabe nombrar sus seis series (`CONO_MEMORIA`, `CONO_ACIERTOS`, `CONO_RACHA`, `CONO_DIAS`, `CONO_PILDORAS` y `CONO_RUTAS`) y la categoría «Memoria» tiene texto e icono (`LucideIcons.brain`). Textos nuevos en es, en y pt: `logrosSerieCono…` y `logroCatMemoria`.

### Arreglado

- **La hora y la batería se leen en Dulce** y en el cuarto de Nori abierto como pantalla: con la barra de arriba transparente, Material las ponía siempre blancas. El color sale ahora del fondo de la identidad.

### Cambiado

- **Los logros comunes llevan también la etiqueta «Conocimiento»** (`CatalogosCore.appsConLogros`). Aviso para Habits y Focus: al subir a esta versión la enseñan aunque Conocimiento no esté publicada.

## 0.73.0 — 20-dic-2026

### Añadido

- **La política de privacidad dentro de la app** (Play la pide en la ficha y también dentro de la app): al final del Perfil, discreto y también para el invitado, el enlace «Política de privacidad», que abre `https://api.norday.app/privacidad.html` (la misma que en Play Console) en el navegador; si no se puede abrir, lo avisa. `services/politica_privacidad.dart` (`urlPoliticaPrivacidad`, `abrirPoliticaPrivacidad`). Textos nuevos en es, en y pt: `perfilPoliticaPrivacidad` y `perfilPrivacidadNoAbre`. Las apps no tienen que hacer nada: les llega con el Perfil.

## 0.72.0 — 20-dic-2026

### Añadido

- **`LineaGanado`** (`widgets/objeto/linea_ganado.dart`, D-126 y D-127), que antes solo tenía Focus: lo ganado, «+25», la moneda (`IconoMoneda`) y «· +5 XP», sin la palabra «monedas»; con 0 monedas, solo «+5 XP»; con los dos a 0, nada. TalkBack lee la frase entera («+25 monedas · +5 XP», `ganadoPremio`, con plural; solo monedas, `monedasGanadas`). Parámetros: `monedas`, `xp`, `estilo` y `ladoMoneda` (16). Textos nuevos en es, en y pt: `ganadoMonedas`, `ganadoXp` y `ganadoPremio`. La usan Focus (historial y resultado) y Habits (detalle del hábito).

### Aviso para Focus

- **Al subir a 0.72.0, Focus tiene que borrar en el mismo cambio su `lib/widgets/linea_ganado.dart`** (y su test) **y sus claves `ganadoMonedas` y `ganadoXp`** de los `app_*.arb`. Si no, `LineaGanado` llega por dos sitios y el nombre queda ambiguo en `estadisticas_screen.dart` y `resultado_screen.dart`, que dejan de compilar. Los tests que las leen de `AppLocalizations` pasan a las del core (`NordayCoreLocalizations`): `primera_sesion_test.dart` (`ganadoMonedas`, `ganadoXp`) y `composicion_test.dart` (`resultadoPremio` pasa a `ganadoPremio`). Tras el cambio, su `resultadoPremio` queda sin uso en `lib/`; `resultadoMonedas` sigue en uso en `resultado_screen.dart`.

## 0.71.0 — 20-dic-2026

### Añadido

- **«¿Cómo nos conociste?»** (D-132): `ComoNosConociste.preguntarSiToca(context)`, que cada app llama al final de su bienvenida, y `ComoNosConocisteScreen` («¿Cómo me has encontrado?», nueve opciones de un toque y «Saltar», en es, en y pt). Sale una vez por móvil y app; la respuesta (también «Saltar», como `SALTADO`) va suelta con `ApiServiceCore.registrarComoNosConociste` a `POST /api/como-nos-conociste` (backend V51) y, si falla, se reintenta al entrar.
- **La valoración de Play** (D-132): `ValoracionPlay.pedirSiToca()` abre la tarjeta de Google tal cual (`in_app_review`, sin preguntas antes ni nada encima) una sola vez por móvil y app, y devuelve si la pidió. Cuándo llamarla lo decide cada app.

## 0.70.0 — 18-dic-2026

### Cambiado

- `SonidoService`: los efectos (logro, completar) suenan como sonidos de la interfaz (`SonidoService.contextoEfectos`: en Android, `USAGE_ASSISTANCE_SONIFICATION`, sin pedir el foco de audio), así que el modo silencio y el de vibración los callan y van con el volumen del sistema, no con el de la música; y a la mitad (`SonidoService.volumenEfectos`, 0,5). Antes sonaban por multimedia, a todo volumen y también en silencio (Quim, 17-dic).

### Arreglado

- Al juntar un invitado con una cuenta que ya existía, la app pasa a esa cuenta: su identidad, sus prendas, su casa y sus preferencias, y vuelve a empezar como tras un login.

## 0.69.0 — 17-dic-2026

### Añadido

- `AroCuentaAtras.haciaArriba(transcurrido, marca)`: el aro del cronómetro. Cuenta hacia arriba (`mm:ss` y, desde la hora, `h:mm:ss`), da una vuelta entera por hora y vuelve a empezar de golpe, lleva un punto en `points` en el minuto 10 (solo en la primera vuelta) y TalkBack dice «Llevas N minutos» (`aroHaciaArribaEtiqueta`). El constructor de siempre no cambia (Q2, T-279).
- `AnilloIdentidad.grosorTrazo(forma, tamano)`: el grosor con que pinta su trazo (T-279).
- `CatalogosCore.categoria(context, codigo, nombreBackend)`: los nombres de las 10 categorías de serie de Norday (`CAT_SALUD` … `CAT_SUENO`) en es, en y pt, los mismos que en Norday Habits, con la caída obligatoria (una propia o un código desconocido, el nombre del backend). Para Focus (D-122, T-280). **Habits sigue con los suyos** (`Catalogos.categoria` y sus claves `cat*`) hasta su próxima versión del core; al pasar, que use `CatalogosCore.categoria` y borre los suyos. Mientras, las 10 claves están duplicadas: si cambia un nombre, en los dos sitios.

## 0.68.0 — 16-dic-2026

### Cambiado

- `sesionAvisoSalir` lleva los segundos de la gracia: `sesionAvisoSalir(int segundos)` (antes, un getter), «Si sales más de 10 segundos, pierdes la sesión». Quien lo use le pasa `sesion.reglas.gracia.inSeconds`: Focus, al subir a esta versión (`sesion_screen.dart` y dos tests) (A17, T-270).

### Añadido

- `OpcionElegible(centrada: true)`: título y subtítulo centrados en columna, sin `inicio` ni `fin`, para el chip de técnica de Focus; la elegida se ve igual que en fila (A7, T-269).
- `fijarOrientacionVertical()` (`orientacion.dart`), subida de Norday Habits. Habits tiene que borrar la suya al pasar a esta versión: si no, el nombre queda ambiguo en su `main.dart` (A11, T-269).
- `ApartadoDesplegable`: el apartado de «Cómo funciona» de Habits como pieza común, con `SuperficieIdentidad`, chevrón Lucide en `points` y «reducir movimiento» (A12, T-269).
- El modo cronómetro del motor de la sesión: `ModoSesion`, `SesionConcentracion.prepararCronometro` (tope de 120 min, `SesionConcentracion.topeCronometro`), `MotorSesion.empezarCronometro` y `MotorSesion.transcurrido`. Cuenta hacia arriba; las reglas, las de siempre; no se alarga. Sin pantalla (T-271).

### Arreglado

- Con «reducir movimiento», el gesto del logro desbloqueado (`GestoCelebracionIdentidad`) ya no se queda congelado en su pico mientras el diálogo está abierto: se queda en su forma final, sin que se vea (A13, T-270).

## 0.67.1 — 16-dic-2026

### Cambiado

- **`OpcionElegible` en Dulce, sin rayas** (F6 del reporte de la APK de
  Focus): la elegida lleva el relleno liso y el filo a lápiz más grueso
  (`OpcionElegible.grosorLapiz`, 2,4). Las rayas del indicador de la barra, en
  una fila ancha con dos líneas (la hoja del sonido de Focus), tapaban el texto.
  Afecta a Focus (sonido, técnicas y «Para»); Habits no usa la pieza.

## 0.67.0 — 16-dic-2026

La del Menú de Habits para las dos apps: el panel común con el aspecto del
Menú de Habits y «Cerrar sesión» en el Perfil. Y fuera lo que ya no se
usaba: Colección y los avatares.

### Cambiado

- `PanelMenuNorday` es ahora el Menú de Norday Habits: a la derecha, ancho justo, iconos en el color de las monedas y entradas por grupos (`grupos:` en lugar de `entradas:`). Ya no lleva «Cerrar sesión» (T-264).

### Añadido

- `PerfilScreen.alCerrarSesion`: «Cerrar sesión» en el Perfil, sobre «Zona de peligro», con confirmación; y `confirmarCerrarSesion` (T-264).

### Retirado

- `ColeccionScreen` y sus textos (`navColeccion` y los 15 `col*`): la identidad
  se cambia en `AparienciaScreen` (T-151, T-262).
- Los avatares: `SelectorAvatarGratis`, `catalogoAvatares`, `AvatarInfo`, `fondoAvatar`, `avatarEquipadoNotifier`, `aplicarAvatarEquipado`, `Equipamiento.equiparAvatar` y `desequiparAvatar`, `ApiServiceCore.otorgarProducto`, `assets/avatares/` y sus 22 textos. `AvatarUsuario` se queda, siempre con tu Nori, y pasa a `widgets/avatar_usuario.dart` (T-263).
- De `PanelMenuNorday`: `entradas`, `cerrarSesion` y `elevacion` (T-264).

## 0.66.0 — 16-dic-2026

La que lleva Norday Focus a la prueba cerrada: juntar al invitado con su
cuenta (también con Google), la oleada 2 del diseño (Menú en panel,
`OpcionElegible`) y la cabecera `X-Norday-App` en todas las peticiones.

### Retirado

- `CatalogosCore.etiquetaOrigenLogro` y el texto `logroOrigenAmbas`, sin uso desde T-164 (T-261).

### Corregido

- T-231: el diálogo del correo ocupado (409 al guardar con correo) lleva
  «Continuar con Google» además de la contraseña: quien creó esa cuenta con
  Google no tiene contraseña y se quedaba sin salida. Con Google, igual.
- T-219 (H-01): `FondoIdentidad` pinta siempre `t.bg` debajo de sus adornos
  (`mundo` y `habitacion`). Antes los fondos solo dibujaban lo suyo y una
  pantalla con el `Scaffold` transparente se quedaba sin fondo (en Dulce,
  texto marrón sobre negro). En Habits no cambia nada a la vista.
- T-219 (H-30): `MascotaScreen(disenoZona: true)` abierta como pantalla (sin
  `embebida`) lleva la flecha y el título con `PaletaCuarto.tinta`, no `t.text`
  (blanco sobre la pared crema), y el título dice «Nori». Sin `disenoZona`, igual.

### Añadido

- T-228 (H-02, D-109): `TextosApp.noriBienvenida` (`WidgetBuilder?`, también en
  `registrar`): el Nori de la bienvenida lo pone la app (p. ej. el de marca de
  Focus). Sin registrar, `NoriMarca` como hoy.
- T-228 (H-27): texto nuevo `tiendaPestanaComidaSola` («Comida», es/en/pt). Si el
  catálogo no trae ninguna pausa (categoría `Protección`), la pestaña del
  escaparate se llama así; con pausas, «Comida y pausas» como hoy.
- T-227a (H-03, H-10, D-109): `OpcionElegible` (`widgets/opcion_elegible.dart`),
  una sola pieza para «opción que se elige» (`titulo`, `subtitulo?`, `inicio?`,
  `fin?`, `elegida`, `alPulsar`, `habilitada`). Elegida: relleno `primary` a
  `AppOpacidad.seleccion`, filo `primaryTrazo` y título en `successText`; en
  Dulce, además, las rayas del indicador de la barra (`BordeLapiz.rayas`). No
  elegida: `SuperficieIdentidad(elegible: true)`. 48 dp como mínimo y
  `Semantics.selected`. El parámetro del estado a la derecha se llama `fin`
  (`final` es palabra reservada). Es nuevo: Habits no cambia.
- T-226a (H-26, D-109): `PanelMenuNorday` y `EntradaMenuNorday`
  (`widgets/panel_menu_norday.dart`), el Menú común como panel sobre la barra:
  entradas de 48 dp como mínimo, iconos en `textMuted`, en Dulce sin sombra y
  con filo a lápiz (en las otras, elevación 8), velo con `AppOpacidad.velo`,
  entrada y salida con `AppMovimiento` (sin movimiento con «reducir
  movimiento») y «Cerrar sesión» con confirmación. Textos nuevos
  `menuCerrarSesionTitulo` y `menuCerrarSesionAccion` (es, en, pt). Es nuevo:
  las apps lo adoptan cuando quieran; Habits no cambia hasta entonces.
- **Aro y superficie «elegible» (T-221, H-07, H-14, H-04)**: `AroCuentaAtras` pinta la cifra con `textScaler` limitado a ×1,3 (con ×2 casi tocaba el trazo; el lector sigue oyendo los minutos) y gana `estiloCifra` (`TextStyle?`, por defecto el de siempre) para que una app ponga una cifra mayor. `SuperficieIdentidad` gana `elegible` (`false` por defecto): en Profundidad, la secundaria pinta relleno `surface` a 0,5 y el filo claro (blanco a 0,08); en Neotokyo+ y Dulce, como siempre. Las filas de lectura siguen sin caja; Habits no cambia.
- **Alargar la sesión en curso (T-218a)**: `SesionConcentracion.alargar(extra, {maximo})` devuelve la misma sesión con `duracionObjetivo + extra` (solo contando o en la gracia, si no `StateError`; si pasa de `maximo`, o `extra` no es positiva, `ArgumentError`) y `MotorSesion.alargar(extra, {maximo = 120 min})` la guarda, notifica `sesion`, pone al día `restante` y mueve el aviso de fin (`cancelarFin` + `programarFin`; en la gracia, el fin vuelve al volver). Sin sesión activa devuelve `null`; si la meta acababa de llegar, gana completar. `AroCuentaAtras` mueve el aro con `AppMovimiento.medio` cuando cambia el total (sin animación con «reducir movimiento»); `AnilloIdentidad` gana `duracion` (por defecto 700 ms, como antes).

### Cambios

- T-228 (H-11): en Dulce, el velo detrás de las hojas (`modalBarrierColor`) es el
  `text` de la identidad a `AppOpacidad.apagado` (0,4) y no el negro de Material
  (gris sucio sobre crema). Profundidad y Neotokyo+ igual que antes. Afecta
  también a Habits, que es lo que pedía la tarjeta.
- T-228 (H-28): Apariencia sin red ya enseñaba `EstadoError` con «Reintentar»
  (T-180a, con test); no ha hecho falta tocar nada.
- **Textos del invitado y pie de la bienvenida por app (T-217a)**: `TextosApp` gana `invitadoGuardar`, `invitadoPerfil` e `invitadoBorrar` (con `invitadoGuardarDe`, `invitadoPerfilDe` e `invitadoBorrarDe`), que caen en `guardaTexto`, `perfilInvitadoTexto` y `perfilInvitadoBorrarCuerpo` (los de siempre: Habits no cambia), y `pieBienvenida` (`pieBienvenidaDe`, `null` sin registrar): un texto pequeño bajo las tres opciones de `BienvenidaScreen`, dentro del mismo desplazamiento. `GuardaANori` y `PerfilScreen` usan los `…De`. Sin textos nuevos en los `.arb`.
- **Juntar al guardar (T-214)**: si el correo ya tiene cuenta (409), `GuardaANori` ya no ofrece entrar en ella perdiendo lo del invitado: el diálogo «Ese correo ya tiene cuenta» pide la contraseña de esa cuenta (o usa Google) y junta al invitado con ella con los nuevos `ApiServiceCore.juntarInvitado` y `juntarInvitadoConGoogle` (`POST /usuarios/{id}/juntar` y `/juntar-google`); sale `guardada`. Contraseña mala: error bajo el campo. `ResultadoGuardaANori.otraCuenta` ya no se devuelve. Textos nuevos `guardaEntrarYTraer`, y cambian `guardaCorreoOcupadoTexto` y `guardaUsarOtro`; fuera `guardaEntrarEnEsa` (es, en, pt).
- **La app se identifica en todas las peticiones (T-258)**: `X-Norday-App` viaja en `getHeaders()` (y por tanto en todas las de las apps) y en las peticiones sin sesión (login, recuperación, restablecimiento, altas e invitado), para que el backend sepa qué app usa cada usuario. Con `appId` vacío, nada.
- **Las cuatro altas llevan `X-Norday-App` (T-233)**: `registro`, `loginConGoogle`, `convertirInvitado` y `convertirInvitadoConGoogle` mandan la cabecera (con `appId` vacío, nada), para que el correo de bienvenida sea el de la app desde la que se crea la cuenta y no siempre el de Habits. El login con correo y el resto de peticiones no cambian.

## 0.65.0 — 15-dic-2026

La que sale con Norday Habits 2.0: el cuarto de Nori, la Tienda nueva, Logros
con series y medallas, la cuenta de invitado, la bienvenida de tres
opciones, el widget de Nori y la auditoría de diseño.

### Cambios

- **La hoja del widget, sin el Grande, elige el Mediano (12-dic)**: si la app no ofrece el Grande (Habits 2.0 lo tiene apagado), `HojaWidgetNori` abre con el Mediano elegido (si tampoco hay Mediano, el primero que haya); con el Grande, como antes. El subtítulo ya no dice «los tres»: «Puedes poner más de uno» (es, en y pt).
- **La hoja del widget ofrece los tres tamaños (T-256a)**: `HojaWidgetNori` enseña una lista de tres tarjetas (Pequeño 2×1, Mediano 2×2, Grande 4×2) con su dibujo a escala, una línea cada una y la etiqueta «Marca desde aquí» en el grande (que se pulsa desde fuera de la app); va elegido el Grande y el botón, ahora «Añadir a la pantalla de inicio» (antes «Añadir a Nori»; fuera `hojaWidgetAnadir`), ancla el elegido. Si no se puede anclar, el paso 3 nombra el tamaño. Nuevo `TamanoWidgetNori` y `WidgetNori.iniciar(receptoresPorTamano:)` (opcional: sin él, todo como antes), `tamanosDisponibles`, `tamanosPuestos()`, `rutaCuartoCompuesto` y `anclar({tamano})`. **`tieneWidget()` es `true` con cualquiera de los receptores puesto** (antes solo miraba el primero: quien tenía solo el 4×2 volvía a ver la oferta). `AnalyticsCore.widgetAnadirPulsado(origen, {tamano})` manda `tamano`. `TextosApp.registrar` gana `widgetGrande` (la línea del grande; caída neutra sin la palabra «hábitos»). Textos nuevos `hojaWidget…` en es, en y pt.
- **Las pestañas de la Tienda no parten una palabra (T-255)**: «Identidades» salía como «Identidade / s». `PestanasBotones` mide la palabra más larga de cada nombre (`escalaParaPalabras`, pública) y, si no cabe en el botón, baja la letra solo en ese botón, con suelo del 60 %; si ni así cabe, se queda como antes. El nombre sigue partiendo entre palabras. Icono, alto, colores, claves y `Semantics` no cambian.
- **La Nori de Logros ya no sale triste (T-254)**: la cabecera pintaba `NoriVestida` sin `estado` y caía en el estado por defecto («triste»). Ahora pasa `estado: 'feliz'` y `fase ?? 'CRIA'`, como el resto de sitios. El estado por defecto no cambia.
- **Las tres hojas del cuarto miden lo mismo y Vestir lleva las fases en una pestaña (T-253)**: `HojaNori` ya no mide lo que tiene: mide siempre `HojaNori.alto(context)` (el de Decorar con una fila de objetos: 12+12 de relleno, 1+1 de borde, título 48, pestañas 48, 8 de aire y una fila de celdas; 254 dp con letra normal; crece con la letra y no pasa de la mitad de la pantalla). Lo que no cabe se desplaza dentro; lo que sobra es aire abajo, y el pie de Comer («El libro de comidas») va pegado abajo. `PestanaHoja` gana `contenido` (un `Widget?` que sustituye a la rejilla). En Vestir, fuera la fila de las tres Nori de encima de las pestañas: pasa a la pestaña nueva «Fase» (`fase`, tras Cabeza y Cuerpo), con `_selectorFases` sin cambios. Texto nuevo `mascotaSitioFase` (es «Fase», en «Stage», pt «Fase»).
- **Neotokyo+: lo hecho en cian y lo semanal en rosa (T-251)**: `success` pasa de rosa a `#00E5FF`. `TokensContextuales` gana `semanal` y `semanalText` (por defecto `streak` / `streakText`; en Neotokyo+ `#FF2E88`) y `tintaExito` (la tinta sobre `success`; por defecto blanco, en Neotokyo+ `#00141A`). `streak`, `primary` y Profundidad y Dulce no cambian. `CheckCircular` pinta la marca con `tintaExito` (Dulce sigue en `text`) y la casilla hecha de `PreviewIdentidadTienda` en Neotokyo+ usa `success`. El widget guarda `nori_color_tinta_exito` (40 claves del contrato).
- **El widget 4×2 sabe qué hábito es cada fila (T-248, H44)**: `HabitoDelDia` gana `id`, `tocable` (por defecto `false`; lo decide la app), `completados` y `meta` (para el aro a medias «1/3»), con `==`, `hashCode` y `toString` al día. Cada elemento de `nori_habitos_hoy` pasa a `{"n", "h", "i", "t", "c", "m"}`: `i`, `c` y `m` solo si no son null; `t` siempre. `WidgetNori.maxHabitosHoy` sube de 4 a 20 (el widget se desplaza). El orden es el que publica la app (pendientes primero).
- **Las pestañas de la Tienda, como botones (T-246, H43)**: nuevo `PestanasBotones` (`widgets/objeto/pestanas_botones.dart`, en el barrel): cuatro botones del mismo ancho con icono y nombre, el elegido relleno en `primary` con su sombra, los demás en `surface2` con borde fino, y la forma de la identidad (chaflán en Neotokyo+, redondeada en las otras). `PestanaObjeto` gana `icono` (opcional; `PestanasObjeto` lo ignora). La Tienda lo usa con Lucide (`shirt`, `sofa`, `palette`, `apple`); las claves `tienda_pestana_<id>` y `tienda_punto_<id>` y el `Semantics` no cambian. El nombre no tiene tope de líneas: con letra grande el botón crece antes que cortarlo. Las hojas del cuarto siguen con `PestanasObjeto`.
- **La Tienda entra con todo plegado (T-245, H42)**: la franja de Temporada y todas las colecciones de Casa salen plegadas cada vez que se entra; dentro de la visita se queda como se ponga y ya no se recuerda entre visitas. Se quitan `claveFranjaAbierta`, `claveColeccionAbierta` y `coleccionesPlegadasDeEntrada` de `TiendaScreen` y todo lo que escribía o leía `tienda_abierta_*` (las claves viejas se quedan sin leer). Con `casillaInicial` (T-155), las colecciones de esa casilla siguen saliendo abiertas.
- **La burbuja de ánimo de Nori lleva la forma de la identidad (T-244, H41)**: al tocar a Nori, `MascotaScreen` pinta `BurbujaContexto` sin `enCuarto` (cristal con cohete en Profundidad, panel cortado en Neotokyo+, post-it en Dulce) en vez de la crema del cuarto. Propuesta para probar en el móvil; la alternativa A (cuarto en dos niveles con barra de XP) queda en el ROADMAP. La frase de la comida y las pistas del cuarto no cambian.
- **La luz de la casa sigue por debajo del recorte (T-243, H40)**: `PintorLuzCasa` (antes privado) pinta, además de `luz_casa.png`, su última fila estirada desde `recorteCuartoHasta × k` hasta el borde de abajo de la capa, en multiplicar. El suelo detrás de los botones ya no se ve más claro que el resto del cuarto; los botones siguen sin oscurecerse.
- **El cuarto entra de una vez, sin piezas ni prendas que aparecen de una en una (12-dic)**: la entrada de la pantalla de Nori espera a que cada pieza esté descomprimida al ancho al que la pinta `ObjetoCasa`, y cada prenda al de `NoriVestida` (`margenAnimacionMascota`, nuevo y público) (`imagenesDelCuarto`, nueva; `ObjetoCasa.anchoDescodificado`, nuevo; seam `MascotaScreen.descomprimirImagen`), con la misma clave de la caché de imágenes. `precargarCuarto` ya no descomprime al ancho de la pantalla (la caché no la reconocía con otro ancho): solo resuelve los ficheros.
- **El cuarto entra entero (T-241, H39)**: nueva `precargarCuarto(context, {usuarioId})` (en el barrel; la app la llama con `unawaited` mientras el usuario está en Hoy): asegura el manifiesto, resuelve los ficheros de la casa puesta y de las prendas puestas y los deja en la caché de imágenes al ancho de la pantalla. Nunca lanza y una segunda llamada en marcha comparte el trabajo. Además, la pantalla de Nori en modo zona no enseña el cuarto a medio montar la primera vez: si falta algún fichero, lo vela (`CuartoNori.opacidadEscena`, nuevo; botones, hoja y barra no se velan) hasta que llegue todo o pasen 1,5 s, y lo muestra con un fundido de 250 ms (sin fundido con «reducir movimiento»). Después de la primera vez no se vuelve a esperar. `CuartoNori` agrupa ahora sus capas del cuarto en una `escena_cuarto`. Nuevos `rutasDelCuarto` y `rutasDePrendasPuestas`.
- **El cuarto se abre entero (T-240, H39)**: `ArtePrendasService` recuerda los ficheros ya encontrados (`imagenYaEncontrada`, síncrono) y `ObjetoCasa` y `NoriVestida` los pintan en el mismo `build`, sin volver a preguntar al volver al cuarto. `ObjetoCasa` descomprime la imagen al ancho al que se pinta (`cacheWidth`), no a tamaño completo.
- **`TituloConFirma`: la firma de la identidad en los títulos de sección (T-238, H38; propuesta para probar)**: `TituloConFirma({titulo, final_, linea})` pinta `[marca] título [línea que se desvanece] [final_]`. Profundidad: estrellita `LucideIcons.sparkle` en `points` y línea de `points` (0,5 → 0). Neotokyo+: sin icono, línea de `primary` (0,7 → 0) con resplandor. Dulce: sin línea recta, subrayado a lápiz ondulado bajo el título en `primaryTrazo` (0,6). `estiloTituloFirma(context, base)` añade letras espaciadas y w700 (Profundidad) o sombra de neón (Neotokyo+). Marca y línea van fuera de la semántica. Usado en Logros («Tus series», grupos de logros…) y en Mi cuenta (`guardaTitulo` y zona de peligro). Se quita dejando de usarlo; ajustes en constantes `tituloFirma…` al principio de `titulo_con_firma.dart`.
- **Garabatos a lápiz en el fondo de Dulce (T-237, H38)**: 8 garabatos quietos detrás de las burbujas de `FondoBurbujas` (3 estrellas, 2 corazones, espiral, nube y flecha curva; 18 a 30 px, en los márgenes), con el trazo de `pintarTrazoLapiz`, `textMuted` a alfa 0,18 × atenuación (0,8 en el nivel habitación). Propuesta para probar en el móvil: se quitan vaciando `_garabatos` y se ajustan con `_alfaGarabatos` y `_grosorGarabatos`.
- **Neón con resplandor y ciudad viva en Neotokyo+ (T-236, H38; propuesta para probar)**: las superficies con el filo de neón de la identidad (`SuperficieIdentidad`, forma `chamfer`) pintan detrás el mismo contorno con `MaskFilter.blur(5)`, grosor 3, en `primary`: alfa 0,35 con el filo fijo, 0,55 encendido, y respirando con el latido en la misma fase (`ResplandorNeonPainter`; no recorta ni cambia el tamaño; con `filo` explícito no sale). El filo no cambia. `FondoCiudad` suma 9 «ventanas de ambiente» (`textMuted`, alfa 0,25 × atenuación, periodo de 5 a 11 s, fundido de 0,8 s, semilla fija) con un `AnimationController` en bucle aparte del gesto; quietas con «reducir movimiento» (la mitad encendidas). Las ventanas del progreso no cambian. Ajustes en constantes con nombre al principio de `superficie_identidad.dart` y `fondo_ciudad.dart`.
- **Cielo vivo en Profundidad y fondos de habitación más presentes (T-235, H38; propuesta para probar)**: `FondoEstelar` pasa a `StatefulWidget` con un solo `AnimationController` en bucle y `RepaintBoundary`; quieto y completo con «reducir movimiento». Tres capas de estrellas (las 44 de siempre, ~60 pequeñas y 6 destacadas con halo y destello en cruz), parpadeo suave (75-100 %) y una estrella fugaz cada 14-22 s solo en el nivel `mundo`. Nebulosas: fuera la del `primary`; azul arriba a la derecha y violeta abajo a la izquierda. El nivel `habitacion` sube de 0,55 a 0,8 en los tres fondos (`atenuacionFondoHabitacion`). Ajustes en constantes con nombre al principio de `fondo_estelar.dart`.
- **Dos pistas de la primera vez en el cuarto (T-207)**: «Este es el cuarto de Nori…» sobre los botones y «¡Su primera comida!…» sobre el libro en la hoja Comer. Nuevos `MascotaScreen.intentarPista` / `cerrarPista` y `PistasCuarto`; la app decide si salen. Textos `pistaCuarto` y `pistaPrimeraComida` (es, en, pt).
- **La hoja Comer, «la comida primero» (T-205, H33)**: título «Comer» y «Tienda ›» como en Decorar (sin el botón verde «Comprar»); debajo, «Hoy puede comer» con un punto por comida del día (llenos los dados) y «N más» o «Por hoy ya ha comido»; la comida en rejilla de tres; al pie, la fila «El libro de comidas · N de M ›» que abre el libro. Fuera la `BarraProgreso`. Textos nuevos `comerHoyPuede`, `comerQuedan`, `comerHoyListo` y `comerLibro` (es, en, pt).
- **Sin zoom: con una hoja abierta el cuarto se queda quieto a pantalla completa (T-202, H34)**: `_pantallaZona` ya no escala el cuarto ni pinta `fondo_cuarto`; fuera `_altoHojaAbierta`, `_medirHojaAbierta` y `_claveHojaZona`. La hoja flota encima y la burbuja sigue pegada a Nori.
- **La marca de la casilla elegida en Decorar, sin nombre y que se desvanece (T-201, H32)**: `_MarcaCasilla` pierde la pastilla con el nombre y pinta solo un borde fino de 2 dp en `PaletaCuarto.verdeTexto` con esquinas de 12; aparece en 150 ms, se queda 600 ms y baja a 0 en 500 ms. Con «reducir movimiento» queda fija con opacidad 0,6.
- **Los cinco botones del cuarto a la misma altura y sin palabras partidas (T-200, H31)**: `_botonesCuarto` alinea la fila por arriba (`CrossAxisAlignment.start`) y `_botonCuarto` pinta la etiqueta con el nuevo `_etiquetaBotonCuarto`: con letra normal, una línea dentro de un `FittedBox(scaleDown)` (encoge solo la que no cabe); con letra grande (más de 1,3), como antes, dos líneas sin encoger.
- **Pared, suelo y techo ya no tienen «Nada» en Decorar (T-199, H30)**: `casillasEstructura` (`casa_nori.dart`) lista lo que forma el cuarto; `pestanaObjetosCasa` gana `conNada` (por defecto `true`) y `_hojaDecorar` lo pone a `false` en esas casillas; `_quitarCasaZona` ignora esas casillas. El resto de casillas conserva su «Nada».

- **Check pendiente en gris, éxito en el widget y texto sin sesión (T-187c, D-107)**: en Profundidad el aro del `CheckCircular` vacío pasa de `aroCheck` amarillo a `aroVacio` (#8D95A0), como en las otras identidades (`tokensProfundidad` ya no declara `aroCheck`); `WidgetNori` escribe `nori_color_exito` (`tokens.success`) y la borra al cerrar sesión; `widgetNoriSinSesion` pasa a «Abre Norday y conoce a Nori» (es/en/pt).
- **Tokens en el login, Mi cuenta y preferencias; velo, ✕ y AppBar (T-187b)**: `login_screen.dart`, `perfil_screen.dart` y `selector_preferencias.dart` pasan a tokens; el velo `Colors.black54` es `Colors.black.withValues(alpha: AppOpacidad.velo)`; ya no queda ningún `Icons.` de Material en `lib/`; y el `AppBar` es transparente (`elevation` y `scrolledUnderElevation` a 0) **por tema**, sin ponerlo a mano en cada pantalla. **Aviso para Habits:** sus barras de Detalle, Formulario, Ideas, Cómo funciona e Invitar, que salían en `surface` con sombra, pasan a transparentes sobre su fondo.
- **Tokens en la tienda y en Nori (T-187a)**: `tienda_screen.dart` y `mascota_screen.dart` sacan espaciados, opacidades y radios de `AppSpacing`, `AppOpacidad`, `AppRadius` y `PaletaCuarto.radio` (nada se mueve más de 2 dp), y `test/tokens_ficheros_test.dart` vigila que no vuelvan los números sueltos.
- **Movimiento (T-186b)**: con «reducir movimiento» el pulso del coach mark se queda quieto, los «+X monedas» ni suben ni crecen, la burbuja flotante no pasea (salta sin animar) y la nota de `AyudaCampo` sale con un fundido sin escala; las transiciones de valoración, celebración, coach mark, campos, ayudas, burbuja y cambio de Nori pasan a `AppMovimiento`.
- **Letra grande sin encoger (T-186a)**: `CabeceraColeccion` ya no lleva `FittedBox` (hasta ×1,3 crece en alto; con más, la imagen va arriba y el nombre y la línea debajo), la maqueta de la identidad va sin escala de letra y sin `FittedBox`, y `test/letra_grande_test.dart` monta cada pantalla del core a ×2 en 360 × 640 y en las tres identidades.
- **Mi cuenta en filas (T-185b)**: nombre, email y contraseña son `FilaCuenta`; tocar una abre una hoja con el campo y «Guardar cambios» (sin los campos rellenos ni la tarjeta de contraseña). El email largo sale con «…», con Google la fila no se toca y «Gestionado por tu cuenta de Google» queda dentro de ella; el avatar pasa de radio 32 a 48. Seams `PerfilScreen.actualizarUsuario` y `cambiarContrasena`.
- **Preferencias en filas comunes (T-185a)**: `FilaCuenta` (icono, etiqueta y valor con flecha, o un interruptor, con `ayuda` opcional) sustituye a los desplegables de 190 × 40 de `SelectorPreferencias`; el idioma se elige en una hoja y la zona se enseña por su ciudad (`ZonaService.nombreCiudad`: «Madrid», no «Europe/Madrid»), con el buscador por ciudad e id.
- **Logros sin códigos crudos y Recetario a la medida (T-184a)**: `logroCategoria` y `logroNivel` ignoran mayúsculas y tildes, el nivel acepta la medalla y un código desconocido da `''`; las filas no dejan huecos. El Recetario pierde los 56 dp de arriba, el nombre probado pasa a `titleMedium` y el «???» a `titleSmall`, y la rejilla de 232 fijos es una lista de filas de dos a la medida.
- **Cabecera de la Tienda (T-183b)**: el «?» del título pasa a icono normal a la derecha (48 dp) en Tienda y Colección; `CabeceraColeccion(integrada: true)` funde la imagen de temporada con el fondo en las identidades oscuras (máscara radial, texto en `t.text`/`t.textMuted`); la comida sin arte sale como un plato (`boton_comer.png` en un círculo) y no como un icono; `PestanasObjeto(repartidas: true)` reparte las pestañas de la Tienda a lo ancho sin cortarlas.
- **Una sola tarjeta de producto en la Tienda (T-183a)**: la franja «Temporada» usa `TarjetaObjeto` (con `insignia` y `conFondo` nuevos), sin tarjeta dentro de tarjeta y sin alto fijo; la insignia pasa a `labelSmall` sin negrita con la forma de la identidad; el nombre sale a dos líneas, el precio en su línea (icono + número, `EstadoObjeto.textoCorto` sin fecha) y la rejilla pasa de 112 a 128 de alto.
- **Una sola barra de progreso (T-182b)**: `BarraProgreso` (6 dp, radio 3, `success` sobre `inactivo`) y su variante `BarraProgreso.cuarto` (`PaletaCuarto.verde` sobre `pista`) sustituyen a las cinco barras sueltas: XP del cuarto, hoja Comer, Recetario, Logros y Colección. Sin cambiar ningún valor ni texto.
- **El acento ya no se usa como texto (T-182a)**: «Equipado/Probando» y la pestaña elegida van en `successText`, la cifra de puntos de la previa en `pointsText`, y los filos, el discontinuo y los puntos de «nueva» (tarjeta, pestañas, Apariencia, Elección de identidad) en `primaryTrazo`. Sin cambiar ningún token.
- **Una sola tarjeta de novedad (T-181)**: `TarjetaNovedad` (y su variante `TarjetaNovedad.enCuarto`, con `PaletaCuarto`) sustituye a las copias sueltas; «¡Nori estrena cuarto!» pasa a usarla (`TarjetaCuartoNuevo` desaparece, queda `DibujoCuartoNuevo`). Texto nuevo `novedadAhoraNo`.
- **Error y vacío comunes (T-180a)**: `EstadoError` (Nori dormida, texto y «Reintentar») y `EstadoVacio` (título, texto y acción opcional), exportados. Tienda, Apariencia, Recetario y Elección de identidad los usan: sin red en la primera carga ya no salen pestañas «vacías» ni una pantalla en blanco, y el recetario sin entradas enseña «Aún no hay comidas». Textos nuevos `recetarioVacioTitulo` y `recetarioVacioTexto`.
- **Esqueleto en la carga inicial (T-180b)**: Tienda, Recetario, Apariencia, Perfil y Elección de identidad enseñan un esqueleto que imita la pantalla (`SkeletonPulso` y `SkeletonBox`) en lugar de un spinner centrado; los indicadores de los botones en marcha y la recarga tras comprar se quedan como estaban.
- Nori (modo zona): al cargar sale el esqueleto del cuarto (`EsqueletoCuarto`) y, si falla la mascota o las casillas, el error del cuarto con «Reintentar» (`ErrorCuarto`, texto `cuartoError`), nunca datos falsos (T-179).

- **El cuarto se aleja dentro de un fondo suyo, y un solo movimiento (T-178c, D-107)**: con una hoja abierta, detrás del cuarto alejado van el techo, la pared y el suelo de `PaletaCuarto` a todo el ancho (ya no se ve el fondo de la app a los lados); el cuarto, la hoja y la barra desplegable usan `AppMovimiento.medio` y `AppMovimiento.curva`.
- **Las piezas del cuarto que seguían con la identidad, con la paleta del cuarto (T-178b, D-107)**: el aviso «¡Nuevo en el libro de comidas!» pasa a cápsula crema con borde y radio 20 (antes, transparente y ilegible en las oscuras); la casilla elegida en Decorar lleva marco y pastilla de nombre en `tinta` con texto `crema`; `PastillaSaldo` gana `enCuarto` (sin fondo ni forma propios) y la barra plegada pinta las monedas en una cápsula igual que la del nombre (48 de alto); `PastillaSaldo.barraCuarto` desaparece; el selector de fases de Vestir pinta aro y candado con `verdeTexto` y `tintaSuave`. Los cinco botones ya eran de radio 20 desde T-175.
- **La letra, la burbuja y las ayudas del cuarto, con la paleta del cuarto (T-178a, D-107)**: `_pantallaZona` va dentro de `EnElCuarto` (nuevo, `paleta_cuarto.dart`) y de un `Theme` con `PaletaCuarto.textoCuarto()`, así que barra, botones y hojas llevan la letra de Profundidad en las tres identidades. `BurbujaContexto` cambia `grande` por `enCuarto`: una sola forma crema con borde, radio 20, sin sombra, cohete ni mayúsculas, y pico hacia Nori. `AyudaCampo` dentro de `EnElCuarto`: «?» en `tintaSuave` con caja de 48 × 48, nota `enCuarto` y «Saber más →» en `verdeTexto`. Fuera del cuarto no cambia nada.
- **Las hojas del cuarto, en «tarjeta flotante» (T-177, H27)**: la `HojaNori` azul marino a todo el ancho no casaba con el cuarto. Ahora es una tarjeta crema (`PaletaCuarto`, radio 20, letra del cuarto, igual en las tres identidades) a 12 dp de los lados y 12 dp sobre el margen del sistema, sin asa; el título, el enlace «Comprar ›»/«Tienda ›» (en `verdeTexto`; cápsula rellena en Comer sin comida) y la ✕ van en una fila, y la celda `TarjetaATienda` del final desaparece. Comer lleva barra de progreso del día; los objetos, en círculos de 64 con pastilla de cantidad, anillo de puesta y borde discontinuo en «Nada». Textos nuevos `hojaComprar` y `hojaTienda`. No cambia qué sale ni qué hace cada toque.
- **El despertador necesita la mesilla (T-176, H28)**: se podía poner sin mesilla y quedaba flotando en la pared. Regla única `casillaNecesita`/`casillaDisponible` (`casa_nori.dart`): sin mesilla el despertador no se pinta, en Decorar sale no disponible con «Necesita una mesilla» y el enlace «Ir a Mesilla ›», la Tienda no lo pone (avisa, sin llamar al backend) y al quitar la mesilla se quita también el despertador (`Equipamiento.desequiparCasaVarios`). Textos nuevos `casaNecesitaMesilla` y `casaIrAMesilla`.
- **Los botones del cuarto, con el estilo de la barra (T-175, H25)**: «Comer», «Vestir»… casi no se leían (letra clara sobre el suelo beis) y no casaban con la barra. Ahora `_botonCuarto` va con `PaletaCuarto` (D-107), igual en las tres identidades: fondo `cremaOpaca`, borde `borde`, radio 20, icono y nombre en `tinta`, y el nombre sobre una cápsula crema. Fuera el `FittedBox`: con letra grande el nombre pasa a dos líneas y no se encoge. Tamaño, orden, claves y semántica no cambian.
- **Las monedas de la barra plegada del cuarto, pegadas al borde derecho (T-174, H24)**: en `_barraPlegada` el `Spacer` y el `Flexible` del nombre se repartían el hueco y las monedas quedaban a ~75 dp del borde; ahora la fila es `spaceBetween` y quedan a 12 dp, con nombre corto o largo. La barra desplegada no cambia.
- **Fuera la hoja plegada del cuarto (T-173, H23)**: la tira con el asa bajo los botones no hacía nada y se quita (`_hojaPlegada` y `_hojaBase` desaparecen). El cuarto, suelo incluido, llega hasta el borde de abajo y los cinco botones quedan a 12 dp (`AppSpacing.ms`) por encima del margen del sistema. Las hojas abiertas (Comer, Vestir, Decorar) no cambian. `GeometriaCuarto` y `CuartoNori` no cambian.
- **En el cuarto, Nori quieta (T-172, H22, D-105)**: `MascotaAnimadaViva` gana `quieta` (por defecto `false`): ninguno de los tres bucles de reposo corre y escala, desplazamiento y giro son los neutros; el aplastón, las caras de comer y los juegos de después de comer siguen. Manda sobre `soloRespira`, que se queda. El cuarto pasa de `soloRespira` a `quieta`; fuera del cuarto no cambia nada.
- **La bienvenida (T-169, D-99)**: `BienvenidaScreen` (`screens/bienvenida_screen.dart`, exportada) es la primera pantalla sin sesión: Nori y tres salidas, «Continuar con Google» (`BotonGoogle`), «Entrar con mi correo» (abre `LoginScreen` con `push`) y «Empezar sin cuenta» (invitado). Parámetros `destinoTrasLogin` y `destinoTrasInvitado` (con `null`, el mismo camino que el login). Lo que el login hacía tras Google pasa a `completarEntradaConGoogle` (`sesion_invitado.dart`), que usan las dos pantallas con el mismo seam `LoginScreen.entrarConGoogle`. Eventos nuevos `AnalyticsCore.bienvenidaVista` y `bienvenidaOpcion` (`google`, `correo`, `invitado`). Textos nuevos `bienvenidaEntrarCorreo`, `bienvenidaSinCuenta` y `bienvenidaSinCuentaNota`. Tras eliminar la cuenta, el Perfil lleva a la bienvenida. `LoginScreen` no cambia.
- **Base del sistema de diseño (T-168, D-107)**: `PaletaCuarto` (`theme/paleta_cuarto.dart`, exportada) con la paleta del cuarto con nombre, radio 20, `estiloBoton()` y `textoCuarto()` (letra de Profundidad en cualquier identidad); `colorBarraCuarto` y hermanas quedan `@Deprecated`. Tokens `AppOpacidad`, `AppMovimiento` y `AppRadius.capsula`. `formaBotonIdentidad` (una sola forma de botón por identidad; se borran los dos `_formaBoton` de Login y Perfil). `deTema`: `elevatedButtonTheme`, `filledButtonTheme` (nuevo), `outlinedButtonTheme` y `segmentedButtonTheme` (nuevo) con esa forma, 48 de alto y la letra de `labelLarge`; diálogo con la forma de la identidad en las tres; hoja con la forma solo arriba y asa. `BotonGoogle` (exportado) según las guías de Google (blanco, borde gris): lo usan Login y «Guarda a Nori».
- **Widget de Nori: varios receptores, hábitos de hoy y el cuarto dibujado (T-165)**: para los tres widgets (2×1, 2×2 y 4×2) del diseño nuevo. `WidgetNori.iniciar` acepta `nombresAndroid` (lista; manda sobre `nombreAndroid`, que sigue valiendo) y cada repintado avisa a todos. `ProgresoDia` gana `habitos` (`HabitoDelDia(nombre, hecho)`, exportado) y `publicarProgresoDia(habitos:)`; `WidgetNori` escribe `nori_habitos_hoy` (JSON `[{"n","h"}]`, como mucho 4, `[]` sin hábitos). Servicio nuevo `CuartoWidgetNori` (`services/cuarto_widget_nori.dart`): compone con `dart:ui` el cuarto sin techo y sin Nori (640 × 640, con lo puesto y el exterior del momento) en `widget_nori/cuarto.png` y escribe `nori_imagen_cuarto`; se rehace al cambiar la casa o el manifiesto y se borra al cerrar sesión. Las claves que ya existían no cambian.

- **Logros: la etiqueta de origen pasa a ser una por app y de su color (T-164)**: un logro compartido enseña «Habits» y «Focus» en vez de «Las dos». Colores fijos en todas las identidades: Habits `#5FA84A`, Focus `#8C7BD6`, Conocimiento `#D9663F` (`colorDeApp`, `theme/colores_app.dart`). Nuevos `CatalogosCore.appsConLogros`, `origenesDeLogro` y `etiquetaApp`, y el texto `logroOrigenConocimiento`. `etiquetaOrigenLogro` y `logroOrigenAmbas` se quedan, pero Logros ya no los usa.
- **La tarjeta «¡Nori estrena cuarto!» con la paleta del cuarto (T-171, H21)**: el cuarto va a sangre arriba (`CuartoEnPequeno(aSangre: true)`, caja cuadrada como la postal para que Nori quepa, sin caja ni canto visibles; sin casillas, Nori sola sobre `PaletaCuarto.pared`) y la tarjeta entera en `PaletaCuarto` (crema, borde de 1 dp encima de la imagen, radio 20, `textoCuarto()`, botón `estiloBoton()`), igual en las tres identidades. Mismos textos, mismo momento.
- **«×N» en lo que se gasta (T-163, H18)**: en las comidas y las pausas la cantidad se dice «×N» en lugar de «Tuyo»/«Tienes N» (texto nuevo `objetoPor`; `EstadoObjeto.textoLector` y `TarjetaObjeto.detalleLector` mantienen «Tienes N» para TalkBack). Lo que se tiene una sola vez sigue con «Tuyo».
- **«Tus series» de Logros, más clara (T-162, H17)**: nuevo `MedallaLogro({medalla, lado = 48})` (los PNG de marketing en `assets/logros/medalla_<metal>.png`, `assetMedalla`; sin medalla, la silueta apagada en un círculo discontinuo). La fila lleva el nombre en `titleMedium` sin separación de letras con el valor («Hábitos activos · 3»), la línea «Bronce · Te faltan 2 para la plata» (texto nuevo `logrosMetalYResto`), la barra del `primary` de la identidad y la medalla siguiente a su derecha. `logrosVerAnteriores` pasa a «Ver N logros más antiguos» (es/en/pt). Se quita el círculo con número y palabra.
- **Nori come (H12, arte de marketing del 10-dic)**: al dar una comida en el cuarto, Nori alterna unos 2 s dos caras nuevas, «bocado» y «masticando» (cada 0,3 s; con «reducir movimiento», fija la de masticar), y después pone la cara sonriente mientras salen las partículas y la frase, que ahora llegan tras masticar; a los 4 s, su ánimo. Seis PNG nuevos (`Nori_<fase>_comiendo_bocado.png` y `…_mastica.png`) con su canónica (la misma silueta que `sonriente`: la ropa usa su arte). `MascotaAnimadaViva` gana `estadoCara` (solo el dibujo) y `ImagenMascota` cambia de imagen sin parpadeo (`gaplessPlayback`). Nuevos `estadoComiendoBocado`, `estadoComiendoMastica` y `esCaraDeComer`.
- **Con una hoja abierta, la app esconde sus pestañas; y la burbuja de Nori se lee (T-160)**: `MascotaScreen` gana `alCambiarHojaAbierta` (`ValueChanged<bool>?`): avisa `true` al abrir Comer, Vestir o Decorar y `false` al cerrarla (solo al pasar de ninguna a alguna y al revés, y solo con `disenoZona`). Al dejar de estar `activa` con una hoja abierta, la cierra y avisa `false`. **La app tiene que esconder sus pestañas** con ese aviso; el core no esconde nada. `BurbujaContexto` gana `grande` (por defecto `false`): letra de 16, color `t.text` y fondo opaco sin degradado; las dos burbujas del cuarto lo usan, fuera del cuarto nada cambia. Sin textos nuevos.
- **La hoja Comer, una bandeja (T-159)**: la hoja baja y Nori queda más grande encima. Las comidas van en una sola fila que se desliza de lado (tarjetas de 96 × 112) y «Comprar comida» va debajo, a todo el ancho. El título pasa a ser «El libro de comidas de Nori», centrado y tocable (con `›`): abre el libro, y el botón del recetario del pie desaparece. La cabecera, centrada, dice «Hoy: 1 de 3 · 2 de 6 probadas». Solo cambia Comer: Vestir, Decorar y la pantalla de Nori de siempre siguen igual. `HojaNori` gana `enFila` y `alTocarTitulo` (sin ellos, todo como antes). Textos: cambian `recetarioTitulo` y `recetarioNuevo` («libro de comidas», en es, en y pt); nuevo `comerProbadas`. `recetarioEntrada` queda sin uso, sin borrar.
- **Los botones del cuarto, más grandes (T-158)**: el icono de Comer, Vestir, Decorar, Tienda y Compartir pasa de 26 a 32 dp y el botón de 56 a 60 dp. Misma forma, orden y geometría; el `FittedBox` los sigue encogiendo si no caben. Sin textos nuevos.
- **La burbuja de ánimo sale al tocar a Nori (T-157)**: en el cuarto ya no sale sola 8 s al entrar (tapaba la cama); sale al tocar a Nori, 8 s, y un segundo toque la esconde. Con una hoja abierta, Nori no se toca; las frases de la comida no cambian. Texto nuevo en es, en y pt: `cuartoTocarNori` (etiqueta del lector de pantalla).
- **Las hojas del cuarto no compran: se compra en la Tienda (T-155)**: Comer, Vestir y Decorar enseñan solo lo tuyo (y «Nada»). La última tarjeta de Vestir y de cada casilla de Decorar es «Más en la tienda», que abre el escaparate en Nori o en Casa filtrada en esa casilla; la de Comer es «Comprar comida», que lo abre en «Comida y pausas». Sin comida, la hoja Comer lo dice («No te queda comida. Hay más en la tienda.») y «Comprar comida» destaca con el filo de `primary`. La hoja se queda abierta mientras estás en la Tienda y al volver ya sale lo comprado. Con una casilla inicial, las colecciones de Casa que tienen algo de esa casilla salen abiertas (sin guardarlo) hasta que se toca su cabecera. **Se quita de la API pública** (ni Habits ni Focus lo usan): `FranjaPrueba`, `EstadoTarjeta.enTienda` y `EstadoTarjeta.probando`, `TarjetaHoja.precio`, `HojaNori.prueba`, los parámetros `catalogo`, `probando`, `ahora` y `alProbar` de `pestanaObjetosCasa`, y `theme/peticion_hoja_nori.dart` (`peticionHojaNoriNotifier`, `PeticionHojaNori`, `HojaPedida`). **Nuevo**: `TarjetaATienda` (texto, `alTocar`, `destacada`), `PestanaHoja.tienda`, el parámetro `tienda` de `pestanaObjetosCasa` y `TiendaScreen.casillaInicial`. Textos nuevos en es, en y pt: `hojaMasEnTienda`, `hojaComprarComida` y `hojaSinComida`. Quedan sin uso, sin borrar: `hojaDejar`, `hojaPruebaPrecio`, `hojaPruebaQuedarian` y `tiendaTeFaltan`.
- **La Tienda: la franja solo con la temporada y todo plegable desde su cabecera (T-156)**: la franja se llama «Temporada» y ya no enseña novedades (se calculan, no se muestran); sin temporada, no sale. La franja y todas las colecciones de la pestaña Casa se pliegan desde su cabecera, con flecha y animadas (con «reducir movimiento», de golpe). De entrada, la franja y la temporada abiertas y Brote y Básica plegadas; se recuerda lo que deja el usuario (`SharedPreferences`, `tienda_abierta_franja` y `tienda_abierta_coleccion_<código>`). Fuera el «Ver las N». TalkBack: botón con estado «desplegada/plegada» y pista «desplegar/plegar»; 48 dp mínimo y letra grande sin salirse. `CabeceraColeccion` tiene `abierta` (con `pistaAbrir`/`pistaPlegar`) y hay un widget nuevo y exportado, `TituloPlegable`. Textos nuevos: `tiendaTemporada`, `tiendaDesplegar`, `tiendaPlegar`.
- **La postal de Nori pinta el cuarto (T-153a)**: `TarjetaNori` deja la escena vieja (fondo con terrario) y pone arriba el cuarto de la pantalla, a sangre (360 × 360, sin techo, con la ventana, lo puesto y Nori vestida) y debajo el nombre, el nivel y la marca. Pieza nueva `prepararTarjetaNori` / `PreparacionTarjetaNori` (`plazoPiezaTarjetaNori`, 4 s): deja listo lo que el cuarto carga asíncrono para que la captura no salga a medias; se pasa con `TarjetaNori(preparacion:)`. `DatosNori.exterior` lleva lo que se ve por la ventana (la pantalla de Nori lo rellena al compartir); sin él, el de la hora. `CuartoEnPequeno` gana `aSangre`, `fase`, `exterior`, `casillas`, `ficheros`, `mascaraCristal`, `prendas` y `manifiesto` (sin ellos, igual que antes) y `piezasDelCuarto`, `ficheros`. `TarjetaNori.nieve` ya no se usa, pero se queda para que las apps compilen.
- **«¡Nori estrena cuarto!», una tarjeta como la del gorro (T-154c)**: el aviso deja de tapar los botones y la hoja plegada y pasa a ser un diálogo centrado sobre un fondo `black54`, con escala y fundido de 300 ms (sin transición con «reducir movimiento»): arriba el cuarto en pequeño con lo que tiene puesto, y debajo el título, el texto y «¡A verlo!» a todo el ancho. Los botones y la hoja plegada se ven debajo, oscurecidos, sin hueco. Ni tocando fuera ni con «atrás» se cierra: solo con «¡A verlo!», que deja la marca `cuarto_aviso_<usuarioId>` (una vez por cuenta, como antes). Solo sale con la pantalla activa, sin hoja abierta y con la ruta de la pantalla arriba del todo; si no, queda pendiente y se reintenta al cerrar la hoja o al volver a la pestaña. Sin textos nuevos.
- **La barra del cuarto, plegada al arrancar (T-154b)**: la barra de arriba sale plegada, con la pastilla del nombre («Nori ▾» o el apodo) a la izquierda y las monedas a la derecha; tocar la pastilla despliega la barra de siempre (nivel, XP, lápiz de renombrar) con un «▴» de 48 × 48 que la recoge. Se recuerda la última elección en `cuarto_barra_desplegada` (`MascotaScreen.claveBarraDesplegada`, `bool` en `SharedPreferences`, del móvil y no de la cuenta). Textos nuevos en es, en y pt: `cuartoBarraMostrarNivel`, `cuartoBarraOcultarNivel` y `cuartoBarraNori`. Accesible como botón con `expanded`. La tarjetita «¡Nuevo en el recetario!» va ahora debajo de la barra en la misma columna y la sigue al plegar o desplegar. Con letra grande, el nivel y la XP de la barra desplegada se cortan con elipsis en vez de desbordar.

- **El cuarto de Nori: la hoja plegada, una tira fina, y el cuarto que se aleja (T-154a)**: la hoja plegada pasa a ser una tira de 40 dp con el asa (más el margen de abajo del sistema); los cinco botones y el suelo bajan con ella y el cuarto gana alto. Con una hoja abierta (Comer, Vestir, Decorar) el cuarto ya no sube y se corta: se aleja entero (`Transform.scale` desde arriba al centro, 250 ms, en el acto con «reducir movimiento») hasta caber encima de la hoja, midiendo su alto real; la burbuja de Nori va fuera de la escala. Nuevo `altoHojaFijo` (por defecto 0; con 0 todo sale como antes) en `GeometriaCuarto.calcular` y en `CuartoNori`; `altoMinimoHoja` no cambia. Cambia D-89 («el cuarto sube con la hoja»). Los botones del cuarto se encogen al ancho que les toca con letra grande.

- **Las sombras del cuarto salen también con Impeller (T-152)**: cada elipse se pinta directamente en su color, con su alfa y su desenfoque, sin capa aparte ni `BlendMode.lighten` (con Impeller no salía nada). `pintarSombraMaximo` pasa a llamarse `pintarSombras`; donde se pisan dos elipses, la sombra queda algo más oscura que con el máximo.

- **`publicar_arte.py --comidas` (T-134)**: publica el arte de las 6 comidas de marketing (la carpeta `para-la-app/`, RGBA de 512 × 512) en `arte/comidas/` y en el apartado `comidas` del manifiesto, sin tocar lo demás. Solo la herramienta: la app no cambia. Ver `docs/funcionamiento/arte-prendas.md`.

- **El recetario de Nori, sobre el cuarto (T-108b con T-133)**: en la hoja Comer, «El recetario de Nori · N de M» abre el libro con lo que Nori ha probado (su recuerdo, cuándo y cuántas veces) y lo que falta en silueta con su pista; la primera vez que come algo, la tarjetita «¡Nuevo en el recetario!» cuelga bajo la barra del cuarto, por encima de la hoja, unos 4 s, y al tocarla abre el libro. Eventos `recetario_nueva` y `recetario_abierto`. Con el arte del manifiesto, la silueta es la imagen teñida de `textMuted`. Ver `docs/funcionamiento/recetario.md`.

- **La tienda y el cuarto con el arte de marketing del 9-dic (T-138 a T-141)**: la moneda, la pausa y «Nada» (T-138), los iconos de los cinco botones del cuarto (T-139), el dibujo de la pestaña vacía y las insignias «Nuevo» y «Temporada» con los colores de cada identidad (`InsigniaTienda`, T-140) y las cabeceras de las colecciones Básica, Brote y de temporada (`CabeceraColeccion`; la de temporada, hasta el 7-ene-2027, T-141). Los PNG, en `assets/tienda/`.

- **El cuarto con la forma de la identidad (T-146, paso 9 de la tienda)**: la hoja plegada tiene la misma forma que la abierta, los cinco botones toman la forma de la identidad (en Neotokyo+, con su filo de neón: `filoNeotokyo`) y las pestañas de la Tienda son las de las hojas del cuarto (`PestanasObjeto`, pieza nueva).

- **Las otras seis Nori, a todo color (T-144)** (pedido de marketing, 8-dic): la cría sonriente y la exultante y los 4 adultos dejan de ser de paleta (256 colores); con las 6 del 18-nov, ya van las 12. El alfa es el mismo de antes. Su canónica y `geometria.json`, regeneradas con `separar_brote.py`, así que Nori con prendas también sale a todo color: la geometría del adulto se mueve 1-2 px (lo alto de la cabeza del sonriente y el exultante, de y=272 a 271; el anclaje del brote del dormido, de (513, 275) a (512, 273), y el del triste, de y=274 a 273); la de la cría no cambia.

- **`SplashGenerico` con la marca abajo (T-145)**: `rutaMarca` (asset de la app, sin `package:`), `anchoMarca` y `altoMarca` (200 × 80 dp) y `margenInferiorMarca` (60 dp), como la marca de la pantalla de arranque de Android 12+, para que la pantalla de carga se vea igual que la del sistema. El símbolo sigue en el centro. Sin `rutaMarca`, nada cambia.

- **Fuera `alVerHabitos` de `MascotaScreen` (T-142)**: sin uso desde T-118; las apps dejan de pasarlo. No cambia nada para el usuario.

- **Los exteriores de verdad, la nieve y las tarjetas del cuarto (T-112g)**: lo que se ve por la ventana son los paisajes de marketing (amanecer, tarde, noche, lluvia y nieve), ajustados al cristal de cada ventana; las piezas del cuarto se ven con su tarjeta en Decorar y en la tienda.

- **La habitación básica de serie y el aviso «¡Nori estrena cuarto!» (T-112e)**: al abrir el cuarto, la app consigue sola las 9 piezas básicas (a 0 puntos) y pone las que falten; una vez por cuenta, la hoja de Nori explica el cuarto nuevo.

- **Las sombras y la luz del cuarto, como las de marketing (T-112d2)**: sombra de contacto, sobre la pared y bajo las patas del sillón; la luz de la casa; Nori a su tamaño en el cuarto; el cambio de luz por la hora, aparcado (luzPorHora).

- **La pantalla de Nori monta el arte del cuarto (T-112d1b)**: las piezas sin dibujo de reserva, el hueco de la ventana con su cristal y la barra de arriba crema al 60 %, igual en las tres identidades.

- **El cuarto pinta el arte de verdad (T-112d1a)**: la mesilla y el despertador detrás de la cama; sin piezas provisionales fuera del ejemplo (una casilla vacía no pinta nada); pared, suelo y techo al ancho y alineados arriba; el hueco de la ventana con la máscara de su cristal.

- **Los datos del cuarto con la primera tanda de arte (T-112c)**: el JSON de marketing del 2-dic (casillas nuevas, sombras por casilla, horizonte), la casilla ventana y los campos cristal, patas, tarjeta y luz de los objetos del manifiesto. Aún no cambia lo que se pinta.

- Fuera la escena vieja de la casa de Nori, los mundos por identidad y los fondos (los sustituye el cuarto).

- **El exterior del cuarto de Nori por la hora (T-111b, fase 1 parte 2)**: lo que se ve por la ventana de `CuartoNori` cambia solo (amanecer, tarde, noche y lluvia) con el tinte del cuarto, el brillo de las lámparas y un fundido de 2 s (de golpe con «reducir movimiento»). Nuevos: `EstadoExterior`, `solDelDia` (salida y puesta del sol, algoritmo de la NOAA, sin red), `estadoExterior` (la regla) y `RelojExterior`; `CuartoNori.exterior`; capas `tinte` y `luces`. Sin ubicación (lo único que hay en esta fase), horas fijas. Aún no lo monta ninguna pantalla. Ver `docs/funcionamiento/cuarto-nori.md`.

- **El esqueleto del cuarto de Nori (T-111a, fase 1 parte 1)**: `CuartoNori` lee las casillas de `assets/cuarto/casillas_nori_v1.json` y pinta el cuarto con piezas provisionales (geometría `GeometriaCuarto`, sombras de contacto, `cuartoEquipadoNotifier` con su copia local, modo depuración) y una app de ejemplo en `example/`. Aún no lo monta ninguna pantalla. Ver `docs/funcionamiento/cuarto-nori.md`.

- **Logros comunes: los textos de los logros de Habits y de Focus en el core, el catálogo entero con `?todos=true` y la etiqueta de origen (T-088)**: la pantalla de Logros enseña a cada logro una etiqueta pequeña («Habits», «Focus» o «Las dos»). `ENFOQUE_TOPE` dice «puntos». Ver `docs/funcionamiento/excepciones-motor-disparadores.md`.

- **Nori con hipo y Nori mimoso (T-080)**: el agua con gas le da hipo (saltitos y burbujas) y la miel de flor lo pone mimoso (balanceo y corazones), durante 10 minutos, en la pantalla de Nori y en la mini Nori. Es un juego: no cambia el ánimo. Con «reducir movimiento», no se mueve.
- **Nori reacciona a cada comida con sus partículas y su frase** (T-079b): en la pantalla de Nori nueva, al dar una comida suelta sus partículas y dice su frase unos segundos. Con «reducir movimiento», solo la frase. Las frases son provisionales.
- **La hoja Comer con las 6 comidas** (T-079a): Comer enseña las comidas que tienes (con cuánto) y las que están a la venta, con el tope del día arriba. `COMIDA_BASICA` se llama ahora «Bayas del bosque». Ver `docs/funcionamiento/casa-nori.md`.
- Las cortinas del cuarto de Dulce ya no tapan la ventana: quedan recogidas a los lados, y se ven el cielo y el ramo.
- **Apariencia: la pantalla para cambiar de identidad** (T-070a): enseña tus identidades con su vista previa, marca la equipada y, tocada otra, la equipa. Si te falta alguna, enlaza a la tienda en la pestaña Identidades. `TiendaScreen.pestanaInicial` abre el escaparate en una pestaña. Colección no cambia (se retirará tras la salida). Ver `docs/funcionamiento/identidades-y-equipamiento.md`.
- **Probar desde la tienda lleva a Nori** (T-069a2, parte 2): en el escaparate,
  «Probar» de una prenda, un fondo o un objeto que no es tuyo vuelve a la
  pantalla de Nori con la hoja abierta y la prueba puesta (sin comprar). El botón
  Tienda de esa pantalla abre el escaparate. Ver
  `docs/funcionamiento/tienda-escaparate.md`.
- **La tienda como escaparate** (T-069a1, parte 1): `TiendaScreen` con
  `escaparate: true` enseña el saldo pequeño en la cabecera, la franja
  «Temporada y novedades» y cuatro pestañas (Nori, Casa, Identidades y Comida y
  pausas). La tienda de siempre ya no enseña fondos ni objetos (van al
  escaparate y a Decorar). Textos nuevos en es/en/pt. Ver
  `docs/funcionamiento/tienda-escaparate.md`.
- **Decorar la casa con los objetos y la alfombra de regalo** (T-068b2, parte
  5b): Suelo, Izquierda, Derecha y Arriba de Decorar ponen, quitan y prueban
  sus objetos (la escena muestra lo que se prueba sin comprarlo). Al abrir la
  casa, las cuentas de antes reciben una vez la alfombra redonda (o la tienen ya
  del backend). `elegirIdentidad` lleva `X-Norday-Core`. Ver
  `docs/funcionamiento/casa-nori.md`.
- **Los objetos de la casa en la escena** (T-068b1, parte 5a): lo puesto en
  Suelo, Izquierda, Derecha y Arriba se ve detrás de Nori. El manifiesto gana el
  apartado `objetos` (una imagen por objeto) y, sin imagen, cada objeto se
  pinta con un dibujo de reserva. Textos nuevos en es/en/pt. Ver
  `docs/funcionamiento/arte-prendas.md` y `casa-nori.md`.
- **Las hojas de la pantalla de Nori** (T-065a2, parte 4b): en el modo zona,
  Comer, Vestir y Decorar abren su hoja (`HojaNori`). Comer da de comer o
  compra más comida; Vestir pone lo tuyo y prueba lo de la tienda; Decorar
  marca los sitios de la casa (tocar uno cambia de pestaña) y prueba los
  fondos. Lo que se prueba se ve en la escena sin comprarlo, y la franja
  compra y pone (o «Dejar» lo quita). `HojaNori` gana `alCambiarPestana` y
  sigue a `pestanaInicial` si cambia. Solo piezas en la pantalla de zona: con
  `disenoZona: false` no cambia nada. Textos nuevos en es/en/pt. Ver
  `docs/funcionamiento/casa-nori.md`.
- **La pantalla de Nori nueva** (T-065a1, parte 4a): `MascotaScreen` con
  `disenoZona` y `alVerHabitos`. En modo zona, la escena de la casa a pantalla
  completa, una barra (las zonas Casa y Jardín, con candado; el saldo y, si lo
  hay, compartir), la tarjeta del momento (sin empezar, a medias, completa o sin
  hábitos; «Luego» la aparta hasta que cambie el progreso) y el panel (nombre,
  frase, XP, casa y los cuatro botones). Comer, Vestir y Decorar aún no están
  encendidos: las hojas son T-065a2. Con `disenoZona: false` (lo normal), la
  pantalla de hoy no cambia. Textos nuevos en es/en/pt. Ver
  `docs/funcionamiento/casa-nori.md`.
- **Equipar la casa y la pestaña Fondo** (T-067b, parte 3): `Equipamiento.equiparCasa`
  y `desequiparCasa` (el mismo camino que las prendas, con su copia local
  `casa_equipada_<usuarioId>`, que no se mezcla con la ropa), el parámetro
  `fondoProbando` de `EscenaNori` (el cielo prueba un fondo sin equiparlo) y
  `pestanaFondo`, la pestaña Fondo de Decorar como función pura. Textos nuevos
  en es/en/pt. Solo piezas nuevas: nadie las monta todavía. Ver
  `docs/funcionamiento/casa-nori.md`.
- **La hoja común de Nori** (T-066, parte 2): `HojaNori`, `PestanaHoja`,
  `TarjetaHoja` y `FranjaPrueba`, la hoja de Comer, Vestir y Decorar (un panel
  dentro de la pantalla, con pestañas, tarjetas y franja de prueba con compra
  ahí mismo), y `NovedadesNori`, lo «nuevo» por usuario. Textos nuevos en
  es/en/pt. Solo piezas nuevas: nadie las monta todavía. Ver
  `docs/funcionamiento/casa-nori.md`.
- **La escena de la casa de Nori** (T-064, parte 1): `EscenaNori`, la casa a
  pantalla completa, y `theme/casa_nori.dart` (`zonaCasa` con cinco sitios,
  `casaEquipadaNotifier`, `aplicarCasaEquipada`). El mundo es de cada identidad
  (Profundidad, Neotokyo+ y Dulce) y los fondos son momentos del cielo (noche,
  atardecer, lluvia). Los sitios son datos. Solo piezas nuevas: nadie las monta
  todavía. `CoposCayendo` deja de ser `@visibleForTesting` porque ahora la usa
  la escena. Textos nuevos en es/en/pt. Ver `docs/funcionamiento/casa-nori.md`.
- **Nori está lleno** (T-077b, D-71): la pantalla de Nori lee `comidasHoy` y
  `comidasMaxDia` de `getMascota`. Si ya ha comido el máximo, «Alimentar» sigue
  pulsable pero no llama al backend: Nori hace su gesto y sale el aviso nuevo
  `mascotaLleno` (es/en/pt). Un 409 al dar de comer, desde Nori o desde
  Colección, enseña el mismo aviso (se mira el código, no el texto) y recarga.
  Sin `comidasMaxDia` (backend anterior), todo como antes.
- **El cohete del check vivo, casi blanco** (T-105, Quim 25-nov): en
  Profundidad el cuerpo del cohete era del mismo amarillo que el aro sin hacer
  y no se veía. Ahora es casi blanco (`colorCuerpoCohete`, `0xFFFFF8E7`), como
  una estrella fugaz; el brillo y la estela siguen en amarillo. Neotokyo+ y
  Dulce, igual.
- **La tienda dice cuánto te falta** (T-075a): si un producto no es gratis hoy
  y el saldo no llega, el botón sale deshabilitado con «Te faltan N puntos»
  (en la tarjeta, en la sección Nori y en la hoja de previsualización). Lo
  gratis y «Equipar» no cambian. Si el backend responde 400 al comprar (el
  saldo cambió en otro móvil), la tienda se recarga para que el botón pase a
  ese estado y sigue saliendo el error de siempre. El 409 se trata igual.

## 0.63.0 — 25-nov-2026

### Nuevo

- **Compartir a Nori** (T-063a): `TarjetaNori`, la postal de Nori (360 × 450,
  fondo y terrario de la identidad, Nori siempre contento, nombre, nivel y la
  marca de la app), y `MascotaScreen.alCompartir`, que pone un botón de
  compartir en la esquina de la escena. Sin él, nada cambia. Ver
  `docs/funcionamiento/tarjeta-nori.md`.

### Cambios

- **El check vivo, más rápido y más vistoso** (T-072, Quim 23-nov): una
  vuelta de 1 s (antes 1,6 s) cada 4 s (antes 8 s), 1,5 veces más gruesa en
  las tres identidades y más opaca (estela de Profundidad al 100 %, halo de
  Neotokyo+ al 90 %). En Dulce el lápiz pinta en el rosa de la identidad
  (`primaryTrazo`) y no en el color del texto. Medidas en constantes al
  principio de `check_vivo.dart`.
- **La mini Nori de Hoy, por toda la altura** (T-071a, Quim, 23-nov): ya no
  está encerrada en la mitad de abajo —se la puede llevar arriba del todo,
  respetando el margen de 12— y su franja prohibida a la derecha baja de 132
  a 86, para quedar 10 px a la izquierda de los checks sin taparlos. Quien ya
  la tenía guardada la ve en el mismo sitio tras actualizar (la posición se
  convierte una sola vez). La línea que enseña la zona al arrastrar se queda.
  `MiniMascota.margenDerecho` por defecto pasa a 86.
- **Comentario de `BurbujaFlotante`**: dice que se queda donde se suelta, no
  que se imanta al borde.
- **Los nombres del ramo de Dulce, más dulces** (Quim, 23-nov): Una rosa ·
  Un mimo · Un ramillete · Flores para ti · Un ramo que sonríe · Jardín en
  flor · Ramo de ensueño · El ramo más bonito, también en inglés y portugués.
  Sin cinco «Ramo de…» seguidos.

## 0.62.0 — 23-nov-2026

### Nuevo

- **Versión recomendada** (T-061b): cuando el aviso de Play no ofrece nada,
  `AvisoActualizacion.comprobar` mira `versionRecomendada` en
  `/version/{appId}` y, si la instalada es menor, enseña una tarjeta de Norday
  con Nori («Hay una versión nueva» / «Actualizar» y «Ahora no»). Una vez por
  versión recomendada; «Actualizar» abre Google Play. No obliga. Evento
  `version_recomendada` en Analytics. Textos en es, en y pt.
- **Nori reacciona al comer** (T-051): al dar de comer con XP, Nori hace el
  mismo gesto que al tocarla. `MascotaAnimadaViva` acepta `reaccion`
  (`Listenable?`); con «reducir movimiento», no se mueve.
- **«Saber más», correo y pista de la tienda** (T-052): `AyudaCampo` acepta
  `alSaberMas`; con él, la nota lleva «Saber más →», que la cierra y abre la
  explicación larga. `escribirANorday(direccion, asunto)` abre el correo con la
  app, su versión y el sistema en el cuerpo (`false` si no hay app de correo).
  La primera vez que se abre la tienda sale una nota junto al saldo («Aquí
  gastas tus puntos…»); se cierra tocando y no vuelve. Evento `pista_vista`
  (parámetro `pista`). Textos en es, en y pt.

### Cambiado

- En la Mascota, «Alimentar» y «Tienda» suben justo debajo de Nori (nombre y
  ánimo), antes del selector de fases: con el vestidor en medio, abajo
  quedaban fuera de la pantalla.

## 0.61.0 — 22-nov-2026

### Nuevo

- **Aviso de versión nueva** (T-058a): `AvisoActualizacion.comprobar(context)`
  avisa, como mucho una vez al día y solo en Android con la app instalada
  desde Play, de que hay una versión nueva. Usa el modo flexible de Google:
  descarga mientras se usa la app y un aviso («Hay una versión nueva lista.»
  / «Reiniciar») pide reiniciar; nunca reinicia sin que se toque el botón. No
  obliga: eso sigue siendo la versión mínima. Evento
  `aviso_actualizacion` en Analytics. El `flutter:` del `pubspec.yaml` sube a
  `>=3.44.0`.
- **Interruptor «Avisos de Norday»** (T-014c): en Perfil, para apagar los
  avisos de la app (como mucho dos a la semana). Solo sale si la app pasa
  `mostrarAvisosApp: true` a `PerfilScreen` (o a `SelectorPreferencias`) y el
  backend devuelve `avisosApp`; Focus no lo ve. Si el guardado falla, el
  interruptor vuelve a como estaba y se avisa. `actualizarPreferencias`
  acepta `avisosApp`.
- **Ayudas con rastro** (T-047): `AyudaCampo` acepta un `id` opcional y, con
  él, abrir la nota registra `ayuda_abierta` (parámetro `ayuda`) en Analytics
  vía `AnalyticsCore.ayudaAbierta`. Tienda y Colección ya pasan el suyo
  (`tienda`, `coleccion`).
- **Datos para el widget de Nori** (T-008b): `WidgetNori` deja en
  `home_widget` lo que pintará el widget nativo (ánimo de hoy y de los
  próximos 7 días, fase, progreso de hoy, identidad, colores y textos ya
  traducidos) y lo borra al cerrar sesión. No escribe nada hasta que la app
  llame a `WidgetNori.iniciar` (T-009). Contrato en
  `docs/funcionamiento/widget-nori.md`. Dependencia nueva: `home_widget`.

### Cambiado

- La ayuda de la tienda menciona la ropa de Nori: «Gasta aquí tus puntos:
  comida para Nori, temas, ropa y más.» (en los tres idiomas).

### Arreglado

- **Ramo de Dulce: cada flor nueva entra con fundido** (T-046). Hasta ahora
  solo la primera de la sesión se fundía; las siguientes aparecían de golpe.

## 0.60.0 — 21-nov-2026

### Nuevo

- **El check vivo** (T-018, experimento): de vez en cuando, y de uno en uno,
  algo da una vuelta de 1,6 s al aro de un check sin hacer. En Profundidad es
  un cohete amarillo con estela; en Neotokyo+, un destello de neón cian que
  recorre el aro; en Dulce, una punta de lápiz que repasa el círculo y se
  borra. Tocar el check corta la vuelta y completa como siempre. Con «reducir animaciones»
  no hay vuelta. Se apaga con `CheckCircular.vivo = false`.
- **Tu Nori como avatar** (T-032): sin avatar equipado, `AvatarUsuario` pinta
  tu Nori, con su fase y lo que lleva puesto (`NoriVestida`, siempre feliz),
  en vez de la cría fija. Sale en Colección y, nuevo, arriba de Mi cuenta
  («Tu Nori» para el lector). La fase llega por `faseMascotaNotifier`, que
  llenan `MiniMascota` y `MascotaScreen` y que se vacía al cerrar sesión.
- **Cierre del día, botón «Compartir» (T-041):** `mostrarCierreDelDia`
  acepta `textoCompartir` y devuelve `ResultadoCierreDelDia` (`cerrado` o
  `compartir`). Con texto, la ceremonia acaba con un botón centrado bajo la
  despedida (a lápiz en Dulce, achaflanado en Neotokyo+), que no se puede
  pulsar hasta que han entrado los textos, y con la acción «Compartir» para el
  lector de pantalla. Sin él, todo igual. Nuevo `FiguraDelDia`: la figura del
  día quieta y en su estado final, para la postal.
- **Login:** en temporada, Nori lleva la prenda de la temporada (la misma
  para todos), según el apartado `login` del manifiesto del arte. Sin red o
  fuera de fechas, sale como siempre.

### Cambiado

- **Neotokyo+, el letrero «La ola»:** el sol sube un poco (su centro, de 20 a
  11 sobre 100) y ya no toca la cresta de la ola (Quim, 21-nov-2026).

### Arreglado

- **Colección:** en la tarjeta de una identidad, el nombre y el botón
  («Equipar», «Conseguir» o «Equipado») van ahora en la misma fila y a la
  misma altura, en vez de el botón en una línea aparte (T-037).

## 0.59.1 — 20-nov-2026

### Arreglado

- **Neotokyo+, cierre del día:** el letrero de la lista ya no se enciende a
  la vez que el grande de la ceremonia. Se veía doble a través del velo y
  estropeaba la sorpresa. Ahora espera apagado y se enciende, todos los
  tubos a la vez, al ritmo del velo que se va.

## 0.59.0 — 20-nov-2026

### Nuevo

- **El letrero de Neotokyo+ y el ramo de Dulce tienen su sitio en la lista de
  Hoy** (D-41): `LetreroDelDia` y `RamoDelDia`, que monta la app en su lista
  de Hoy y que crecen ahí con cada hábito hecho. El ramo va a grafito
  mientras el día está abierto (`RamoDulce.boceto`). Sustituye a T-030.

### Cambiado

- `CapaProgresoIdentidad` ya no pinta el letrero de Neotokyo+: se formaba
  por encima de toda la pantalla, detrás de los hábitos. Solo la usa
  Profundidad. `CapaLetrero` desaparece.
- La ceremonia del cierre pinta la figura en grande: en Neotokyo+, el
  letrero que se enciende tubo a tubo (`PintorLetreroCeremonia`); en Dulce,
  el ramo entero a grafito, que se colorea y se ata en `duracionRamoCierre`
  (1,9 s), sin depender de cuántos hábitos hay.
- Se exporta `nombreLetrero`, para que la app lo lea en voz alta.
- Los sonidos, más bajos: el de completar baja 8 dB (estaba a -12 LUFS y
  saturaba) y el de logro, 2,5 dB. Los dos quedan a unos -20 LUFS, con los
  picos a -6 dBFS. Mismo formato (MP3, 256 kbps, 44,1 kHz).

## 0.58.0 — 20-nov-2026

### Cambiado

- **El aro del check vacío es amarillo en Profundidad** (`aroCheck`, nuevo
  token de `TokensContextuales`): `#FFB020`, solo en Profundidad. Al
  completar el check el aro se funde con el relleno, y también al deshacer,
  para que no quede un borde amarillo alrededor del verde. Neotokyo+ y Dulce
  no lo declaran y pintan el check igual que antes. `aroVacio` no cambia:
  sigue siendo el contorno del tema, las estrellas de valoración, el
  indicador de nivel y los campos.

## 0.57.0 — 19-nov-2026

### Nuevo

- **El letrero del día de Neotokyo+** (D-35): la figura del día de Neotokyo+,
  como la constelación en Profundidad y el ramo en Dulce.
  - Ocho letreros de neón, uno por número de hábitos (de 1 a 8): la luna, la
    taza, el gato, el ramen, el torii, la ola, el koi y Nori. Cada hábito es
    un tubo (`letreros.dart`, `catalogoLetreros`, `letreroPara`,
    `nombreLetrero`; los dibujos se generan con
    `tool/letreros_neotokyo/generar_dart.py`).
  - De día, `CapaProgresoIdentidad` pinta en Neotokyo+ los tubos de los
    hábitos hechos como cristal apagado (`CapaLetrero`, por delante del
    contenido y con mezcla aditiva, como la constelación). El tubo nuevo
    entra con un fundido.
  - Al cerrar el día, en Hoy, los tubos se encienden uno a uno con el
    parpadeo del neón (uno por tubo, por debajo de los tres destellos por
    segundo de WCAG 2.3.1), en rosa, cian y amarillo, y el letrero entero
    zumba. Después se queda encendido.
  - `mostrarCierreDelDia` tiene ceremonia también en Neotokyo+: el velo, el
    letrero que se enciende y, cuando termina
    (`duracionEncendidoLetrero`), los tres textos con el nombre del letrero.
  - Textos nuevos en es, en y pt: `letreroLuna` … `letreroNori`.

## 0.56.0 — 18-nov-2026

### Nuevo

- **El vestidor y la tienda de Nori** (N-10, T-028):
  - `VestidorNori`, debajo del selector de fases de la pantalla de Nori: una
    fila por sitio con «Nada» y las prendas que tienes, que se ponen y se
    quitan con `Equipamiento.equiparPrenda`/`desequiparPrenda`. Sale del
    inventario que la pantalla ya pide, nunca del catálogo: una prenda que
    ya no se vende sigue siendo tuya. Una prenda que no se ve en la fase de
    ahora avisa: «Se verá cuando Nori sea cría».
  - La tienda gana la sección «Nori»: las prendas a la venta hoy, por
    colección, con una Nori pequeña que la lleva puesta, el precio de la
    oferta de hoy («Gratis», «Hasta el 6 ene»; si se solapan, la de inicio
    más reciente, como el backend), «Tuyo» y «Probar» (Nori en
    grande con la prenda, sin llamar al backend). Sin `ofertas`, el precio de
    siempre; con todas en otros días, no sale (`precioEnTienda`,
    `models/precio_tienda.dart`).
  - Un 409 al comprar (fuera de temporada, actualizar la app o ya es tuyo)
    dice «No se ha podido comprar. Hemos puesto la tienda al día.»
    (`tiendaCompraRechazada`) y recarga la tienda.
  - Colección ya no enseña las prendas.
  - La descripción del gorro de Papá Noel ya no dice «solo por unos días»:
    se regala toda la Navidad y es tuyo para siempre (Quim, 18-nov).
  - `TiendaScreen` gana seams de test (`obtenerSaldo`, `obtenerCatalogo`,
    `obtenerInventario`, `comprar`, `ahora`), y `equiparTema`,
    `equiparAvatar` y `desequiparAvatar` pasan por los de `Equipamiento`
    (en producción, lo mismo que antes).
- **Nori vestida** (N-9, T-027): `NoriVestida` pinta a Nori con lo que lleva
  puesto, por capas sobre la canónica (cuerpo, prenda de cuerpo, de cabeza y
  brote, que una prenda sube u oculta), dentro de la animación. Sale vestida
  en la pantalla de Nori (también las miniaturas de las fases) y en la mini
  Nori de Hoy; sin prendas, exactamente como antes. El lector oye «Lleva: …».
  El manifiesto del arte pasa a ser uno para toda la app
  (`manifiestoArteNotifier`), para la nieve y las prendas. Los 24 cuerpos y
  brotes de la canónica entran en el `pubspec.yaml` (unos 3,5 MB más).
- **El terrario nevado** (Nori vestida, N-11, T-026): `TerrarioIdentidad`
  gana `nieve` (por defecto `false`): un manto quieto sobre el suelo en las
  tres formas (a lápiz en Dulce) y copos que caen, que se paran con «reducir
  animaciones». La pantalla de Nori carga el manifiesto del arte, sin
  esperarlo, y pone la nieve entre sus fechas (la fecha del móvil). Sin
  manifiesto en el servidor, no hay nieve.
- **Nori canónica** (Nori vestida, N-1 y N-2): `assets/mascota/canonica/`,
  los 12 dibujos de Nori separados en cuerpo y brote, con su geometría
  (`docs/funcionamiento/nori-canonica.md`), y `tool/nori_canonica/`, el
  script que los separa y la hoja de revisión del arte. Las apps las usan
  desde N-9 (ver «Nori vestida»).
- **`ImagenMascota`** (`widgets/imagen_mascota.dart`) y
  `ladoOriginalMascota`: una ilustración de Nori descodificada a
  `tamaño × densidad × margen` píxeles, nunca más de 1024 (Nori vestida,
  N-3).
- **La pantalla negra en el contrato:** `Nori_<fase>_<estado>_pantalla.png`
  y su caja (`pantalla`) en `geometria.json`. Ninguna prenda entra en ella;
  su borde puede tocar el canto (regla del arte del 16-nov).
- **El arte de las prendas se descarga** (Nori vestida, N-8, T-021):
  `ArtePrendasService` (`services/arte_prendas_service.dart`) y
  `ManifiestoArte`/`PrendaArte` (`models/manifiesto_arte.dart`). El
  manifiesto (`/arte/manifiesto-v1.json`) y las imágenes WebP se bajan del
  servidor y se guardan en disco; sin red, el último manifiesto bueno, y si
  no hay ninguno, Nori sin prendas. Nada lanza. Ver
  `docs/funcionamiento/arte-prendas.md`.
- **Textos de Nori vestida** (N-12, T-020), en es, en y pt: las cuatro
  prendas y sus descripciones, las colecciones Invierno y Navidad
  (`CatalogosCore.coleccion`), los sitios y los textos del vestidor y de la
  tienda.
- **`tool/nori_canonica/publicar_arte.py`** (Nori vestida, N-13): deja la
  carpeta `arte/` lista para el servidor: cada PNG de una prenda revisada en
  WebP (alfa sin pérdida, comprobado al descodificar; color a calidad 90),
  con la huella de sus píxeles en el nombre, y el manifiesto
  `manifiesto-v1.json` con la prenda añadida (sin tocar las demás) y la
  nieve, si se pide. Ver `docs/funcionamiento/arte-prendas.md`.
- **`tool/nori_canonica/sacar_prenda.py`** (Nori vestida, M-8): saca la
  prenda de una imagen de IA, la alinea con el cuerpo canónico y deja el PNG
  final con un informe, una imagen de control y su `prenda.json`.
- **Las prendas puestas** (Nori vestida, N-7): `theme/prendas.dart`
  (`sitiosPrenda`, `prendasEquipadasNotifier` y `aplicarPrendasEquipadas`),
  y en `Equipamiento`, `equiparPrenda` y `desequiparPrenda`. Lo puesto sale
  del inventario (la `categoria` del producto es el sitio), con copia local
  por usuario para cuando no hay red. Temas y avatares, igual que antes.
- **`versionCore`** (`lib/version_core.dart`, Nori vestida N-6): la versión
  del core, que el catálogo de productos y la compra mandan en
  `X-Norday-Core`. Un test vigila que es la del `pubspec.yaml`. Un backend
  anterior ignora la cabecera.

### Cambia

- **Textos de Nori** (M-3, acordado con marketing el 16-nov): el ánimo
  triste pasa de «te echa de menos» a «te espera» («waiting for you», «à tua
  espera»), sin culpa. Nori es chico: «O Nori cresceu», «comida para o
  Nori», «passa de cria a adulto» y «Give him a name».
- `MascotaAnimadaViva` (y con ella `MiniMascota`, `NoriMarca` y la pantalla
  de Nori), el selector de fases de `MascotaScreen` y `AvatarUsuario` sin
  avatar ya no descodifican el PNG de 1024 × 1024 entero (4 MB por imagen):
  lo piden a su tamaño en pantalla. `MascotaAnimadaViva` deja un margen de
  1,25 para el estirón de la respiración y el squish.
- **Seis Nori a todo color, sin escalones** (pedido de marketing, 18-nov): los
  4 huevos y la cría triste y la dormida dejan de ser de paleta (256 colores)
  y ya no tienen escalones de color en el cuerpo. **Los huevos, sin la sombra
  pegada debajo** (decisión de Quim): ninguna otra fase la tenía y en los
  fondos oscuros parecía una neblina. Su canónica y `geometria.json`,
  regeneradas: la caja del cuerpo de los huevos acaba en y=853 (antes 891).
  Pesan más (de unos 80 KB a 170-400 KB cada una, 1,4 MB en total),
  comprimidas sin pérdida.
- **El token de avisos se reenvía una vez con la cabecera de la app**
  (T-019): `NotificacionesService` apunta lo enviado en
  `fcm_token_enviado_v2_<usuarioId>` y borra la clave antigua. Un móvil que
  envió su token antes de que el backend guardara uno por app (V24), sin
  `X-Norday-App`, lo vuelve a enviar una sola vez al actualizar la app, y su
  fila de `usuario_dispositivo` deja de faltar.
- **Cerrar sesión quita el token de avisos de esta app** (T-004b):
  `ApiServiceCore.logout()` pide al backend, antes de borrar la sesión, que
  quite el token que `NotificacionesService` tiene apuntado como enviado
  (`quitarFcmToken`, `POST /usuarios/{id}/fcm-token/quitar`, con la cabecera
  de la app; solo lo quita si sigue siendo el de este móvil). Tope de 3 s y
  sin bloquear la salida; deja de escuchar las renovaciones. La sesión
  caducada y la cuenta eliminada no llaman al backend. Necesita el backend
  con T-004a.

### Arreglado

- **`BurbujaFlotante` ya no lanza en áreas pequeñas** (T-003a): el recorrido
  de cada eje se protege antes de usarlo como límite de `clamp`, divisor o
  tamaño. Eran los 11 cierres de Crashlytics al arrastrar a Nori en
  pantallas bajas.

### Compatibilidad

- **Dependencia nueva: `path_provider: ^2.1.5`** (la caché del arte, T-021).
  Las apps la reciben sola con `flutter pub upgrade norday_flutter_core`.
- **Los 24 cuerpos y brotes de la canónica entran en el `pubspec.yaml`**:
  unos 3,5 MB más en cada app.
- Ninguna firma pública existente cambia. `MascotaAnimadaViva` gana
  `vestida` (por defecto `false`) y `TerrarioIdentidad`, `nieve` (por
  defecto `false`).
- Necesita el backend con V28 a V30 (ofertas, una prenda por sitio y la
  versión mínima del core) para que salgan las prendas; con uno anterior, la
  tienda y Colección se ven como antes.

## 0.55.0 — 15-nov-2026

### Nuevo

- **`TextosApp`** (`l10n/textos_app.dart`): cada app registra en `main()` su
  nombre, el lema del login, el texto de la actualización obligatoria y el de
  borrado de cuenta (`TextosApp.registrar(...)`). Lo que no registre cae en
  un texto neutro del core.
- **Sesión de concentración con bloqueo suave**:
  - `SesionConcentracion`, `EstadoSesion`, `MotivoPerdida`, `ReglasSesion`
    y `generarClave()` (`services/sesion_concentracion.dart`): la máquina de
    estados pura.
  - `SesionConcentracion.versionFormato` (1), `marcarSalidaPendiente`,
    `quitarSalidaPendiente` y `salidaPendienteMonoMs`.
  - `MotorSesion`, `FuenteReloj`, `FuentePantalla`, `AvisosSesion` y
    `AvisosSesionNulos` (`services/motor_sesion.dart`): ciclo de vida,
    persistencia, recomposición y avisos. `MotorSesion.avisarDesbloqueo()`
    (la app lo llama desde un receptor de `ACTION_USER_PRESENT`) y el
    parámetro `intervaloVigilancia` (2 s): en `paused` con la sesión
    corriendo se consulta la pantalla periódicamente. Sin servicio en primer
    plano no hay garantía completa: Android puede congelar la app.
  - `AroCuentaAtras` (`widgets/aro_cuenta_atras.dart`).
  - Textos: `sesionAvisoSalir`, `sesionAvisoGraciaTitulo`,
    `sesionAvisoGraciaCuerpo`, `sesionAvisoFinTitulo`, `sesionAvisoFinCuerpo`
    y `aroCuentaAtrasEtiqueta` (es, en, pt).

### Cambia

- `appTitulo`, `loginTagline`, `actualizacionTexto` y `perfilEliminarCuerpo`
  pasan a ser la caída neutra («Norday» y frases sin dominio). Las claves
  siguen existiendo. **Una app que no registre sus textos con `TextosApp`
  verá los neutros**: Norday Habits tiene que registrarlos al subir a esta
  versión.
- **`appTitulo` vale ahora «Norday», no «Norday Habits».** Quien lo lea
  directamente —por ejemplo, `onGenerateTitle` del `MaterialApp`, como hace
  hoy Norday Habits— verá «Norday» en el título de la tarea (Recientes)
  hasta que use su propio texto.
- `ApiServiceCore.actualizarFcmToken` manda la cabecera `X-Norday-App` con
  `ApiServiceCore.appId` (sin ella si `appId` está vacío), para que el
  backend guarde un token de avisos por app.

### Arreglado

- **`VersionMinimaService.vigilarAlVolver()` ya no comprueba en el arranque.**
  Escuchaba `onResume`, que en un arranque en frío de Android también salta
  (de ningún estado directamente a `resumed`): era una segunda petición
  además de la del splash y, con el proceso lanzado en segundo plano,
  fallaba por red. Ahora se ignora la primera llegada a primer plano, salvo
  que la app ya estuviera en `resumed` al empezar a vigilar. Volver del
  segundo plano y volver de `inactive` (cortina de notificaciones, diálogo
  del sistema) siguen comprobando. No se usa `onRestart` porque solo salta
  en `paused` → `hidden` y perdería las vueltas desde `inactive`.
- El log `Versión mínima: no se pudo comprobar` incluye el `cuerpo` de la
  `ApiException` (la causa real: DNS, TLS, el cuerpo de un 5xx).
  `ApiException.toString()` no cambia: lo que no se captura acaba en
  Crashlytics y no debe llevar cuerpos.
- `VersionMinimaService.reiniciarParaTest()` (`@visibleForTesting`), para
  los tests del ciclo de vida.

### Reglas de la sesión que conviene saber

- **Reinicio:** al recomponer, una sesión activa se da por perdida
  (`MotivoPerdida.reinicio`) si el reloj monótono está por debajo del
  inicio o si el instante de arranque del móvil (hora de pared menos
  monótono) se ha desplazado más de 5 minutos
  (`ReglasSesion.toleranciaArranque`). Eso incluye **cambiar la hora a mano
  más de 5 minutos con el proceso muerto** durante una sesión.
- Una marca provisional de salida (proceso muerto entre las dos consultas
  de pantalla) cuenta como salida al recomponer.

### Compatibilidad

- Ninguna firma pública existente cambia. Sin dependencias nuevas.
