# Compartir a Nori: `TarjetaNori` y `alCompartir`

T-063a, rehecha en T-153a (9-dic) para pintar el cuarto nuevo en lugar de la
escena vieja.

## `TarjetaNori` (`widgets/tarjeta_nori.dart`, exportada)

La postal: una imagen quieta de 360 × 450 lógicos (`TarjetaNori.ancho` y
`.alto`), para capturar a 1080 × 1350 con `pixelRatio: 3`.

- Capas: una base opaca (`ColoredBox` con `t.bg`; desde T-219 `FondoIdentidad`
  también la pinta, pero esta base se queda: es la que cubre el PNG si el fondo
  cambia), `FondoIdentidad` y,
  encima, una `Column`:
  - **el cuarto a sangre**, 360 × 360: `CuartoEnPequeno(aSangre: true)`. Ocupa
    todo el ancho, sin esquinas, recortado por arriba (sube hasta dejar 8 px de
    referencia sobre la ventana: sin techo) y por abajo donde caiga. Lleva lo
    puesto, la ventana con su exterior y Nori quieta, vestida y **siempre
    `feliz`**. Ya **no hay terrario**.
  - la franja de abajo (90): nombre (o el de la fase si está vacío), «Nivel N»
    y la marca.
- Sin aro de XP ni halo animado. No llama al backend.
- Parámetros: `fase` (código), `nombre`, `nivel`, `marca`, `preparacion`,
  `exterior` y `nieve`. `TarjetaNori.de(DatosNori, {preparacion, marca})` es el
  atajo desde lo que entrega `alCompartir`. `prendas`, `manifiesto` e `imagen`
  son para tests, como en `NoriVestida`.
- **`nieve` ya no se usa** (desde T-153a): la postal pinta el cuarto, que no
  tiene terrario. Ninguna app lo pasa ya: se puede quitar en otra versión.
- **La ventana**: `exterior` (que en `DatosNori.exterior` manda la pantalla de
  Nori: el `RelojExterior` al pulsar «Compartir») o, con `null`,
  `estadoExterior(DateTime.now())`. Lo puesto, no la prueba.
- **La marca de abajo** («Norday Habits») sale de `marca` si se pasa; si no, de
  `TextosApp.nombreDe(context)` y, sin registrar, de «Norday». El core no conoce
  ninguna app.

## Capturarla: primero `prepararTarjetaNori`

El cuarto carga cosas asíncronas que la espera de «no queda ninguna
`RenderImage` sin `image`» no ve (casillas, ficheros de las piezas, máscara del
cristal, luz de la casa). Por eso:

1. `final prep = await prepararTarjetaNori(context)`
   (`widgets/preparacion_tarjeta_nori.dart`). Lee las casillas, baja en paralelo
   el fichero de cada pieza puesta y la máscara del cristal, y deja en la caché
   de imágenes la máscara y la luz de la casa. **Nunca lanza**: lo que falle, no
   entra. Con la casa vacía no pide manifiesto ni ficheros.
2. Montar `TarjetaNori.de(datos, preparacion: prep, marca: …)`. Con
   `preparacion`, todo sale en el primer fotograma; las imágenes que quedan por
   decodificar son `RenderImage`.
3. Esperar que no quede ninguna `RenderImage` sin `image` y las capas
   `prenda_<sitio>` de Nori (Habits, plazo de 6 s), y capturar
   (`RepaintBoundary` + `toImage`).

**Plazo**: cada pieza tiene `plazoPiezaTarjetaNori` (4 s, por debajo de los 6 s
de la espera de Habits); pasado, esa pieza sale sin ella. Un fichero roto da un
hueco vacío: nunca deja la postal esperando.

Sin `preparacion`, la tarjeta pinta `casaEquipadaNotifier.value` y el cuarto se
carga solo, como en la Tienda: sirve para verla en un test o en pantalla, no
para capturarla al instante.

## `MascotaScreen.alCompartir`

`Future<void> Function(DatosNori)?`. `DatosNori` = `fase` (la **elegida**, no la
real), `nombre` (vacío si no tiene), `nivel` y `exterior` (opcional: lo que se
ve por la ventana; `null` si la pantalla no lo lleva).

- Con él, un `IconButton` (Lucide `share2`) en la esquina superior derecha de la
  escena, con tooltip y etiqueta de accesibilidad `mascotaCompartir` («Compartir
  a Nori»); en el cuarto, el quinto botón.
- Mientras el futuro no termina el botón está desactivado (no se lanza dos
  veces); se reactiva aunque falle.
- Sin él, la pantalla queda como antes.

Hoy solo lo pasa Habits. Otra app lo reutiliza con su propio `alCompartir` y, si
quiere, `marca`.

## Probarlo a ojo

`NORDAY_NORI_PNG=/carpeta flutter test test/tarjeta_nori_test.dart` exporta la
postal a 1080 × 1350 en las tres identidades (`nori_TEMA_….png`), usando
`prepararTarjetaNori` como Habits. Sin la variable, ese test se salta.
