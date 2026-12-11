# El recetario de Nori

Un librito con cada comida que Nori ha probado (T-108b). La primera vez que come
algo, Nori lo apunta con **una frase de recuerdo**, distinta de la frase de
reacción que ya dice al comer. Lo que aún no ha probado sale como una silueta
con «???» y una pista.

Completarlo es un objetivo **sin obligar a nada**: sin rachas, sin avisos y sin
«ahora o nunca». Lo de temporada vuelve cada año.

## El contrato con el backend

- `POST {baseUrl}/gamificacion/productos/usar/{usuarioId}/{productoId}` devuelve
  además **`primeraVez`**: `true` la primera vez que el usuario come esa comida.
  `ApiServiceCore.usarProducto` lo deja en `'primeraVez'`. Un servidor de antes
  no lo manda, y entonces es `false`.
- `GET {baseUrl}/gamificacion/recetario/{usuarioId}`
  (`ApiServiceCore.getRecetario`), con sesión y la cabecera `X-Norday-Core`,
  como el catálogo. Devuelve una lista en el orden del catálogo:

  ```json
  [{"codigo": "COMIDA_BASICA", "nombre": "Bayas del bosque", "probada": true,
    "primeraVez": "2026-12-03T10:15:00Z", "veces": 12, "aLaVenta": true},
   {"codigo": "COMIDA_TURRON", "nombre": "Turrón", "probada": false,
    "primeraVez": null, "veces": 0, "aLaVenta": false}]
  ```

  El nombre que se enseña es el traducido del core si conoce el código; si no,
  el `nombre` del backend (la caída de siempre de los catálogos).

## La primera vez

Solo en el modo zona (`disenoZona: true`). Al comer, si la respuesta trae
`primeraVez: true`, además de la reacción de siempre (partículas, frase, XP y
nivel, sin cambios) sale **una tarjetita** arriba, bajo la barra (en la misma columna, así que sigue
a la barra plegada o desplegada, T-154b), con el dibujo
de la comida, «¡Nuevo en el recetario!» y la frase de recuerdo. Dura unos 4 s y,
al tocarla, abre `RecetarioScreen`.

**No es un `SnackBar`.** Abajo la taparía la hoja Comer, que está abierta al
comer. Subir un `SnackBar` con un margen inferior grande lo deja dibujado fuera
de su caja, y entonces no recibe los toques. Es un widget propio
(`ValueKey('recetario_nuevo')`) en el `Stack` de la pantalla de Nori, encima de
todo.

Las frases de recuerdo están en `lib/l10n/frases_comida.dart`:
`recuerdoDeComida(l, codigo)`, `null` para una comida que no se conoce. Los
textos en castellano son provisionales hasta los de marketing.

## La pantalla

`RecetarioScreen(usuarioId: …)` (`lib/screens/recetario_screen.dart`), vestida
con la identidad:

- el título «El libro de comidas de Nori», y arriba «3 de 6» con una barra de progreso
  fina;
- una cuadrícula de dos columnas, en el orden de la respuesta;
- **probada:** el dibujo, el nombre, la frase de recuerdo, «La probó el 3 dic.»
  y «Se la ha comido 12 veces» (plural de ICU);
- **no probada:** el dibujo en silueta (`DibujoComida(silueta: true)`), «???» y
  la pista: «En la tienda» si `aLaVenta`, «Vuelve en su temporada» si no;
- cargando, sin red o con error: un indicador o un aviso con «Reintentar».

**La entrada** (T-159), el título de la hoja Comer (modo zona): «El libro de
comidas de Nori ›», centrado y tocable (`HojaNori.alTocarTitulo`,
`ValueKey('hoja_titulo')`). Ya no hay botón en el pie (`boton_recetario` se
quitó). La cuenta («2 de 6 probadas», `comerProbadas`) sale de `getRecetario`,
que se pide al abrir la hoja, y va en la cabecera tras «Hoy: 1 de 3 · »; si
falla, la cabecera sale sin ella. El nombre nuevo es el mismo en el libro, en la
tarjetita («¡Nuevo en el libro de comidas!») y en el título.

## Los logros

El backend siembra dos: `RECETARIO_3` («Paladar curioso», «Prueba 3 comidas
distintas») y `RECETARIO_COMPLETO` («Recetario completo», «Prueba todas las
comidas de Nori»). Sus nombres y descripciones están en `catalogos_core.dart`.

## Los eventos

En `AnalyticsCore`, que nunca lanzan:

- `recetario_nueva` `{comida: codigo}` (`recetarioNueva`), al salir la
  tarjetita;
- `recetario_abierto` (`recetarioAbierto`), al abrir la pantalla.

## La disposición (T-184a)

Sin relleno de 56 arriba (la barra ya aparta): `AppSpacing.sm`. Las celdas
van en un `ListView` de filas de dos (`IntrinsicHeight` + `Row` con
`stretch`): las dos de una fila miden lo mismo (la más alta) y crecen con la
letra; no hay alto fijo. Jerarquía: el nombre probado en `titleMedium`
(`t.text`, hasta 2 líneas), el «???» en `titleSmall` con `t.textMuted`. La
fecha y las veces quedan abajo (`Spacer`).

## Los tests

`test/recetario_api_test.dart`, `test/recuerdos_comida_test.dart`,
`test/recetario_screen_test.dart` y `test/comer_primera_vez_test.dart`.
