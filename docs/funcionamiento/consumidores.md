# Consumidores del core

En el `CLAUDE.md` queda una línea por app. **Al día el 29-dic-2026**
(comprobado en el `pubspec.yaml` de cada app, en la rama que se cita). La
**0.77.0** sale para la 1.0.1 de Focus, que va a la prueba cerrada; Habits y
Conocimiento pasan a ella en su próxima versión. La 0.76.0 no la llegó a
publicar ninguna.

- `habitos_app_mobile` (Norday Habits) — por tag (`ref: vX.Y.Z`):
  - **`main`: `v0.73.0`**: la 2.1.0 (14), publicada en Play el 20-dic-2026.
    La app queda en pausa (su `docs/CIERRE.md`).
  - **Una versión siguiente** se prueba con una rama `wip-prueba-<fecha>` de
    este repo (Habits la fija por commit en la suya; nunca se mergea) y sale con
    el tag que sube Quim (`docs/procedimientos/publicar-version.md`).
- `enfoque_app_mobile` (Norday Focus) — por tag:
  - **`main`: `v0.73.0`**: la 1.0.0 (1), preparada para la prueba cerrada de
    Play, sin publicar.
  - **`wip-focus-101`: `v0.75.0`**: la 1.0.1, en pruebas en el móvil
    (su `docs/CIERRE.md`).
- `conocimiento_app_mobile` (Norday Conocimiento) — en construcción, nunca
  publicada:
  - **`wip-conocimiento`: `v0.75.0`**, por tag. Es la app de verdad (su
    `docs/ESTADO.md`): usa la bienvenida, el invitado, Nori, la tienda, los
    logros, `LineaGanado` y «¿Cómo nos conociste?». **Se la cuenta como a las
    otras dos** al cambiar una firma pública.
  - **`main`**: la app de antes, fijada al commit `a873d8f` (12-ago-2026),
    anterior a `v0.1.0`, hasta que se mergee la rama.

**Antes de cambiar una firma pública**, buscar quién la usa en las tres apps
(`CLAUDE.md`, «Compilar y probar»).
