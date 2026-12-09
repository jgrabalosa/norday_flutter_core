# La tienda como escaparate (T-069a1)

La moneda se llama "monedas" (coins, moedas), siempre con la palabra entera; las claves del `.arb` conservan su nombre (`puntos`, `logrosPuntos`…).

`TiendaScreen` tiene dos formas, con `escaparate` (por defecto `false`):

- **La tienda de siempre** (`escaparate: false`): saldo grande arriba y una
  lista «Catálogo» con las prendas en la sección Nori y el resto debajo. Focus
  la usa y no tiene casa, así que **no enseña fondos ni objetos**: van al
  escaparate y a Decorar.
- **El escaparate** (`escaparate: true`):
  - **Cabecera**: el saldo pequeño (con el icono de puntos) en la barra de arriba. La
    tarjeta grande del saldo no sale.
  - **Franja «Temporada y novedades»** (solo si hay algo): una fila con scroll
    de tarjetas pequeñas. Primero la temporada (la colección cuya oferta vigente
    acaba antes, con «Hasta el…») y luego las novedades, con «Nuevo». Tocar una
    tarjeta cambia a su pestaña; la compra se hace en la pestaña.
  - **Cuatro pestañas, en rejilla** (D-98, T-132): una rejilla de 3 columnas
    de `TarjetaObjeto` (las mismas tarjetas que las hojas del cuarto, de 112 de
    alto) con su dibujo (`DibujoObjeto`) y su estado (`EstadoObjeto`). **Las
    tarjetas no compran: al tocarlas, la ficha.** Nori agrupa las prendas por
    colección; Identidades (temas y avatares) y Comida y pausas (lo demás), una
    rejilla sin grupos. Lo consumible nunca es «Tuyo» (se vuelve a comprar) y
    lleva «Tienes N» de detalle. Una pestaña sin nada a la venta enseña un texto
    corto.
  - **La pestaña Casa, por colección con el filtro por casilla:** arriba, una
    ficha «Todas» y una por casilla con algo (solo con dos o más casillas);
    debajo, cada colección con su título y lo tuyo («Brote · 1 de 13 tuyas»,
    «Básica · tuya entera»; la cuenta es de la colección entera, no de lo
    filtrado), lo que no tiene colección después y **la básica (`CASA`) plegada
    al final** con «Ver las N». Una colección sin nada que pase el filtro no
    sale.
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
    ya se ve puesto); una identidad o un avatar se quedan en la tienda, ya
    puestos. Si falla, la ficha sigue abierta con el error. Lo tuyo,
    «Seguir mirando», que la cierra. Lo consumible conserva el botón.

## La regla, pura (`lib/models/escaparate_tienda.dart`)

- `pestanaDe(producto)`: prendas → Nori; objetos de la casa (`esDeCasa`, la
  categoría es una casilla de `casillasCasa`) → Casa; `Tema` y `Avatar` → Identidades; lo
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
`alIrANori` sigue ahí (lo pasa la pantalla de Nori del modo zona: el botón
Tienda abre el escaparate con `alIrANori` = volver con `pop`). La petición
`peticionHojaNoriNotifier` (`lib/theme/peticion_hoja_nori.dart`) la sigue
atendiendo la pantalla de Nori; desde la tienda ya no se pone. La tienda de
siempre (sin escaparate) no cambia: `_HojaProbar` para las prendas.

Cómo lo atiende la pantalla de Nori: en `docs/funcionamiento/casa-nori.md`.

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
- **Casa:** Brote («N de M tuyas») y Básica («Tuya entera», o «Tuya entera ·
  Ver las N» plegada; tocar la cabecera la despliega; la clave
  `tienda_coleccion_<código>` va en la cabecera). Una
  colección sin imagen (otro código) conserva el título de texto de siempre.
- **Temporada:** `coleccion_temporada.png` encima de la franja, con el título
  «Temporada y novedades» y la línea «colección · Hasta el…» (la franja no los
  repite), solo si la franja trae una temporada y hoy es ≤
  `TiendaScreen.cabeceraTemporadaHasta` (**7-ene-2027 incluido**; es de Navidad).
  Después, la franja sigue como antes, sin cabecera. Usa `TiendaScreen.ahora`.
- La tienda de siempre (`escaparate: false`) no cambia.

**Insignias (T-140):** `InsigniaTienda` (`lib/widgets/objeto/insignia_tienda.dart`)
con `TipoInsigniaTienda.nuevo` o `.temporada`: píldora, `labelMedium` en negrita,
sin borde, relleno 8 × 2. Los colores salen de `IdentidadPaleta`
(`insigniaNuevoFondo/Texto`, `insigniaTemporadaFondo/Texto`, obligatorios en las
tres identidades; contraste ≥ 5,8:1). En la franja, «Temporada»
(`tiendaInsigniaTemporada`) en las tarjetas de `franja.deTemporada` y «Nuevo» en
las novedades; si fuera las dos cosas, solo «Temporada».
