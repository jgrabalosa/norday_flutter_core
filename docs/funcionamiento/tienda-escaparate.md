# La tienda como escaparate (T-069a1)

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

- `pestanaDe(producto)`: prendas → Nori; fondos y objetos (`esDeCasa`, la
  categoría está en `sitiosCasa`) → Casa; `Tema` y `Avatar` → Identidades; lo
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
