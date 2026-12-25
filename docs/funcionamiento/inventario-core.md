# Qué vive en el core: inventario

La regla Motor vs Disparadores está en el `CLAUDE.md`; aquí, el inventario
detallado de lo que hay en cada carpeta, y qué se queda en la app. **Al día con
la 0.76.0** (25-dic-2026).

**Aquí (motor):**

- `services/` — `ApiServiceCore` (sesión, usuario, preferencias, gamificación,
  tienda, mascota, notificaciones), `ApiException`/`TipoErrorApi`,
  `AnalyticsCore` (los eventos comunes: entradas y altas, bienvenida, invitado,
  ayudas y pistas, avisos de versión, widget, libro de comidas),
  `AvisoActualizacion` (aviso de versión nueva
  con el modo flexible de Play; ver `docs/funcionamiento/aviso-actualizacion.md`),
  `CelebracionService`, `SonidoService`,
  `IdiomaService`, `ZonaService`, `OrigenInstalacionService` (install referrer
  de Play, enviado una vez por dispositivo tras el primer login),
  `ComoNosConociste` («¿Cómo nos conociste?», D-132: la app llama a
  `preguntarDesdeElSegundoDia(context)`, que nunca la enseña el primer día
  (D-157), o a `preguntarSiToca(context)` si ya lleva su cuenta; sale una vez
  por móvil y app, un toque o «Saltar», y la respuesta va suelta a
  `POST /api/como-nos-conociste`, sin el usuario; si no llega, se reintenta
  al entrar, junto al origen),
  `ValoracionPlay` (la valoración de Play, D-132: `pedirSiToca()` abre la
  tarjeta de Google tal cual una sola vez por móvil y app y devuelve si la
  pidió, para que la app apunte su evento; cuándo llamarla lo decide cada
  app) y
  `RecorridoService` (si el recorrido guiado
  ya se hizo; sólo un sí o un no) y `NotificacionesService` (el permiso de
  notificaciones y el registro del aviso en el backend: el login solo
  registra si el permiso ya está dado; la app lo pide en contexto. El
  registro es idempotente por usuario y token, escucha las renovaciones del
  token y la app lo llama al arrancar con sesión y al volver a primer plano;
  al cerrar sesión, `logout()` quita el token de esta app en el backend, con
  tope de 3 s y sin bloquear la salida),
  `VersionMinimaService` (la versión mínima por app, `GET
  /api/version/{appId}`: la app pregunta en su splash con
  `hayQueActualizarAlArrancar()`, que no espera a la red si la última mínima
  guardada ya deja pasar, y, si toca, `bloquear()` abre
  `ActualizacionObligatoriaScreen`; `vigilarAlVolver()`, llamado en `main()`,
  comprueba al volver a primer plano, pero no en la primera llegada de un
  arranque en frío, desde 0.55.0. Nunca bloquea por un fallo de red),
  `ArtePrendasService` (el manifiesto y las imágenes del arte de las prendas,
  descargados y guardados en disco; ver `docs/funcionamiento/arte-prendas.md`)
  y el manifiesto compartido (`manifiesto_compartido.dart`:
  `manifiestoArteNotifier`, `asegurarManifiesto` y `recargarManifiesto`, uno
  para la nieve y las prendas),
  y la sesión de concentración con bloqueo suave: `SesionConcentracion` (la
  máquina de estados pura) y `MotorSesion` (ciclo de vida, persistencia y
  avisos; ver `sesion-concentracion.md`),
  y `WidgetNori` (deja con `home_widget` los datos que lee el widget nativo de
  Nori; no hace nada hasta que la app llama a `iniciar`; ver
  `docs/funcionamiento/widget-nori.md`).
- `orientacion.dart` (en la raíz de `lib/`, T-269): `fijarOrientacionVertical()`, la app solo en vertical; la app la espera en `main()` antes de `runApp`. Sale de Habits.
- `theme/` — `AppTheme` y tokens, `IdentidadPaleta` y `catalogoIdentidades`,
  `Equipamiento`, `assetMascota` y `animoDeMascota` (el ánimo sale de
  `animo` y, si no viene, de `estado`), `refrescoMascotaNotifier`,
  `faseMascotaNotifier` (la fase elegida de la mascota, nunca `faseReal`:
  la llenan `MiniMascota` y `MascotaScreen` al leerla bien y al elegir otra,
  la escucha `AvatarUsuario` y `ApiServiceCore` la vacía al cerrar sesión),
  `nombreMascotaNotifier` (el nombre que el usuario le ha puesto, `null` si no
  tiene —vacío o en blanco cuenta como `null`— o aún no se sabe: lo llena
  `ApiServiceCore.getMascota` con cada lectura correcta y
  `actualizarNombreMascota` al cambiarlo, y lo vacía al cerrar sesión; la app
  lo lee para rotular la pestaña de Nori sin pedir la mascota otra vez) y
  `nombreMascotaMax` (12, el tope del campo del nombre),
  `tonoError`, `progreso_dia.dart` (cuántos hay, cuántos hechos y cuánto se
  lleva del día con lo hecho a medias, sin decir cuáles: de ahí dibuja el
  fondo), `prendas.dart` (los sitios de las prendas de Nori y lo que lleva
  puesto, ver `prendas-de-nori.md`).
- `models/` — `usuario.dart`, `manifiesto_arte.dart` y `precio_tienda.dart`
  (`precioEnTienda`: el precio de hoy de un producto según sus `ofertas`, y
  `esPrenda`) y `estado_objeto.dart` (`EstadoObjeto`: el estado de un objeto,
  con su texto y su color; ver `objetos.md`).
- Logros (T-123): `models/logros_progreso.dart` (series, medallas y progreso),
  `services/fuente_logros.dart` (`FuenteLogros`: de dónde saca la pantalla sus
  datos, con respaldo para el backend viejo) y `theme/medallas.dart`
  (`ColoresMedalla`, colores fijos); ver `docs/funcionamiento/logros.md`.
- `widgets/` — 85 ficheros: 74 en `lib/widgets/` y 11 en
  `lib/widgets/objeto/`. Lo que no está en estas categorías, en «Lo demás»:
  - versión recomendada (1): `TarjetaVersionRecomendada` (Nori, título, texto
    y «Actualizar» / «Ahora no», sobre `SuperficieIdentidad`; la enseña
    `AvisoActualizacion` en un diálogo, T-061b);
  - saldo (1): `PastillaSaldo` y `ColoresPastillaSaldo`
    (`widgets/objeto/pastilla_saldo.dart`, T-127): icono de monedas y cifra
    en una pastilla con la forma de la identidad; colores de la identidad,
    o, con `enCuarto: true`, solo icono y cifra en la tinta del cuarto; ver `objetos.md`;
  - pestañas (2): `PestanasBotones` (`widgets/objeto/pestanas_botones.dart`,
    T-246), los cuatro botones con icono de la Tienda; claves
    `tienda_pestana_<id>` y `tienda_punto_<id>`. Y `PestanasObjeto` y
    `PestanaObjeto` (`widgets/objeto/pestanas_objeto.dart`, T-146): de
    `PestanasObjeto` no tira nadie hoy (las hojas del cuarto pintan sus
    pestañas en `HojaNori`);
  - botón de compra (1): `BotonPrecio` (`widgets/objeto/boton_precio.dart`,
    T-128): solo el precio (monedas y cifra, «Gratis» o «Te faltan N»
    apagado), con `primary` y `tinta` de la identidad; ver `objetos.md`;
  - tarjeta de objeto (1): `TarjetaObjeto.compacta`
    (`widgets/objeto/tarjeta_objeto.dart`, T-129): la tarjeta de la rejilla y la
    franja de la Tienda; «Probando» lleva el filo discontinuo; ver `objetos.md`;
  - piezas de la Tienda (3, en `widgets/objeto/`): `CabeceraColeccion`,
    `TituloPlegable` e `InsigniaTienda`; ver `tienda-escaparate.md`;
  - dibujo de objeto (1): `DibujoObjeto` (`widgets/objeto/dibujo_objeto.dart`,
    T-129): una sola forma de dibujar «Nada», una pieza de la casa, una
    comida, una prenda o el icono de su categoría; ver `objetos.md`;
  - lo ganado (1): `LineaGanado` (`widgets/objeto/linea_ganado.dart`, D-126 y
    D-127, 0.72.0; venía de Focus): «+25», `IconoMoneda` y «· +5 XP», sin la
    palabra «monedas»; con 0 monedas, solo «+5 XP»; con los dos a 0, nada.
    TalkBack lee la frase entera (`ganadoPremio` o `monedasGanadas`). La usan
    Focus (historial y resultado) y Habits (detalle del hábito);
  - figura del día (1): `FiguraDelDia`, la figura de la identidad equipada
    quieta y en su estado final (constelación encendida, ramo atado o letrero
    encendido), a un `tamano` dado, sin animación ni red. Es lo que pinta la
    postal del cierre (T-043, en la app);
  - postal de Nori (1): `TarjetaNori` y `DatosNori`
    (`widgets/tarjeta_nori.dart`): la postal de 360 × 450 para compartir a
    Nori, con Nori siempre contento; la marca llega por parámetro o por
    `TextosApp`. `DatosNori` (fase, nombre, nivel) es lo que recibe
    `MascotaScreen.alCompartir` (T-063a). Ver `tarjeta-nori.md`;
  - tarjeta de novedad (1): `TarjetaNovedad` y `TarjetaNovedad.enCuarto`
    (`widgets/tarjeta_novedad.dart`), el diálogo único de «mira lo nuevo»
    (T-181). Ver `sistema-de-diseno.md`;
  - barra de progreso (1): `BarraProgreso` y `BarraProgreso.cuarto`
    (`widgets/barra_progreso.dart`), la única barra con valor (T-182b). Ver
    `sistema-de-diseno.md`;
  - fila de cuenta (1): `FilaCuenta` (`widgets/fila_cuenta.dart`, T-185a), la
    fila de lista común (icono, etiqueta y valor con flecha, o un interruptor,
    con `ayuda` opcional); la usa `SelectorPreferencias`;
  - datos de la casa (1): `theme/casa_nori.dart` (`casillasCasa`,
    `nombreCasilla`, `casaEquipadaNotifier`, `aplicarCasaEquipada`); ver
    `casa-nori.md`;
  - error y vacío comunes (T-180a, exportados): `EstadoError`
    (`widgets/estado_error.dart`) y `EstadoVacio` (`widgets/estado_vacio.dart`);
    los usan Tienda, Apariencia, Recetario y Elección de identidad (ver
    `sistema-de-diseno.md`);
  - esqueleto y error del cuarto (T-179, `widgets/esqueleto_cuarto.dart`, sin
    exportar): `EsqueletoCuarto` y `ErrorCuarto`, de `MascotaScreen` en modo
    zona (ver `cuarto-nori.md`);
  - cuarto de Nori (1): `CuartoNori` (`widgets/cuarto_nori.dart`), con
    `CasillasCuarto` (`models/cuarto_nori.dart`, lee
    `assets/cuarto/casillas_nori_v1.json`), `GeometriaCuarto`,
    `cuartoEquipadoNotifier` (`theme/cuarto_nori_estado.dart`) y
    `DepuracionCuarto`. Lo monta `MascotaScreen` en modo zona (T-111c; ver
    `cuarto-nori.md`);
  - el cuarto en pequeño (1): `CuartoEnPequeno` (`widgets/cuarto_en_pequeno.dart`,
    T-132b), para la ficha de la Tienda (D-98); el mismo fichero tiene
    `piezasDelCuarto`, `formasDelCuarto`, `rutaCristalDelCuarto` y
    `cajaCristalDelCuarto`, que comparte con `MascotaScreen`. Ver «El cuarto
    en pequeño» en `cuarto-nori.md`;
  - el exterior del cuarto (T-111b): `EstadoExterior`, `solDelDia` y
    `estadoExterior` (`theme/exterior_cuarto.dart`, puras) y `RelojExterior`
    (`services/reloj_exterior.dart`); ver «El exterior y la luz» en
    `cuarto-nori.md`;
  - escena de mascota (9): `MascotaAnimadaViva` (con `vestida`, la pinta
    `NoriVestida` dentro de la misma animación; con `reaccion`, un
    `Listenable` cuyo aviso lanza el gesto del toque sin ser un toque: la
    pantalla de la Mascota lo avisa al comer con XP, T-051), `MiniMascota` (vestida),
    `NoriVestida` (Nori con lo que lleva puesto, por capas sobre la canónica;
    sin prendas, el dibujo de siempre; ver `nori-canonica.md`),
    `ImagenMascota` (Nori descodificada a su tamaño en pantalla: todo lo que
    pinte un PNG de Nori pasa por ella; también `AvatarUsuario`, en
    `widgets/avatar_usuario.dart`, que pinta tu Nori vestida,
    con la fase de `faseMascotaNotifier` —sin ella, la cría— y siempre
    feliz: sale arriba de Mi cuenta, T-032), halo, terrario (con `nieve`: manto
    quieto y copos, que la pantalla de Nori pone entre las fechas del
    manifiesto del arte), `AnilloIdentidad` (el aro de XP, que también usa el resumen del
    día; `AnilloIdentidad.grosorTrazo` da el grosor de su trazo, T-279), `BurbujaContexto` y `CelebracionNivel`;
  - pantallas de entrada (3): `NoriMarca` (con `vestida: true`, solo en el
    login, lleva la prenda de la temporada según el apartado `login` del
    manifiesto del arte, `ManifiestoArte.prendasLogin`; nunca lo equipado de
    nadie; el splash no se viste), `WordmarkIdentidad` y `LogoGoogle`;
  - superficies (2): `SuperficieIdentidad` y `CampoIdentidad`;
  - opción elegible (1): `OpcionElegible` (`widgets/opcion_elegible.dart`,
    T-227a): la fila que se toca para elegir (destino, sonido, técnica).
    Elegida = relleno `primary` a `AppOpacidad.seleccion` + filo `primaryTrazo`
    + título `successText` (en Dulce, filo a lápiz más grueso y sin rayas, F6); no elegida =
    `SuperficieIdentidad(elegible: true)`. Estado a la derecha: `fin`. Con `centrada: true`, título y subtítulo centrados en columna, sin `inicio` ni `fin` (el chip de técnica de Focus, T-269);
  - apartado desplegable (1): `ApartadoDesplegable` (`widgets/apartado_desplegable.dart`, T-269): el apartado de «Cómo funciona» de Habits hecho pieza común. `SuperficieIdentidad`, título y chevrón Lucide en `points`; abre con `AnimatedSize` (sin él con «reducir movimiento»); cabecera de 48 dp como mínimo, botón con `expanded` para TalkBack. No guarda estado: la pantalla lleva `abierto` y decide si uno a la vez. Ver `sistema-de-diseno.md`;
  - menú (2): `PanelMenuNorday` y `EntradaMenuNorday`
    (`widgets/panel_menu_norday.dart`, T-226a; el aspecto del Menú de Habits
    desde T-264): el Menú de las apps, a la derecha y encima de la barra, tan
    ancho como su entrada más larga, con la superficie de la identidad. La app
    pasa las entradas por grupos (`icono`, `texto`, `alPulsar`, `destacada`);
    entre grupo y grupo, un filo en el color de las monedas. Se abre con
    `PanelMenuNorday.mostrar(context, grupos:, alturaBarra:)`. Entradas
    ≥ 44 dp, iconos en `points` (la destacada, en `primaryTrazo`). Y
    `confirmarCerrarSesion` (`widgets/confirmar_cerrar_sesion.dart`), el
    diálogo de cerrar sesión que usa el Perfil;
  - lenguaje a lápiz (1): `lapiz.dart`, con el trazo, las rayas y
    `BordeLapiz`, que es el lenguaje de Dulce. `BordeLapiz` admite relleno a
    rayas, solo donde se pinta detrás del contenido. En Dulce, botones,
    diálogos, tarjetas, hojas y campos van a lápiz (la forma llega a
    `AppTheme.deTema` por `FuentesIdentidad.forma`). El trazo lleva presión y
    grano, y el sombreado (`pintarSombreado`) una intensidad por punto. Lo que
    se repite se graba una vez en una caché (`pintarConCache`): imágenes a
    la densidad de la pantalla, con su desborde y como mucho 12 millones de
    píxeles. El anillo de Nori, en Dulce, también va a lápiz. Las burbujas
    del fondo y las del ritmo (`IndicadorNivel`) también van a lápiz.
  - papel (1): `grano_papel.dart`, el grano de Dulce, encima de toda la
    pantalla. No recibe toques ni semántica; la app lo monta en Dulce;
  - fondos y cierre del día (12): `FondoIdentidad` y `CapaProgresoIdentidad`
    (las únicas puertas al fondo y a la capa de la constelación;
    `FondoIdentidad` pinta `t.bg` opaco debajo de los adornos, T-219), los tres
    dibujos —cielo estelar (vivo desde H38: parpadeo y estrella fugaz en un
    solo `AnimationController`, quieto con «reducir movimiento»; ajustes en
    las constantes de arriba de `fondo_estelar.dart`), ciudad y burbujas, los
    tres a `atenuacionFondoHabitacion` = 0,8 en las pantallas de nivel 2—, el catálogo de
    constelaciones, su capa, el cierre del día, el ramo de Dulce
    (`RamoDulce`, con `boceto` a grafito, y `nombreRamo`) y el letrero de
    Neotokyo+ (`letreros.dart` con sus datos generados en
    `letreros_datos.dart`; D-35). **El letrero y el ramo del día tienen su
    sitio en la lista de Hoy** (D-41, 20-nov-2026): `LetreroDelDia` y
    `RamoDelDia`, que monta la app y que crecen ahí con cada hábito hecho.
    Antes el letrero iba en una capa por encima de la pantalla y se formaba
    detrás de los hábitos;
  - guía (2): `AyudaCampo` (el interrogante junto a un campo) y `CoachMark`
    (el foco del recorrido guiado). `AyudaCampo` acepta un `id` opcional
    (minúsculas y guiones bajos: `tienda`): con él, abrir la
    nota —no cerrarla— registra el evento `ayuda_abierta` (parámetro `ayuda`)
    por `AnalyticsCore.ayudaAbierta`; sin él no registra nada. Seam de test:
    `AnalyticsCore.enviarEvento`. Con `alSaberMas` (`VoidCallback?`) la nota
    lleva debajo «Saber más →», que la cierra y llama al callback. Cerca de
    ellos, `services/escribir_a_norday.dart` (`escribirANorday`) y la pista de
    la tienda (ver `ayudas-y-pistas.md`);
  - sesión (1): `AroCuentaAtras`, la cuenta atrás `mm:ss` dentro del
    `AnilloIdentidad`, que se vacía con el tiempo; con `AroCuentaAtras.haciaArriba`, el del cronómetro: cuenta hacia arriba, una vuelta por hora y un punto en el minuto 10 (T-279, ver `sesion-concentracion.md`);
  - genéricos (10): anillo de progreso, `+X` flotante, check, skeleton,
    splash, hoja de valoración, selector de idioma y zona,
    `EstrellaValoracion` (la estrella de la valoración: a lápiz en Dulce),
    `BurbujaFlotante` (arrastre que gana al pager; se queda donde se suelta,
    sin imán a los lados; `MiniMascota` la usa con toda la altura del área
    y una franja derecha de 86, que sale de la lista de Hoy: 16 + 16 de
    relleno y 56 de caja del check, más 12 de margen y 10 de hueco; guarda su
    posición una sola vez en el formato nuevo con
    `MiniMascota.claveFormatoNuevo`) e
    `IndicadorNivel` (un nivel de 1 a 5 con el dibujo de la identidad:
    estrellas en Profundidad, ventanas en Neotokyo+ y burbujas a lápiz en
    Dulce);
  - tienda y vestidor (2): la vista previa de una identidad y
    `VestidorNori` (ver `prendas-de-nori.md`).
- `screens/` — 12 pantallas: bienvenida, login, recuperación, elección de
  identidad (onboarding), «¿Cómo nos conociste?», tienda, mascota, logros,
  apariencia, perfil, actualización obligatoria
  (`ActualizacionObligatoriaScreen`) y el recetario de Nori
  (`RecetarioScreen`, ver `recetario.md`).
- `l10n/` — `NordayCoreLocalizations`, `CatalogosCore` (con `CatalogosCore.categoria`: los nombres de las 10 categorías de serie de Norday, `CAT_SALUD` … `CAT_SUENO`, los mismos que en Habits; T-280), `MensajesError`
  (errores de red al idioma activo), `MensajesMascota` (fase, estado y
  frase de la mascota), `frases_comida.dart` (la frase y el recuerdo de cada
  comida; `recetario.md`) y `TextosApp` (los textos que dependen de qué app es;
  ver los puntos de extensión).
- `assets/` — animations (`confetti.json`, sin uso desde que
  `CelebracionService` dejó Lottie), sounds, cuarto (`cuarto-nori.md`), tienda
  (`tienda-escaparate.md`), logros (las cuatro medallas) y mascota.
  `assets/mascota/canonica/` es Nori separada en cuerpo y brote, con su
  geometría y la máscara de la pantalla negra (Nori vestida, N-1): un
  contrato para el arte de las prendas,
  en `docs/funcionamiento/nori-canonica.md`. Desde N-9 se declaran en el
  `pubspec.yaml`, uno a uno, sus 36 cuerpos y brotes (no las máscaras ni
  `geometria.json`, que son de las herramientas).
- `tool/nori_canonica/` — scripts de Python: `separar_brote.py` (genera esa
  carpeta), `hoja_revision.py` (la hoja con la que se revisa el arte de Nori
  y de sus prendas, N-2) y `sacar_prenda.py` (saca la prenda de una imagen de
  IA y la deja en el lienzo de Nori, M-8) y `publicar_arte.py` (pasa las
  prendas, los objetos de la casa y las comidas ya revisados a WebP con el alfa
  sin pérdida y la huella de los píxeles en el nombre, y escribe el
  manifiesto; `arte-prendas.md`), con sus tests
  (`py -m unittest discover -s tool/nori_canonica -p "test_*.py"`).
- `tool/letreros_neotokyo/` — `letreros.py` (los 8 letreros de Neotokyo+ en
  PNG, para revisarlos; necesita Pillow y numpy) y `generar_dart.py`, que
  escribe `lib/widgets/letreros_datos.dart` (y lo formatea con `dart`). Un
  letrero se cambia ahí y se vuelve a generar, nunca a mano en el `.dart`.

**En la app (disparadores):** `ApiServiceHabitos`, `AnalyticsHabitos`,
`Habito`, `HomeShell`, dashboard, hábitos, detalle de hábito, alta/edición de
hábito, `Catalogos` (los logros de hábito y la pausa), y `assets/branding/`.

## Lo demás

Una línea por pieza; el detalle, en el documento que se cita.

**Pantallas (`screens/`)**
- `BienvenidaScreen`: la primera pantalla sin sesión, Nori y tres salidas (Google, correo, sin cuenta; D-99). `cuenta-invitado.md`.
- `LoginScreen` y `RecuperacionScreen`: el login con correo o Google y la recuperación de contraseña; tras entrar, `destinoTrasLogin` (`puntos-de-extension.md`).
- `EleccionIdentidadScreen`: la identidad gratis del alta (carrusel).
- `ComoNosConocisteScreen`: «¿Cómo me has encontrado?», Nori, las nueve opciones (`OpcionElegible`) y «Saltar»; devuelve el código y no manda nada (lo hace `ComoNosConociste`).
- `AparienciaScreen`: cambiar de identidad entre las que tienes; quien no tiene ninguna, elige ahí la primera (0.76.0). Sustituyó a la antigua Colección, retirada en T-262.
- `TiendaScreen`: el escaparate de cuatro pestañas, la ficha con el cuarto en pequeño y «Ponérmelo ahora». `tienda-escaparate.md`.
- `LogrosScreen`: las series con medalla, «Esta semana» y «Este mes»; con `irA`, se abre en un logro. `logros.md`.
- `PerfilScreen`: «Mi cuenta» (preferencias, idioma, zona, cerrar sesión —con `alCerrarSesion`— y borrar cuenta). Al final, discreto y también para el invitado, el enlace «Política de privacidad» (0.73.0; Play lo pide dentro de la app): `services/politica_privacidad.dart` abre `urlPoliticaPrivacidad` (`https://api.norday.app/privacidad.html`, la misma que en Play Console: no se cambia aquí sin cambiarla antes allí) en el navegador; seam de test, `abrirEnlacePrivacidad`.
- `MascotaScreen`: el cuarto de Nori (modo zona) con sus hojas; la entrada espera a piezas y prendas descomprimidas a su ancho. `cuarto-nori.md`.
- `RecetarioScreen`: el libro de comidas de Nori. `recetario.md`.

**El cuarto y Nori (`widgets/`, `models/`, `theme/`)**
- `ObjetoCasa` (una pieza del cuarto; `anchoDescodificado`), `decorar_casa.dart` (las tarjetas de una casilla de Decorar), `sombras_cuarto.dart` (las sombras de contacto y de patas), `PaletaCuarto` / `EnElCuarto` (los colores fijos del cuarto). `cuarto-nori.md`, `casa-nori.md`, `objetos.md`.
- `forma_pieza.dart`: `FormaPieza`, `cajaNori` y `formaNori` (la silueta y la base de cada pieza y de Nori en su casilla).
- `precarga_cuarto.dart`: `precargarCuarto` (resuelve ficheros, no descomprime) y `rutasDePrendasPuestas`.
- `capas_nori.dart`: qué prendas se pintan sobre Nori según fase y estado (lo comparten `NoriVestida`, la precarga y el widget).
- `comidas.dart`, `DibujoComida`, `ParticulasComida`, `estado_comida.dart` (hipo y mimoso): la comida. `recetario.md`.
- `HaloIdentidad`, `TerrarioIdentidad`, `mascota_refresh.dart`: la mascota fuera del cuarto (pantalla de hoy y modo antiguo).
- `NovedadesNori`: lo «nuevo» de las hojas de Nori, por usuario.

**La tienda, los logros y la marca**
- `escaparate_tienda.dart` (las cuatro pestañas y la franja), `preview_identidad_tienda.dart` (`ChipIdentidad`, la vista previa de una identidad en la ficha).
- `MedallaLogro` (el PNG de cada metal) y `AnimacionPuntos` («+X» flotando).
- `SplashGenerico` (el arranque con Nori), `BotonGoogle` (el único botón de Google, blanco), `TituloConFirma` (los títulos con la marca de la identidad).

**El día y las identidades**
- `CheckCircular` (el gesto de marcar), `check_vivo.dart` (la vuelta de la figura al marcar), `cierre_del_dia.dart` (el cierre al completar el día), `capa_constelacion.dart` (la constelación de Profundidad, por encima del contenido), `AnilloProgreso`.
- Los fondos de cada identidad: `fondo_ciudad.dart` (Neotokyo+) y `fondo_burbujas.dart` (Dulce); el de Profundidad, en `fondo_estelar.dart`.
- `ValoracionSheet`: el diálogo genérico de valoración tras una acción.

**El widget de Nori**
- `HojaWidgetNori`: la hoja que lo ofrece; con `receptoresPorTamano`, la lista de tamaños (en Habits, Pequeño y Mediano mientras el 4×2 está apagado). `widget-nori.md`.
- `cuarto_widget_nori.dart` y `retrato_widget_nori.dart`: el cuarto y Nori compuestos en PNG para el widget nativo.

**El invitado y la tarjeta**
- `sesion_invitado.dart` (entrar sin cuenta, juntar con la cuenta, preferencias tras entrar) y `GuardaANori` (la hoja «Guarda a Nori»). `cuenta-invitado.md`.
- `preparacion_tarjeta_nori.dart`: deja lista la postal de «Compartir mi Nori» antes de capturarla. `tarjeta-nori.md`.

`colores_app.dart`: el color de cada app en las etiquetas de origen de Logros (`logros.md`).
