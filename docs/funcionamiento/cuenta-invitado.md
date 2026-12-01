# Cuenta de invitado

Las apps dejan probar sin registrarse. El backend crea una **cuenta de
invitado**: un usuario normal con `proveedorAuth` `INVITADO`, un correo de
relleno (`…@norday.invalid`) y sin contraseña conocida. Esta capa vive en
`ApiServiceCore` y `AnalyticsCore`; las pantallas son de otras tarjetas.

## Qué guarda el móvil y dónde

En `_almacenSeguro` (cifrado), junto al token:

- `invitado_secreto`: 43 caracteres base64url (32 bytes de `Random.secure()`).
- `invitado_usuario_id`: el id de la cuenta.

**No son parte de la sesión**: `_limpiarSesionLocal` no los borra, para que una
sesión caducada pueda volver a entrar. La sesión (token y `proveedorAuth`
`INVITADO` en `SharedPreferences`) se guarda como en cualquier login.
`ApiServiceCore.esInvitado()` mira ese `proveedorAuth`.

## Cómo se crea

`entrarComoInvitado()`:

1. Si hay secreto e id guardados, `POST /usuarios/invitado/entrar`. Con 200,
   guarda token y usuario.
2. Si no hay nada, o `entrar` da 401: borra lo guardado, genera un secreto,
   **lo guarda antes de llamar** y hace `POST /usuarios/invitado`. Al volver,
   guarda el id y manda `AnalyticsCore.invitadoCreado` (evento
   `invitado_creado` + `setUserId`).
3. Sin red o con un 5xx lanza `ApiException` y no borra lo guardado.

Todo con `timeoutAuth` y sin `Authorization`.

## Cómo se renueva

`renovarSesionInvitado()` llama a `invitado/entrar` y guarda token y usuario
nuevos (`true`). Con 401 olvida al invitado y devuelve `false`; sin red,
`false` sin borrar nada. Nunca lanza.

- `_sesionCaducada` (un 401 con sesión): si es un invitado, intenta renovar; si
  sale bien, ni borra la sesión ni llama a `alCaducarSesion`.
- `descartarSesionCaducada` (arranque): token caducado de un invitado → renueva
  (`false`); 401 → borra como siempre (`true`); sin red → no borra (`false`).
  Con menos de 7 días de vida, renueva sin esperar.

## Cuándo se olvida

Se borran secreto e id en: `logout()` de un invitado, `eliminarUsuario` de un
invitado, al convertirlo, y cuando `invitado/entrar` da 401.

## Cómo se convierte

- `convertirInvitado({nombre, email, contrasena})`:
  `POST /usuarios/{id}/convertir` con la sesión.
- `convertirInvitadoConGoogle()`: el `idToken` sale del mismo método privado que
  usa `loginConGoogle`; `null` si el usuario cancela. `POST
  /usuarios/{id}/convertir-google`.

Con 200: token nuevo, usuario, olvida al invitado y `AnalyticsCore.registro`.
Un 409 o un 400 salen como `ApiException` (`codigoEstado`), sin tocar nada.

## Contrato del backend

- `POST /usuarios/invitado` `{"secreto"}` → 201 con el JSON de `login-google`
  (`token`, `usuarioId`, `nombre`, `username`, `email`, `proveedorAuth`,
  `idioma`, `zonaHoraria`, `esNuevo: true`).
- `POST /usuarios/invitado/entrar` `{"usuarioId", "secreto"}` → 200 igual (sin
  `esNuevo`); 401 si ya no vale. Sin `Authorization`.
- `POST /usuarios/{id}/convertir` (con sesión) `{"nombre"?, "email",
  "contrasena"}` → 200 con sesión y token nuevo; 409 si el correo ya tiene
  cuenta o la cuenta ya no es invitada; 400 si los datos no valen.
- `POST /usuarios/{id}/convertir-google` (con sesión) `{"idToken"}` → igual;
  400 si el token no vale.

Tests: `invitado_entrar_test.dart`, `invitado_caducidad_test.dart`,
`invitado_convertir_test.dart`.
