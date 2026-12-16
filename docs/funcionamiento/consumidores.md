# Consumidores del core

Movido del `CLAUDE.md` (cabecera). En el `CLAUDE.md` queda un resumen. **Al día
el 16-dic-2026.**

- `habitos_app_mobile` (Norday Habits) — por tag (`ref: vX.Y.Z`):
  - **`main`: `v0.65.0`**: la 2.0.0 (13), publicada en Play el 15-dic-2026.
    Antes, `v0.63.0` en `main` y `v0.62.0` en la 1.4.0+12 de Play.
  - **Una versión siguiente** se prueba con una rama `wip-prueba-<fecha>` de
    este repo (Habits la fija por commit en la suya; nunca se mergea) y sale con
    el tag que sube Quim (`docs/procedimientos/publicar-version.md`).
- `enfoque_app_mobile` (Norday Focus) — **`main`: `v0.62.0`**. **La cadena de
  Focus (`wip-focus-066`, enfoque#37), por tag `v0.66.0`** (16-dic-2026): la
  0.66.0 es la 0.65.0 de la 2.0 más las cadenas del core que pedía Focus
  (T-214 a T-231, la oleada 2 y `X-Norday-App`). Entra en `main` de Focus
  cuando Quim la apruebe, tras su APK de prueba.
- Habits puede seguir en `v0.65.0`: la 0.66.0 no quita nada que use (comprobado el
  16-dic: Habits `main` pasa entero contra ella). Subirla es otro paso, con su
  versión de Habits.
- `conocimiento_app_mobile` (Norday Conocimiento) — fijado al commit
  `a873d8f`, del 12-ago-2026, anterior a `v0.1.0`. No recibe nada de lo que
  se ha hecho aquí desde entonces. Lo lleva su propio proyecto.

**Antes de cambiar una firma pública**, buscar quién la usa en las tres apps
(`CLAUDE.md`, «Compilar y probar»).
