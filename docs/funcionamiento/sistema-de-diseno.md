# Sistema de diseño

> Nota: el documento de T-168 no estaba en esta rama; este fichero nace con el
> apartado de T-180a. Al juntar ramas, fusionarlo con el de T-168.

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
