# Widget de Nori: los datos que deja el core

`WidgetNori` (`lib/services/widget_nori.dart`) guarda, con el paquete
`home_widget`, todo lo que necesita el widget nativo de Nori (T-009, en la app,
en Kotlin) para pintarse sin abrir la app, también al cambiar de día.

**El widget no calcula nada.** El ánimo de cada día lo da el backend (decisión
de Quim, 13-nov); las frases, los colores y los textos ya vienen resueltos. Así
su Nori es siempre la de la app.

No sabe de hábitos: solo habla de progreso (`hechos` de `total`).

## Cómo se usa

- `WidgetNori.iniciar(nombreAndroid: '…')` — lo llama la app (T-009) con el
  nombre del proveedor del widget. **Hasta que alguien lo llame no escribe
  nada**: `conocimiento_app_mobile` no lo llama nunca y no se entera.
- **Varios receptores** (un widget por tamaño: 2×1, 2×2 y 4×2):
  `WidgetNori.iniciar(nombresAndroid: [...])`. Si viene, manda sobre
  `nombreAndroid` (que se queda para Focus y Habits de hoy) y cada repintado
  llama a `HomeWidget.updateWidget` una vez por nombre, con el mismo criterio de
  nombre completo/corto. `anclar` (sin tamaño) y `puedeAnclar` usan el primero
  de la lista; `tieneWidget` mira todos. Con `receptoresPorTamano` ver «Los tres
  tamaños».
- Estático, como `NotificacionesService`. Los seams de test (`guardarClave`,
  `repintar`, `ahora`, `reiniciarParaTest`, `pendiente`) están en la clase.
- **Nunca lanza.** Cualquier error se traga y se escribe con `debugPrint`.
- Las escrituras van en cola, en el orden en que ocurren los cambios.
- `nombreAndroid` puede ser el nombre de la clase del receptor (a `home_widget`
  le toca anteponerle el `applicationId`) o su **nombre completo con el
  paquete**. **Las apps con flavors que cambian el `applicationId` tienen que
  pasar el completo.** Ejemplo, Habits:
  `com.norday.habitos.widget.NoriWidgetReceiver`; su flavor `prueba` cambia el
  `applicationId` (`com.norday.habitos.prueba`) pero las clases de Kotlin siguen
  en `com.norday.habitos`, y con el nombre corto buscaría
  `com.norday.habitos.prueba.widget.…` y no lo encontraría.
- Tras cada cambio guardado pide el repintado con `HomeWidget.updateWidget`:
  si `nombreAndroid` lleva algún punto, con
  `qualifiedAndroidName: nombreAndroid`; si no, con
  `androidName: nombreAndroid` (`WidgetNori.parametroDeRepintado` lo decide).
- Los textos se resuelven sin `BuildContext`: `lookupNordayCoreLocalizations`
  con `IdiomaService.localeNotifier.value`.

## Quién escribe cada clave y cuándo

| Cuándo | Qué escribe |
|---|---|
| `iniciar` | identidad (`nori_identidad` y colores) y textos/frases, en el idioma actual |
| Cada lectura correcta de `ApiServiceCore.getMascota` | `nori_sesion`=`true`, `nori_fecha`, `nori_fase`, `nori_nombre`, `nori_animo`, `nori_animos_siguientes`, `nori_asset_*` |
| Cambia `progresoDiaNotifier` y su `fecha` es **hoy** | `nori_hechos`, `nori_total`, `nori_avance`, `nori_progreso_fecha`, `nori_habitos_hoy`. Si no es hoy (el usuario mira otro día de la tira), se ignora |
| Cambia `identidadEquipadaNotifier` | `nori_identidad` y los seis `nori_color_*` |
| Cambia `IdiomaService.localeNotifier` | las cinco `nori_frase_*` y los seis `nori_texto_*` |
| `ApiServiceCore._limpiarSesionLocal` (`logout`, cuenta eliminada, sesión caducada en marcha y token caducado al arrancar) | borra **todas** las claves y deja `nori_sesion`=`false` |

## El contrato (lo que lee T-009)

| Clave | Tipo | Qué es |
|---|---|---|
| `nori_sesion` | bool | Si hay sesión y datos de Nori |
| `nori_fecha` | String `yyyy-MM-dd` | El día al que se refieren `nori_animo` y el progreso (el de la última lectura) |
| `nori_fase` | String | `HUEVO`, `CRIA` o `ADULTO`: el campo `fase` (la elegida), nunca `faseReal`. Sin campo, `HUEVO` (como `MascotaScreen`) |
| `nori_nombre` | String | Nombre de Nori, o vacío |
| `nori_animo` | String | Ánimo de `nori_fecha` (`animo`, con `animoDeMascota`: si no viene, `estado`; sin ninguno, `triste`, como `assetMascota`) |
| `nori_animos_siguientes` | String | JSON tal cual llega de `animosSiguientes`; `[]` si el backend no lo manda |
| `nori_asset_dormida`, `_feliz`, `_exultante`, `_triste` | String | La ruta de `assetMascota(fase: …, estado: …)` para la fase guardada |
| `nori_imagen_dormida`, `_feliz`, `_exultante`, `_triste` | String | Ruta **absoluta** del PNG de Nori vestida y recortada de cada cara (ver «El retrato de Nori»). Si falta, usar `nori_asset_*` |
| `nori_imagen_fase` | String | La fase (`HUEVO`, `CRIA`, `ADULTO`) con la que se dibujaron los cuatro PNG |
| `nori_imagen_cuarto` | String | Ruta **absoluta** del PNG (640 × 640) del cuarto sin techo y sin Nori (ver «El cuarto del widget»). Si falta, el widget usa su fondo de siempre |
| `nori_habitos_hoy` | String (JSON) | Los hábitos de hoy, `[{"n": "Leer 10 min", "h": true, "i": 7, "t": true, "c": 1, "m": 3}, …]`: como mucho 20 (`maxHabitosHoy`), en el orden en que la app los publicó (pendientes primero); `[]` sin hábitos. `n` nombre, `h` hecho, `t` si un toque lo marca (true) o solo abre la app (false), siempre presente. `i` (id del hábito), `c` (completados) y `m` (meta, para el aro a medias «1/3») faltan —clave ausente, no `null`— cuando la app no los publica. Misma fecha que `nori_progreso_fecha` |
| `nori_hechos`, `nori_total` | int | Progreso de hoy |
| `nori_avance` | double | De 0 a 1, el mismo `avance` de `ProgresoDia` |
| `nori_progreso_fecha` | String `yyyy-MM-dd` | El día del progreso guardado |
| `nori_identidad` | String | Código de la identidad equipada (`TEMA_PROFUNDIDAD`…) |
| `nori_color_fondo`, `_superficie`, `_acento`, `_texto`, `_texto_suave` | int (ARGB) | Colores de esa identidad: `tokens.bg`, `surface`, `primary`, `text`, `textMuted` |
| `nori_color_exito` | int (ARGB) | `tokens.success` de la identidad equipada: lo hecho en el widget (en Neotokyo+, el cian `#00E5FF`). Sin ella, el widget usa `nori_color_acento` |
| `nori_color_tinta_exito` | int (ARGB) | `tokens.tintaExito`: lo que va ENCIMA de `nori_color_exito` cuando es relleno (el check). Blanco salvo en Neotokyo+ (`#00141A`; el blanco sobre el cian da 1.54). Sin ella, blanco |
| `nori_frase_dormida`, `_feliz`, `_exultante`, `_triste`, `_huevo` | String | `mascotaAnimoAtencion`, `mascotaAnimoFeliz`, `mascotaAnimoExultante`, `mascotaAnimoTriste` y `mascotaAnimoHuevo`, en el idioma de la app |
| `nori_texto_empieza`, `nori_texto_sin_sesion`, `nori_texto_todo_hecho`, `nori_texto_progreso`, `nori_texto_progreso_corto`, `nori_texto_accesible` | String | Textos del widget, ya traducidos |

### Detalles que el widget debe saber

- **Marcadores sin sustituir.** `nori_texto_progreso`, `_progreso_corto` y
  `_accesible` se guardan con `{hechos}`, `{total}` y (el accesible) `{frase}`
  tal cual: lo que cambia cada día lo rellena el widget nativo. `{frase}` es
  la `nori_frase_*` del ánimo (o `nori_frase_huevo` si `nori_fase` es `HUEVO`,
  como `MensajesMascota.contexto`).
- **Las rutas de los dibujos son las de Flutter dentro del paquete del core**:
  `assets/mascota/Nori_{fase}_{estado}.png`, relativas a
  `packages/norday_flutter_core/`. El widget nativo debe resolverlas desde los
  assets de Flutter de la app, no como recursos de Android.
- **Nori vestida**: el widget usa `nori_imagen_<ánimo>` (el PNG que dibuja el
  core, con la ropa puesta y recortado) si existe y, si no, `nori_asset_<ánimo>`
  (Nori sin prendas). Ver «El retrato de Nori».
- **Siete días**: `nori_animos_siguientes` trae los de los días siguientes; más
  allá, el widget se queda con el último.
- **El progreso puede ser de ayer.** `nori_progreso_fecha` dice a qué día
  pertenece; si no es hoy, el widget no debe enseñarlo como de hoy.
- **Tras cerrar sesión no queda ningún texto** (se borra todo, incluido
  `nori_texto_sin_sesion`): el widget necesita un texto de respaldo propio para
  `nori_sesion` = `false`. Los textos y la identidad vuelven en el siguiente
  `iniciar` o cambio de idioma/identidad.

## El retrato de Nori

(`lib/services/retrato_widget_nori.dart`, T-009i.) El Kotlin no ve las prendas
—se bajan dentro de la app—, así que el core dibuja la Nori del widget.

- **Qué:** las cuatro caras (dormida, feliz, exultante, triste) para la fase
  de la última lectura, con las prendas puestas. Se compone con `dart:ui`
  (`PictureRecorder` y `Canvas`), no con `renderFlutterWidget`, que pinta en un
  fotograma y saldría sin ropa. La decisión de capas es la de `NoriVestida`
  (`capasNori`, `lib/theme/capas_nori.dart`): cuerpo canónico, prendas en el
  orden de `ordenCapasPrenda`, brote encima (salvo que una prenda lo oculte) y
  subido `subidaBrote`. Una prenda que no se puede traer no se pinta.
- **Cuándo:** tras `alLeerMascota` (en la misma escritura y el mismo repintado
  que los datos) y cuando cambian `prendasEquipadasNotifier` o
  `manifiestoArteNotifier`, siempre por la cola. No se repite si la firma (fase,
  prendas puestas y rutas de prenda pintadas) es la misma; una prenda que faltó
  cambia la firma y se reintenta.
- **Dónde:** `<getApplicationSupportDirectory()>/widget_nori/nori_<ánimo>.png`,
  512×512, escrito primero como `.part` y renombrado. Las cinco claves
  (`nori_imagen_*`) se escriben juntas y solo con los cuatro ficheros
  guardados; si algo falla se borran y el widget vuelve a `nori_asset_*`.
  `alCerrarSesion` borra también la carpeta.
- **Recorte común:** se calcula una sola caja con todo lo no transparente
  (alfa > 8) de las cuatro caras, cuadrada, centrada, sin salirse del lienzo y
  con un 4 % de margen; las cuatro se recortan con ella, para que Nori no
  cambie de sitio al cambiar de ánimo.

## El cuarto del widget

(`lib/services/cuarto_widget_nori.dart`, T-165.) El widget nuevo pone a Nori en
un rincón de su cuarto; el Kotlin no ve el cuarto, así que el core lo dibuja.

- **Qué:** el cuarto **sin techo y sin Nori**, con lo puesto en la casa
  (`casaEquipadaNotifier`) y el exterior del momento (`estadoExterior(ahora)`).
  Se compone con `dart:ui` como el retrato, con la geometría de la pantalla de
  referencia (`GeometriaCuarto`): exterior en el hueco del cristal, pared (con el
  hueco) y suelo, y las piezas de la ventana, cortina, librería, planta, lámpara
  de leer, sillón, mesilla, despertador, cama y alfombra, de atrás adelante. Sin
  sombras, sin luces y sin lámpara de techo (cuelga de un techo que no está).
  Pared o suelo sin arte, color liso.
- **Recorte:** cuadrado del ancho del cuarto, desde 8 px de referencia sobre la
  ventana; PNG de **640 × 640**.
- **Cuándo:** tras `alLeerMascota` (en la misma escritura y repintado) y cuando
  cambian `casaEquipadaNotifier` o `manifiestoArteNotifier`, siempre por la
  cola. No se repite si la firma (lo puesto, el exterior y las rutas pintadas)
  es la misma.
- **Dónde:** `<getApplicationSupportDirectory()>/widget_nori/cuarto.png`, primero
  `.part` y luego renombrado. `nori_imagen_cuarto` solo con el fichero escrito;
  si algo falla, la clave se borra y el widget usa su fondo de hoy.
  `alCerrarSesion` borra la clave y la carpeta.

## Qué falta

- El widget nativo y su llamada a `iniciar` (T-009, en la app).
- Que el backend mande `animosSiguientes` (T-008a/T-008c); mientras tanto se
  guarda `[]`.

## Ofrecer el widget desde la app

Casi nadie añade un widget si la app no se lo ofrece. El core pone lo
compartido; **dónde y cuándo se ofrece lo decide la app** (Menú, tras el primer
cierre del día, tarjeta del lunes; nunca a quien ya lo tiene).

Tres funciones de `WidgetNori`, que **nunca lanzan**:

- `puedeAnclar()` → `Future<bool>`: `false` sin `iniciar`, fuera de Android o si
  el móvil no deja anclar; si no, lo que diga `home_widget`.
- `anclar({TamanoWidgetNori? tamano})` → `Future<bool>`: pide al sistema anclar
  el widget del receptor de ese tamaño (si hay `receptoresPorTamano`) o, si no,
  el primero de `iniciar`, con el mismo criterio de nombre que el repintado
  (`parametroDeRepintado`). `true` si se pudo pedir; el sistema enseña su
  diálogo y aquí no se sabe si la persona acepta.
- `tieneWidget()` → `Future<bool>`: si hay puesto un widget de **cualquiera** de
  los receptores (`getInstalledWidgets`; compara con el nombre completo o, si se
  pasó el corto, con que la clase acabe en `.<nombre>`). Quien solo tiene el 4×2
  cuenta como que lo tiene. `false` si no se puede saber.
- `tamanosPuestos()` → `Future<Set<TamanoWidgetNori>>`: de qué tamaños hay
  widget puesto. Vacío sin `receptoresPorTamano` o si no se puede saber.

### Los tres tamaños

`enum TamanoWidgetNori { pequeno, mediano, grande }` (2×1, 2×2, 4×2).
`iniciar(receptoresPorTamano: {…})` dice qué receptor es cada uno; es opcional y
**sin él todo va como antes** (Focus no lo pasa). Los receptores que se
repintan son sus valores, en el orden de `nombresAndroid` si también llega y, si
no, mediano, pequeño, grande (el primero es el que ancla `anclar()` sin tamaño).
`WidgetNori.tamanosDisponibles` los lista (vacío sin el mapa) y
`WidgetNori.rutaCuartoCompuesto` da el PNG del cuarto que se guarda para el
widget (o `null`), que la hoja usa de fondo de los dibujos.

Seams de test: `sistemaPermiteAnclar`, `pedirAnclar`, `clasesInstaladas` y
`esAndroid`; `reiniciarParaTest` los restaura.

### La hoja

`HojaWidgetNori.mostrar(context, origen: …, conAhoraNo: false)`
(`lib/widgets/hoja_widget_nori.dart`) abre una hoja inferior (desplazable):

- **Con `tamanosDisponibles`** (T-256a): «Nori en tu pantalla de inicio»,
  «Elige el tamaño. Puedes poner más de uno.» y una tarjeta por tamaño que la
  app ofrezca (radio accesible: `Semantics(inMutuallyExclusiveGroup, checked,
  button)`; toda la tarjeta se toca), cada una con su dibujo a escala, el
  nombre con la medida («Grande · 4×2») y una línea. Al abrir va elegido el
  **Grande** si la app lo ofrece (el que se pulsa desde fuera de la app, con la
  etiqueta «Marca desde aquí»); si no, el **Mediano**; si no, el primero.
  **Habits, en la 2.0, ofrece solo Pequeño y Mediano** (el 4×2, apagado: su
  receptor con `enabled="false"` y `widgetGrandeDisponible = false` en la app). La elegida lleva el filo en `primary` (con
  el resplandor en Neotokyo+); las otras, el filo apagado. Con letra ≥ 1,3 (o
  si no cabe a 320 dp) el dibujo va encima del texto.
- **Los dibujos** son de Flutter (el nativo no se puede pintar aquí): fondo del
  cuarto compuesto o `surface2`; `NoriVestida` feliz con su ropa; las cifras de
  `progresoDiaNotifier`; en el grande, los tres primeros de
  `ProgresoDia.habitos` (o tres rayas grises). Sin semántica: la dan los textos
  de la opción.
- **La línea del grande** habla de hábitos en Habits, y el core no puede: la
  neutra del core es «Tu lista de hoy. Márcala sin abrir la app.»
  (`hojaWidgetLineaGrande`) y la app pone la suya con
  `TextosApp.registrar(widgetGrande: …)` (punto de extensión 11).
- **Sin el mapa** (otra app): un solo dibujo con «3 de 5» y el texto de
  siempre.
- El botón es «Añadir a la pantalla de inicio» (`hojaWidgetAnadirInicio`) y
  ancla el tamaño elegido (`anclar(tamano:)`). Si no se puede anclar, o
  `anclar` devuelve `false`, salen los tres pasos a mano (la lista se sigue
  viendo; el paso 3 dice «Arrastra el de 4×2 donde quieras» con el tamaño
  elegido) y «Entendido»;
- con `conAhoraNo`, un «Ahora no» discreto.

Devuelve `ResultadoHojaWidget`: `anadir` (se pidió el anclaje), `ahoraNo`, o
`cerrada` (deslizar, tocar fuera, atrás o «Entendido»).

### Eventos

`AnalyticsCore`, con `origen` puesto por la app (`menu`, `cierre_dia`,
`semana`…): `widgetOfrecido` → `widget_ofrecido` al abrirse;
`widgetAnadirPulsado` → `widget_anadir_pulsado`; `widgetAhoraNo` →
`widget_ahora_no`. `widgetAnadirPulsado(origen, {tamano})` manda además
`tamano` (`pequeno`, `mediano` o `grande`) cuando la hoja ofrecía tamaños.
