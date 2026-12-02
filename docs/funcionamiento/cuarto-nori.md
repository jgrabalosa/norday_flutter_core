# El cuarto de Nori: `CuartoNori`

T-111a (fase 1, parte 1). El esqueleto del cuarto de marketing: una pieza nueva
del core que lee las casillas de un JSON y pinta el cuarto con piezas
provisionales. **No lo monta ninguna pantalla todavía** (no toca `EscenaNori`,
`MascotaScreen` ni `casa_nori.dart`). La parte 2 (T-111b) pone el exterior por el
cristal, el tinte del cuarto y el arte.

## Qué es

Una pantalla de referencia de **1080 × 2340** (vertical):

| Zona                  | Referencia (px)                                   |
| --------------------- | ------------------------------------------------- |
| El cuarto             | 0-1520 (el techo llega arriba, tras la barra de estado) |
| Botones redondos (5)  | 1550-1654                                         |
| La hoja               | desde 1700 hasta abajo                            |

`CuartoNori(casillas, nori, piezas, botones, hoja, depuracion)`
(`lib/widgets/cuarto_nori.dart`, exportado). El core no sabe qué son los botones
ni la hoja (Motor vs Disparadores): los pone quien lo monta. `nori` es lo que se
pone en la casilla «nori» (llena su rectángulo; el ejemplo lo alinea abajo).

## El JSON: la fuente de verdad de las medidas

`assets/cuarto/casillas_nori_v1.json` (declarado en el `pubspec.yaml`, se lee con
`packages/norday_flutter_core/assets/cuarto/casillas_nori_v1.json`).
**Ninguna medida del cuarto se escribe en el código**: todo sale de aquí. Si un
número no está en el JSON, va en una constante con nombre y comentario, en un
sitio (ver «Constantes»). Manda el JSON aunque algún documento diga otra cosa
(el borde de arriba del cuarto es 342, no 343).

| Campo                  | Qué es                                                      |
| ---------------------- | ----------------------------------------------------------- |
| `pantalla_ref`         | 1080 × 2340                                                 |
| `cuarto_px`            | tamaño del cuarto: 1080 × 1015                              |
| `cuarto_arriba_px`     | borde de arriba del cuarto: 342                             |
| `linea_pared_suelo`    | fracción del alto del cuarto: 0,7                           |
| `H_px_pantalla`        | lo que mide 1 H en la referencia: 213,2                     |
| `recorte_cuarto_px`    | de arriba a abajo del cuarto: 0-1520                        |
| `botones_px`           | 1550-1654                                                   |
| `hoja_desde_px`        | 1700                                                        |
| `casillas`             | 12 casillas (ver abajo)                                     |
| `fondos`               | `techo`, `pared`, `suelo` (con `px`) y `exterior` (dentro de la ventana) |

Cada **casilla**: `x` y `y` (fracciones del cuarto; una `y` negativa está por
encima del cuarto, en el techo), `ancho_H`/`alto_H`, `lienzo_px` (el tamaño de
entrega de todas sus piezas: cambiar una por otra no mueve nada), `apoyo`
(`abajo_centro`, `centro`, `arriba_centro`) y `angulo`. La **ventana** añade
`cristal_fraccion` (el hueco transparente del marco dentro de su lienzo).

Modelo (`lib/models/cuarto_nori.dart`): `CasillasCuarto`, `CasillaCuarto`,
`FondoCuarto` y `ApoyoCasilla`. `CasillasCuarto.desdeJson` ignora los campos
desconocidos; si falta uno necesario lanza `FormatException` con su nombre
(`casillas.cama.lienzo_px`). `CasillasCuarto.cargar()` lee el asset una vez con
`rootBundle` y lo guarda (`CasillasCuarto.cargadas`).

## La geometría: `GeometriaCuarto.calcular(casillas, pantalla)`

Función pura (`lib/models/geometria_cuarto.dart`) que da, en px de pantalla, el
rectángulo de cada casilla, de los fondos, del cristal (`exterior`), de la zona
de botones y de la hoja.

- **k = min(ancho / 1080, alto / ALTO_MINIMO)**, con `ALTO_MINIMO =
  hoja_desde_px + kPestanaMinimaHoja` (96 px de referencia). Normalmente manda el
  ancho.
- El cuarto se ancla arriba (y = 0). Si manda el alto (tablet, plegable), el
  cuarto queda centrado en horizontal y el techo, la pared y el suelo llegan a los
  dos bordes.
- **Si sobra alto**, se lo queda el suelo: la hoja asoma siempre
  `(2340 − 1700)·k`, su borde sube, los botones suben con ella (misma separación
  que en la referencia) y el suelo llega hasta el borde de arriba de la hoja más
  `(1760 − 1700)·k`.
- **Si falta alto**, la hoja asoma menos, nunca menos de su pestaña (lo garantiza
  `k`).
- Lo que se usa como tamaño va protegido con `max(0.0, …)`; un área absurda no
  lanza.

Casilla en pantalla: `x = desplazamiento + x0·1080·k`, `y = (342 + y0·1015)·k`.
`recorte_cuarto_px` se lee pero no se aplica como recorte: ninguna pieza lo
pasa y el suelo sí llega por detrás de los botones.

## Las capas

`ordenCapasCuarto` (un solo sitio), de atrás adelante: exterior, pared, suelo,
techo, ventana, cortina, librería, planta, lámpara de leer, sillón, cama,
mesilla, despertador, alfombra, Nori, cable, lámpara de techo, [el tinte del
cuarto: T-111b], botones, hoja. Cada capa lleva `ValueKey('capa_<id>')`.

El **exterior** va en el hueco del cristal y detrás de la pared. **El widget
recorta ese hueco en CUALQUIER pared** (la provisional o una pieza `pared` de
verdad, con un `ClipPath`): una pared no trae agujero y se puede cambiar sin
mirar dónde está la ventana. Si la ventana cambia de casilla, el hueco la sigue
solo.

## Piezas provisionales

Sin pieza en `piezas`, una casilla pinta un rectángulo redondeado del tamaño
EXACTO de su casilla, con un color suave distinto y su id del JSON pequeño en el
centro (relleno de desarrollo, no un texto de la app). La ventana es solo el
marco (el cristal, transparente); la cortina es translúcida para que se vea la
ventana; el exterior es un cielo de día liso. Pared crema, suelo madera clara y
techo con 3 vigas de lado a lado. Los colores están juntos al principio del
fichero.

El **cable** de la lámpara de techo lo pinta el widget: una línea fina del borde
de arriba de la pantalla al centro de arriba de su casilla.

## Sombras de contacto

Una elipse difuminada bajo cada pieza con `apoyo: abajo_centro` (y bajo Nori),
centrada en el centro de abajo de su casilla, justo antes de pintar la pieza
(`ValueKey('sombra_<id>')`). No llevan ventana, cortina, alfombra ni lámpara de
techo (su apoyo es otro).

## Constantes (ajustables con Quim)

- `kPestanaMinimaHoja` = 96 (geometría).
- `sombraFactorAncho` = 0,8; `sombraAltoRef` = 28 px de referencia (· k);
  `sombraOpacidad` = 0,22 (`widgets/cuarto_nori.dart`).
- Colores y radio de las provisionales, y el cable: privados, en el mismo
  fichero.

## Accesibilidad

El cuarto entero es una imagen decorativa (`ExcludeSemantics` por capa) salvo lo
que pongan `nori`, `botones` y `hoja`.

## El estado

`lib/theme/cuarto_nori_estado.dart`:

- `cuartoEquipadoNotifier` (casilla o fondo → código), con TODAS las casillas y
  fondos del JSON; de momento todas `codigoPiezaProvisional` («provisional»).
  `aplicarCuartoEquipado(casillas, mapa)` se queda solo con los id que existen,
  publica un mapa inmodificable y no avisa si no cambia.
- La copia local, en `SharedPreferences`, `cuarto_nori_<usuarioId>`
  (`guardarCopiaCuarto`, `aplicarCopiaCuarto`): mismas reglas que la de la casa
  (ver `casa-nori.md`, «La copia local»). Se guarda solo lo que no es
  provisional (sin nada, se quita la clave); lo corrupto se ignora y todo queda
  provisional.
- Todavía no habla con el backend.

## Depuración

`DepuracionCuarto(superposicion: ImageProvider?, opacidad: 0.5, bordes: false)`
(`widgets/depuracion_cuarto.dart`), parámetro `depuracion` de `CuartoNori`. Con
superposición, pinta esa imagen encima de todo, del tamaño de la pantalla de
referencia por `k` y con el mismo desplazamiento horizontal. Con `bordes`, el
contorno de cada casilla con su id y su tamaño en H. **Solo hace algo con
`kDebugMode`**; en release se ignora.

## La app de ejemplo

`example/` (Android, sin publicar; los textos van literales): el cuarto a
pantalla completa (edge-to-edge) con Nori cría contento (`MascotaAnimadaViva`,
como la pantalla de Nori), 5 círculos crema sin acción y una hoja de relleno. Un
botón de depuración (arriba a la derecha, bajo la barra de estado) abre dos
interruptores: «Maqueta 50 %» (la v13, `example/assets/cuarto_nori_v13_tarde.jpg`,
con la ventana de ANTES: no coincide) y «Bordes». La maqueta NO entra en los
assets del core.

```
cd example
flutter run
```

## Tests y PNG

`test/cuarto_nori_test.dart`. Un test que solo corre a petición exporta las
tres pantallas (`cuarto_1080x2340.png`, `cuarto_1080x1920.png`,
`cuarto_1600x2560.png`):

```
NORDAY_CUARTO_PNG=/ruta/carpeta flutter test test/cuarto_nori_test.dart --plain-name exporta
```
