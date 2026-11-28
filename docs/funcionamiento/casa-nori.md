# La casa de Nori: `EscenaNori`

T-064 (parte 1). Hoy Nori no vive en ningún sitio: su «terrario» es una franja
de suelo. La casa es donde vive, y ocupa toda la pantalla de Nori. Esta tarea
solo añade las piezas; nadie las monta todavía (eso es T-065, detrás del
interruptor `pantallaNoriZona` de Habits).

## Las dos capas

- **El mundo es de la identidad.** Cada identidad pinta la casa a su manera,
  con el progreso del día dentro (`widgets/mundo_casa.dart`, no se exporta: la
  puerta es `EscenaNori`, como `FondoIdentidad` con los fondos de pantalla).
  - Profundidad: cielo de estrellas con la constelación del día dentro (la de
    `PintorConstelacion` con `progresoDiaNotifier`, quieta y sin la capa de
    encima) y una isla de cristal donde pisa Nori.
  - Neotokyo+: un ventanal a la ciudad, cuyas ventanas se encienden con el
    progreso, y suelo oscuro con rejilla.
  - Dulce: un cuarto a lápiz (ventana con cortinas, suelo) con `RamoDelDia` en
    la ventana.
- **Las cosas son de Nori**: él, su ropa y sus objetos. Van encima y son
  iguales en las tres identidades. Los pone quien monta la escena (`nori`,
  `capas`).

Todo son formas pintadas con los tokens de la identidad: ni imágenes ni assets.

## Los fondos son momentos del cielo

`casaEquipadaNotifier['Fondo']` dice qué momento. `momentoDeFondo(codigo)`:

| Código            | Momento     | Profundidad            | Neotokyo+                       | Dulce                          |
| ----------------- | ----------- | ---------------------- | ------------------------------- | ------------------------------ |
| `null` (de serie) | Noche       | estrellas              | ciudad de noche                 | noche con estrellas            |
| `FONDO_ATARDECER` | Atardecer   | bandas violeta→naranja | cielo magenta y naranja         | sol a lápiz, manchas rosa/naranja |
| `FONDO_LLUVIA`    | Lluvia      | estrellas fugaces      | lluvia cian con reflejos        | nubes y gotas a lápiz          |

Un código que no se conoce se pinta como Noche. Un fondo nuevo es un valor
más de `MomentoCielo`, su código en `momentoDeFondo` y un `case` en cada mundo.

La **nieve** va encima de cualquier fondo, como en el terrario
(`manifiestoArteNotifier`, `nieveActiva`): manto quieto en el suelo y copos
que caen (`CoposCayendo`). Con «reducir movimiento», los copos no se mueven.

## Dónde van las cosas: el área

El mundo llena TODA la pantalla. El suelo, Nori y los sitios se colocan en el
**área**: la pantalla menos `huecoInferior` (lo que tapan un panel o una hoja;
se anima con 300 ms, de golpe con «reducir movimiento»). Con la hoja abierta
todo sube y se sigue viendo. El suelo está en `lineaSuelo` (0,80 del área).

## Los sitios son datos

`theme/casa_nori.dart`:

- `SitioZona(id, caja, apoyo, marcable)`: la `caja` en fracciones del área
  (`null` = todo el mundo), `apoyo` (`abajo`: de pie; `arriba`: colgado) y si se
  marca en Decorar.
- `ZonaNori(id, nombre, sitios)` y `zonaCasa` con **cinco** sitios: `Fondo`,
  `Suelo` (bajo Nori), `Izquierda` y `Derecha` (de pie, a sus lados) y `Arriba`
  (colgado, de lado a lado).
- `sitiosCasa` (los id, en orden), `casaEquipadaNotifier` (sitio → código) y
  `aplicarCasaEquipada`: igual que las prendas — solo los sitios de
  `sitiosCasa`, mapa inmodificable y sin avisar si no cambia.

`EscenaNori` recorre `zona.sitios` y no sabe cuáles son: pinta `capas[id]` en
la caja de cada sitio, y las marcas y el «Probando» salen de los mismos datos.

### Cómo se añade un sitio

1. Una línea `SitioZona(...)` en `zonaCasa` (y su id en el orden que toque).
2. Su nombre: una clave `casaSitio…` en los tres ARB y un `case` en
   `nombreSitioCasa` (sin él, se ve el id, nunca vacío).

Nada más: `sitiosCasa`, las marcas, las capas y `aplicarCasaEquipada` lo
recogen solos. Una **zona** nueva (p. ej. una estantería con huecos, que NO va
en esta tarea) es otra `ZonaNori` que se pasa en `zona`.

## Marcar sitios y «Probando»

- `marcarSitios`: cada sitio marcable lleva un contorno de puntos con su
  nombre (el Fondo, una etiqueta arriba a la izquierda). `sitioElegido`: línea
  continua en el color primario. Tocar llama a `alTocarSitio(id)`.
- Cada marca es un botón accesible (`Semantics`, con su nombre) de 48 px como
  mínimo: una caja más pequeña se amplía alrededor de su centro.
- `sitioProbando`: ese sitio lleva la etiqueta «Probando» (`casaProbando`).

## Tests

`test/escena_nori_test.dart`. El test de exportación solo corre a petición:

```
NORDAY_CASA_PNG=/ruta/carpeta flutter test test/escena_nori_test.dart --plain-name exporta
```

Deja 9 PNG (`casa_<identidad>_<fondo>.png`): 3 identidades × 3 fondos.
