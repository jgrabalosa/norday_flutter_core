# Consumidores del core

En el `CLAUDE.md` queda una línea por app. **Al día el 21-dic-2026**
(comprobado en el `pubspec.yaml` y el `pubspec.lock` de `main` de cada app).

- `habitos_app_mobile` (Norday Habits) — por tag (`ref: vX.Y.Z`):
  - **`main`: `v0.73.0`**: la 2.1.0 (14), publicada en Play el 20-dic-2026.
    La app queda en pausa (su `docs/CIERRE.md`).
  - **Una versión siguiente** se prueba con una rama `wip-prueba-<fecha>` de
    este repo (Habits la fija por commit en la suya; nunca se mergea) y sale con
    el tag que sube Quim (`docs/procedimientos/publicar-version.md`).
- `enfoque_app_mobile` (Norday Focus) — por tag:
  - **`main`: `v0.73.0`**: la 1.0.0 (1), preparada para la prueba cerrada de
    Play. Ya usa la `LineaGanado` del core (su copia, borrada). La app queda
    en pausa (su `docs/CIERRE.md`).
- `conocimiento_app_mobile` (Norday Conocimiento) — fijado al commit
  `a873d8f`, del 12-ago-2026, anterior a `v0.1.0`. No recibe nada de lo que
  se ha hecho aquí desde entonces. Lo lleva su propio proyecto.

**Antes de cambiar una firma pública**, buscar quién la usa en las tres apps
(`CLAUDE.md`, «Compilar y probar»).
