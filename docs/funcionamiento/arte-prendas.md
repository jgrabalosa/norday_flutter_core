# El arte de las prendas de Nori: manifiesto y caché

El arte de las prendas **no va dentro del core**: se descarga del servidor, en
WebP, y se guarda en disco para siempre. Un manifiesto JSON dice, por prenda,
cómo se pinta. Esto es el modelo y el servicio (T-021). Los usan `NoriVestida`
(N-9), el vestidor y la pantalla de Nori (N-10).

- Modelo: `lib/models/manifiesto_arte.dart` (`ManifiestoArte`, `PrendaArte`).
- Servicio: `lib/services/arte_prendas_service.dart` (`ArtePrendasService`).
- Tests: `test/arte_prendas_test.dart`.

## El manifiesto

Se sirve en `<servidor>/arte/manifiesto-v1.json`. `<servidor>` es
`ApiServiceCore.baseUrl` sin el `/api` final.

```json
{
  "version": 1,
  "nieve": { "desde": "2026-12-01", "hasta": "2027-01-06" },
  "login": [
    { "desde": "2026-11-24", "hasta": "2027-01-07", "prendas": ["PRENDA_GORRO_NOEL"] }
  ],
  "prendas": {
    "PRENDA_GORRO_LANA": {
      "sitio": "cabeza",
      "fases": ["huevo", "cria", "adulto"],
      "oculta": [],
      "subidaBrote": { "huevo": 76, "cria": 24, "adulto": 58 },
      "imagenes": {
        "huevo": "prendas/gorro_lana_huevo.62733313.webp",
        "cria": "prendas/gorro_lana_cria.28e8ce75.webp",
        "adulto": "prendas/gorro_lana_adulto.75dc2a70.webp"
      }
    },
    "PRENDA_BUFANDA": {
      "sitio": "cuerpo",
      "fases": ["huevo", "cria", "adulto"],
      "oculta": [],
      "imagenes": {
        "huevo": "prendas/bufanda_huevo.0a1b2c3d.webp",
        "cria": "prendas/bufanda_cria.1a2b3c4d.webp",
        "adulto": "prendas/bufanda_adulto.2a3b4c5d.webp",
        "cria_dormido": "prendas/bufanda_cria_dormido.3a4b5c6d.webp"
      }
    }
  }
}
```

- La clave de cada prenda es el **código del producto** del backend.
- `sitio`: `"cabeza"` o `"cuerpo"`, en minúscula, como en
  `hoja_revision.py`. Ojo: `sitiosPrenda` (`theme/prendas.dart`) usa la
  `categoria` del backend, con mayúscula inicial (`Cabeza`, `Cuerpo`). No son
  la misma cadena. `NoriVestida` toma el sitio de `prendasEquipadasNotifier`
  (la `categoria`); solo `ManifiestoArte.prendasLogin` lee el `sitio` del
  manifiesto y lo convierte a la forma de `sitiosPrenda`. Un sitio que no esté
  ahí no cuenta.
- `subidaBrote` es opcional: píxeles del lienzo de 1024, por fase. Si falta una
  fase, 0 (`PrendaArte.subidaBroteEn`).
- `oculta`: capas de Nori que la prenda tapa. Hoy solo puede traer `"brote"`.
- `imagenes`: claves `<fase>` o `<fase>_<estado>`. Las rutas son relativas a
  `<servidor>/arte/` y **llevan la huella en el nombre**: si una imagen cambia,
  cambia el nombre. Por eso la caché nunca caduca. Es lo mismo que el
  `prenda.json` de la hoja de revisión (`tool/nori_canonica/hoja_revision.py`).
- `PrendaArte.imagenPara(fase, estado)` busca primero `<fase>_<estado>`, luego
  `<fase>`, y si no hay ninguna, `null`.

## Qué hace la app sin red o con algo que no entiende

`ArtePrendasService.cargarManifiesto()` **nunca lanza**:

1. Si la respuesta es 200, el JSON es válido y `version` es 1, lo guarda como
   «último bueno» y lo devuelve.
2. Si no hay red, la respuesta no es 200, el JSON está roto o la `version` no
   es 1 (un manifiesto de un formato futuro), devuelve el último bueno.
3. Si nunca bajó ninguno, `ManifiestoArte.vacio`: sin prendas ni nieve. Nori se
   queda sin prendas, y no se rompe nada.

Un manifiesto que no se entiende no pisa el último bueno.

El último bueno se guarda en `SharedPreferences` bajo
`arte_manifiesto_ultimo_bueno`, con el JSON tal cual llegó (se vuelve a
validar al leerlo).

## La caché de imágenes

`ArtePrendasService.imagen(ruta)`:

- Carpeta: `getApplicationSupportDirectory()/arte` (la de soporte de la app, no
  la de caché del sistema, que Android puede vaciar). La ruta del manifiesto se
  respeta como subcarpetas (`arte/prendas/gorro_lana_cria.28e8ce75.webp`).
- Si el fichero ya está, se devuelve **sin pedir nada a la red**.
- Si no, se descarga de `<servidor>/arte/<ruta>` y se guarda. Solo vale un 200
  con cuerpo; si falla, `null`.
- **Nunca queda un fichero a medias**: se escribe a `<nombre>.part` y se
  renombra al nombre final, que dentro de una carpeta es atómico. Si algo falla
  se borra el `.part`. Así, que exista el fichero con su nombre significa que
  está entero.
- **Una sola descarga por imagen a la vez**: todas las Nori de la app cambian
  a la vez, así que la primera vez que sale una prenda varias piden la misma
  imagen. Quien la pide mientras ya se está bajando espera a esa descarga,
  aunque use otro `ArtePrendasService`. Antes, la segunda petición recibía
  `null`.
- **Los ficheros ya encontrados se recuerdan para toda la app (T-240)**:
  `imagen` guarda en un mapa estático cada fichero que devuelve, y
  `imagenYaEncontrada(ruta)` lo da **síncrono**. `ObjetoCasa` y `NoriVestida`
  lo miran primero y pintan en el mismo `build`, así que al volver al cuarto no
  se «monta» pieza a pieza. Sin límite (son rutas, no imágenes); con un `imagen`
  inyectado (tests) no se usa. `ObjetoCasa` además descomprime al ancho al que
  se pinta (`cacheWidth` = ancho × `devicePixelRatio`), no a tamaño completo.
- Para siempre: no hay caducidad ni limpieza. Las imágenes viejas (huella
  antigua) quedan huérfanas; son pocas y pequeñas.
- La ruta se valida porque el manifiesto viene de fuera: si trae `..`, empieza
  por `/` o tiene caracteres fuera de `[a-z0-9_./-]`, `null` sin pedir nada.

## La nieve

`nieve.desde` y `nieve.hasta` (`AAAA-MM-DD`, ambas incluidas) se comparan con
la **fecha del móvil** (`ManifiestoArte.nieveActiva(hoy)`, solo la fecha, sin
hora). La nieve es **solo visual**: no cambia nada del backend ni de la
gamificación, y quien cambie la hora del móvil verá nieve cuando no toca.
Sin `nieve` en el manifiesto, nunca hay.

**El manifiesto, uno para toda la app (T-027):** la nieve y las prendas leen
el mismo, `manifiestoArteNotifier` (`services/manifiesto_compartido.dart`),
que empieza en el vacío. Dos funciones lo piden, y las dos comparten la
petición en marcha (diez Nori a la vez, una sola petición):

- `recargarManifiesto()` lo pide otra vez. Lo llama la pantalla de Nori
  (`MascotaScreen`) en `_cargarDatos`: al montarse, cada vez que su pestaña
  vuelve a estar activa y al tirar para recargar, **aparte, sin esperarlo**
  (la petición tiene hasta 15 s y `_cargarDatos` no puede tardar más por
  ella).
- `asegurarManifiesto()` lo pide solo si nunca se ha pedido en este proceso.
  Lo llama cada `NoriVestida` **con prendas puestas** al montarse (la mini
  Nori de Hoy, que es la primera que se ve). Sin prendas no se pide nada.

Hasta que llega, el vacío: sin nieve ni prendas. En `_escenario` decide con la fecha del móvil en cada `build`
(`nieveActiva(DateTime.now())`, escuchando el notifier), así que el 7-ene la nieve se va sola al
repintar o al volver a la pestaña, sin temporizador de medianoche.

`TerrarioIdentidad` **solo recibe el `bool`** (`nieve`): no llama a la red ni
lee el manifiesto. Con nieve pinta un manto quieto sobre el suelo, con el
estilo de cada forma (en Dulce, a lápiz) y copos que caen por encima de la
escena: un solo controlador y un solo pintor para todos, que se paran con
«reducir animaciones» (la nieve quieta se queda). Sin nieve, el terrario es
el de siempre, sin la capa ni el controlador en el árbol.

## La Nori del login (`login`, T-036)

Opcional. Una lista de periodos, cada uno con `desde` y `hasta` (`AAAA-MM-DD`,
ambos incluidos, como la nieve) y las `prendas` que lleva Nori en la pantalla
de entrada esos días, **la misma para todos** (en el login no hay sesión, así
que no se sabe qué lleva cada uno). Las prendas van por **código de
producto**, como las claves de `prendas`, y todas están en el manifiesto;
una por sitio y sin periodos que se pisen (lo comprueba `publicar_arte.py`).
Así las fechas se cambian publicando el manifiesto, sin versión nueva de la
app.

Cómo lo lee el core:

- `ManifiestoArte.login` es la lista de periodos (`PeriodoLogin`); uno con
  fechas raras o `desde` después de `hasta` se ignora.
- `ManifiestoArte.prendasLogin(hoy)` da sitio → código (`Cabeza`, `Cuerpo`,
  como `sitiosPrenda`), con las prendas de los periodos que incluyen la fecha
  de `hoy` (sin hora), solo las que están en `prendas` y cuyo `sitio` conoce
  `sitiosPrenda`. Sin el apartado, fuera de fechas o con datos raros, vacío.
- `NoriMarca(vestida: true)` (solo `LoginScreen`) pinta a Nori en huevo y
  contenta con ese mapa, que recalcula cuando llega un manifiesto nuevo. Lo
  pasa a `NoriVestida` por su parámetro `prendas`, a través de
  `MascotaAnimadaViva.prendas`: **nunca** `prendasEquipadasNotifier`, porque
  en el login puede haber otra cuenta. La prenda que no se ve en el huevo (el
  traje) no sale.
- `LoginScreen` llama a `asegurarManifiesto()` al abrirse, sin esperarlo. Sin
  red, sin manifiesto o sin el fichero bajado, Nori sale sin vestir, sin
  errores.
- El splash (`SplashGenerico`) no se viste.

## Cómo se publica (N-13)

Con `tool/nori_canonica/publicar_arte.py`, desde las carpetas revisadas de
cada prenda (los PNG `<prenda>_<fase>[_<estado>].png` de 1024 × 1024 y su
`prenda.json`):

```
py tool/nori_canonica/publicar_arte.py CARPETA [CARPETA...] --salida SALIDA \
    [--manifiesto EL_DEL_SERVIDOR.json] [--nieve 2026-11-20 2027-01-06 | --sin-nieve] \
    [--login 2026-11-24 2027-01-07 gorro_noel [--login ...] | --sin-login]
```

- Cada PNG pasa a WebP con el **alfa sin pérdida** (`alpha_quality=100`) y el
  color a calidad 90. Se descodifica otra vez: si el alfa no sale idéntico,
  no se publica. El informe da el tamaño y el error de color donde se ve
  (alfa ≥ 128): con las 15 imágenes de la primera temporada, de 22 a 36 KB y
  una media de ±2 a ±4 sobre 255.
- El nombre lleva los 8 primeros caracteres del SHA-256 **de los píxeles**
  (RGBA de 8 bits, por filas), no del fichero: el mismo dibujo guardado otra
  vez da el mismo nombre; uno nuevo, otro. Como la app guarda las imágenes
  por su nombre para siempre, cambiar un dibujo es publicarlo con otro nombre.
- La prenda entra en el manifiesto por su código de producto
  (`PRENDA_<prenda en mayúsculas>`); las demás no se tocan si se parte del
  manifiesto que ya está en el servidor (`--manifiesto`). La nieve se pone,
  se quita o se deja como estaba.
- La Nori del login, igual: `--login DESDE HASTA PRENDA [PRENDA...]`, una vez
  por periodo, la pone (la prenda, por su código corto o de producto; se
  guarda como de producto); `--sin-login` la quita; sin ninguna de las dos se
  deja como estaba. Una prenda que no está en el manifiesto, dos en el mismo
  sitio o dos periodos que se pisan no publican nada.
- `SALIDA` tiene que estar vacía o no existir. Si algo no se puede publicar
  (falta una fase, un nombre que no casa o en mayúsculas, otro tamaño, un PNG
  o un JSON rotos, un `sitio`, `oculta` o `subidaBrote` que no valen, una
  fecha mal escrita), no queda nada en ella: lo que se copia al servidor es
  siempre una pasada entera. Los JSON se leen con o sin BOM.
- **Sin `--manifiesto` se parte de cero** (y la herramienta lo avisa): el
  manifiesto que se suba sustituye al del servidor, así que tiene que llevar
  todas las prendas.
- La huella es la del PNG, no la del WebP: si un día cambia la calidad o la
  versión de libwebp, el mismo dibujo sale con el mismo nombre y otros bytes,
  y los móviles se quedan con el que ya tienen. Para que cambie de verdad,
  tiene que cambiar el dibujo.

La carpeta `SALIDA/arte/` se copia al servidor: primero a staging, se mira en
la app de prueba, y luego a producción (`encargos/arte-servidor.md`, §3, en
el proyecto).

## Los objetos de la casa (`objetos`, T-068b1)

Opcional. Por código de producto, el arte de un objeto de la casa. A diferencia
de las prendas, un objeto tiene **una sola imagen**, sin fases ni estados:

```json
"objetos": {
  "OBJETO_COJIN_GRANDE": { "sitio": "alfombra", "imagen": "objetos/cojin_grande.1a2b3c4d.webp" }
}
```

- `sitio`: una casilla de `casillasCasa` (`alfombra`, `planta`,
  `lampara_leer`...). Se compara sin mayúsculas y se guarda en minúscula; un
  sitio viejo (`Suelo`, `Izquierda`...) se rechaza.
- `imagen`: ruta relativa a `<servidor>/arte/`, con la huella en el nombre,
  como en las prendas.
- **Tolerancia**: `ManifiestoArte.fromJson` ignora (no entra en el mapa) un
  objeto sin `imagen` o con un `sitio` que no es de la casa, y lo que no es un
  mapa. Nunca lanza. Un manifiesto sin `objetos` queda con el mapa vacío.
- `ArtePrendasService` no cambia: `imagen(ruta)` baja y guarda cualquier ruta
  válida, también la de un objeto.
- **El dibujo de reserva**: si no hay entrada, imagen, red o fichero, el objeto
  se pinta con un dibujo sencillo de su sitio (`ObjetoCasa`): una elipse baja
  en el suelo, una maceta con hojas a la izquierda, un poste con pantalla a la
  derecha y una guirnalda arriba. Son los únicos colores fijos del objeto, a
  propósito, hasta que llegue el arte.
- **`conReserva`** (T-112d1b, por defecto `true`): con `false`, mientras no hay
  fichero no se pinta el dibujo de reserva, solo un hueco vacío; con fichero,
  igual. La `Semantics` con el nombre no cambia. Lo usa el cuarto de Nori.
- Tests: `test/manifiesto_objetos_test.dart` (el apartado) y
  `test/objeto_casa_test.dart` (el widget, el dibujo de reserva y los nombres).

### Los campos del cuarto (T-112b)

Con el arte del cuarto (2-dic-2026), una entrada puede llevar además:

```json
"OBJETO_VENTANA_BROTE": {
  "sitio": "ventana",
  "imagen": "objetos/ventana_brote.d037e7c5.webp",
  "cristal": "objetos/ventana_brote_cristal.d0f63967.webp"
},
"OBJETO_SILLON_BROTE": {
  "sitio": "sillon",
  "imagen": "objetos/sillon_brote.cf9b3247.webp",
  "patas": [[157, 1126, 36], [702, 1262, 87]]
}
```

- `imagen`: del tamaño del lienzo de su casilla (`lienzo_px` del JSON del
  cuarto), transparente y sin sombra. Techo, pared y suelo, opacos.
- `cristal` (solo `ventana`): una máscara del tamaño del lienzo, opaca donde va
  el cristal. La pared se recorta con ella: así el hueco tiene la forma de cada
  ventana (con arco o con barras), no un rectángulo.
- `patas` (el sillón): `[x, y, ancho]` en px del lienzo, una por pata. Con
  ellas se pinta la sombra `patas` en lugar de la de contacto.
- `tarjeta` (256 × 256, para la hoja y la tienda): las 22 de la primera tanda
  llegaron el 2-dic (T-112g). `luz` (el brillo de noche de las lámparas, del
  tamaño del lienzo): opcional; no va en la versión 1.
- `cristal_caja` (solo `ventana`, T-112g): la caja de la máscara del cristal,
  `[x0, y0, x1, y1]` en px del lienzo con los extremos incluidos. El exterior
  (`assets/cuarto/exterior_<estado>.webp`, del core) la cubre centrado, como
  `BoxFit.cover`, y la máscara lo recorta.
- `cristal_caja` en el core (T-112g): `ObjetoArte.cristalCaja`, un `Rect` en px
  del lienzo (`Rect.fromLTRB(x0, y0, x1 + 1, y1 + 1)`: el JSON lleva los
  extremos incluidos). Tolerante como los demás: 4 números finitos con
  `x0 <= x1` y `y0 <= y1`; si no, `null` sin lanzar. `MascotaScreen` se lo pasa
  a `CuartoNori.cajaCristal` en fracciones del lienzo de la ventana.
- `ObjetoCasa.tarjeta` (T-112g, por defecto `false`): con `true` pinta la
  `tarjeta` del objeto (`BoxFit.contain`); si no trae, la imagen de siempre. La
  usan la hoja de Decorar y la tienda (pestaña Casa y franja) para las piezas
  cuya categoría es una casilla de `casillasCasa`.
- `silueta` (`[x0, y0, x1, y1]`, la caja de lo dibujado con alfa > 40) y `base`
  (`[xa, xb, yb]`: de dónde a dónde llega la pieza en sus filas de abajo, y la
  fila de abajo), en px del lienzo, extremos incluidos (T-112d2). Todas las
  piezas menos pared, suelo y techo. Son los datos que `sombra_contacto` y
  `sombra_huella` de `escena.py` sacan de la imagen: así el móvil no tiene que
  medirla. La referencia está en `docs/referencia/escena_marketing_20261202.py`.
- El core lo lee desde T-112c en `ObjetoArte` (`cristal`, `tarjeta`, `luz`,
  `patas`, esta con `PataObjeto {x, y, ancho}`). Todos son opcionales y
  `ObjetoArte.fromJson` nunca lanza: `cristal`, `tarjeta` y `luz` solo valen si
  son texto no vacío (si no, `null`); `patas` es una lista de `[x, y, ancho]`
  con `x >= 0`, `y >= 0` y `ancho > 0`, y si una sola no vale quedan todas
  fuera (`[]`). Un campo opcional que no vale nunca deja fuera al objeto.
- **`silueta` y `base` (T-112d2)**: `ObjetoArte.silueta` es un `Rect`
  (`x0, y0, x1, y1`, con `x1` e `y1` INCLUIDOS: el último píxel dibujado) y
  `ObjetoArte.base` un `BaseObjeto {xa, xb, yb}`. Son tolerantes: la silueta
  vale con 4 números finitos y `x0 <= x1`, `y0 <= y1`; la base, con 3 y
  `xa <= xb`; si no, `null` sin lanzar. `FormaPieza.deObjeto(objeto,
  casilla.lienzo)` los pasa a fracciones de la casilla (con las patas); sin
  silueta o sin base no hay forma y, por tanto, esa pieza no lleva sombra.

**Cómo se publican:** `publicar_arte.py --casa CARPETA` (se puede repetir), con
la carpeta de la tanda de marketing (su `casa.json` y los PNG, en la carpeta o
en `piezas/`; las tarjetas, en `tarjetas/` o junto a las piezas). Con la
versión 1 (2-dic): `piezas/` del zip del arte, `tarjetas/` del de las tarjetas
y el `casa.json` de las tarjetas, que sustituye al del arte. El código de producto es `OBJETO_<CODIGO>` salvo los de
`CODIGOS_PRODUCTO` (la alfombra básica es `OBJETO_ALFOMBRA_REDONDA`). La
máscara del cristal la saca el script del propio PNG: lo transparente
(alfa < 128) encerrado por el marco. Una ventana sin marco cerrado no se
publica. `luz_casa.png` no va al servidor: es un asset del core. Tests:
`tool/nori_canonica/test_publicar_objetos.py`.

## Las comidas (`comidas`, T-079a)

Opcional. Por código de producto, la imagen de una comida de Nori. Como un
objeto, una sola imagen:

```json
"comidas": {
  "COMIDA_MIEL": { "imagen": "comidas/miel.1a2b3c4d.webp" }
}
```

- `imagen`: ruta relativa a `<servidor>/arte/`, con la huella en el nombre.
- Sin `imagen`, la entrada se ignora; un apartado que no es un mapa tampoco
  lanza. Un manifiesto sin `comidas` queda con el mapa vacío.
- `DibujoComida` (`lib/widgets/dibujo_comida.dart`) pinta la imagen si llega, y
  si no la silueta del cuenco (`tienda-escaparate.md`, «Comida sin arte»). Pide
  la imagen una sola vez. Lo usan la hoja Comer, la tienda y el recetario.
- **En silueta** (`silueta: true`, el recetario, T-108b): la imagen se pinta
  teñida de `textMuted` (`ColorFiltered` con `BlendMode.srcIn`); sin imagen, el
  icono en `textMuted`.

### Cómo se publican (`--comidas`, T-134)

Con `publicar_arte.py` (ver «Cómo se publica»), en el PC, desde la raíz del
core, como las prendas y los objetos:

```
py tool/nori_canonica/publicar_arte.py --comidas <entrega>\para-la-app --manifiesto <el del servidor> --salida <carpeta vacía>
```

- **Solo la carpeta `para-la-app/`** de la entrega de marketing; **`taller/`
  nunca** (son sus originales y sus scripts).
- **Las huellas, antes, a mano:** el SHA-256 de cada PNG contra su
  `huellas.txt` (en PowerShell, `Get-FileHash`; en Linux, `sha256sum -c`). El
  script no las mira: ignora todo lo que no sea `.png`.
- Tienen que estar **exactamente los seis** de `COMIDAS` (`agua_fresca`,
  `bayas` → `COMIDA_BASICA`, `chocolate`, `turron`, `agua_gas` y `miel`), en
  **RGBA de 512 × 512**; si sobra uno, falta otro o uno no cumple, no se publica
  nada.
- Cada PNG pasa tal cual a `arte/comidas/<nombre>.<huella>.webp` (el alfa sin
  pérdida y comprobado; la huella, de los píxeles: el mismo dibujo da el mismo
  nombre en staging y en producción) y entra en `comidas` por su código, **sin
  tocar las demás comidas ni el resto del manifiesto** (con `--manifiesto`).
- Tests: `tool/nori_canonica/test_publicar_comidas.py`.
