# Consumidores del core

Movido del `CLAUDE.md` (cabecera). En el `CLAUDE.md` queda un resumen. **Al día
el 12-dic-2026.**

- `habitos_app_mobile` (Norday Habits) — por tag (`ref: vX.Y.Z`):
  - **`main`: `v0.63.0`** (la 1.4.0+12 de Play salió con este core).
  - **La 2.0** se prueba con la rama `wip-prueba-4dic` de este repo (Habits la
    fija por commit en su propia `wip-prueba-4dic`; nunca se mergea) y sale con
    **`v0.65.0`** (`version:` del `pubspec.yaml` y `versionCore`), con el tag que
    sube Quim (`docs/procedimientos/publicar-version.md`).
- `enfoque_app_mobile` (Norday Focus) — **`main`: `v0.62.0`**. Su rama de prueba
  (`wip-prueba-focus`) fija un commit de la cadena del core de Focus
  (`wip-prueba-4dic` → T-214 → … → T-231), que se une después de la 2.0 de
  Habits. Hasta subir de core, no ve lo que el backend da a partir de una versión
  mínima mayor (las prendas, la casa, las comidas nuevas).
- `conocimiento_app_mobile` (Norday Conocimiento) — fijado al commit
  `a873d8f`, del 12-ago-2026, anterior a `v0.1.0`. No recibe nada de lo que
  se ha hecho aquí desde entonces. Lo lleva su propio proyecto.

**Antes de cambiar una firma pública**, buscar quién la usa en las tres apps
(`CLAUDE.md`, «Compilar y probar»).
