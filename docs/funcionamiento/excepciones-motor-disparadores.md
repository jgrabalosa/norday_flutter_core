# Excepciones conocidas a «Motor vs Disparadores»

Movido del `CLAUDE.md`. La regla (ningún widget ni servicio del core conoce
conceptos de dominio) sigue en el `CLAUDE.md`; aquí, lo que hoy se la salta.

**Excepciones conocidas**, que se saltan la regla y están pendientes de
limpiar (comprobadas contra el código el 23-dic-2026, v0.75.0):

- **Los textos de los logros de Habits y de Focus viven en el core** (T-088,
  30-nov-2026; decisión de Quim del 24-nov). Así cada app nombra también los
  logros de la otra, en la pantalla de Logros y en las celebraciones. Son
  `logroHabitos*` / `logroDescHabitos*` (42 códigos) y `logroEnfoque*` /
  `logroDescEnfoque*` (21 códigos), en es, en y pt, copiados de los `app_*.arb`
  de cada app. Habits sigue con su `registrarLogrosDeDominio` (Focus, no), pero
  lo del core manda. La excepción es `ENFOQUE_TOPE`: su descripción dice «monedas»
  (`coins`, `moedas`). Los códigos y sus mapas están en `catalogos_core.dart`.

- **Los nombres de las series de logros** de las tres apps
  (`logrosSerie…`, con las de Conocimiento, `logrosSerieCono…`, y su categoría,
  `logroCatMemoria`, desde la 0.74.0). Una serie nueva puede traer el nombre
  del servidor (`logros.md`, «Qué series conoce»).

- La vista previa de la tienda (`preview_identidad_tienda.dart`) pinta
  una pantalla «Hoy» de mentira con dos tarjetas de hábito, con textos del
  core: `plantillaBeberAgua` y `tiendaPreviewHabito2`. La ve cualquier app que
  abra la tienda o la elección de identidad, también Focus. Las pestañas de
  abajo ya no: las pone la app con `TextosApp.pestanas` y, sin registrar, salen
  las de Habits (Hoy, Nori, Hábitos y Menú). Limpiar el resto es rediseñar la
  maqueta, no cambiar textos.
- `logroDescPrimerosPasos` («Completa tu primer hábito») es la descripción
  de un logro genérico del core, y `CatalogosCore` da prioridad a la del core
  sobre la que registre la app.
- `prodDescEscudoRacha` habla de hábitos, pero el producto está retirado
  (24-ago-2026) y el backend no lo manda.

Ya no son excepciones: `ApiServiceCore.appId` vale `''` por defecto (sin
app, no se manda `X-Norday-App`; cada app lo fija antes de `runApp`), y
`constelacionPara`/`nombreConstelacion` reciben un `total` neutro. Nombre,
lema del login, actualización obligatoria y borrado de cuenta salen de
`TextosApp` desde v0.55.0.
