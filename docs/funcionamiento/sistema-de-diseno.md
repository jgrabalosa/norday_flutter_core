# Sistema de diseño

> Nota: el documento de T-168 no estaba en esta rama; este fichero nace con el
> apartado de T-180a. Al juntar ramas, fusionarlo con el de T-168.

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
- **Habits** pasará a usarla para la bienvenida, el gorro, el permiso de avisos
  y «así fue tu semana» (otra tarjeta), en lugar de sus cuatro copias.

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
