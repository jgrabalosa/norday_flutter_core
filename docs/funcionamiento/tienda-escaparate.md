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
  - **Cuatro pestañas**: Nori (las prendas por colección), Casa (fondos, luego
    objetos por sitio), Identidades (temas y avatares) y Comida y pausas (lo
    demás). Una pestaña sin nada a la venta enseña un texto corto. Lo que es de
    la casa y ya es tuyo dice «Tuyo» (se pone desde Decorar).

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

## «Probar» lleva a la pantalla de Nori (T-069a2)

En el escaparate, con `alIrANori` (lo pasa quien abre la tienda; la pantalla
de Nori del modo zona lo pasa), «Probar» de lo que **no** es tuyo no abre una
hoja aparte: pone una petición y vuelve a la pantalla de Nori.

- Una prenda que no es tuya: `PeticionHojaNori(hoja: vestir, sitio: <categoría>)`.
- Un fondo o un objeto que no es tuyo: gana un «Probar» junto a su botón de
  comprar, con `hoja: decorar`. Lo que ya es tuyo, como antes: la prenda con
  su «Probar» de hoy; lo de casa, «Tuyo» y sin «Probar».
- La petición vive en `peticionHojaNoriNotifier` (`lib/theme/peticion_hoja_nori.dart`).
  Solo hay una a la vez. Nunca compra: la franja de la pantalla de Nori sí.
- Sin escaparate o sin `alIrANori`, todo como antes (`_HojaProbar` para las
  prendas; lo de casa sin «Probar»).
- El botón Tienda del panel de la pantalla de Nori (modo zona) abre el
  escaparate con `alIrANori` = volver (`pop`).

Cómo lo atiende la pantalla de Nori: en `docs/funcionamiento/casa-nori.md`.
