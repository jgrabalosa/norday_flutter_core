# La casa de Nori: `EscenaNori`

T-064 (parte 1). Hoy Nori no vive en ningún sitio: su «terrario» es una franja
de suelo. La casa es donde vive, y ocupa toda la pantalla de Nori. Esta tarea
solo añade las piezas; nadie las monta todavía (eso es T-065, detrás del
interruptor `pantallaNoriZona` de Habits).

> **Desde T-111e1 el core usa las casillas del cuarto, no los sitios de
> abajo.** Todo lo que sigue sobre `EscenaNori`, `MundoCasa`, `zonaCasa`
> (`Fondo`, `Suelo`, `Izquierda`, `Derecha`, `Arriba`) y los fondos está
> **obsoleto**: sigue compilando y con sus tests, marcado `@Deprecated`, hasta
> la tarjeta de limpieza del cuarto. Lo vigente es la sección siguiente.

## Las casillas (T-111e1)

Lo puesto en la casa se guarda **por casilla del cuarto**: la categoría del
producto es la casilla, en minúscula, igual que los ids de
`assets/cuarto/casillas_nori_v1.json` (el backend, V46).

- `casillasCasa` (`lib/theme/casa_nori.dart`): `alfombra`, `planta`,
  `lampara_leer`, `cama`, `mesilla`, `despertador`, `libreria`, `sillon`,
  `lampara_techo`, `cortina`, `pared`, `suelo`, `techo`. Ese orden es el de la
  tienda y el de las pestañas de Decorar. Pared, suelo y techo no tienen caja
  en el JSON. `sitiosCasa` ya no existe.
- `nombreCasilla(l, id)`: el nombre traducido (`casilla*` en los `.arb`); un id
  desconocido se ve tal cual.
- `casaEquipadaNotifier` (casilla → código), `aplicarCasaEquipada` y
  `Equipamiento` (validación, copia local, inventario) usan `casillasCasa`. Un
  sitio viejo se rechaza.
- `esDeCasa`: la categoría está en `casillasCasa`. La pestaña Casa de la tienda
  agrupa por casilla en ese orden, solo las que tienen productos.
- `ObjetoArte.fromJson` acepta como `sitio` una casilla (sin mayúsculas, se
  guarda en minúscula). Los cinco sitios viejos tal cual (`Suelo`...) dan
  `null`. `ObjetoCasa`: dibujo de reserva de `alfombra` (el de Suelo), `planta`
  (el de Izquierda) y `lampara_leer` (el de Derecha); cualquier otra casilla,
  un rectángulo redondeado neutro.
- **Decorar** (`MascotaScreen._hojaDecorar`): sin fondos. Una pestaña
  `pestanaObjetosCasa` por casilla, **solo las que tienen algo** (algo tuyo en
  el inventario, algo a la venta hoy o algo puesto); si no sale ninguna, la de
  `alfombra`. Empieza en la primera que salga; si la pedida (por la tienda o la
  guardada) no sale, la primera. Una petición de Decorar es siempre un objeto.
- La alfombra de regalo se mira y se pone en `alfombra`.
- **Decorar en el cuarto (T-111e2)**: `CuartoNori` pinta lo puesto, más lo que
  se prueba (`_mapaCasaConPrueba`), como un `ObjetoCasa` por casilla de
  `casillasCasa` (`piezas`). Con Decorar abierta, **solo se marca la casilla de
  la pestaña abierta** (borde `marca_<id>` con su nombre); **tocar una pieza del
  cuarto abre su pestaña** (`casilla_<id>` → `_tocarSitioDecorar`); **solo se
  pueden tocar las casillas que tienen pestaña** (las mismas que calcula
  `_casillasDecorar`: una casilla sin nada, como `cama` sin productos, no
  tiene área). Pared, suelo y techo se tocan igual que el resto. Sin Decorar
  abierta no hay marca ni áreas. Al tocar una pieza, `HojaNori` cambia de
  pestaña porque sigue a `pestanaInicial`. Un toque sobre una pieza no tocable
  cae en el área de lo que haya detrás (p. ej. la pared).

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

## La hoja común: `HojaNori` (T-066)

Comer, Vestir y Decorar se hacen igual: una hoja que sube hasta media pantalla,
con pestañas por sitio y tarjetas, donde tocar pone y tocar lo que no tienes lo
prueba. Una sola pieza para las tres (`widgets/hoja_nori.dart`, exportada). Nadie
la monta todavía (T-065).

- **No es un `showModalBottomSheet`**: es un panel que se pinta DENTRO de la
  pantalla, en un `Stack`, pegado abajo; la escena de encima se sigue viendo y
  tocando. `HojaNori.alturaMaxima(alto)` (la mitad) es lo que T-065 pasará como
  `huecoInferior` de `EscenaNori`. Con más tarjetas, se desplazan dentro.
- **Lleva**: asa, título y subtítulo, botón de cerrar (48 px, tooltip
  `comunCerrar`), `cabecera` opcional (Vestir pondrá las fases), pestañas,
  tarjetas en tres columnas, `pie` opcional y `prueba` (la franja).
- **Datos**: `PestanaHoja(id, nombre, tarjetas)` y `TarjetaHoja(codigo, nombre,
  dibujo, estado, precio, cantidad, nueva, ocupada, alTocar)`. `EstadoTarjeta`:
  `nada`, `puesta`, `tuya`, `enTienda`, `probando`. La hoja ordena siempre:
  «Nada» (o lo de serie), lo tuyo y lo de la tienda (estable dentro de cada
  grupo). Textos: «Nada», «En uso», «Lo tienes», «{n} puntos» (o «Gratis»),
  «Probando» (`casaProbando`) y «Tienes {n}» (`cantidad` > 1).
- **`FranjaPrueba(nombre, precio, saldo, alDejar, alComprar, comprando)`**:
  «{nombre} · {precio} puntos», «Te quedarían {saldo − precio} puntos», «Dejar» y
  «Comprar y poner». Sin saldo: `tiendaTeFaltan` y «Comprar y poner»
  desactivado. Con `comprando`, el botón va ocupado. La compra es ahí mismo:
  quien monta la hoja llama a `TiendaScreen.comprar` y pone `comprando`.
- **Reglas**: nunca una hoja encima de otra (al abrirse una, la anterior llama a
  su `alCerrar`); Atrás cierra (`PopScope`) y quita la prueba; el botón de
  cerrar también quita la prueba (llama a `prueba.alDejar` y luego a
  `alCerrar`); una tarjeta `ocupada` no se puede volver a tocar.
- **Accesibilidad**: cada tarjeta es un botón con «nombre, estado» (y «Nuevo»),
  de 48 px como mínimo. Con «reducir movimiento», la hoja aparece sin animar.
- Las superficies son `SuperficieIdentidad` y los botones usan los tokens.

### «Nuevo»: `NovedadesNori`

`services/novedades_nori.dart`, en `SharedPreferences` y por usuario
(`novedades_nori_vistas_<usuarioId>`): guarda los códigos ya vistos.

- `nuevas(tenidos)`: la PRIMERA vez todo lo que ya se tiene se da por visto y
  no devuelve nada (para que no salga todo como nuevo al estrenar la pantalla);
  después, lo que entra en el inventario y no está visto.
- `marcarVistas(codigos)`: lo da por visto.
- En la hoja, `TarjetaHoja.nueva` pone un punto en la tarjeta y en el botón de
  su pestaña. Al enseñar una pestaña, la hoja llama a `alVerNuevas(códigos)`
  con las nuevas de esa pestaña; quien monta la hoja llama a `marcarVistas`. El
  punto desaparece cuando recalcula `nueva` (al volver a abrir la hoja).

Exportar la hoja para verla: `NORDAY_HOJA_PNG=/ruta/carpeta flutter test
test/hoja_nori_test.dart --plain-name exporta` (un PNG por identidad).

## Equipar la casa (T-067b)

- **El camino**: `Equipamiento.equiparCasa(usuarioId, productoId, codigo, sitio)`
  y `desequiparCasa(usuarioId, productoId, sitio)` son el mismo camino que
  `equiparPrenda`: primero el backend, luego se pinta (`aplicarCasaEquipada`)
  y se guarda la copia. Un sitio que no está en `sitiosCasa` lanza
  `ArgumentError` sin llamar al backend. Tras el inventario, lo puesto en los
  sitios de la casa se publica en `casaEquipadaNotifier`.
- **La copia local**: `casa_equipada_<usuarioId>`, igual que
  `prendas_equipadas_<usuarioId>`. Sin red, se aplica la copia del usuario;
  sin copia o corrupta, la casa queda vacía (la noche de serie).
- **No se mezcla con la ropa**: prendas y casa tienen cada una su notifier, su
  copia y su lista de sitios (`sitiosPrenda` y `sitiosCasa`). Una prenda nunca
  va a la casa ni al revés. Ambas usan el mismo `_equipadosPorSitio`: si un
  sitio tiene dos equipadas, gana la de `usuarioProductoId` más alto.
- **El fondo de prueba**: `EscenaNori(fondoProbando: codigo)` pinta el cielo con
  ese fondo en lugar del puesto, sin equiparlo. Sin él, manda el puesto.
- **La pestaña Fondo**: `pestanaFondo(...)` (`widgets/decorar_casa.dart`) es una
  función pura que devuelve la `PestanaHoja` de `sitioFondo`. Tarjetas: «Noche»
  (puesta si no hay fondo; tocarla quita el fondo); los fondos del inventario
  (puesta o tuya; tocar una tuya la pone); y los del catálogo que no tienes y
  están a la venta hoy (la que se prueba sale `probando`; las demás, `enTienda`
  con su precio, y tocarlas las prueba). Lo mal formado se salta.
- Solo piezas nuevas: nadie las monta todavía (T-065).

## La pantalla (T-065a1, cambiada por T-111c)

`MascotaScreen(disenoZona: true)` es la pantalla de Nori nueva. Con `false`
(lo normal), sale la de hoy, sin cambios.

**Desde T-111c el modo zona es el cuarto** (`CuartoNori`, ver `cuarto-nori.md`),
que sustituye a `EscenaNori`. Opción A del encargo: el cuarto solo cambia la
pestaña de Nori. Si las casillas del JSON no cargan, sale el esqueleto.

- **Las capas**, de atrás adelante: el cuarto a pantalla completa (con Nori en
  su casilla, los botones y la hoja plegada); la barra fina arriba; la burbuja
  encima de Nori; y, con una hoja abierta, la hoja.
- **La barra fina** (`_barraCuarto`; opción 1 de las tres, las otras dos están
  en el encargo cuarto-integracion): fila 1, el nombre con el lápiz (editar),
  « · Con hipo» o « · Mimoso» si hay estado de comida, y a la derecha el saldo;
  fila 2, «Nivel N», la barra de XP y «X / Y XP». Si se cambia de opción, solo
  cambia ese método y la burbuja.
- **Los cinco botones** (`_botonesCuarto`): Comer (con el ancla del recorrido),
  Vestir, Decorar, Tienda y Compartir (solo con `alCompartir`; apagado mientras
  se prepara la postal). Círculo de 56 con icono Lucide y el nombre debajo; se
  encogen (`FittedBox`) antes que desbordar. Iconos: `utensils`, `shirt`,
  `sofa`, `shoppingBag`, `share2`.
- **La hoja plegada** (`_hojaPlegada`): llena la zona `hoja` del cuarto, con el
  asa y la franja del día: la frase de `progresoDiaNotifier` según la
  identidad (sin hábitos, sin empezar, a medias con cuántos faltan, completa) y,
  si hay `alVerHabitos` y el día no está completo, «Ver mis hábitos». No se
  arrastra ni se despliega (vendrá).
- **La burbuja** sobre Nori: la frase de la comida (4 s, también con una hoja
  abierta, porque se come desde ella) o, si no hay, la de ánimo, 8 s cada vez
  que `_cargarDatos` termina con la pantalla activa (con una hoja abierta, no).
- **Con una hoja abierta**, los botones y la franja desaparecen y el cuarto
  sube (250 ms, sin animar con «reducir movimiento») lo justo para que el borde
  de abajo de Nori quede 16 px por encima del de arriba de la hoja.
- **El exterior** lo da un `RelojExterior()` (sin ubicación ni lluvia) que crea
  y libera la pantalla.
- **Quitado** del modo zona: las píldoras Casa y Jardín, el botón de compartir
  de la barra, «sitios puestos», el panel de abajo, la tarjeta del momento y
  «Luego». Los textos siguen en los `.arb`.
- **Decorar en el cuarto** (T-111e2): el cuarto pinta lo puesto y, con Decorar
  abierta, marca la casilla elegida y deja tocar las casillas con pestaña
  (ver «Las casillas»). Con Decorar, el cuarto sube lo justo para que se vean
  Nori **y** la casilla elegida por encima de la hoja:
  `max(0, max(nori.bottom, elegida.bottom) + 16 - arribaDeLaHoja)`; con otra
  hoja, solo Nori. Una casilla de fondo (pared, suelo, techo) no cuenta para
  la subida: llega hasta abajo.
- **Saldo**: se pide al cargar y al volver de la tienda; si falla, no se pinta.

## Las hojas (T-065a2)

En el modo zona, los botones Comer, Vestir y Decorar abren su hoja (`HojaNori`).
Solo hay una abierta. Con ella, la tarjeta del momento y el panel no se pintan:
la escena sube hasta `HojaNori.alturaMaxima` y la hoja va pegada abajo. Cerrarla
(su X, Atrás o abrir otra) quita la prueba y vuelven la tarjeta y el panel.

- **Comer**: una pestaña. Si tienes comida, su tarjeta (con cuántas tienes) da de
  comer, con su lleno y su reacción. «Comprar más» sale si la comida está a la
  venta hoy: tocarla prueba la comida (sin cambiar a Nori) y abre la franja.
- **Vestir**: el selector de fases arriba y una pestaña por sitio (`Cabeza` y
  `Cuerpo`). «Nada» quita lo puesto en ese sitio. Lo tuyo se pone. Lo de la
  tienda se PRUEBA: Nori lo lleva puesto en la escena, sin comprarlo, y la
  franja compra y pone.
- **Decorar**: una pestaña por sitio de `zonaCasa`. Los sitios se marcan en la
  escena; tocar uno cambia la pestaña de la hoja (la hoja la sigue por
  `pestanaInicial`). Fondo es `pestanaFondo` (T-067b): probar un fondo lo
  pone en el cielo (`fondoProbando`) sin comprarlo. Los otros cuatro sitios, de
  momento, solo «Nada» y «Pronto» (los llena T-068).
- **La prueba**: `_Prueba` (prenda, fondo o comida). Probar no compra. «Dejar»
  la quita. «Comprar y poner» compra con `ApiServiceCore.comprarProducto` y, si
  es una prenda o un fondo, lo pone con `Equipamiento`; luego recarga y celebra
  los logros. Un 409 avisa y quita la prueba; un 400 (saldo) y otros errores,
  el aviso de siempre.
- **El catálogo** (`getCatalogoProductos`) se carga con el saldo en el modo zona.
  Si falla, las hojas salen sin lo que se vende.
- **Iconos provisionales** hasta el arte de marketing: comida `apple`; prendas
  `crown` (Cabeza) y `shirt` (Cuerpo); fondos `moon`, `sunset`, `cloudRain` y
  `image` si no se conoce; «Comprar más» `plus`; «Nada» `circleOff`.

## Los objetos en la escena (T-068b1)

(Obsoleto desde T-111e1: ahora son casillas.) Lo que hay puesto en un sitio
de la casa (`Suelo`, `Izquierda`, `Derecha`, `Arriba`) se pinta en la escena detrás de Nori. `MascotaScreen._capasCasa`
convierte `casaEquipadaNotifier` en `EscenaNori.capas`: por cada sitio con un
código, un `ObjetoCasa(codigo, sitio)`. El fondo no es un objeto y no entra
(el cielo lo pinta `MundoCasa`). Al cambiar lo puesto, la pantalla se repinta
(ya escucha `casaEquipadaNotifier`).

- `ObjetoCasa` (`lib/widgets/objeto_casa.dart`) pide la imagen del manifiesto
  (`objetos[codigo].imagen`) como `NoriVestida` pide las suyas. Sin imagen,
  sin red o con una ruta mala, pinta el **dibujo de reserva** de su sitio:
  formas grises neutras, nunca un hueco.
- Los apoyos los pone `EscenaNori` según el sitio (abajo o arriba); el objeto
  solo ocupa su caja.
- Decorar, las hojas y la compra de objetos no cambian en esta parte
  (T-068b2).
- Ver `docs/funcionamiento/arte-prendas.md` (apartado `objetos`).

## Decorar con los objetos (T-068b2)

(Obsoleto desde T-111e1: sin fondos y por casillas, ver arriba.) Decorar tiene una pestaña por sitio de la casa. **Fondo** es `pestanaFondo`
(sin cambios). **Suelo, Izquierda, Derecha y Arriba** son `pestanaObjetosCasa`
(`lib/widgets/decorar_casa.dart`), una función pura con el mismo orden de
tarjetas: «Nada» primero (siempre con estado `nada`; tocarla quita lo puesto si
hay algo), lo tuyo del sitio (puesto o tuyo) y lo de la tienda con su precio.
Un objeto de otro sitio nunca sale.

- Tocar un objeto tuyo lo pone (`Equipamiento.equiparCasa` con su sitio).
- Tocar uno de la tienda lo **prueba**: la escena lo pinta en su sitio, en
  lugar del puesto, y la franja compra y pone (`_comprarPrueba`, igual que el
  fondo). Probar no compra.
- Lo que se prueba en un sitio de objetos lo marca `sitioProbando` en la
  escena.

### La alfombra de regalo

`codigoAlfombraRegalo` (`OBJETO_ALFOMBRA_REDONDA`, en `lib/theme/casa_nori.dart`)
es el objeto que se regala al abrir la casa, una vez por cuenta:

- Las cuentas nuevas la reciben del backend al registrarse con el core
  0.65.0 o más (el backend lo da solo con esa cabecera).
- A las cuentas de antes, `MascotaScreen._asegurarAlfombra`, al cargar la casa
  (solo en el modo zona): si el inventario ya la tiene, pone la marca; si el
  catálogo la trae a precio 0, la compra y, si `alfombra` está libre, la pone; y
  deja la marca `casa_alfombra_regalo_<usuarioId>` en `SharedPreferences`.
- Si algo falla, no hay marca ni aviso: se reintenta al abrir la casa otra
  vez. Si el catálogo no la da a precio 0, tampoco hay marca.
- Los logros que devuelve la compra se ignoran.

La cabecera `X-Norday-Core` la lleva también `elegirIdentidad`, por lo mismo:
el backend solo regala la alfombra a quien elige identidad con este core.

## La petición de la tienda (T-069a2)

`MascotaScreen._atenderPeticion` atiende `peticionHojaNoriNotifier` solo en el
modo zona, con la pantalla activa y cargada: abre la hoja pedida (Vestir o
Decorar), pone su pestaña en el sitio y prueba el objeto (prenda, fondo u
objeto) sin comprarlo. Se llama al cambiar el notifier, al cargar los datos
(también al volver a la pestaña) y lo vacía al atenderla. Si la pantalla no
está activa, la petición se queda hasta que lo esté.

## La hoja Comer con las seis comidas (T-079a)

`MascotaScreen._hojaComer` (modo zona) enseña las seis comidas de
`codigosComida` (`lib/theme/comidas.dart`), en su orden:

- **Lo tuyo** (inventario con `cantidad > 0`): cada una con su cantidad («Tienes
  {n}») y su dibujo. Tocarla da de comer ese producto (`_darComida`, el mismo
  camino que la pantalla de hoy: el tope del día, la XP, la reacción y el
  nivel).
- **Lo de la venta** (a la venta hoy, lo tengas o no): con su precio y, si su
  oferta vale hasta una fecha, «Hasta el…». Tocarla la prueba y la franja
  compra (`<CODIGO>#comprar`).
- **Arriba**, «Hoy: {n} de {max}» (si el tope del día viene en `/mascota`).

La pantalla de hoy (`disenoZona: false`) sigue dando de comer `COMIDA_BASICA`,
como antes. El dibujo de cada comida es su imagen del manifiesto (`comidas`) o
su icono (`DibujoComida`). La tarjeta «Comprar más» ya no existe: la sustituyen
las tarjetas de la venta.

## La reacción a cada comida (T-079b)

Al dar una comida en la pantalla de Nori nueva (modo zona), Nori reacciona con
las partículas de esa comida y con su frase (`MascotaScreen._reaccionarA`):

- **De dónde sale el código**: del `codigoConsumido` de la RESPUESTA del backend,
  nunca del código que la app cree haber dado. Un código desconocido no hace ni
  partículas ni frase; el gesto y el +XP de siempre, como antes.
- **Partículas** (`ParticulasComida`, `particulaDe` en `lib/theme/comidas.dart`):
  agua fresca, gotas; bayas, semillas; chocolate, vapor; turrón, migas; agua con
  gas, burbujas; miel, corazones. Una ráfaga de 1,5 s, con los colores de la
  identidad, sin tocar a Nori.
- **Frase** (`fraseDeComida`, `lib/l10n/frases_comida.dart`): en una burbuja
  encima de Nori, unos 4 s. Otra comida antes de tiempo la sustituye.
- **Reducir movimiento**: la frase sí sale; las partículas no pintan nada.
- **Textos**: las frases son provisionales (hasta los textos de marketing). Las
  de inglés y portugués las escribió el equipo con el mismo tono que las de
  español.
- La pantalla de hoy (`disenoZona: false`) no cambia: no tiene frase ni
  partículas.

## Nori con hipo y mimoso (T-080)

Dos comidas dejan a Nori en un estado de juego durante **10 minutos**
(`lib/theme/estado_comida.dart`). Es un juego encima: no cambia el ánimo, la
cara ni nada del backend.

- **Agua con gas**: hipo. Cada 3 a 5 s, un saltito y una burbuja que sale de
  encima de Nori, sube y se rompe.
- **Miel de flor**: mimoso. Un balanceo lento de lado a lado (±4°) y un
  corazoncito cada 4 a 6 s.
- **Qué lo pone**: el `codigoConsumido` de la respuesta del backend, como la
  reacción de T-079b. Una comida con estado nueva reinicia los 10 minutos con
  su estado; una comida normal no cambia nada.
- **Guardado**: en `SharedPreferences`, por usuario (`estado_comida_<id>`),
  con su hora de fin. Al volver a abrir la app dentro de esos 10 minutos, el
  estado sigue; pasados, se quita y se borra la clave. Un valor mal escrito se
  ignora.
- **Dónde se ve**: en la escena de la pantalla de Nori nueva (bajo el nombre del
  panel sale «Con hipo» o «Mimoso», mientras el panel se ve) y en la mini Nori.
- **Reducir movimiento**: ni saltitos, ni balanceo, ni burbujas, ni corazones.
  La línea de texto sí sale.
- La pantalla de hoy (`disenoZona: false`) no cambia.
