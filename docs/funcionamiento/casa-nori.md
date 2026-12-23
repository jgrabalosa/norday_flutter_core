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
  `lampara_techo`, `ventana`, `cortina`, `pared`, `suelo`, `techo`. Ese orden es el de la
  tienda y el de las pestañas de Decorar. Pared, suelo y techo no tienen caja
  en el JSON. `sitiosCasa` ya no existe.
- `casillaNecesita` y `casillaDisponible(casilla, casa)` (T-176): una casilla
  que necesita otra puesta (hoy `despertador` → `mesilla`; sin ella flotaría en
  la pared). Es la única regla; nada repite los nombres. Sin la necesaria:
  no se pinta (`piezasDelCuarto`, la postal y el cuarto del widget); Decorar la
  enseña no disponible con «Necesita una mesilla» y el enlace «Ir a Mesilla ›»
  (`AvisoPestana`); la Tienda no la pone (`SnackBar`, sin backend; comprar sí);
  y al quitar la necesaria en Decorar se quita también la dependiente
  (`Equipamiento.desequiparCasaVarios`, la casa se actualiza una vez).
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
- **Decorar** (`MascotaScreen._hojaDecorar`): una pestaña
  `pestanaObjetosCasa` por casilla, **solo las que tienen algo** (algo tuyo en
  el inventario, algo a la venta hoy o algo puesto); si no sale ninguna, la de
  `alfombra`. Una casilla con algo solo en la Tienda tiene pestaña, con «Nada»
  y el enlace a la Tienda (T-155). **Pared, suelo y techo no llevan «Nada»**
  (`casillasEstructura`, T-199): siempre hay una puesta. Empieza en la primera que salga; si la guardada
  no sale, la primera.
- La alfombra de regalo (una de las nueve básicas) se mira y se pone en `alfombra`.
- **Decorar en el cuarto (T-111e2)**: `CuartoNori` pinta lo puesto
  (`_casaPuesta`), como un `ObjetoCasa` por casilla de
  `casillasCasa` (`piezas`). Con Decorar abierta, **solo se marca la casilla de
  la pestaña abierta** (borde `marca_<id>`, que se desvanece; ver
  `cuarto-nori.md`); **tocar una pieza del
  cuarto abre su pestaña** (`casilla_<id>` → `_tocarSitioDecorar`); **solo se
  pueden tocar las casillas que tienen pestaña** (las mismas que calcula
  `_casillasDecorar`: una casilla sin nada, como `cama` sin productos, no
  tiene área). Pared, suelo y techo se tocan igual que el resto. Sin Decorar
  abierta no hay marca ni áreas. Al tocar una pieza, `HojaNori` cambia de
  pestaña porque sigue a `pestanaInicial`. Un toque sobre una pieza no tocable
  cae en el área de lo que haya detrás (p. ej. la pared).

## La hoja común: `HojaNori` (T-066)

Comer, Vestir y Decorar se hacen igual: una hoja que sube hasta media pantalla,
con pestañas por sitio y tarjetas, donde tocar pone. Solo enseña lo tuyo: lo que
no tienes se compra en la Tienda (T-155). Una sola pieza para las tres
(`widgets/hoja_nori.dart`, exportada).

- **No es un `showModalBottomSheet`**: es un panel que se pinta DENTRO de la
  pantalla, en un `Stack`, pegado abajo; la escena de encima se sigue viendo y
  tocando. Mide siempre `HojaNori.alto(context)`, con tope en la mitad de la
  pantalla (`HojaNori.alturaMaxima`; T-253, `cuarto-nori.md`). Con más
  tarjetas, se desplazan dentro.
- **La tarjeta flotante (T-177, H27)**: la hoja es una tarjeta crema separada
  `HojaNori.margen` (12) de los lados y 12 por encima del margen de abajo del
  sistema (`MediaQuery.paddingOf(context).bottom`), radio 20, fondo
  `PaletaCuarto.cremaOpaca`, borde de 1 `PaletaCuarto.borde`, sin sombra, sin
  asa, relleno 12 × 14. Todo con `PaletaCuarto` y `textoCuarto()`, igual en las
  tres identidades (D-107).
- **Lleva**: cabecera en una fila (título, enlace a la Tienda y ✕ de 48 px con
  tooltip `comunCerrar`), subtítulo, `cabecera` opcional (Comer: «Hoy puede
  comer»), pestañas (con dos o más; la elegida en `tinta` sobre cápsula
  `hueco`), los objetos en círculos (o `PestanaHoja.contenido`: las fases de
  Vestir) y `pie` opcional (Comer: el libro de comidas).
- **Los objetos (T-177)**: círculo de 64 en `hueco` con el dibujo (44) y el
  nombre debajo (`labelMedium`, dos líneas con «…»). Cantidad: pastilla `tinta`
  abajo a la derecha (`cantidad_<codigo>`); la semántica sigue diciendo «Tienes
  N». Puesta: anillo de 2 `verdeTexto` y su texto de estado. Nada: borde
  discontinuo y el nombre una sola vez. Ocupada: `AppOpacidad.deshabilitado`;
  pestaña con aviso (T-176): `AppOpacidad.apagado`. La celda crece con la letra
  (`HojaNori.altoCelda`).
- **Datos**: `PestanaHoja(id, nombre, tarjetas, tienda)` y `TarjetaHoja(codigo,
  nombre, dibujo, estado, cantidad, nueva, ocupada, alTocar)`. `EstadoTarjeta`:
  `nada`, `puesta`, `tuya`. La hoja ordena siempre: «Nada» (o lo de serie) y lo
  tuyo (estable dentro de cada grupo). Los textos del estado son los de
  `EstadoObjeto` (`objetos.md`).
- **A la Tienda (T-155)**: con `PestanaHoja.tienda` (`TarjetaATienda(texto,
  alTocar, destacada)`), el enlace (`hoja_ir_tienda`) va **en la cabecera**, a la
  derecha del título, en `labelLarge` y `PaletaCuarto.verdeTexto` («Tienda ›» en
  las tres hojas; el «›» lo pone el widget). Con letra grande baja a su línea,
  bajo el título. Es un botón para TalkBack con ese texto, de 48 × 48 como
  mínimo. No hay celda de Tienda al final de la rejilla. Sin `tienda`, no sale.
- **Sin uso hoy en el core** (T-205 los dejó de usar en Comer): `destacada` (el
  enlace en cápsula rellena), `enFila` (los objetos en una fila que se desliza)
  y `alTocarTitulo` (el título como botón). Sin `enFila`, la rejilla de tres
  columnas.
- **Reglas**: nunca una hoja encima de otra (al abrirse una, la anterior llama a
  su `alCerrar`); Atrás y el botón de cerrar llaman a `alCerrar` (`PopScope`);
  una tarjeta `ocupada` no se puede volver a tocar.
- **Aviso a la app (T-160)**: `MascotaScreen.alCambiarHojaAbierta`
  (`ValueChanged<bool>?`) avisa con `true` al abrir Comer, Vestir o Decorar y con
  `false` al cerrarla, solo al pasar de «ninguna» a «alguna» y al revés, y solo
  con `disenoZona`. Sirve para que la app esconda sus pestañas y Nori sea el
  centro; el core no esconde nada. Cierra por la X, Atrás o abriendo otra. Si la
  pantalla deja de estar `activa` (cambio de pestaña) con una hoja abierta, la
  cierra y avisa `false`; en `dispose` con una hoja abierta, también.
- **Las burbujas de Nori**: la frase de la comida, con `BurbujaContexto(enCuarto:
  true)` (la paleta del cuarto); la de ánimo, con la forma de la identidad
  (T-244), sin `enCuarto`.
- **Accesibilidad**: cada tarjeta es un botón con «nombre, estado» (y «Nuevo»),
  de 48 px como mínimo. Con «reducir movimiento», la hoja aparece sin animar.

### «Nuevo»: `NovedadesNori`

`services/novedades_nori.dart`, en `SharedPreferences` y por usuario
(`novedades_nori_vistas_<usuarioId>`): guarda los códigos ya vistos. **Hoy no lo
usa nadie**: `MascotaScreen` monta las tres hojas sin tarjetas nuevas.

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
pestaña de Nori. Si las casillas del JSON no cargan, sale `ErrorCuarto`
(`cuarto-nori.md`, «Cargando y error»).

- **Las capas**, de atrás adelante: el cuarto a pantalla completa (con Nori en
  su casilla y los botones); la barra fina arriba; la burbuja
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
  se prepara la postal). Cómo son, en `cuarto-nori.md` («La hoja y los
  botones, con la paleta del cuarto»); se encogen antes que desbordar.
- **Sin hoja plegada (T-173)**: el cuarto, suelo incluido, llega hasta el
  borde de abajo, y los cinco botones quedan a 12 dp (`AppSpacing.ms`) por
  encima del margen del sistema (`altoHojaFijo` = `padding.bottom` + 12). Abajo
  no hay franja del día (la frase del momento ni «Ver mis hábitos»; T-118,
  cambia D-89): `alVerHabitos` salió de `MascotaScreen` en T-142; los textos
  `momento*` siguen en el `.arb`.
- **La burbuja** sobre Nori: la frase de la comida (4 s, también con una hoja
  abierta, porque se come desde ella) o, si no hay, la de ánimo, 8 s **al tocar
  a Nori** (T-157, cambia D-89: ya no sale sola al entrar, tapaba la cama). Un
  segundo toque mientras se ve la esconde. Con una hoja abierta no hay área de
  Nori ni burbuja de ánimo; en Decorar las casillas se tocan como siempre.
  El área de Nori (`casilla_nori`) es un botón con la etiqueta `cuartoTocarNori`.
- **Con una hoja abierta**, los botones desaparecen y el cuarto se queda quieto
  a pantalla completa: la hoja flota encima (`cuarto-nori.md`, «Casilla
  elegida y casillas tocables»).
- **El exterior** lo da un `RelojExterior()` (sin ubicación ni lluvia) que crea
  y libera la pantalla.
- **Quitado** del modo zona: las píldoras Casa y Jardín, el botón de compartir
  de la barra, «sitios puestos», el panel de abajo, la tarjeta del momento y
  «Luego». Los textos siguen en los `.arb`.
- **Decorar en el cuarto** (T-111e2): el cuarto pinta lo puesto y, con Decorar
  abierta, marca la casilla elegida y deja tocar las casillas con pestaña
  (ver «Las casillas»).
- **Saldo**: se pide al cargar y al volver de la tienda; si falla, no se pinta.

## Las hojas (T-065a2)

En el modo zona, los botones Comer, Vestir y Decorar abren su hoja (`HojaNori`).
Solo hay una abierta; con ella, los botones del cuarto no se pintan, y vuelven
al cerrarla (su X, Atrás). Las hojas no compran (T-155): solo enseñan lo tuyo, y
el «Tienda ›» de la cabecera abre la Tienda.

- **Comer**: tus comidas (ver «La hoja Comer…»). La Tienda, en «Comida y pausas».
- **Vestir**: una pestaña por sitio (`Cabeza` y `Cuerpo`) y la de «Fase»
  (T-253). «Nada» quita lo puesto en ese sitio. Lo tuyo se pone. La Tienda, en
  Nori.
- **Decorar**: una pestaña por casilla con algo (ver «Las casillas»). Las
  casillas se marcan en el cuarto; tocar una cambia la pestaña de la hoja (la
  hoja la sigue por `pestanaInicial`). La Tienda, en Casa filtrada en esa
  casilla (`casillaInicial`).
- **La Tienda desde una hoja**: `_abrirTiendaZona(pestana:, casilla:)` abre el
  escaparate con `alIrANori` (vuelve con `pop`). **La hoja se queda abierta**:
  al volver se recargan los datos y el saldo, y ya sale lo comprado para
  ponerlo o darlo. El botón Tienda del cuarto la abre sin pestaña ni casilla.
- **El catálogo** (`getCatalogoProductos`) se carga con el saldo en el modo
  zona: lo usan las básicas de la casa y las casillas de Decorar con algo a la
  venta. Si falla, esas casillas no salen.
- **Los dibujos**, con `DibujoObjeto` (`objetos.md`).

## Los objetos en el cuarto (T-068b1)

`ObjetoCasa` (`lib/widgets/objeto_casa.dart`) pide la imagen del manifiesto
(`objetos[codigo].imagen`) como `NoriVestida` pide las suyas. Sin imagen, sin
red o con una ruta mala, pinta el **dibujo de reserva** de su casilla: formas
grises neutras, nunca un hueco. Ver `docs/funcionamiento/arte-prendas.md`
(apartado `objetos`).

## Decorar con los objetos (T-068b2)

Cada pestaña de Decorar es `pestanaObjetosCasa`
(`lib/widgets/decorar_casa.dart`), una función pura: «Nada» primero (siempre con
estado `nada`; tocarla quita lo puesto si hay algo; sin ella con `conNada:
false`), lo tuyo de la casilla (puesto o tuyo) y, con `tienda`, el enlace a la
Tienda de la cabecera. Un objeto de otra casilla nunca sale, y lo que no tienes
tampoco.

- Tocar un objeto tuyo lo pone (`Equipamiento.equiparCasa` con su casilla).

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

Es una `TarjetaNovedad.enCuarto` (`sistema-de-diseno.md`; clave
`aviso_cuarto`), bloqueante y sin «Ahora no», con el cuarto en pequeño a sangre
en una caja cuadrada (`DibujoCuartoNuevo`, con lo que tiene puesto; sin
casillas, Nori sola), el título, el texto y «¡A verlo!». **No se cierra tocando fuera ni con «atrás»**: solo con «¡A
verlo!», que pone la marca `cuarto_aviso_<usuarioId>` (si guardar falla, se
cierra igual; un segundo toque no hace nada). Debajo, la pantalla se ve tal
cual, oscurecida: los botones están en el árbol, sin hueco.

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

## La hoja Comer con las seis comidas (T-079a)

`MascotaScreen._hojaComer` (modo zona) enseña las seis comidas de
`codigosComida` (`lib/theme/comidas.dart`), en su orden:

- **Lo tuyo** (inventario con `cantidad > 0`), en la rejilla de tres: cada una
  con su cantidad y su dibujo. Tocarla da de comer ese producto (`_darComida`,
  el mismo camino que la pantalla de hoy: el tope del día, la XP, la reacción y
  el nivel).
- **«La comida primero» (T-205, H33)**: el título es «Comer» y la cabecera lleva
  «Tienda ›», como las otras dos.
- **Arriba** (si el tope del día viene en `/mascota`), «Hoy puede comer», un
  punto por comida del día (llenos los dados, `punto_comida_lleno`) y «N más»;
  con el tope, «Por hoy ya ha comido». TalkBack lee «Hoy: {n} de {max}»
  (`comerHoyDe`). **Sin comida**, debajo, «No te queda comida. Hay más en la
  tienda.» (`hoja_sin_comida`).
- **Al pie**, la fila «El libro de comidas · N de M ›» (`hoja_libro_comidas`),
  que abre el libro (`recetario.md`).

La pantalla de hoy (`disenoZona: false`) sigue dando de comer `COMIDA_BASICA`,
como antes. El dibujo de cada comida es su imagen del manifiesto (`comidas`) o
la silueta del cuenco (`DibujoComida`).

## La reacción a cada comida (T-079b)

**Primero come** (`MascotaScreen._comer`, marketing, 10-dic): unos 2 s
alternando las caras «bocado» y «masticando» cada 0,3 s (con «reducir
movimiento», fija la de masticar), en `MascotaAnimadaViva.estadoCara` (solo
cambia el dibujo; cómo se mueve lo sigue diciendo el ánimo; la imagen cambia sin
parpadeo, `gaplessPlayback`). **Después**, la cara `feliz` (sonriente) mientras
salen las partículas y la frase; a los 4 s, su ánimo de siempre. La pantalla de
hoy (sin `disenoZona`) reacciona como siempre, sin caras de comer.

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
- **Dónde se ve**: en la escena de la pantalla de Nori nueva (junto al nombre, en
  la barra desplegada, sale «Con hipo» o «Mimoso») y en la mini Nori.
- **Reducir movimiento**: ni saltitos, ni balanceo, ni burbujas, ni corazones.
  La línea de texto sí sale.
- La pantalla de hoy (`disenoZona: false`) no cambia.
