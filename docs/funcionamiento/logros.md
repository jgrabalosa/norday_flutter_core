# Logros y su celebración

Lo que hay que saber antes de tocar `screens/logros_screen.dart`,
`services/fuente_logros.dart`, `models/logros_progreso.dart`,
`theme/medallas.dart` o `services/celebracion_service.dart` (T-123a a T-123d).

## La pantalla de Logros

De arriba abajo (la maqueta C, D-93):

1. **El saldo** en la barra superior.
2. **Nori con su frase** (`logrosNori…`: la primera, cuántos llevas, cuántos
   faltan para el siguiente).
3. **Conseguido**, agrupado por fecha («Esta semana», «Este mes» y «Antes»,
   plegado si hay algo reciente).
4. **Tus series**: una fila por serie conocida, con su medalla, su barra y «te
   faltan N».
5. **Por conseguir**. Sin los logros de las series que salen en «Tus series»;
   los de una serie que la app no conoce se quedan aquí.

Las fechas («Hoy», «Ayer»…) se cuentan con `diasNaturales`, que no se
equivoca el día del cambio de hora.

### Categoría y nivel: nunca un código crudo (T-184a)

`CatalogosCore.logroCategoria` y `logroNivel` buscan la clave sin distinguir
mayúsculas ni tildes (`MASCOTA`, `Mascota`, `EXPLORACION`, `FACIL`). El nivel
acepta además la medalla (`BRONCE` → «Bronce»). Un valor desconocido con pinta
de código (`^[A-Z0-9_]+$`, p. ej. `HABITOS`) da `''`; una palabra normal
(`Social`) sale tal cual. La pantalla no deja huecos: sin categoría, la fila
conseguida lleva solo la fecha; en la tarjeta, con uno solo de categoría/nivel
sale ese, y con ninguno, solo la descripción. Los títulos de grupo («Esta
semana», «Este mes», «Antes») se quedan; la sección va en `titleSmall` y el
grupo en `labelLarge`.

### De dónde salen los datos: `FuenteLogros`

`FuenteLogros` (`services/fuente_logros.dart`) agrupa cuatro funciones: `saldo`,
`catalogo`, `conseguidos` y `progreso`. `FuenteLogros.api` es la real; los
tests pasan una falsa y prueban la pantalla sin red.

**El respaldo con el backend viejo:**

- `catalogo` pide el catálogo por usuario. Si el backend contesta **404**, usa
  el catálogo de siempre (`getCatalogoLogros`). Cualquier otro error se
  relanza.
- `progreso` (las series) ante cualquier `ApiException` devuelve `null`: la
  pantalla **no enseña la sección de series**. Sin series, la pantalla es la
  de antes, con el catálogo plano.

### Colores de las medallas

`ColoresMedalla` (`theme/medallas.dart`) son **colores fijos y los mismos en las
tres identidades**: el oro tiene que leerse como oro en cualquier tema. Por eso
no salen de `IdentidadPaleta` ni de los tokens. `ColoresMedalla.metal` es el
del icono de `MedallaLogro` (bronce `#B0703A`, plata `#9A9A96`, oro `#D99A1E`,
diamante `#3D8FD9`).

### Etiquetas de origen por app (T-164)

Cada logro lleva **una etiqueta por app** (un `Wrap`), no una «Las dos».
`CatalogosCore.origenesDeLogro(logro)`: `origenApp` conocido → esa app; `null`
(compartido) → `appsConLogros` (`habitos`, `enfoque`, `conocimiento`);
desconocido → ninguna. El nombre sale de
`etiquetaApp` y el color de `colorDeApp` (`theme/colores_app.dart`), fijos y
iguales en las tres identidades: Habits `#5FA84A`, Focus `#8C7BD6`, Conocimiento
`#D9663F`. Fondo al 16 %, borde al 55 %, texto `t.text`, en la forma de la
identidad. Sin color conocido, la etiqueta gris de antes.
`etiquetaOrigenLogro` y `logroOrigenAmbas` se quitaron en T-261.

### Qué series conoce

`_nombreSerie` (`logros_screen.dart`): las cinco de Habits, las cuatro de Focus
y las seis de Conocimiento (`CONO_…`). Una serie nueva del backend necesita aquí
su nombre, **o que lo mande el servidor** (`ProgresoSerie.nombre`, el campo
`nombre` del progreso: para las series que dependen del contenido de una app). Sin
ninguno de los dos no sale en «Tus series» y sus logros se quedan en «Por
conseguir». El texto de aquí manda sobre el del servidor. Los **textos** de los logros de Conocimiento los pone su app; en
Habits y en Focus salen con el nombre en español que manda el backend. Las
categorías con icono propio están en `iconosCategoria` (`logros_screen.dart`); la
de Conocimiento es «Memoria».

### La insignia de un logro conseguido

El que es de una serie (el servidor manda `medalla`) sale con su `MedallaLogro`,
como en «Tus series»; el suelto, con Nori (`NoriLogro`, D-157) en la figura de la identidad. Lo
mismo en el diálogo de la celebración. Uno por conseguir lleva siempre el candado.

### Abrirla en un logro (`irA`)

`LogrosScreen(irA: codigo)` se abre desplazada hasta ese logro: conseguido, su fila
(si está en «Antes», se despliega); sin conseguir, la de su serie o, si no sale en
«Tus series», la suya de «Por conseguir». Con un código que no está, arriba, como
siempre. La fila lleva un filo en el color de las monedas que se va solo
(`_Destino`); con «reducir movimiento» se queda, sin parpadear. Va en una región
viva: TalkBack la lee al llegar. Con `irA` la lista monta todas las filas
(`scrollCacheExtent`): a una sin montar no se puede bajar.

### La fila de «Tus series» (T-162)

De izquierda a derecha: `MedallaLogro` (48), y una columna con el nombre
(`titleMedium`, `letterSpacing: 0`, «Hábitos activos · 3»; `RITMO` sin valor),
la línea («Bronce · Te faltan 2 para la plata», `logrosMetalYResto`; sin
medalla, solo el texto) y la barra, del `primary` de la identidad, con la
medalla siguiente (`MedallaLogro` de 16) a su derecha. `RITMO` sin medalla
conserva su icono de actividad en el círculo discontinuo.

**Las medallas son el arte de marketing** (10-dic,
`encargos/PEDIDO_MARKETING_2026-12-10_medallas.md`): `assets/logros/medalla_<metal>.png`,
256 × 256 y la misma silueta en las cuatro (`assetMedalla(m)`). Sin medalla,
`MedallaLogro` pinta la silueta de bronce teñida de `textMuted` (`BlendMode.srcIn`)
dentro del círculo discontinuo; `RITMO` conserva su icono.

## La celebración (`CelebracionService`)

El diálogo que sale al conseguir un logro (D-93):

- **Las monedas.** Del catálogo se guarda `puntos` por código. Si es mayor que
  0, una fila con `LucideIcons.coins` y `logrosPuntos(n)`. Sin catálogo (o sin
  `puntos`), no hay fila.
- **«Ver mis logros».** El core no sabe el usuario ni cómo abre cada app sus
  pantallas: la app pone `CelebracionService.alVerLogros` (un `VoidCallback`,
  que abre `LogrosScreen` con su usuario; lo pone Habits, y lo pusieron Focus y
  Conocimiento). Con los dos a `null`, no sale el enlace.
- **`CelebracionService.alVerLogro`** (con el código del logro, 0.75.0): lo
  mismo, pero para abrir Logros en él (`LogrosScreen(irA:)`). Si está puesto,
  manda sobre `alVerLogros`. Lo ponen Focus (1.0.1) y Conocimiento; Habits, al subir de core.
- Al tocar el enlace, el diálogo se cierra devolviendo `true`, **se vacía la
  cola** (los demás logros ya se ven en Logros) y se llama a `alVerLogro` o
  a `alVerLogros`.
  «¡Genial!» y tocar fuera siguen igual: pasan al siguiente de la cola.

## Lo que falta

La **copa en la librería del cuarto**, con un puntito hasta que se entra en
Logros (D-93). No está hecha.
