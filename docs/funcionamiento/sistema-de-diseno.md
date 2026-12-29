# Sistema de diseño

Los tokens y las piezas de la identidad (`TituloConFirma`, `AppOpacidad`,
`PaletaCuarto`…), en `identidades-y-equipamiento.md`, «Tokens y piezas comunes».

## Barra de progreso (T-182b)

Una sola barra: `BarraProgreso(valor, etiquetaSemantica)`
(`widgets/barra_progreso.dart`), 6 dp de alto (`BarraProgreso.alto`), radio 3
(`BarraProgreso.radio`), todo el ancho. Pista y, encima a la izquierda, lo
hecho (`valor` limitado a 0..1). No usa `LinearProgressIndicator` (el de
Material 3 deja un hueco y un punto al final).

- **Normal:** relleno `success` sobre la pista `inactivo`. La usan Recetario
  y Logros.
- **`BarraProgreso.cuarto`:** `PaletaCuarto.verde` sobre `PaletaCuarto.pista`,
  igual en las tres identidades (D-107). La usa la XP del cuarto.
- **Semántica:** `label` = `etiquetaSemantica`, `value` = «67 %» (redondeado).
- Un `LinearProgressIndicator` sin `value` sigue valiendo como «cargando».

## Tarjeta de novedad (T-181)

Una sola tarjeta para todo aviso «mira lo nuevo»: `TarjetaNovedad`
(`widgets/tarjeta_novedad.dart`), un diálogo centrado (ancho máx. 460, alto máx.
85 % con scroll) con dibujo, título (`headlineSmall`), texto (`bodyMedium`),
botón principal y «Ahora no».

- **API:** `titulo`, `texto`, `textoBoton`, `alPulsar` (`null` = botón
  desactivado), `cargando` (indicador de 20, no se toca), `conAhoraNo` (por
  defecto `true`), `alAhoraNo` (`null` = cerrar), `dibujo` (`null` = Nori, con
  la fase de `faseMascotaNotifier` y tamaño 120; el gorro pasa su propio Nori),
  `dibujoASangre` (arriba, a todo el ancho, sin relleno), `contenido` (algo
  propio bajo el texto, como las cifras de la semana), `claveSuperficie` y
  `bloqueante` (atrás no la cierra; sin él, atrás = «Ahora no» o, sin este,
  cerrar).
- **Se enseña con** `TarjetaNovedad.mostrar(context, constructor: …)`: velo
  `AppOpacidad.velo`, entrada de fundido y escala 0,92→1 en
  `AppMovimiento.medio` (sin movimiento con «reducir movimiento»). Tocar fuera
  no la cierra salvo `cerrarAlTocarFuera`.
- **Identidad o cuarto:** `TarjetaNovedad` va con `SuperficieIdentidad`;
  `TarjetaNovedad.enCuarto` es la variante del cuarto de Nori (D-107): crema,
  borde y radio de `PaletaCuarto`, letra del cuarto, igual en las tres
  identidades. Solo se usa para lo que vive en el cuarto («¡Nori estrena
  cuarto!», con el cuarto a sangre en caja cuadrada 1:1).
- **Habits** la usa para la presentación de Nori, el gorro, el permiso de avisos
  y «Así fue tu semana».

## Error y vacío (T-180a)

Dos vistas comunes, sin superficie propia (van sobre el fondo de la pantalla),
centradas, con scroll si no caben y ancho máximo 360:

- **`EstadoError(texto, alReintentar)`** (`widgets/estado_error.dart`): Nori
  dormida, el texto y «Reintentar». Úsalo cuando una pantalla **nunca llegó a
  cargar**. Claves `estado_error` y `estado_error_reintentar`.
- **`EstadoVacio(titulo, texto, {ilustracion, textoAccion, alAccion})`**
  (`widgets/estado_vacio.dart`): la pantalla cargó bien y no hay nada. Nori
  contenta por defecto. El botón sale solo con `textoAccion` **y** `alAccion`:
  si la pantalla no sabe a dónde mandar, sin acción. Claves `estado_vacio` y
  `estado_vacio_accion`.

**El error solo sale si la pantalla nunca cargó.** Si ya tenía datos (por
ejemplo, la recarga tras comprar en la Tienda), se dejan los que había y el
fallo se dice con un `SnackBar`: no se tira lo que la persona ya está viendo.

Nunca se pinta un vacío por un error: un fallo de red no es «no hay nada».

Los esqueletos de carga son de T-180b; el error del cuarto de Nori es de T-179
(`ErrorCuarto`) y no usa estas vistas.

## Apartado desplegable (T-269)

`ApartadoDesplegable(titulo, cuerpo, abierto, alPulsar)`
(`widgets/apartado_desplegable.dart`): el apartado que se despliega al tocar
su título, el de «Cómo funciona» de Norday Habits hecho pieza común (A12 de
la auditoría de Focus).

- **Aspecto:** `SuperficieIdentidad` sin relleno y `elegible` (sin él, en
  Profundidad no hay tarjeta); la cabecera con el título
  en `titleMedium` y el chevrón Lucide (abajo, cerrado; arriba, abierto) de
  20 en `points`. Abierto, el cuerpo debajo con 16 a los lados y abajo; un
  `Text` sin estilo sale en `bodyMedium` y `text`.
- **Toque:** solo la cabecera, de 48 dp como mínimo
  (`ApartadoDesplegable.altoMinimoCabecera`), con la forma de la tarjeta.
- **Movimiento:** `AnimatedSize` con `AppMovimiento.corto`. Con «reducir
  movimiento», de golpe y sin `AnimatedSize` (con duración cero salta una
  aserción).
- **TalkBack:** la cabecera es un botón con el título y `expanded`.
- **Sin estado:** la pantalla lleva cuál está abierto; «uno a la vez» lo
  decide ella. Lo usan Focus y Conocimiento («Cómo funciona», entre otros);
  Habits sigue con el suyo.
