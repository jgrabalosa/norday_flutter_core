# Los puntos de extensión

La sesión con bloqueo suave (`FuenteReloj`, `FuentePantalla`, `AvisosSesion`)
está en `sesion-concentracion.md`.

1. **`LoginScreen.destinoTrasLogin`** y **`PerfilScreen.destinoTrasLogin`** —
   `Widget Function(BuildContext, bool mostrarOnboarding)`. El paquete no sabe
   cuál es la pantalla principal de cada app. Con
   **`BienvenidaScreen.destinoTrasInvitado`**, a dónde va quien empieza sin
   cuenta (`cuenta-invitado.md`).
2. **`CatalogosCore.registrarLogrosDeDominio`** — la app le pasa sus logros
   (nombres y descripciones) al arrancar. Aquí viven los logros que no saben
   de dominio: `BIENVENIDO`, `PRIMEROS_PASOS`, `LOGIN_GOOGLE`, los tres de
   identidad (`IDENTIDAD_PROFUNDIDAD`, `IDENTIDAD_NEOTOKYO_PLUS`,
   `IDENTIDAD_DULCE`), los dos de la mascota (`MASCOTA_CRIA`,
   `MASCOTA_ADULTO`) e `INTERACCION_RESENA` (retirado el 24-ago-2026). Desde
   T-088 también los de Habits y Focus (ver
   `excepciones-motor-disparadores.md`): ya no hace falta registrarlos.
   Sirve para los que el core no tiene (los de Conocimiento). Si el core ya
   traduce un código, manda el core.
   **`CatalogosCore.registrarProductosDeDominio`** hace lo mismo con los
   productos propios de una app: `nombres`, `descripciones` y `usos`. `usos`
   lo leía Colección (retirada en T-262) en vez del botón «Usar»; hoy
   `CatalogosCore.productoUso` no tiene ningún llamador en el core. Norday
   Habits registra así la pausa (`PAUSA_HABITO`). Si el core traduce el mismo
   código, manda el core.
3. **`nordayNavigatorKey`** (`navegacion.dart`) — cada app se lo pasa a su
   `MaterialApp` en vez de declarar el suyo. Lo usa `CelebracionService`, que
   puede dispararse desde cualquier sitio. Qué abre su «Ver mis logros» lo
   pone la app: **`CelebracionService.alVerLogro`** (con el código) o
   `alVerLogros` (`logros.md`).
4. **`MascotaScreen.ayudaAnimo`** y **`MascotaScreen.ayudaXp`** — `Widget?`.
   El core deja el hueco de la ayuda y la app pone el texto, porque explicar
   por qué Nori está como está o de dónde sale la XP es hablar del dominio.
   Si son `AyudaCampo`, dentro del cuarto (`EnElCuarto`) se pintan con la
   paleta del cuarto sin que la app haga nada (T-178a).
   **`MascotaScreen.alCompartir`** — `Future<void> Function(DatosNori)?`: con
   él sale el botón de compartir; la app captura `TarjetaNori` y la comparte
   (ver `tarjeta-nori.md`).
   **`MascotaScreen.alCambiarHojaAbierta`** — avisa de que se abre o se cierra
   una hoja del cuarto, para que la app esconda sus pestañas (`casa-nori.md`).
   **`MascotaScreen.intentarPista`** — `Future<bool> Function(String id)?` — y
   **`MascotaScreen.cerrarPista`** — `void Function(String id)?` (T-207): las
   dos pistas de la primera vez del cuarto. Los ids son `PistasCuarto.cuarto`
   (burbuja `pista_cuarto` sobre los botones, al pintar el cuarto cargado sin
   hoja) y `PistasCuarto.primeraComida` (burbuja `pista_primera_comida` en el
   pie de la hoja Comer, sobre el libro, tras una comida que va bien con el
   libro a 0 probadas). El core solo pregunta: la app decide si sale (una vez
   por cuenta, como mucho una al día, nunca con la guía) y, si dice `true`, la
   apunta como vista. Sin `intentarPista` no sale ninguna. `cerrarPista` avisa
   de que se fue (tocada, un botón, abrir una hoja o cerrar la de Comer).
5. **`EleccionIdentidadScreen.alElegir`** — qué hace la app cuando el usuario
   ha elegido su identidad gratis en el onboarding.
6. **El progreso del día**: la app publica cuántos hay y cuántos hechos con
   `publicarProgresoDia` (y `limpiarProgresoDia`), y monta en su lista de
   Hoy la figura de la identidad: `ConstelacionDelDia` (Profundidad, D-166),
   `LetreroDelDia` (Neotokyo+) o `RamoDelDia` (Dulce), cada una con su
   `alto` (D-41). Puede pasar además
   el `avance` del día, de 0 a 1 con lo hecho a medias; sin él vale
   `hechos / total`. El core no sabe qué se cuenta. Si la app ha iniciado
   `WidgetNori`, el progreso **de hoy** también llega al widget de Nori (ver
   `widget-nori.md`); el de otro día de la tira se ignora.
7. **El cierre del día**: la app monta `CapaCierreDelDia` y llama a
   `mostrarCierreDelDia(titulo:, despedida:)` con los textos ya traducidos,
   cuando se completa lo último del día. La app decide cuándo y cuántas veces
   (Norday Habits: una vez al día por usuario, nunca en el onboarding). Hoy
   hace algo en las tres: en Profundidad (las estrellas, que entran una a una
   en grande y se realzan en `duracionConstelacionCierre`), en Dulce (el ramo de todas las flores, a grafito como en Hoy, que
   se colorea y se ata en `duracionRamoCierre`) y en Neotokyo+ (el letrero de
   neón, un tubo por hábito, que la ceremonia enciende en grande; los textos
   esperan a `duracionEncendidoLetrero`). El ramo de la lista queda
   debajo del velo y, al irse, ya está en su estado final. **Compartir
   (T-041):** `mostrarCierreDelDia` acepta `textoCompartir` (ya traducido) y
   devuelve `Future<ResultadoCierreDelDia>` (`cerrado`, `compartir`). Con
   texto sale un botón centrado bajo la despedida (a lápiz en Dulce,
   achaflanado en Neotokyo+), con el mismo bloqueo que el toque de cerrar, y
   el nodo del lector gana la acción «Compartir»; pulsarlo cierra y devuelve
   `compartir`, cualquier otro cierre `cerrado`. Sin texto, todo como antes.
   La app (T-043) hace la postal con `FiguraDelDia`. El letrero de la
   lista espera apagado mientras dura la ceremonia y se enciende al ritmo del
   velo que se va (si no, se veía doble a través del velo: 20-nov-2026); la
   constelación de la lista se va y vuelve con el velo por lo mismo. Lleva lector de pantalla (los tres textos y la acción Cerrar) y vibra al salir el nombre de la constelación. La app envuelve las páginas y la barra con `OcultoAlLectorDuranteCierre` para que el lector no llegue a lo de debajo durante la ceremonia.
8. **`SplashGenerico.rutaImagen`** — el símbolo de cada app. Sin él, el
   splash pinta a Nori (`NoriMarca`). **`rutaMarca`** (T-145): la imagen de
   marca de la app abajo, centrada, como la `branding` de
   `flutter_native_splash`; asset de la app, sin `package:`. Por defecto a
   `anchoMarca` × `altoMarca` = 200 × 80 dp y a `margenInferiorMarca` = 60
   dp del borde de abajo, lo que pinta Android 12+ (AOSP,
   `splash_screen_view.xml` y `starting_surface_brand_image_*`); en Android
   7-11 la app pone `branding_bottom_padding` a lo mismo. Va en un `Stack`:
   el símbolo sigue en el centro de la pantalla. Sin `rutaMarca`, igual que
   antes. El wordmark es opcional: quien enseña la marca no pasa `wordmark`.
9. **`ApiServiceCore.appId`** — la cabecera `X-Norday-App`. Vale `''` por
   defecto: sin él no se manda la cabecera y `VersionMinimaService` no
   pregunta. Cada app lo fija antes de `runApp` (`'habitos'`, `'conocimiento'`,
   `'enfoque'`…). La llevan **todas las peticiones** (`getHeaders()` y las
   cabeceras sin sesión), para que el backend sepa qué app usa cada usuario
   (`usuario_app`) y, además, filtre los dos catálogos, guarde un token de
   avisos por usuario y app (`actualizarFcmToken`, `quitarFcmToken`) y elija
   el correo de bienvenida. Sin cabecera, el backend lo cuenta como
   `habitos`. Una app desconocida para el backend da 400. El catálogo de
   productos y la compra llevan además `X-Norday-Core` con `versionCore`,
   que no depende de la app (ver «Publicar una versión»).
10. **`NORDAY_API_URL`** — la URL del backend, como constante de compilación:
   `--dart-define=NORDAY_API_URL=<url>`. Sin ella, `ApiServiceCore.baseUrl`
   es producción (`https://api.norday.app/api`). Sigue siendo `const`: las
   apps la copian en las suyas (Norday Habits, en `ApiServiceHabitos`).
11. **`TextosApp`** (`l10n/textos_app.dart`) — los textos que dependen de qué
   app es, como `String Function(BuildContext)` ya traducidos: `nombre`
   (wordmark del login), `lemaLogin`, `actualizacionObligatoria` (cuerpo de
   `ActualizacionObligatoriaScreen`), `eliminarCuenta` (primera
   confirmación de `PerfilScreen`) y `widgetGrande` (la línea del widget 4×2 en
   `HojaWidgetNori`). La app llama a `TextosApp.registrar(...)`
   en `main()`, antes de `runApp`; registrar sustituye todos, y lo que
   quede a `null` cae en la caída neutra del core (`appTitulo` «Norday»,
   `loginTagline`, `actualizacionTexto`, `perfilEliminarCuerpo`,
   `hojaWidgetLineaGrande`), que no
   nombra ningún dominio. También `pieBienvenida` (sin registrar, no sale) y
   los del invitado, `invitadoGuardar`, `invitadoPerfil` e `invitadoBorrar`,
   cuya caída sí habla de hábitos (`cuenta-invitado.md`); y `pestanas` (una
   lista de `PestanaDeApp`: icono y texto), las de la vista previa de una
   identidad, que sin registrar son las de Habits; y `muestraIdentidad`
   (`MuestraDeApp`), lo que esa vista enseña encima: la pantalla principal de
   la app en pequeño, pintada con la identidad que recibe y nunca con la
   equipada (`MaquetaPreviewIdentidad.decoracionTarjeta` da la superficie).
   Sin registrar, «Hoy» con dos hábitos. El core lee con `TextosApp.nombreDe(context)` y
   sus hermanos, nunca la clave directamente. El título de la tarea
   (`onGenerateTitle`) es de cada app: no lo pinta el core.
   `TextosApp.noriBienvenida` (`WidgetBuilder?`, T-228) es el Nori de la
   bienvenida: la app pone el suyo de marca; sin registrar, `NoriMarca`.
12. **`PerfilScreen.alCerrarSesion`** — `VoidCallback?`. Lo que hace la app al
   cerrar sesión: el core no sabe a qué pantalla se vuelve (la bienvenida de
   cada app). Con él, el Perfil enseña «Cerrar sesión» sobre «Zona de peligro»,
   y pide confirmar (`confirmarCerrarSesion`) antes de llamarlo. Sin él no hay
   botón, y tampoco sale a un invitado. Antes estaba en el Menú
   (`PanelMenuNorday.cerrarSesion`, retirado en T-264).
