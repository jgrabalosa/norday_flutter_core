# La tienda como escaparate (T-069a1)

La moneda se llama "monedas" (coins, moedas), siempre con la palabra entera; las claves del `.arb` conservan su nombre (`puntos`, `logrosPuntos`…).

`TiendaScreen` tiene dos formas, con `escaparate` (por defecto `false`):

- **La tienda de siempre** (`escaparate: false`): saldo grande arriba y una
  lista «Catálogo» con las prendas en la sección Nori y el resto debajo. **No
  enseña fondos ni objetos**: van al escaparate y a Decorar. Hoy ninguna app la
  usa (solo la abre la pantalla de Nori sin `disenoZona`).
- **El escaparate** (`escaparate: true`), el de Habits, Focus y Conocimiento:
  - **Cabecera**: el saldo pequeño (con el icono de puntos) en la barra de arriba. La
    tarjeta grande del saldo no sale.
  - **Franja «Temporada»** (solo si hay temporada): una fila con scroll de
    tarjetas pequeñas de la temporada (la colección cuya oferta vigente acaba
    antes, con «Hasta el…»). Las novedades se calculan pero no se enseñan (H5,
    9-dic). Plegable. Tocar una tarjeta cambia a su pestaña; la compra se hace
    en la pestaña.
  - **Cuatro pestañas, en rejilla** (D-98, T-132): una rejilla de 3 columnas
    de `TarjetaObjeto` (las mismas tarjetas que las hojas del cuarto y que la
    franja, de 128 de alto + 4 renglones extra con letra grande) con su dibujo (`DibujoObjeto`) y su estado (`EstadoObjeto`). **Las
    tarjetas no compran: al tocarlas, la ficha.** Nori agrupa las prendas por
    colección; Identidades (temas) y Comida y pausas (lo demás), una
    rejilla sin grupos. Lo consumible nunca es «Tuyo» (se vuelve a comprar) y
    lleva «Tienes N» de detalle. Una pestaña sin nada a la venta enseña un texto
    corto.
  - **La pestaña Casa, por colección con el filtro por casilla:** arriba, una
    ficha «Todas» y una por casilla con algo (solo con dos o más casillas);
    debajo, cada colección con su título y lo tuyo («Brote · 1 de 13 tuyas»,
    «Básica · tuya entera»; la cuenta es de la colección entera, no de lo
    filtrado), lo que no tiene colección después y **la básica (`CASA`) al
    final**. Todo plegable desde su cabecera y, de entrada, plegado (ver «Plegar
    (T-156)»). Una colección sin nada que pase el filtro
    no sale.
  - **La ficha** (`_FichaTienda`, una hoja desde abajo): el nombre, la colección
    (y la casilla en la casa), el saldo con `PastillaSaldo`, la vista, el estado,
    la descripción y **una sola acción: `BotonPrecio`** (sin «Probar»: la ficha
    ya lo enseña). La vista: una identidad, su `MaquetaPreviewIdentidad`; **una
    pieza de la casa, tu cuarto en pequeño (`CuartoEnPequeno`) con lo que
    llevas y esa pieza en su casilla, con el filo discontinuo de «Probando»
    si aún no la llevas puesta**; una prenda, Nori llevándola con lo demás que
    lleva; lo demás, su dibujo en grande. **Tras comprar, la ficha sigue abierta** y pasa a «Tuyo» con el
    saldo nuevo (escucha `_cambios`, que avisa tras recargar). **Lo tuyo sin
    poner, «Ponérmelo ahora»** (T-132c): lo pone (`_equipar`, que ya sabe poner
    también lo de la casa con `Equipamiento.equiparCasa`), cierra la ficha y,
    si es de la casa o una prenda, llama a `alIrANori` (vuelve al cuarto, donde
    ya se ve puesto); una identidad se queda en la tienda, ya
    puesta. Si falla, la ficha sigue abierta con el error. Lo tuyo,
    «Seguir mirando», que la cierra. Lo consumible conserva el botón.

## La regla, pura (`lib/models/escaparate_tienda.dart`)

- `pestanaDe(producto)`: prendas → Nori; objetos de la casa (`esDeCasa`, la
  categoría es una casilla de `casillasCasa`) → Casa; `Tema` → Identidades; lo
  demás, incluida una categoría que no se conoce → Comida y pausas.
- `franjaEscaparate(catalogo, ahora)`:
  - **Temporada**: de los productos con una oferta vigente hoy y con `coleccion`,
    gana la colección cuya oferta vigente acaba antes. `deTemporada` son sus
    productos con oferta vigente; `hasta`, esa fecha.
  - **Novedades**: los productos a la venta hoy que no están en la temporada y
    tienen `fechaAlta` (`AAAA-MM-DD`) de hace 30 días o menos, o una oferta
    vigente cuyo `desde` es de esos días. Una fecha mal escrita o ausente no
    cuenta, y tampoco una futura.
  - Los días se comparan por fecha, sin hora, como `precioEnTienda`.

La oferta vigente se elige igual que en `precioEnTienda` (la de `desde` más
reciente entre las que valen hoy). `escaparate_tienda.dart` la repite porque
`precioEnTienda` no devuelve el `desde`; si cambia una, cambia la otra.

Tests: `test/escaparate_tienda_test.dart` (la regla) y
`test/tienda_escaparate_test.dart` (la pantalla).

## «Probar» ya no sale en el escaparate (D-98)

Desde T-132 el escaparate no tiene «Probar»: la ficha enseña cómo queda.
`alIrANori` solo lo usa «Ponérmelo ahora» (vuelve al cuarto); lo pasan la
pantalla de Nori del modo zona y el Menú de cada app. La petición a la pantalla de Nori
(`peticionHojaNoriNotifier`) ya no existe (T-155). La tienda de siempre (sin
escaparate) no cambia: `_HojaProbar` para las prendas.

## Quién abre el escaparate, y dónde (T-155)

- `pestanaInicial`: la pestaña con la que se abre (sin ella, Nori).
- `casillaInicial`: la casilla del filtro de Casa con la que se abre (solo con
  el escaparate). Si esa casilla no tiene nada, «Todas». Las colecciones de
  Casa que tienen algo de esa casilla salen **abiertas**; tocar su cabecera la
  pliega como siempre y ya manda lo tocado.
- Las hojas del cuarto, con su «Tienda ›»: Comer en «Comida y pausas»; Vestir
  en Nori; Decorar en Casa con la casilla de su pestaña. El botón Tienda del cuarto, sin nada (Nori). Ver
  `docs/funcionamiento/casa-nori.md`.

**Arte de la tienda:** la moneda (`IconoMoneda`, `moneda.png`, a todo color), la
pausa (`pausa.png`, por categoría `Protección`) y «Nada» (`nada.png`, teñido con
el texto) salen de `assets/tienda/`, dibujados por marketing (9-dic), en lugar
de los iconos de Lucide.

**Pestaña vacía (T-140):** sin nada a la venta, `tienda_vacia.png` (Nori con su
cesta) a 160 de alto, centrada y con `excludeFromSemantics: true`, y debajo el
texto `tiendaPestanaVacia` (el que lee TalkBack).

**Cabeceras de colección (T-141):** `CabeceraColeccion`
(`lib/widgets/objeto/cabecera_coleccion.dart`, exportado; imagen, nombre, línea).
La imagen de marketing (`coleccion_basica.png`, `coleccion_brote.png`,
`coleccion_temporada.png`, 1080 × 360, 3:1) a todo el ancho, con las esquinas de
`formaIdentidad` (`ShapeBorderClipper`) y `excludeFromSemantics`. En el 39 %
izquierdo (la zona lisa), el nombre (`titleLarge` en negrita, `#3A2A1F`) y debajo
la línea (`bodySmall`, `#6E5A4B`): colores fijos, los mismos en las tres
identidades (en las oscuras queda una tarjeta clara, a propósito). Con letra
grande el texto parte líneas y, si no cabe a lo alto, se encoge (`FittedBox`).
TalkBack lee «nombre. línea».
- **Casa:** Brote («N de M tuyas») y Básica («Tuya entera»), plegables con su
  flecha (ver «Plegar»; la clave `tienda_coleccion_<código>` va en la
  cabecera). Una colección sin imagen (otro código) lleva un `TituloPlegable`
  «Nombre · cuenta».
- **Temporada:** `coleccion_temporada.png` encima de la franja, con el título
  «Temporada» y la línea «colección · Hasta el…» (la franja no los
  repite), solo si la franja trae una temporada y hoy es ≤
  `TiendaScreen.cabeceraTemporadaHasta` (**7-ene-2027 incluido**; es de Navidad).
  Después, la franja sigue como antes, sin cabecera. Usa `TiendaScreen.ahora`.
- La tienda de siempre (`escaparate: false`) no cambia.

**Insignias (T-140):** `InsigniaTienda` (`lib/widgets/objeto/insignia_tienda.dart`)
con `TipoInsigniaTienda.nuevo` o `.temporada`: pequeña, como las etiquetas de
origen de Logros (T-183a): `labelSmall` sin negrita, relleno 8 × 4, forma
`formaIdentidad(id, radio: radioSecundario)`. Los colores salen de `IdentidadPaleta`
(`insigniaNuevoFondo/Texto`, `insigniaTemporadaFondo/Texto`, obligatorios en las
tres identidades; contraste ≥ 5,8:1). En la franja, «Temporada»
(`tiendaInsigniaTemporada`) en las tarjetas de `franja.deTemporada`. **«Nuevo» ya
no sale en ningún sitio** (T-156, H5: la franja solo enseña la temporada); la
insignia, `tiendaNuevo` y los colores se quedan para cuando vuelvan las
novedades. El parámetro `nueva` de `_tarjetaFranja` es hoy siempre `false`.

## Plegar (T-156)

Decidido por Quim el 9-dic (H5 y H6).

- **Qué se pliega:** la franja y **todas las colecciones con nombre** de la
  pestaña Casa (Temporada, Brote, Básica, otras). Lo que no tiene colección (o
  una colección que el cliente no sabe nombrar) no tiene cabecera y no se pliega.
  La pestaña Nori no se pliega.
- **De entrada, todo plegado** (H42, Quim, 12-dic): la franja y todas las
  colecciones. Dentro de la visita, lo que se toque se queda así (mapa
  `_abiertas` en memoria; cambiar de pestaña y volver no lo pierde). **No se
  recuerda entre visitas**: nada en `SharedPreferences`; las claves viejas
  `tienda_abierta_*` de los móviles ni se leen ni se borran. Excepción: con
  `casillaInicial` (T-155), las colecciones con algo de esa casilla salen
  abiertas hasta que se toque su cabecera; la franja, plegada.
- **La cabecera:** con imagen (`CabeceraColeccion` con `abierta`, más
  `pistaAbrir`/`pistaPlegar`), la flecha (`LucideIcons.chevronDown`, 20) al final
  de la línea, dentro del `FittedBox`; abierta, girada media vuelta. Sin imagen
  (la franja desde el 8-ene y las colecciones sin imagen), `TituloPlegable`
  (`lib/widgets/objeto/titulo_plegable.dart`, exportado): botón de 48 dp como
  mínimo, el texto parte líneas. La línea de la cabecera es solo la cuenta
  («1 de 13 tuyas» / «Tuya entera»): el «Ver las N» desapareció
  (`tiendaVerTodas` queda en los `.arb` sin uso).
- **Semántica:** botón con `expanded` y pista de TalkBack
  («desplegar»/«plegar», `tiendaDesplegar`/`tiendaPlegar`, en minúscula).
- **Animación:** lo que se pliega va en `AnimatedSize` (arriba) con
  `identidad.duracionTransicion` y `Curves.easeOutCubic` en las tres (la curva de
  Dulce rebota y la lista saltaría). Con «reducir movimiento»
  (`MediaQuery.disableAnimationsOf`) se pliega de golpe y **no se usa
  `AnimatedSize`**: con duración cero su controlador avisa durante el layout y
  salta una aserción.
- El filtro por casilla no abre ni pliega nada. Tocar una tarjeta de la franja
  sigue cambiando de pestaña.
- **La franja** (H5): solo `franja.deTemporada`, con el título «Temporada»
  (`tiendaTemporada`). Sin temporada no sale. Las novedades se siguen
  calculando (`franjaEscaparate`) pero no se enseñan. **T-183a:** cada producto
  es una `TarjetaObjeto.compacta` (clave `franja_$id`, `insignia: temporada`,
  `conFondo: true`), la misma que la rejilla y con el mismo dibujo, estado y
  detalle; mide de ancho una columna de la rejilla. La fila
  (`escaparate_franja`) es un scroll horizontal con `IntrinsicHeight`: sin alto
  fijo, mide lo que la tarjeta más alta. Sin caja alrededor. Desde el 8-ene (sin cabecera de imagen), el «colección ·
  Hasta el…» y las tarjetas se pliegan con el título.

## La cabecera (T-183b)

- **El «?» del título** de la Tienda es un `AyudaCampo` normal a la
  derecha del título: icono de 18 en una caja de 48, centrado en vertical, con
  `AppSpacing.xs` de separación. El parámetro `superindice` sigue existiendo en
  `AyudaCampo`: lo usan las apps en `ayudaAnimo` y `ayudaXp`, no el core. El título lleva `Flexible` y
  puntos suspensivos para no desbordar con letra grande.
- **`CabeceraColeccion(integrada: true)`**: en una identidad oscura
  (`estimateBrightnessForColor(t.bg)`), la imagen va sin `ClipPath` ni forma,
  dentro de un `ShaderMask` (`dstIn`, `RadialGradient` centrado en el árbol) que
  funde lo claro de alrededor con el fondo; el nombre sale en `t.text` y la línea
  y la flecha en `t.textMuted`. En una clara (Dulce), igual que sin ella. Solo la
  pasa la cabecera de temporada: su imagen es un objeto sobre nieve clara; las de
  Brote y Básica son un cuarto entero y no se pueden fundir.
- **Comida sin arte** (`DibujoComida`): un círculo de `t.inactivo` con la silueta
  del cuenco de Comer (`assets/tienda/boton_comer.png`, 60 % del lado, en
  `t.textMuted`), con o sin `silueta`. `iconoComida` (`theme/comidas.dart`) ya
  no tiene llamadores en `lib/`.
- **Pestañas: `PestanasBotones` (T-246, H43)**: la Tienda ya no usa
  `PestanasObjeto`. Son cuatro botones del mismo ancho (12 de margen, 8 entre
  ellos, 68 de alto mínimo) con icono de Lucide de 22 y el nombre debajo, sin
  tope de líneas (el botón crece con la letra). El elegido, relleno `primary`
  con texto e icono en `tinta` y sombra; los demás, `surface2` con borde fino.
  La forma es la de la identidad (`BeveledRectangleBorder` con `chaflan` en
  Neotokyo+; `RoundedRectangleBorder` con `radioSecundario` en las otras).
  Claves `tienda_pestana_<id>` y `tienda_punto_<id>`. `PestanasObjeto` sigue en
  el core sin nadie que la use (las hojas del cuarto pintan las suyas). Con el
  `TabController` y el `TabBarView`, la elegida sigue al controlador y tocar una
  llama a `animateTo`.
  **Una palabra nunca se parte (T-255)**: el nombre parte solo entre palabras
  («Comida y pausas» en dos líneas). Si la palabra más larga no cabe en el
  ancho del botón, `escalaParaPalabras(texto, estilo, escala, ancho)` da el
  factor de letra (entre 0,6 y 1,0; 1,0 si cabe o si ni con el suelo cabría) y
  solo ese botón encoge; con letra grande del sistema encoge igual. El ancho
  disponible sale de la cuenta (el `LayoutBuilder` va fuera del
  `IntrinsicHeight`, que no admite uno dentro): botón − 2×4 de relleno − 2 de
  borde.
