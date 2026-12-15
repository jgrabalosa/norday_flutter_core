# El cuarto de Nori: `CuartoNori`

T-111a (fase 1, parte 1) y T-111b (parte 2). El cuarto de marketing: una pieza
nueva del core que lee las casillas de un JSON y pinta el cuarto con piezas
provisionales; con T-111b, lo que se ve por la ventana cambia según la hora
(ver «El exterior y la luz»). **Desde T-111c lo monta `MascotaScreen` en modo
zona** (`disenoZona: true`), con la barra fina, los
cinco botones y la hoja plegada (ver `casa-nori.md`, «La pantalla»). Sin
`piezas`: el arte va en otra tarjeta.

**La barra como pantalla (T-219, H-30):** `MascotaScreen(disenoZona: true)` sin
`embebida` (la abre así el Menú de Focus) lleva un `AppBar` con
`PaletaCuarto.tinta` fija para la flecha y el título, no `t.text`: sobre la
pared crema, `t.text` es blanco en Profundidad y Neotokyo+. El título es
«Nori» (`cuartoBarraNori`). Sin `disenoZona`, la barra de siempre («Mascota»).
Embebida, no hay barra. Test: `test/barra_cuarto_pantalla_test.dart`.

**Los iconos de los botones (T-139):** Comer, Vestir, Decorar, Tienda y
Compartir ya no son Lucide sino el arte de marketing
(`assets/tienda/boton_comer|vestir|decorar|tienda|compartir.png`, 144 px,
blanco puro). Se pintan con `Image.asset(..., package: 'norday_flutter_core',
width: 32, height: 32, color: t.text, colorBlendMode: BlendMode.srcIn)`, es
decir, teñidos con el color de texto de la identidad. Desde T-158 el botón mide
60 dp y el icono 32 (`_ladoBotonCuarto`, `_ladoIconoBotonCuarto`; antes 56 y
26); el `FittedBox` los encoge si no caben. `_botonCuarto` recibe la
ruta del PNG, no un `IconData`.

## Qué es

Una pantalla de referencia de **1080 × 2340** (vertical):

| Zona                  | Referencia (px)                                   |
| --------------------- | ------------------------------------------------- |
| El cuarto             | 0-1520 (el techo llega arriba, tras la barra de estado) |
| Botones redondos (5)  | 1520-1696 (con su nombre debajo)                  |
| La hoja               | desde 1700 hasta abajo                            |

`CuartoNori(casillas, nori, piezas, botones, hoja, exterior, depuracion, altoMinimoHoja, altoHojaFijo, provisionales, mascaraCristal)`
(`lib/widgets/cuarto_nori.dart`, exportado). El core no sabe qué son los botones
ni la hoja (Motor vs Disparadores): los pone quien lo monta. `nori` es lo que se
pone en la casilla «nori» (llena su rectángulo; el ejemplo lo alinea abajo).

## La hoja y los botones siguen la identidad (T-146)

- **La hoja plegada** (`_hojaBase` de `MascotaScreen`; el aviso «¡Nori estrena
  cuarto!» ya no la usa: es una tarjeta, T-154c) es una `SuperficieIdentidad` protagonista, la misma
  que la hoja abierta (`HojaNori`): Profundidad, radio `radioHero` (24);
  Neotokyo+, achaflanada con su filo; Dulce, con el borde a lápiz. No hay un
  `BorderRadius` fijo: si cambia una, cambia la otra.
- **Los cinco botones** (`_botonCuarto`) tienen la forma de
  `formaIdentidad(…, radio: radioSecundario)`, en el `Material` y en el
  `InkWell`. Borde `textMuted` al 0,3 en Profundidad y Dulce; en Neotokyo+, el
  filo de neón (`filoNeotokyo`, el mismo de `SuperficieIdentidad`). Tamaño 56.
- **Las pestañas** de la hoja y las del escaparate de la Tienda son la misma
  pieza, `PestanasObjeto`. En la Tienda se conservan el `TabController` y el
  `TabBarView`: la elegida sigue al controlador y tocar una llama a `animateTo`.
- No cambian la barra crema de arriba, sus colores fijos ni el arte.

## Las hojas abiertas: una sola altura y Vestir (T-253)

- **Comer, Vestir y Decorar miden siempre lo mismo**: `HojaNori.alto(context)`,
  por piezas: relleno 12+12, borde 1+1, título 48, pestañas 48, 8 de aire de la
  rejilla y una fila de celdas (`altoCelda`, que crece con la letra). 254 dp con
  letra normal; tope `alturaMaxima` (la mitad del alto). La tarjeta se monta con
  ese alto exacto: lo que no cabe se desplaza dentro y lo que sobra es aire
  abajo. El pie de Comer («El libro de comidas») va pegado abajo si sobra sitio
  y se desplaza con el resto si no.
- **Vestir ya no tiene fila de fases encima**: Nori se ve sobre la hoja al
  probar ropa. Las fases (huevo, cría, adulto, con candado las no
  desbloqueadas) están en la pestaña **«Fase»** (id `fase`, la tercera tras
  Cabeza y Cuerpo), que usa `PestanaHoja.contenido` (un widget en lugar de la
  rejilla; sin enlace a la Tienda). Sigue siendo `_selectorFases` con
  `_elegirFase` optimista. `_pestanaVestir` recuerda también `fase`.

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
| `botones_px`           | 1520-1696 (D-89; el JSON de marketing dice 1550-1654, pero en el core manda 1520-1696: con el nombre debajo no cabían) |
| `hoja_desde_px`        | 1700                                                        |
| `horizonte_px`         | línea del horizonte de las sombras de contacto: 690 (obligatorio) |
| `sombras`              | apartado de la raíz con el `color` de todas las sombras, `[r, g, b]` 0-255: `[70, 45, 25]` (obligatorio). Sus textos y `referencia` se ignoran |
| `casillas`             | 12 casillas (ver abajo)                                     |
| `fondos`               | `techo` (0-205, opaco, va encima de la pared), `pared` (0-1052), `suelo` (1052-2340) y `exterior` (dentro de la ventana) |

El suelo llega al final de la pantalla (2340): lo de abajo queda detrás de los
botones y de la hoja.

Cada **casilla**: `x` y `y` (fracciones del cuarto; una `y` negativa está por
encima del cuarto, en el techo), `ancho_H`/`alto_H`, `lienzo_px` (el tamaño de
entrega de todas sus piezas: cambiar una por otra no mueve nada), `apoyo`
(`abajo_centro`, `centro`, `arriba_centro`) y `angulo`. La **ventana** añade
`cristal_fraccion` (el hueco transparente del marco dentro de su lienzo).
Además, cada casilla puede traer `sombras` (lista de `contacto`, `pared` y/o
`patas`; si falta, ninguna; un valor desconocido lanza `FormatException`) y
`opcional` (`true` en la cortina: se puede quitar del todo; si falta, `false`).
`nota` se ignora. Aún no se pinta nada con ellos (T-112d).

Modelo (`lib/models/cuarto_nori.dart`): `CasillasCuarto`, `CasillaCuarto`,
`FondoCuarto`, `ApoyoCasilla` y `TipoSombra`. `CasillasCuarto.desdeJson` ignora los campos
desconocidos; si falta uno necesario lanza `FormatException` con su nombre
(`casillas.cama.lienzo_px`). `CasillasCuarto.cargar()` lee el asset una vez con
`rootBundle` y lo guarda (`CasillasCuarto.cargadas`).

## La geometría: `GeometriaCuarto.calcular(casillas, pantalla, {altoMinimoHoja, altoHojaFijo})`

Función pura (`lib/models/geometria_cuarto.dart`) que da, en px de pantalla, el
rectángulo de cada casilla, de los fondos, del cristal (`exterior`), de la zona
de botones y de la hoja.

- **k = min(ancho / 1080, alto / ALTO_MINIMO)**, con `ALTO_MINIMO =
  hoja_desde_px + kPestanaMinimaHoja` (96 px de referencia). Normalmente manda el
  ancho.
- **`altoMinimoHoja`** (por defecto 0; `CuartoNori` lo recibe y lo pasa):
  si es > 0, `k` también se limita a `(alto − altoMinimoHoja) / hoja_desde_px`,
  así la hoja asoma al menos esos píxeles de PANTALLA (no de referencia). Nunca
  negativo. `MascotaScreen` pasa 96, lo que mide la hoja plegada (asa + franja).
  Con 0, todo sale como antes.
- **`altoHojaFijo`** (por defecto 0; `CuartoNori` lo recibe y lo pasa; T-154a):
  si es > 0, la hoja asoma EXACTAMENTE eso en px de pantalla
  (`hojaArriba = alto − altoHojaFijo`), `k` también se limita a
  `max(0, alto − altoHojaFijo) / hoja_desde_px`, y los botones (pegados encima,
  4 px de referencia·k) y el suelo (`hojaArriba + 640·k`) bajan con ella.
  `MascotaScreen` pasa 40 más el `padding.bottom` del sistema. Ejemplo, 411 × 770
  con 40: `k = 411/1080`, hoja en 730, botones unos 83 dp más abajo que antes.
  Con 0, todo sale como antes.
- El cuarto se ancla arriba (y = 0). Si manda el alto (tablet, plegable), el
  cuarto queda centrado en horizontal y el techo, la pared y el suelo llegan a los
  dos bordes.
- **Si sobra alto**, se lo queda el suelo: la hoja asoma siempre
  `(2340 − 1700)·k`, su borde sube, los botones suben con ella (misma separación
  que en la referencia) y el suelo llega hasta el borde de arriba de la hoja más
  `(2340 − 1700)·k`.
- **Si falta alto**, la hoja asoma menos, nunca menos de su pestaña (lo garantiza
  `k`).
- Lo que se usa como tamaño va protegido con `max(0.0, …)`; un área absurda no
  lanza.

Casilla en pantalla: `x = desplazamiento + x0·1080·k`, `y = (342 + y0·1015)·k`.
`recorte_cuarto_px` se lee pero no se aplica como recorte: ninguna pieza lo
pasa y el suelo sí llega por detrás de los botones.

## Las capas

`ordenCapasCuarto` (un solo sitio), de atrás adelante: exterior, pared, suelo,
techo, ventana, cortina, librería, planta, lámpara de leer, sillón, mesilla,
despertador, cama, alfombra, Nori, cable, lámpara de techo, **luz_casa**
(la luz común de la casa, T-112d2), **tinte** (el color del cuarto según la
hora) y **luces** (el brillo de las lámparas) — estas dos SOLO con `luzPorHora`
—, **casillas_tocables** (ver abajo), botones, hoja. Cada capa lleva
`ValueKey('capa_<id>')`.

La mesilla y el despertador van ANTES que la cama (T-112d1a): la cama los tapa.

El **exterior** va en el hueco del cristal y detrás de la pared. **El widget
recorta ese hueco en CUALQUIER pared** (la provisional o una pieza `pared` de
verdad): una pared no trae agujero y se puede cambiar sin mirar dónde está la
ventana. Si la ventana cambia de casilla, el hueco la sigue solo.

### Casillas vacías: `provisionales` (T-112d1a)

- `provisionales: false` (por defecto): una casilla (también la ventana) sin
  pieza en `piezas` NO pinta nada: ni rectángulo, ni etiqueta, ni sombra de
  contacto. Nori sigue igual. Sin pieza de ventana, ni exterior ni hueco en la
  pared.
- `provisionales: true`: como antes, el rectángulo con su id. Lo usa el ejemplo.
- Pared, suelo y techo sin pieza se ven provisionales SIEMPRE: el cuarto nunca se
  ve vacío por detrás.

### Fondos al ancho y alineados arriba

La pieza de pared, suelo o techo se pinta al ANCHO del rectángulo de su fondo
(`g.fondos[id]`), alineada arriba y conservando la proporción (un `FittedBox`
`fitWidth`, `topCenter`, `hardEdge`). El suelo mide 1080 × 1288 en la
referencia: si el rectángulo es más alto, lo de abajo queda sin pieza (detrás de
la hoja); si es más bajo, la pieza se corta por abajo. Las casillas no cambian:
su pieza llena su rectángulo. La pieza provisional de un fondo llena el
rectángulo, sin `FittedBox`.

### La máscara del cristal (`mascaraCristal`)

`ImageProvider?`: la máscara del cristal de la ventana puesta, opaca donde va el
cristal y del tamaño del lienzo de la ventana. Una vez decodificada:

- la pared se pinta con el hueco que da la máscara (un `ShaderMask` con
  `BlendMode.dstOut` y un `ImageShader` de la máscara, estirada sobre el
  rectángulo de la casilla `ventana` en las coordenadas de la pared);
- el exterior se pinta en TODO el rectángulo de la casilla `ventana` (la pared
  tapa lo que no es cristal), no en `g.exterior`.

Sin máscara (`null`, aún sin decodificar o error al decodificarla) vuelve a lo de
siempre: recorte rectangular de `g.exterior` y exterior en `g.exterior`. Un error
nunca lanza. La resolución del proveedor va en un `StatefulWidget` privado
(suelta el viejo al cambiar de proveedor y quita su listener al morir).

### Lo monta `MascotaScreen` (T-112d1b)

- **La habitación básica de serie y el aviso (T-112e)**: al abrir el cuarto la
  app consigue sola las nueve piezas de `piezasBasicasCuarto` (a 0 puntos) y
  pone las que falten, una vez por cuenta; después, una vez por cuenta, el aviso
  «¡Nori estrena cuarto!» sale como tarjeta (diálogo) sobre la pantalla, con los
  botones y la hoja plegada debajo, oscurecidos, hasta «¡A verlo!» (T-154c).
  Reglas y marcas en `casa-nori.md` («La alfombra de regalo y la habitación
  básica de serie»).

- **Piezas sin reserva**: todas las del cuarto son `ObjetoCasa(..., conReserva:
  false)`: mientras no hay fichero no se pinta nada (ni dibujo de reserva).
- **Fondos en su caja de referencia**: pared, suelo y techo van dentro de un
  `SizedBox.fromSize(size: casillas.fondos[id]!.px.size)` (con el JSON de hoy:
  techo 1080 × 205, pared 1080 × 1052, suelo 1080 × 1288), que es el hijo con
  tamaño propio que necesita el `FittedBox` de `CuartoNori`. Si el fondo no está
  en el JSON, esa pieza no entra.
- **La barra de arriba se pliega (T-154b)**: arranca plegada (pastilla del
  nombre y monedas) y se despliega con la barra de siempre; ver `casa-nori.md`.
  Como su alto cambia, la tarjetita del recetario va **debajo de la barra, en la
  misma `Column`** (ya no se mide la barra) y la sigue al plegar o desplegar.
- **La máscara del cristal sale del manifiesto**: la ruta es
  `manifiestoArteNotifier.value.objetos[<código en «ventana», con la prueba
  encima>]?.cristal`. Cuando cambia (otra ventana, llega o cambia el manifiesto)
  se pide el fichero sin esperar y, al llegar, si la ruta sigue siendo la misma
  y la pantalla está montada, se pasa `FileImage` a `CuartoNori.mascaraCristal`.
  Sin ruta o sin fichero, `null`. Nunca lanza. Seam de test:
  `MascotaScreen.imagenArte` (también para las `ObjetoCasa` del cuarto).
- **La barra de arriba (D-89)** es crema al 60 % (`colorBarraCuarto`), deja ver el
  cuarto por detrás y es igual en las tres identidades: colores fijos
  (`colorTextoBarraCuarto`, `colorTextoSuaveBarraCuarto`, `colorXpBarraCuarto`),
  no los tokens. Mismos textos, estructura y toques.
- **Formas y Nori a su tamaño (T-112d2)**: `formas` sale de cada `ObjetoArte`
  puesto (silueta, base y patas entre `casillas[id].lienzo`; sin silueta o sin
  base, sin forma) más `'nori': formaNori(rect de la casilla nori, fase)`.
  `_noriCuarto` pinta a Nori en `cajaNori(...)` (un cuadrado de lado T con los
  pies en el borde de abajo de la casilla), sin recortar (`Clip.none`).
  `luzPorHora: false`.
- **Test a petición con el arte real**: `test/cuarto_arte_real_test.dart` pinta
  la colección `basica` y la `brote` a 1080 × 2340 y exporta
  `build/cuarto_arte_basica.png` y `build/cuarto_arte_brote.png`, con las
  sombras (formas del manifiesto y `formaNori`), Nori cría sonriente
  (`Image.asset`) en `cajaNori` y `luzPorHora: false`. Ya no se cuelga: carga
  TODAS las imágenes (también Nori) ANTES de `pumpWidget`, dentro de
  `tester.runAsync`, con `provider.resolve(ImageConfiguration.empty)` y un
  `Completer` en su `ImageStreamListener` (durante el tiempo simulado de
  `pumpWidget` las imágenes empiezan a cargarse y `precacheImage` esperaba una
  carga que nunca avanzaba). Necesita una carpeta `arte/` hecha con
  `publicar_arte.py --casa`:

```
NORDAY_ARTE_CUARTO=<carpeta arte> flutter test test/cuarto_arte_real_test.dart
```

## Casilla elegida y casillas tocables (T-111e2)

Tres parámetros opcionales, para Decorar. Sin ellos el cuarto es idéntico (la
capa `casillas_tocables` ni entra en el árbol):

- `casillaElegida` (`String?`): se marca con un borde redondeado (radio 12,
  3 px, `tokens.primary`) del tamaño de su casilla, con una etiqueta pequeña
  centrada encima (fondo blanco al 90 %, borde del mismo color, `labelMedium`).
  Clave: `ValueKey('marca_<id>')`.
- `casillasTocables` (`Set<String>`, vacío) y `alTocarCasilla`
  (`ValueChanged<String>?`): sobre cada casilla tocable, un área transparente
  (`ValueKey('casilla_<id>')`, `Semantics(button: true, label: nombre)`) que
  llama con su id. Si dos se pisan, gana la de delante (la que va después en
  `ordenCapasCuarto`). Valen también `pared`, `suelo` y `techo` (su rectángulo
  es el de `g.fondos`).
- `nombreCasilla` (`String Function(String)?`): el nombre de la etiqueta y de
  Semantics; sin él, el id.
- `casillaProbando` (`String?`, T-132b): la casilla con una pieza a prueba que
  aún no es tuya. Su rectángulo lleva el filo discontinuo de «Probando»
  (`PintorFiloDiscontinuo`, radio 12, `tokens.primary`), sin etiqueta ni
  toques. Clave: `ValueKey('probando_<id>')`. Va en la misma capa que la marca.

La marca y las áreas van en la capa `casillas_tocables`, entre `luces` y
`botones`: encima de piezas, tinte y luces, debajo de botones y hoja. La marca
no recibe toques.

**Con una hoja abierta** (H34, 11-dic): el cuarto se queda quieto a pantalla
completa, a escala 1, y la hoja flota encima. Antes (T-154a, T-178c) el cuarto
se alejaba con `Transform.scale` y llevaba detrás un `fondo_cuarto`; ambos se
quitaron, y con ellos la medida de la hoja (`_claveHojaZona`).
- La burbuja va fuera del cuarto, pegada a Nori, en `bottom: alto − nori.top + 4`.
- La burbuja de ánimo sale **al tocar a Nori** (T-157), no al entrar: sin hoja
  abierta, `casillasTocables` lleva `'nori'` y `_tocarNori()` la enseña 8 s o,
  si ya se ve, la esconde.

## El exterior y la luz

T-111b. Lo que se ve por el cristal cambia solo según la hora. **Diseño de
marketing, decidido por Quim el 2-dic.**

### La regla

Cinco estados, `EstadoExterior { amanecer, tarde, noche, lluvia, nieve }`
(`lib/theme/exterior_cuarto.dart`); `tarde` es el de día.

Con la salida y la puesta del sol del día (calculadas en el móvil, sin red, con
latitud y longitud):

| Estado   | Desde                             | Hasta                            |
| -------- | --------------------------------- | -------------------------------- |
| amanecer | 45 min antes de la salida del sol | 1 h después de la salida         |
| tarde    | el fin del amanecer               | 45 min después de la puesta      |
| noche    | 45 min después de la puesta       | el amanecer (pasa la medianoche) |

Sin ubicación, o si ese día no hay salida o puesta (latitudes polares), horas
fijas en la **hora local del móvil**: amanecer de 7:00 a 9:00, noche de 20:30 a
7:00, tarde el resto.

**Lluvia y nieve** (T-112g): de noche, `noche`; si no, si nieva, `nieve`; si no,
si llueve, `lluvia`; si no, la de la hora. (Nevando y lloviendo a la vez,
`nieve`.) La regla de la hora no cambia: solo se añade la nieve.
**Nunca un error**: lo que falle (coordenadas absurdas, NaN), horas fijas.

Todas las horas están juntas y con nombre al principio del fichero:
`antelacionAmanecer` (45 min), `duracionAmanecerTrasSalida` (1 h),
`retrasoNocheTrasPuesta` (45 min), `minutoFijoAmanecer` (7:00),
`minutoFijoTarde` (9:00), `minutoFijoNoche` (20:30).

### Las funciones (puras)

- `solDelDia(DateTime dia, double latitud, double longitud)` →
  `({DateTime salida, DateTime puesta})?`, en UTC. Algoritmo de la NOAA (Solar
  Calculator) con la refracción estándar (zenit 90,833°), afinado una vez con
  el sol de la propia salida y puesta. `null` si el sol no sale o no se pone, o
  si las coordenadas no valen. Se escribe, no se importa: el core no gana
  dependencias.
- `estadoExterior(ahora, {latitud, longitud, lloviendo = false, nevando = false})`: la regla.
  El día del sol es el día solar del lugar (la hora UTC corrida por la
  longitud), así la noche que pasa la medianoche se compara con la salida del
  sol que le toca.
- Cifras de referencia de los tests (timeanddate.com, Madrid): 21-jun-2026
  sale 6:44 y se pone 21:48 (CEST); 21-dic-2026 sale 8:34 y se pone 17:51 (CET).

### El reloj: `RelojExterior`

`lib/services/reloj_exterior.dart`. Un `ValueNotifier<EstadoExterior>` que
calcula al crearse, al volver la app a primer plano (`WidgetsBindingObserver`,
`resumed`) y cada 15 min con un `Timer` mientras vive. **Solo avisa si el
estado cambia.** El reloj (`DateTime Function() ahora`), la ubicación
(`latitud`, `longitud`; `null` en esta fase), `lloviendo` y `nevando` (siempre
`false` en esta fase) se pasan en el constructor. `dispose()` para el `Timer` y el
observador.

### En `CuartoNori`

Parámetro `exterior` (por defecto `tarde`):

- **El exterior** (la capa `exterior`, T-112g): por defecto, el paisaje de
  marketing de cada estado, el asset del core
  `assets/cuarto/exterior_<estado>.webp` (`package: 'norday_flutter_core'`, 1024
  × 1024), con `BoxFit.cover`, centrado y `gaplessPlayback`. Si el asset falla
  (`errorBuilder`), el degradado liso de antes (amanecer, melocotón claro a
  amarillo pálido; tarde, azul cielo; noche, azul marino oscuro; lluvia, gris
  azulado; nieve, blanco azulado). Si `piezas` trae `exterior_<estado>`, se
  pinta eso (y `exterior` a secas, el de T-111a, sirve para todos los estados).
- **Dónde va**: con `mascaraCristal` y `cajaCristal` (la caja del cristal en
  FRACCIONES del lienzo de la ventana), el exterior ocupa esa caja dentro del
  rectángulo de la casilla `ventana`, no la casilla entera: así `cover` ajusta
  el paisaje al cristal de cada ventana. Con máscara y sin caja, toda la
  casilla; sin máscara, el hueco del JSON (`g.exterior`). La pared y la máscara
  no cambian: el exterior sigue debajo de la pared y del marco. La caja sale
  del manifiesto (`ObjetoArte.cristalCaja`, clave `cristal_caja`); `MascotaScreen`
  la divide por el `lienzo` de la casilla ventana.
- **El tinte** (capa `tinte`, entre `lampara_techo` y `botones`): un color
  translúcido por estado, constantes `tinteCuartoAmanecer`, `tinteCuartoTarde`
  (ninguno), `tinteCuartoNoche` y `tinteCuartoLluvia` (la nieve usa el de la
  lluvia) (**se ajustan con Quim**). Los botones y la hoja no se tiñen.
- **Las luces** (capa `luces`, justo después del tinte): para `lampara_techo` y
  `lampara_leer`, si `piezas` trae `<casilla>_luz`, se pinta en su casilla con
  `BlendMode.plus`; si no, un brillo provisional (degradado radial amarillo
  cálido, centrado en la casilla y del doble de grande). Entero de noche y con
  lluvia, al 50 % al amanecer, nada de tarde.
- **El fundido**: al cambiar `exterior`, el exterior, el tinte y las luces pasan
  al estado nuevo en 2 s (`duracionFundidoExterior`) sin que se mueva nada. El
  cielo nuevo entra encima del viejo (el hueco no se transparenta). Con
  «reducir movimiento» (`MediaQuery.maybeDisableAnimationsOf`), de golpe.

### Qué queda para la fase 2

Lo decide Quim: la **ubicación aproximada** (permiso, privacidad y de dónde
sale) y el **servicio del tiempo** (para saber si llueve). Hoy no hay permisos
ni red en el core ni en el ejemplo, y `RelojExterior` va sin ubicación y sin
lluvia.

### Depuración en el ejemplo

El panel del ejemplo lleva un selector «Exterior»: Automático (el de
`RelojExterior`) o forzado a amanecer, tarde, noche, lluvia o nieve.

### Capturas a petición para marketing

`test/cuarto_arte_real_test.dart` (solo con `NORDAY_ARTE_CUARTO=<carpeta arte>`;
sin ella, skip) exporta en `build/` a 1080 × 2340 (dpr 1): `cuarto_arte_basica.png`
y `cuarto_arte_brote.png` (con el exterior de tarde de verdad y la caja del
cristal); `cuarto_exterior_<ventana>_<estado>.png` (basica y brote × los cinco
estados, 10 PNG); y `hoja_tarjetas_<casilla>.png` para cama, ventana y pared:
una **cuadrícula** de 1080 de ancho con las tarjetas de esa casilla (la básica y
la Brote, `ObjetoCasa(tarjeta: true)` a 70 px sobre `surface`, con su nombre
debajo), no la hoja de Decorar de `MascotaScreen`.

## Piezas provisionales

Con `provisionales: true` (sin él, una casilla vacía no pinta nada; ver arriba),
una casilla sin pieza en `piezas` pinta un rectángulo redondeado del tamaño
EXACTO de su casilla, con un color suave distinto y su id del JSON pequeño en el
centro (relleno de desarrollo, no un texto de la app). La ventana es solo el
marco (el cristal, transparente); la cortina es translúcida para que se vea la
ventana; el exterior es un degradado liso por estado (ver «El exterior y la luz»). Pared crema, suelo madera clara y
techo con 3 vigas de lado a lado. Los colores están juntos al principio del
fichero.

El **cable** de la lámpara de techo lo pinta el widget como la referencia: color
(120, 95, 70), grosor 3·k, del borde de arriba de la pantalla hasta el borde de
arriba de su silueta + 2·k (`formas['lampara_techo'].silueta.top`); sin forma,
hasta el borde de arriba de la casilla.

## Sombras (T-112d2)

Las tres sombras son las de `escena.py` de marketing, con sus fórmulas TAL CUAL:
están en `docs/referencia/escena_marketing_20261202.py` (`sombra_contacto`,
`sombra_huella`, `sombra_pared`). Las medidas están en px de la pantalla de
referencia (1080 × 2340) y en el móvil se multiplican por `k`; los desenfoques
son sigma = el radio de PIL, por `k`. No inventamos ningún número.

- **Quién las lleva**: la lista `sombras` del JSON de cada casilla (Nori:
  `["contacto"]`, con fuerza 1,2). Van justo antes de la pieza (también Nori) y
  en este orden: `pared` si la casilla la tiene; después `contacto` o `patas`.
  Solo con pieza y con su forma: **sin forma no hay sombra** (nunca se
  inventa). Claves: `sombra_pared_<id>`, `sombra_contacto_<id>`,
  `sombra_patas_<id>`.
- **La forma** (`FormaPieza`, `models/forma_pieza.dart`): silueta, base y
  patas en FRACCIONES del rectángulo de su casilla (pueden salirse de 0-1). Sale
  de `silueta`, `base` y `patas` del manifiesto dividiendo por
  `casilla.lienzo` (`FormaPieza.deObjeto`). Se pasa a `CuartoNori.formas`.
- **Contacto** (`PintorSombraContacto`): `w` = ancho de la base, `cx` su centro,
  `yb` su fila de abajo; `aplast = clamp((yb_ref − 690) / 1600, 0,10, 0,35)`
  (690 = `horizonte_px`). Núcleo: elipse `(cx ± 0,55w, yb ± 0,35·w·aplast)`,
  intensidad 110·fuerza, desenfoque `max(3, 0,03w)`. Ancha: `dx = 0,18w`, elipse
  `(cx − 0,6w + dx, yb − 0,5·w·aplast, cx + 0,75w + dx, yb + 0,9·w·aplast)`,
  intensidad 70·fuerza, desenfoque `max(8, 0,09w)`.
- **Patas** (`PintorSombraPatas`, el sillón): `cx` = centro de las patas, `cy` =
  media de `y` − 0,04h, `sx = max(ancho entre patas, 0,3·pw) · 0,62`. Huella:
  elipse `(cx − 0,9sx, cy − 0,1h, cx + 1,15sx, cy + 0,04h)`, intensidad 150,
  desenfoque `max(8, 0,1sx)`. Cada pata: `r = max(ancho·0,9, 0,055·pw)`, elipse
  `(x − r, y − 0,32r, x + 1,3r, y + 0,3r)`, intensidad 170, desenfoque 3.
- **Una encima de otra, no el máximo (T-152, 9-dic)**: cada elipse se pinta
  directamente en el color `sombras.color` (70, 45, 25), con su intensidad como
  alfa y su `MaskFilter.blur`, en modo normal y sin capa aparte (`pintarSombras`,
  `widgets/sombras_cuarto.dart`). Antes se juntaban con el máximo, como
  `ImageChops.lighter` (una capa con filtro de color y `BlendMode.lighten`), pero
  con Impeller no salía nada: `lighten` es una mezcla avanzada. Donde se pisan
  dos elipses, la sombra queda algo más oscura que en `escena.py`.
- **Pared** (`sombra_pared`): la silueta de la pieza (el mismo widget),
  desplazada (+16, −6)·k, desenfocada sigma 16·k, en el color (90, 60, 35) — OJO,
  otro color que el de contacto —, al 22 % y recortada por encima de la línea
  pared-suelo + 4·k.

## La luz de la casa (`luz_casa`) y `luzPorHora`

- **`luz_casa`**: la capa va justo después de `lampara_techo` (encima de todo el
  cuarto y de Nori, debajo de botones y hoja). Pinta
  `assets/cuarto/luz_casa.png` (paquete `norday_flutter_core`) en el recorte del
  cuarto (de 0 a `recorte_cuarto_px[1]`, con el ancho y el desplazamiento del
  cuarto) con `BlendMode.multiply`. La imagen se resuelve como la máscara (un
  resolutor que nunca lanza; sin imagen, no se pinta, pero la capa existe).
  Ignora toques y va en `ExcludeSemantics`. `luzCasaImagen` es el seam de test.
- **`luzPorHora`** (`false` por defecto): con `false` NO se añaden las capas
  `tinte` ni `luces` (marketing las ha aparcado); con `true`, como antes (el
  ejemplo lo usa). El exterior por la hora no cambia.

## Nori a su tamaño: `cajaNori` y `formaNori`

`cajaNori(casillaNori, fase)` da el cuadrado donde se pinta el lienzo de 1024
de Nori: lado `T = alto de la casilla / ((787 − 230) / 1024)`: el CUERPO de Nori
cría (sin el brote, que empieza en 230) llena el alto de su casilla, como en la
maqueta de marketing, y el brote asoma por encima (Quim, 2-dic, la opción A);
huevo y adulto, a la misma escala,
centrado en x y con los pies (el «abajo» visible de su fase: cría 787, huevo
853, adulto 894) en el borde de abajo de la casilla. `formaNori(casillaNori,
fase)` da su `FormaPieza` (base y silueta con alfa > 40, medidas el 2-dic) en
fracciones de la casilla. Fase desconocida: la de cría.

## Constantes (ajustables con Quim)

- `kPestanaMinimaHoja` = 96 (geometría).
- Las sombras no tienen constantes ajustables: son las fórmulas de la
  referencia (ver «Sombras»). Antes (T-111) había `sombraFactorAncho`,
  `sombraAltoRef` y `sombraOpacidad`; ya no existen.
- Colores y radio de las provisionales, y el cable: privados, en el mismo
  fichero.

## Accesibilidad

El cuarto entero es una imagen decorativa (`ExcludeSemantics` por capa) salvo lo
que pongan `nori`, `botones` y `hoja`, y las áreas tocables de Decorar (botón
con el nombre de la casilla; la marca va excluida).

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

## Cómo se mueve Nori en el cuarto

En el cuarto, Nori está quieta (`MascotaAnimadaViva.quieta`, H22, D-105): ni
respira, ni vaivén, ni balanceo; antes solo respiraba y parecía flotar. El
aplastón y la comida siguen igual; en Hoy y en los demás sitios, las tres capas de siempre.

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

`test/cuarto_nori_test.dart` y `test/exterior_cuarto_test.dart` (la regla, el
sol y el reloj). Dos tests que solo corren a petición exportan las tres
pantallas (`cuarto_1080x2340.png`, `cuarto_1080x1920.png`,
`cuarto_1600x2560.png`) y, en 1080 × 2340, un PNG por estado del exterior
(`cuarto_1080x2340_<estado>.png`):

```
NORDAY_CUARTO_PNG=/ruta/carpeta flutter test test/cuarto_nori_test.dart --plain-name exporta
```

## El cuarto en pequeño: `CuartoEnPequeno` (T-132b, D-98)

`widgets/cuarto_en_pequeno.dart`. Lo usa la ficha de la Tienda para enseñar
una pieza de la casa en tu cuarto antes de comprarla.

- Recibe `casa` (lo puesto con la pieza a prueba ya encima) y
  `casillaProbando`. Lee las casillas (`CasillasCuarto.cargar`) y pide la
  máscara del cristal de la ventana como `MascotaScreen`.
- Pinta `CuartoNori` con la geometría de la pantalla de referencia a su ancho
  (`anchoMaximo`, 320 por defecto; alto = ancho · 2340 / 1080) y lo recorta
  por debajo de lo más bajo del cuarto (la alfombra) más `24·k`, con radio 12.
  Sin botones, sin hoja y sin toques. Por la ventana, `exterior` (por defecto
  `EstadoExterior.tarde`).
- Nori va quieta: `NoriVestida` con `prendasEquipadasNotifier`, en `cajaNori`,
  en la fase de `faseMascotaNotifier` (cría si no se sabe), con su
  `formaNori` para la sombra.
- **Las piezas, las formas y el cristal salen de las mismas funciones que usa
  `MascotaScreen`** (`piezasDelCuarto`, `formasDelCuarto`,
  `rutaCristalDelCuarto`, `cajaCristalDelCuarto`): un cambio en cómo se monta
  el cuarto vale para los dos.
- Seams de test: `cargarCasillas` e `imagen`. Tests:
  `test/cuarto_en_pequeno_test.dart`.
- **Parámetros para la postal de Nori (T-153a)**, todos opcionales; sin ellos,
  igual que en la Tienda:
  - `fase`: la fase de Nori (`null`: `faseMascotaNotifier` o cría).
  - `exterior`: lo que se ve por la ventana.
  - `casillas`: ya leídas; se usan desde el primer fotograma y no se llama a
    `cargarCasillas`.
  - `ficheros` (casilla → `File`): va a `piezasDelCuarto(ficheros:)`; cada pieza
    es un `Image.file` (con `errorBuilder` vacío) y una casilla que no esté en el
    mapa no entra. Sin él, `ObjetoCasa`.
  - `mascaraCristal`: ya resuelta; se usa tal cual y no se pide nada.
  - `prendas` y `manifiesto`: van a la `NoriVestida` de Nori (el `imagen` que ya
    existía también).
  - `aSangre`: sin esquinas (`ClipRect`), todo el ancho y alto de la caja, y el
    cuarto subido para dejar 8 px de referencia (`8·g.k`) por encima del borde
    de arriba de la casilla `ventana` (sin ella, de `g.cuarto`): sin techo. Por
    abajo se recorta donde caiga.

## Cargando y error (T-179)

En modo zona, mientras carga sale `EsqueletoCuarto` (pared y suelo lisos de
`PaletaCuarto`, barra y botones en esqueleto; con las casillas cargadas, la
línea del suelo es la de `GeometriaCuarto`). Si `getMascota` falla y nunca había
cargado, o si fallan las casillas, sale `ErrorCuarto` (Nori, `cuartoError` y
«Reintentar», que lo vuelve a cargar): nunca se pinta el cuarto con valores de
partida. Si la mascota ya había cargado y falla al volver a la pestaña, se
quedan los datos y sale el `SnackBar` de siempre. La pantalla antigua (sin
`disenoZona`) no cambia. Seam de test: `MascotaScreen.cargarCasillas`.

## La primera entrada, entera (T-241, H39)

Dos piezas para que el cuarto no se vea montándose pieza a pieza:

- **`precargarCuarto(context, {usuarioId})`** (`widgets/precarga_cuarto.dart`,
  en el barrel). La app la llama con `unawaited` mientras el usuario está en
  Hoy. Asegura el manifiesto, saca las rutas de la casa puesta
  (`rutasDelCuarto`, con el mismo criterio que `piezasDelCuarto`) y de las
  prendas puestas (`rutasDePrendasPuestas`, la misma decisión que
  `NoriVestida`), las resuelve con `ArtePrendasService().imagen` (quedan en la
  caché común de T-240). **No descomprime** (desde el 12-dic): antes hacía
  `precacheImage` al ancho de la pantalla, pero cada pieza se pinta al ancho de
  su casilla y la caché de imágenes distingue por ancho, así que no servía y
  gastaba memoria. Nunca lanza; una segunda llamada con la primera en marcha
  devuelve el mismo `Future`. Seams: `imagen`, `casa` y `prendas`.
- **El fundido de entrada** en `MascotaScreen` (modo zona). Al pintar el cuarto
  por primera vez, con su geometría, cada pieza de la casa cuenta cuando está
  **descomprimida al ancho al que la pinta `ObjetoCasa`**
  (`imagenesDelCuarto`: la casilla, o la caja de su fondo en pared, suelo y
  techo; `ObjetoCasa.anchoDescodificado`), con la misma clave de la caché que
  `Image.file(cacheWidth:)`; si no, las piezas salían de una en una al levantar
  el velo (Quim, 12-dic). **Las prendas, igual**: cada una descomprimida al
  ancho al que la pinta `NoriVestida` dentro de `MascotaAnimadaViva`
  (`ImagenMascota.anchoDescodificado` con el lado de Nori en su casilla,
  `cajaNori`, y `margenAnimacionMascota`). Seam:
  `MascotaScreen.descomprimirImagen` (por defecto `precacheImage`; una imagen
  rota cuenta como lista). Si todo está listo, se ve como siempre. Si no, `CuartoNori.opacidadEscena` es 0 (la
  `escena_cuarto`: fondo, piezas, Nori y sombras; los botones, la hoja, las
  áreas tocables y la barra no se velan) hasta que llegue todo o pasen 1,5 s, y
  entonces sube a 1 en 250 ms. Con «reducir movimiento», de golpe. Una vez
  resuelta, no se vuelve a esperar en la vida de la pantalla (cambiar una pieza
  en Decorar se ve al momento). Si hay algo puesto y el manifiesto aún no ha
  llegado, también se espera (con el mismo plazo).
