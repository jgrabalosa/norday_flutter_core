# Los mundos (en pruebas)

D-152 (24-dic-2026): un solo mundo por cuenta, con tres caras. De momento solo
está la de **Profundidad**, la galaxia, y solo para el laboratorio de Focus
(la app de prueba). **No sale en ninguna app publicada.** Rama `wip-mundos`.

## Qué hay (`lib/mundo/`)

| Fichero | Qué hace |
|---|---|
| `vista_galaxia.dart` | `VistaGalaxia`, el widget. Recibe el arte, cuántas `piezas` hay (1 a 1.000) y qué constelación se mira (`grupo`) |
| `galaxia_cuentas.dart` | Funciones puras: en qué fase está, dónde va cada constelación, qué figura es, de qué color es cada estrella |
| `galaxia_escena.dart` | El estado en un momento: crecer, girar, nacer una estrella, acercarse. El tiempo se lo dan; los tests lo llevan a mano |
| `galaxia_pintor.dart` | Pinta una escena |
| `galaxia_arte.dart` | `ArteGalaxia`: carga y guarda las imágenes; `AtlasGalaxia`: los destellos y soles en una sola imagen |
| `ritmo_mundo.dart` | El paso, con tope de imágenes por segundo |

Shaders, en `shaders/`: `mundo_disco.frag` (el cielo, el disco girando y las
galaxias vecinas, de una pasada) y `mundo_capa.frag` (una foto con los bordes
difuminados).

## Reglas

- **El core no sabe qué es una pieza.** Diez piezas son una constelación; que
  una pieza sean 25 minutos de concentración lo sabe Focus. Los nombres de las
  constelaciones y los textos los pone la app.
- **El arte no va en el paquete**: `ArteGalaxia.carga` recibe una función que
  lee cada fichero. Son 22 imágenes WebP y `datos.json`, 1,1 MB.
- **Los fondos se abren cuando hacen falta** (`pide`) y hay seis abiertos como
  mucho: cada uno son unos 10 MB en memoria.
- **Nada de `BlendMode.screen` a pantalla completa**: en Impeller obliga a
  copiar la pantalla por cada capa. Por eso el disco va en un solo shader.
- **Sin `Ticker`**: pide una imagen en cada refresco aunque no se pinte nada.
  `RitmoMundo` solo la pide cuando toca.
- Se para sola si no se ve (`TickerMode`) y se queda quieta con «reducir
  movimiento».

## Comprobado y sin comprobar

- Las imágenes que pinta Flutter, con Skia y con Impeller, son las de la página
  que aprobó Quim: de 0,2 a 0,7 de diferencia media sobre 255, a 390×844. Dos
  cambios a propósito: la franja de abajo, que en la página se estiraba, va en
  espejo; y la constelación 20 y la 21 (y la 30 y la 31…) ya no repiten figura.
- **En el Xiaomi (28-dic-2026)** va fluida: de 104 a 119 imágenes por segundo.
  Sin medir, la batería: para eso es el laboratorio.
- Las motas de los hilos eran cuadrados y en el móvil se notaba; ahora son
  discos de borde suave (30-dic-2026). Sin ver en un móvil.
- En los tests de este paquete los shaders están en `shaders/`; en una app, en
  `packages/norday_flutter_core/shaders/` (`ArteGalaxia.carpetaShaders`).
