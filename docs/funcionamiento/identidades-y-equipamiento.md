# Equipamiento e identidades

Movido del `CLAUDE.md` (sección «Equipamiento»). Las prendas de Nori están en
`prendas-de-nori.md`.

La fuente de verdad es el backend, no el dispositivo: se lee con
`getInventarioProductos()` y se casa el `codigo` del producto contra
`catalogoIdentidades`. Ningún `productoId` está cableado en el cliente.

Un tema no es sólo color: `catalogoIdentidades` (`theme/identidades_paleta.dart`)
tiene tres identidades, y cada una lleva además tipografía, radios, forma de
superficie, fondo y ritmo de animación (`IdentidadPaleta`, en
`theme/identidad_paleta.dart`):

| Identidad | Código | Títulos | Cuerpo | Forma | Fondo |
|---|---|---|---|---|---|
| Profundidad | `TEMA_PROFUNDIDAD` | Space Grotesk | Manrope | `glass` | cielo estelar, con constelación |
| Neotokyo+ | `TEMA_NEOTOKYO_PLUS` | Chakra Petch | IBM Plex Sans | `chamfer` | ciudad |
| Dulce | `TEMA_DULCE` | Quicksand | Quicksand | `pill` a lápiz | papel claro (y burbujas) |

Dulce escribe a mano, en Caveat y un 25 % más grande (`fontNombres` y
`escalaNombres`), solo los nombres de ítem (`titleMedium`), los botones
(`labelLarge`) y el título de una `OpcionElegible`. Lo que se lee va en Quicksand a 500 (`pesoLectura`): hasta la
D-158 iba todo en Caveat y los párrafos costaban. Un dato que quiera el tamaño de
`labelLarge` (una cuenta, unos minutos, un saldo) va con `estiloDato(context)`.

**La pestaña elegida** de la barra de abajo va en una pastilla, la misma en las
tres apps (`barraNavegacionIdentidad`, `widgets/barra_navegacion.dart`, D-158).

**El cielo de Profundidad** no lleva estrellas grandes debajo de un texto
(D-158): `FondoIdentidad()` es para pantallas de mucho cielo (bienvenida,
sesión, tarjetas de compartir), `FondoIdentidad.conTexto()` para las pestañas y
demás pantallas que se leen, y `FondoIdentidad.habitacion()` para el nivel 2.
Lo mismo en Neotokyo+ con las líneas de neón de las azoteas (`conCantos`): solo
en la ciudad abierta, porque sobre un texto parecían un tachado. Dulce no cambia.

**Son tres.** Alba se eliminó del cliente el 8-oct-2026: ya no está en el
catálogo ni existe `FormaIdentidad.hairline`. En el backend, `TEMA_ALBA`
sigue con `activo = false`.

**Avatares retirados** desde el 15-sep-2026 y borrados del core en T-263: el avatar del usuario es su Nori (`AvatarUsuario`, `widgets/avatar_usuario.dart`).

**Neotokyo+: lo hecho en cian, lo semanal en rosa** (T-251, Quim, 12-dic).
`success` es `#00E5FF` (antes rosa, igual que `primary`): la única cosa de
estado en cian, para que se vea de un vistazo qué está hecho (13.03 / 12.48 /
12.05 sobre bg / surface / surface2; vale como relleno y como texto, así que no
declara `successText`). Lo semanal pasa a rosa con dos papeles nuevos,
`semanal` y `semanalText` (`#FF2E88`; 5.72 / 5.48 / 5.29), que por defecto
siguen a `streak` / `streakText` (Profundidad y Dulce no cambian). `streak` NO
se toca: sigue siendo el cian que pinta la decoración (ciudad, letreros, cohete
de la burbuja, celebración, cierre del día, vuelta del check, iconos del Menú).
Encima del cian no vale el blanco (1.54), así que `tintaExito` (por defecto
blanco; en Neotokyo+ `#00141A`, 12.24) es la tinta de lo que va sobre `success`
cuando es relleno: la marca de `CheckCircular` (salvo en Dulce, que usa `text`),
la casilla hecha de la vista previa de la tienda y la clave del widget
`nori_color_tinta_exito`.

**`aroCheck` y `aroVacio`** (`TokensContextuales`): `aroVacio` es el contorno
de lo vacío en general (`ColorScheme.outline`, estrellas de valoración,
`IndicadorNivel`, campos). `aroCheck` es solo el aro del `CheckCircular` vacío
(y su check insinuado) y el check de muestra de la vista previa de la tienda;
sin declarar vale su `aroVacio`. Desde T-187c (D-107) ninguna identidad lo
declara: el aro pendiente de Profundidad fue `#FFB020` (decisión del 14-nov),
pero en el móvil un aro naranja en cada hábito por hacer se leía como un aviso,
y pasó al gris de `aroVacio` (`#8D95A0`, 6,42:1 sobre el cielo); lo hecho sigue
en verde. El campo se conserva por si una identidad futura lo necesita. En
Profundidad el aro pasa al color del relleno a medida que éste crece (y vuelve
al deshacer); Neotokyo+ y Dulce pintan el check como siempre.

Hay tres notifiers y
`aplicarIdentidadEquipada` mueve los tres: `identidadEquipadaNotifier` (la
identidad completa), `fuentesEquipadasNotifier` (las familias, con el peso de
lo que se lee, la escala de los nombres y la forma: lo que `AppTheme.deTema`
necesita sin poder importar el catálogo) y
`temaEquipadoNotifier` (sólo los colores, que es lo que escucha el
`MaterialApp` de cada app y las pantallas aún sin migrar). El color va el
último a propósito: es el que dispara el repintado, así que cuando salta, la
letra ya está puesta.

El `TextTheme` sale de la identidad equipada: `display*`/`headline*`/`title*`
en `fontDisplay`, `body*`/`label*` en `fontBody`, y `titleMedium`/`labelLarge`
en `fontNombres` si la identidad la tiene. `fontAcento` no entra en ese
mapeo —se invoca a mano en el único detalle que la usa—, y **las mayúsculas,
el tracking y la itálica tampoco**: eso lo aplica cada pantalla donde tiene
sentido. En el tema global, Neotokyo+ pondría en mayúsculas hasta el cuerpo de
un artículo.

Quien pinta según la identidad no mira el `codigo` sino
`IdentidadPaleta.forma`: los cinco widgets de la escena de mascota resuelven su
tratamiento con un `switch` exhaustivo sobre `FormaIdentidad`. Una identidad
nueva declara su forma y hereda halo, terrario, aro y burbuja; una forma nueva
rompe la compilación justo en los sitios que hay que revisar. Todo lo que anime
lee `MediaQuery.maybeDisableAnimationsOf`, como ya hacía `MascotaAnimadaViva`.

**Una tarjeta o un campo nuevos no se escriben a mano**: `SuperficieIdentidad`
y `CampoIdentidad` (`widgets/`) ya resuelven los tres tratamientos, y
`formaIdentidad`/`BordeChaflan` dan la figura para botones, recortes e
insignias. En Neotokyo+ las secundarias son transparentes y el filo puede ir
`fijo`, `latiendo` o `encendido` (`FiloNeon`). En Profundidad la secundaria tampoco
pinta caja, salvo con `elegible: true` (T-221): relleno `surface` a 0,5 y el
filo claro de la protagonista, para las opciones que se tocan para elegir; las
filas de lectura (historial, Hoy) no lo llevan. En Neotokyo+ y Dulce `elegible`
no cambia nada. Un `Card` de Material en medio
de una pantalla achaflanada canta, y cuatro copias del mismo `switch` acaban
divergiendo. Es el equivalente aquí de `identidad_ui.dart` en la app de
hábitos.

`Equipamiento.cargarDeUsuario(usuarioId)` y
`Equipamiento.cargarDeUsuarioSiSePuede(usuarioId)` **no se pueden llamar en
`main()`**: antes del login no hay ni `usuarioId` ni token. Van tras el login y
tras el splash con sesión guardada, así que hasta que responde se ve el tema
por defecto. Sigue sin ser fuente de verdad —manda siempre el backend—, pero
las dos guardan por usuario la última identidad que el backend confirmó
(`identidad_equipada_<usuarioId>`); no se borra al cerrar sesión.
En el splash se usa `Equipamiento.cargarAlArrancar(usuarioId)` (D-157): con copia
local la pone y contesta enseguida, y pide el inventario por detrás; sin copia,
espera 5 s como mucho. Lo que se equipe mientras tanto no lo pisa la respuesta
que salió antes.

`cargarDeUsuario` deja subir el fallo de red. `cargarDeUsuarioSiSePuede` no:
aplica esa copia y reintenta hasta 3 veces cada 15 s.


## Dónde se cambia la identidad (T-070a)

- **Apariencia** (`screens/apariencia_screen.dart`, `AparienciaScreen`): la
  pantalla para cambiar de identidad. Enseña las que tienes, cada una con su
  vista previa; la equipada va con «En uso» y su borde. Tocar otra la equipa
  con `Equipamiento.equiparTema`, una vez. Si hay alguna que no tienes, abajo
  enlaza al escaparate de la tienda en la pestaña Identidades
  (`TiendaScreen.pestanaInicial`). Se abre desde el Menú de cada app.
- **Quien aún no tiene ninguna** ve todas en Apariencia y tocar una es su elección
  gratuita (`elegirIdentidad`; un 409 se relee, como en `EleccionIdentidadScreen`).
- Colección se retiró en T-262 (D-68): la identidad se cambia en Apariencia y
  lo demás, en la Tienda y el cuarto.

## Tokens y piezas comunes (T-168)

- **AppBar transparente por tema (T-187b).** `appBarTheme` de `deTema` ya
  es transparente, con `elevation` y `scrolledUnderElevation` a 0: ninguna
  pantalla lo pone a mano. **La hora y la batería** (0.74.0): con la barra
  transparente, Material las ponía siempre blancas; su color sale del fondo de
  la identidad (`iconosBarraEstado`, `app_theme.dart`), y en el cuarto abierto
  como pantalla van oscuras.

- **Acento: relleno, texto o trazo (T-182a).** `primary` y `points` como
  **relleno** (fondo de botón, halo, barra) se quedan. Como **texto**,
  `successText` / `pointsText` (4,5:1). Como **trazo** (borde, filo, punto,
  icono fino), `primaryTrazo` (3:1). El rosa de Dulce como texto da 2,6:1.

- **`PaletaCuarto`** (`theme/paleta_cuarto.dart`): la paleta con nombre del
  cuarto, radio 20, `estiloBoton()` y `textoCuarto()` (la letra de Profundidad,
  sea cual sea la identidad). **Regla (D-107): «el cuarto es un lugar, no una
  pantalla».** Todo lo que vive en el cuarto (barra, botones, burbuja, hojas,
  avisos, ayudas, la tarjeta de estreno, su esqueleto) va con esta paleta, radio
  20 y la letra fija del cuarto, igual en las tres identidades; lo que se abre
  encima (celebraciones, diálogos) y las pantallas a las que se navega siguen la
  identidad. `verde` es relleno, nunca texto; los aros del cuarto y el texto
  verde van en `verdeTexto`.
- **`EnElCuarto`** (`theme/paleta_cuarto.dart`, T-178a): `InheritedWidget` sin
  datos que marca «esto está en el cuarto» (`EnElCuarto.de(context)`).
  `_pantallaZona` se envuelve en él y en un `Theme` con `textoCuarto()`: la letra
  del cuarto está en un solo sitio. `BurbujaContexto(enCuarto: true)` es la
  burbuja del cuarto (una forma, con pico) y `AyudaCampo` se pinta con la paleta
  del cuarto cuando hay un `EnElCuarto` encima.
- **`AppOpacidad`**, **`AppMovimiento`** y **`AppRadius.capsula`**
  (`theme/app_theme.dart`): las opacidades y duraciones con nombre. Lo nuevo sale
  de ahí; los usos viejos se irán pasando. Con «reducir movimiento»
  (`MediaQuery.disableAnimationsOf`) solo fundidos o nada: el pulso del coach
  mark queda quieto, los «+X» no suben ni crecen, la burbuja flotante no pasea,
  la nota de `AyudaCampo` no escala y el gesto de la celebración de un logro
  (`GestoCelebracionIdentidad`) se queda en su forma final, sin que se vea nada
  (T-270).
- **`formaBotonIdentidad(id, {lado})`** (`widgets/superficie_identidad.dart`):
  la única forma de botón por identidad. `deTema` la usa en elevated, filled,
  outlined y segmented (48 de alto, `labelLarge` de la identidad). Diálogo con la
  forma de la identidad en las tres; hoja con la forma solo arriba y asa 32 × 4.
- **`BotonGoogle`** (`widgets/boton_google.dart`): el único botón de Google
  (fondo blanco, borde #747775, texto #1F1F1F, según las guías de marca).
- **`TituloConFirma`** y **`estiloTituloFirma`** (`widgets/titulo_con_firma.dart`,
  T-238): el título de sección con la firma de la identidad (por
  `identidad(context).fondo`): estrellita y línea dorada en Profundidad, línea
  de neón con resplandor en Neotokyo+, subrayado a lápiz en Dulce. Quien lo usa
  pone el texto; `estiloTituloFirma` añade letras espaciadas (Profundidad) o la
  sombra de neón (Neotokyo+). Constantes `tituloFirma…` al principio del fichero.
