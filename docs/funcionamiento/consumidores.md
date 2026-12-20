# Consumidores del core

En el `CLAUDE.md` queda una línea por app. **Al día el 20-dic-2026**
(comprobado en el `pubspec.yaml` y el `pubspec.lock` de cada rama).

- `habitos_app_mobile` (Norday Habits) — por tag (`ref: vX.Y.Z`):
  - **`main`: `v0.65.0`**: la 2.0.0 (13), publicada en Play el 15-dic-2026.
  - **La versión que va a salir, en `wip-habits-071`: `v0.72.0`**.
  - **Una versión siguiente** se prueba con una rama `wip-prueba-<fecha>` de
    este repo (Habits la fija por commit en la suya; nunca se mergea) y sale con
    el tag que sube Quim (`docs/procedimientos/publicar-version.md`).
- `enfoque_app_mobile` (Norday Focus) — por tag:
  - **`main`: `v0.62.0`**.
  - **La cadena de Focus (`wip-focus-066`, enfoque#37): `v0.70.0`**, y
    **`wip-focus-071`: `v0.71.0`**. Entran en `main` de Focus cuando Quim las
    apruebe, tras su APK de prueba.
  - **Al subir a `v0.72.0`, Focus tiene que borrar en el mismo cambio su copia
    de `LineaGanado`** (el fichero, su test y sus claves `ganadoMonedas` y
    `ganadoXp`): el detalle está en el `CHANGELOG.md`, 0.72.0, «Aviso para
    Focus».
- `conocimiento_app_mobile` (Norday Conocimiento) — fijado al commit
  `a873d8f`, del 12-ago-2026, anterior a `v0.1.0`. No recibe nada de lo que
  se ha hecho aquí desde entonces. Lo lleva su propio proyecto.

**Antes de cambiar una firma pública**, buscar quién la usa en las tres apps
(`CLAUDE.md`, «Compilar y probar»).
