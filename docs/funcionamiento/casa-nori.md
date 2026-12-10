# La casa de Nori

La casa es donde vive Nori. Desde T-111c la pestaña de Nori es el cuarto
(`CuartoNori`, ver `cuarto-nori.md`) y lo puesto en la casa se guarda por
**casilla** del cuarto. Este documento cuenta las casillas, Decorar, la hoja
común y la pantalla.

Los mundos de cada identidad (isla, piso, cuarto a lápiz) se borraron en T-111g;
están en el historial de git.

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
- La alfombra de regalo (una de las nueve básicas) se mira y se pone en `alfombra`.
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

## La hoja común: `HojaNori` (T-066)

Comer, Vestir y Decorar se hacen igual: una hoja que sube hasta media pantalla,
con pestañas por sitio y tarjetas, donde tocar pone y tocar lo que no tienes lo
prueba. Una sola pieza para las tres (`widgets/hoja_nori.dart`, exportada). Nadie
la monta todavía (T-065).

- **No es un `showModalBottomSheet`**: es un panel que se pinta DENTRO de la
  pantalla, en un `Stack`, pegado abajo; la escena de encima se sigue viendo y
  tocando. `HojaNori.alturaMaxima(alto)` (la mitad) es lo que la pantalla usa
  para subir el cuarto. Con más tarjetas, se desplazan dentro.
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
  y se guarda la copia. Una casilla que no está en `casillasCasa` lanza
  `ArgumentError` sin llamar al backend. Tras el inventario, lo puesto en las
  casillas de la casa se publica en `casaEquipadaNotifier`.
- **La copia local**: `casa_equipada_<usuarioId>`, igual que
  `prendas_equipadas_<usuarioId>`. Sin red, se aplica la copia del usuario;
  sin copia o corrupta, la casa queda vacía (la noche de serie).
- **No se mezcla con la ropa**: prendas y casa tienen cada una su notifier, su
  copia y su lista de sitios (`sitiosPrenda` y `casillasCasa`). Una prenda nunca
  va a la casa ni al revés. Ambas usan el mismo `_equipadosPorSitio`: si un
  sitio tiene dos equipadas, gana la de `usuarioProductoId` más alto.

## La pantalla (T-065a1, cambiada por T-111c)

`MascotaScreen(disenoZona: true)` es la pantalla de Nori nueva. Con `false`
(lo normal), sale la de hoy, sin cambios.

**Desde T-111c el modo zona es el cuarto** (`CuartoNori`, ver `cuarto-nori.md`).
Opción A del encargo: el cuarto solo cambia la
pestaña de Nori. Si las casillas del JSON no cargan, sale el esqueleto.

- **Las capas**, de atrás adelante: el cuarto a pantalla completa (con Nori en
  su casilla, los botones y la hoja plegada); la barra fina arriba; la burbuja
  encima de Nori; y, con una hoja abierta, la hoja.
- **La barra fina** (`_barraCuarto`; opción 1 de las tres, las otras dos están
  en el encargo cuarto-integracion), **plegable (T-154b)**:
  - **Plegada** (al arrancar): a la izquierda una pastilla crema con el nombre
    (el apodo o «Nori», `cuartoBarraNori`) y `chevronDown`, y a la derecha las
    monedas sobre otra pastilla crema. Tocar la pastilla despliega; **no**
    renombra. Sin estado de comida, nivel ni XP.
  - **Desplegada**: fila 1, el nombre con el lápiz (editar), el botón `chevronUp`
    (48 × 48, recoge), « · Con hipo» o « · Mimoso» si hay estado de comida, y a
    la derecha el saldo; fila 2, «Nivel N», la barra de XP y «X / Y XP». El
    renombrado está solo aquí.
  - **Se recuerda**: `MascotaScreen.claveBarraDesplegada`
    (`cuarto_barra_desplegada`, `bool` en `SharedPreferences`; sin valor,
    plegada). Es del móvil, no de la cuenta.
  - **Lector de pantalla**: botón con `expanded`, «Mostrar nivel»
    (`cuartoBarraMostrarNivel`) o «Ocultar nivel» (`cuartoBarraOcultarNivel`).
  - El cambio anima con `AnimatedSize` (200 ms); con «reducir movimiento» es en
    el acto.

  Si se cambia de opción, solo cambia ese método y la burbuja.
- **Los cinco botones** (`_botonesCuarto`): Comer (con el ancla del recorrido),
  Vestir, Decorar, Tienda y Compartir (solo con `alCompartir`; apagado mientras
  se prepara la postal). Círculo de 56 con icono Lucide y el nombre debajo; se
  encogen (`FittedBox`) antes que desbordar. Iconos: `utensils`, `shirt`,
  `sofa`, `shoppingBag`, `share2`.
- **La hoja plegada** (`_hojaPlegada`): una tira de 40 dp (más el margen de
  abajo del sistema; T-154a, `altoHojaFijo`) con el asa y nada más
  (`Key('hoja_plegada')`); los cinco botones y el suelo van pegados a ella. Desde T-118 (4-dic-2026) **no lleva
  la franja del día** (la frase del momento y «Ver mis hábitos»): decidido por
  Quim, «fuera de la pantalla de Nori lo que lleva a Hábitos, y la frase
  también, por ahora» (cambia D-89). `alVerHabitos` salió de
  `MascotaScreen` en T-142 (9-dic-2026); los textos `momento*` siguen en el
  `.arb`. No se arrastra ni se despliega (vendrá).
- **La burbuja** sobre Nori: la frase de la comida (4 s, también con una hoja
  abierta, porque se come desde ella) o, si no hay, la de ánimo, 8 s cada vez
  que `_cargarDatos` termina con la pantalla activa (con una hoja abierta, no).
- **Con una hoja abierta**, los botones y la hoja plegada desaparecen y el cuarto
  se aleja entero (T-154a: escala desde arriba al centro, 250 ms, sin animar con
  «reducir movimiento») hasta caber, con 16 px de margen, encima de la hoja
  abierta; ya no sube. Ver «Cómo se aleja» en `cuarto-nori.md`.
- **El exterior** lo da un `RelojExterior()` (sin ubicación ni lluvia) que crea
  y libera la pantalla.
- **Quitado** del modo zona: las píldoras Casa y Jardín, el botón de compartir
  de la barra, «sitios puestos», el panel de abajo, la tarjeta del momento y
  «Luego». Los textos siguen en los `.arb`.
- **Decorar en el cuarto** (T-111e2): el cuarto pinta lo puesto y, con Decorar
  abierta, marca la casilla elegida y deja tocar las casillas con pestaña
  (ver «Las casillas»). Con Decorar, el cuarto se aleja entero (no sube): caben
  encima de la hoja Nori y todas las casillas, así que no salta al cambiar de
  pestaña. Los toques de las casillas se transforman con la escala.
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
- **Decorar**: una pestaña por casilla con algo (ver «Las casillas»). Las
  casillas se marcan en el cuarto; tocar una cambia la pestaña de la hoja (la
  hoja la sigue por `pestanaInicial`).
- **La prueba**: `_Prueba` (prenda, objeto o comida). Probar no compra. «Dejar»
  la quita. «Comprar y poner» compra con `ApiServiceCore.comprarProducto` y, si
  es una prenda o un objeto, lo pone con `Equipamiento`; luego recarga y celebra
  los logros. Un 409 avisa y quita la prueba; un 400 (saldo) y otros errores,
  el aviso de siempre.
- **El catálogo** (`getCatalogoProductos`) se carga con el saldo en el modo zona.
  Si falla, las hojas salen sin lo que se vende.
- **Iconos provisionales** hasta el arte de marketing: comida `apple`; prendas
  `crown` (Cabeza) y `shirt` (Cuerpo); «Comprar más» `plus`; «Nada» `circleOff`.

## Los objetos en el cuarto (T-068b1)

`ObjetoCasa` (`lib/widgets/objeto_casa.dart`) pide la imagen del manifiesto
(`objetos[codigo].imagen`) como `NoriVestida` pide las suyas. Sin imagen, sin
red o con una ruta mala, pinta el **dibujo de reserva** de su casilla: formas
grises neutras, nunca un hueco. Ver `docs/funcionamiento/arte-prendas.md`
(apartado `objetos`).

## Decorar con los objetos (T-068b2)

Cada pestaña de Decorar es `pestanaObjetosCasa`
(`lib/widgets/decorar_casa.dart`), una función pura: «Nada» primero (siempre con
estado `nada`; tocarla quita lo puesto si hay algo), lo tuyo de la casilla
(puesto o tuyo) y lo de la tienda con su precio. Un objeto de otra casilla
nunca sale.

- Tocar un objeto tuyo lo pone (`Equipamiento.equiparCasa` con su casilla).
- Tocar uno de la tienda lo **prueba**: el cuarto lo pinta en su casilla, en
  lugar del puesto, y la franja compra y pone (`_comprarPrueba`). Probar no
  compra.

### La alfombra de regalo y la habitación básica de serie (T-112e)

`codigoAlfombraRegalo` (`OBJETO_ALFOMBRA_REDONDA`, en `lib/theme/casa_nori.dart`)
es el objeto que se regala al abrir la casa, una vez por cuenta. Desde T-112e es
una de las nueve piezas de `piezasBasicasCuarto` (casilla → código, colección
CASA a 0 puntos, en este orden): techo, pared, suelo, ventana, cortina, cama,
librería, lámpara de techo y alfombra.

- Las cuentas nuevas reciben la alfombra del backend al registrarse con el core
  0.65.0 o más (el backend lo da solo con esa cabecera).
- `MascotaScreen._asegurarBasicas` (sustituye a `_asegurarAlfombra`), al cargar
  el cuarto (solo en el modo zona), UNA VEZ por cuenta (marca
  `cuarto_basicas_<usuarioId>` en `SharedPreferences`; con la marca no hace
  nada). Para cada pieza, EN ORDEN y una detrás de otra (nunca en paralelo): si
  el inventario ya la tiene, no se compra; si no, tiene que estar en el
  catálogo a precio 0 hoy (`precioEnTienda`) — si no, se sigue con la siguiente
  y no habrá marca, se reintenta otro día — y se compra; y si su casilla está
  vacía en `casaEquipadaNotifier`, se pone (`Equipamiento.equiparCasa`); si ya
  tiene algo, no se toca.
- Solo si las nueve quedan en el inventario se pone la marca. Un fallo de red
  en cualquiera: sin marca y sin aviso; se reintenta al abrir otra vez (las ya
  compradas no se vuelven a comprar). Al acabar se recarga el inventario. Los
  logros que devuelve la compra se ignoran. La marca vieja
  `casa_alfombra_regalo_<usuarioId>` ya no se mira (y no se borra).

### El aviso «¡Nori estrena cuarto!» (T-112e, T-154c)

Es una **tarjeta de novedad** como la del gorro de Papá Noel: un diálogo
(`showGeneralDialog`) centrado sobre una barrera `Colors.black54`, con escala y
fundido de 300 ms (sin transición con «reducir movimiento»). Dentro, una
`SuperficieIdentidad` protagonista (clave `aviso_cuarto`) con el cuarto en
pequeño (`CuartoEnPequeno`, 160 dp, con lo que tiene puesto; sin casillas, Nori
sola), el título (header para el lector de pantalla), el texto y «¡A verlo!» a
todo el ancho. **No se cierra tocando fuera ni con «atrás»**: solo con «¡A
verlo!», que pone la marca `cuarto_aviso_<usuarioId>` (si guardar falla, se
cierra igual; un segundo toque no hace nada). Debajo, la pantalla se ve tal
cual, oscurecida: los botones y la hoja plegada están en el árbol, sin hueco.

Sale UNA vez por cuenta. `_revisarAviso` (al acabar `_asegurarBasicas`) lo deja
pendiente (`_avisoPendiente`) con el modo zona, la marca de las básicas y sin la
del aviso; `_intentarAviso` lo enseña (`_avisoMostrando`) solo si, además, la
pantalla está activa, no hay hoja abierta y la ruta de la pantalla es la de
arriba (`ModalRoute.isCurrent`: no cae sobre la Tienda, el renombrado, una
celebración u otra tarjeta). Si no puede, queda pendiente y se reintenta al
cerrar una hoja y cada vez que `_asegurarBasicas` acaba (al volver a la
pestaña o de la Tienda). El core no se coordina con las tarjetas de Habits.
Textos: `cuartoAvisoTitulo`, `cuartoAvisoTexto`, `cuartoAvisoBoton` (es, en, pt).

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
