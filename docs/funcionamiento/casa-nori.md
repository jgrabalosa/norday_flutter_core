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
  grupo). Textos: «Nada», «En uso», «Lo tienes», «{n} monedas» (o «Gratis»),
  «Probando» (`casaProbando`) y «Tienes {n}» (`cantidad` > 1).
- **`FranjaPrueba(nombre, precio, saldo, alDejar, alComprar, comprando)`**:
  «{nombre} · {precio} monedas», «Te quedarían {saldo − precio} monedas», «Dejar» y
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

## La pantalla (T-065a1)

`MascotaScreen(disenoZona: true)` es la pantalla de Nori nueva. Con `false`
(lo normal), sale la de hoy, sin cambios.

- **Las capas**, de atrás adelante: la escena (`EscenaNori`, con `zonaCasa`) a
  pantalla completa; la barra arriba; la tarjeta del momento; el panel abajo.
- **La barra**: las zonas «Casa» (elegida) y «Jardín» (con candado; tocarla
  enseña «Pronto»). A la derecha, el saldo (se pide al cargar y al volver de la
  tienda; si falla, no se pinta) y el botón de compartir, si hay `alCompartir`.
- **La tarjeta del momento**: depende de `progresoDiaNotifier` y de la identidad
  (Profundidad, Neotokyo+ y Dulce tienen su frase). Estados: sin hábitos
  (`total == 0`), sin empezar (`hechos == 0`), a medias (con cuántos faltan) y
  completa. «Ver mis hábitos» sale solo sin empezar o a medias y con
  `alVerHabitos`. «Luego» la aparta en memoria hasta que cambie el valor de
  `progresoDiaNotifier`; no se guarda nada.
- **Cuándo sale la tarjeta**: solo si cabe. Se mira que el alto de la pantalla
  menos la barra y el panel sea al menos el de la tarjeta más 200 px, para que
  Nori tenga sitio. Si no cabe, no se pinta.
- **Cómo se mide el hueco de Nori**: la barra, el panel y la tarjeta se miden
  DESPUÉS de pintar (`GlobalKey` y `addPostFrameCallback`). Las medidas viven en
  un `ValueNotifier` y solo cambian si se mueven más de 1 px, así que no hay
  bucle de repintados. El panel es el hueco de Nori (`huecoInferior` de la
  escena). La tarjeta va `Offstage` cuando no debe verse: así sigue medida y
  vuelve sin esperar un frame.
- **Los botones del panel**: Comer (con el ancla del recorrido), Vestir y
  Decorar (sin acción hasta T-065a2) y Tienda, que abre la tienda y al volver
  recarga los datos y el saldo.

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

Lo que hay puesto en un sitio de la casa (`Suelo`, `Izquierda`, `Derecha`,
`Arriba`) se pinta en la escena detrás de Nori. `MascotaScreen._capasCasa`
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

Decorar tiene una pestaña por sitio de la casa. **Fondo** es `pestanaFondo`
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
  catálogo la trae a precio 0, la compra y, si `Suelo` está libre, la pone; y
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
