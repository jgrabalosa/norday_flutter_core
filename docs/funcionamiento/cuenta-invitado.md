# Cuenta de invitado

Las apps dejan probar sin registrarse. El backend crea una **cuenta de
invitado**: un usuario normal con `proveedorAuth` `INVITADO`, un correo de
relleno (`…@norday.invalid`) y sin contraseña conocida. La capa de datos vive en
`ApiServiceCore` y `AnalyticsCore`; las pantallas son `BienvenidaScreen` y la
hoja `GuardaANori`. Qué hace cada app con ellas, en su documentación.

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

- `juntarInvitado({email, contrasena})` y `juntarInvitadoConGoogle()` (`null` si
  cancela): `POST /usuarios/{id}/juntar` y `/juntar-google`, con la sesión del
  invitado. Terminan igual (`_terminarConversion`: guardan la sesión de la
  cuenta y olvidan al invitado). 400 si las credenciales no valen; 409 si la
  cuenta ya no es invitada.

## La hoja Guarda a Nori

`GuardaANori.mostrar(context, origen:, destinoTrasLogin:)`
(`widgets/guarda_a_nori.dart`) abre la hoja inferior con la que el invitado
guarda su cuenta. Empuja a Google (botón relleno, a todo lo ancho); «Prefiero
usar mi correo» despliega nombre (opcional), correo y contraseña en la misma
hoja; «Más tarde» va abajo, apagado. Dónde y cuándo se abre lo decide la app;
`origen` (`primer_dia`, `huevo`, `menu`, `perfil`…) lo pone quien la abre y la
hoja no lo interpreta.

Si la sesión no es de invitado no abre nada, no manda eventos y devuelve
`null`. Si no, devuelve un `ResultadoGuardaANori`:

- `guardada`: Google o correo salieron bien. Sale un `SnackBar` «Nori está a
  salvo en tu cuenta» (del `ScaffoldMessenger` de quien la abrió).
- `masTarde`: «Más tarde», deslizar, tocar fuera o atrás.
- `otraCuenta`: ya no se devuelve (ver el 409).

Google pasa por el seam `GuardaANori.convertirConGoogle` (por defecto
`ApiServiceCore.convertirInvitadoConGoogle`); si devuelve `null` (canceló), la
hoja sigue abierta con `loginCancelado`. Los errores se enseñan dentro de la
hoja con `MensajesError.de`. El correo solo exige que correo y contraseña no
estén vacíos; lo demás lo valida el backend (como en el registro del login).

**Eventos** (`AnalyticsCore`, nunca lanzan): `muro_visto {origen}` al abrirse;
`muro_aceptado {origen, metodo}` (`google` o `correo`) al salir bien;
`muro_mas_tarde {origen}` con `masTarde`.

**Embudo de altas y entradas** (T-107j). Todo evento de entrada o alta fija
también el id de usuario en Firebase (seam `AnalyticsCore.fijarUsuario`; los
eventos, `enviarEvento`). Ningún dato personal va en un evento.

| Evento | Parámetros | Cuándo sale |
|---|---|---|
| `registro_completado` | `metodo` (`correo`/`google`), `desde_invitado` (`si`/`no`) | Alta con correo en el login (`no`); alta con Google en el login (`no`); el invitado guarda su cuenta en «Guarda a Nori» (`si`, con su `metodo`) |
| `login` | `metodo` (`correo`/`google`/`invitado`) | Login con correo; Google con cuenta ya existente; `entrarComoInvitadoEnLaApp` con un invitado ya guardado |
| `invitado_creado` | — | `entrarComoInvitadoEnLaApp` sin invitado guardado |
| `muro_visto` / `muro_aceptado` / `muro_mas_tarde` | ver arriba | La hoja «Guarda a Nori» |

`desde_invitado` es texto porque Firebase no admite booleanos. Al guardar, el
alta (`registro_completado`) sale antes que `muro_aceptado`.

**El correo ya tiene cuenta (409)** (T-214, «juntar al guardar»), por cualquiera
de las dos vías: diálogo «Ese correo ya tiene cuenta» («Entra en ella y lo que
has hecho aquí sin cuenta se pasa a tu cuenta.»). «Usar otro correo» vuelve a la
hoja. «Entrar y traer lo de aquí» (principal) junta al invitado con esa cuenta:
- Si se intentó con correo, el diálogo pide la contraseña de esa cuenta (campo
  con ojo) y llama a `ApiServiceCore.juntarInvitado` (seam
  `GuardaANori.juntarConCorreo`).
- Si fue con Google, no hay campo y llama a `juntarInvitadoConGoogle` (seam
  `GuardaANori.juntarConGoogle`); `null` = canceló, aviso `loginCancelado`.
- Si fue con correo, el diálogo lleva además «¿Creaste esa cuenta con Google?»
  y «Continuar con Google» (T-231): una cuenta hecha con Google no tiene
  contraseña. Junta con `juntarConGoogle` (nunca `juntarConCorreo`), sin pedir
  la contraseña; cancelar o fallar deja el diálogo abierto.
- Bien: la hoja se cierra con `guardada` (mismos eventos que al guardar) y el
  usuario ahora es otro (T-311): `GuardaANori.mostrar` carga el equipamiento y
  las preferencias de la cuenta (`Equipamiento.cargarDeUsuarioSiSePuede` y
  `sincronizarPreferenciasTrasEntrar`; si fallan, se sigue) y la app vuelve a
  empezar desde `destinoTrasLogin(context, false)`, quitando todas las
  pantallas (con `EleccionIdentidadScreen` antes si la cuenta no tiene
  identidad). El aviso «Tu cuenta está guardada» sale igual. Al **convertir**
  (el usuario es el mismo) no se hace nada de esto.
- Contraseña mala (400) o sin red: el error bajo el campo (`MensajesError.de`),
  el diálogo y la hoja siguen abiertos.

`ResultadoGuardaANori.otraCuenta` ya no se devuelve; el valor se conserva para
no romper un `switch` de las apps. Ya no se olvida al invitado ni se abre el
login por este camino.

Test: `guarda_a_nori_test.dart`.

## Arrancar la app sin login (T-107f)

- `ApiServiceCore.hayInvitadoGuardado()`: si este móvil tiene guardados
  secreto e id de un invitado.
- `SesionInvitado.entrarComoInvitadoEnLaApp()` (`services/sesion_invitado.dart`):
  `esNuevo` (no había invitado guardado antes de llamar),
  `entrarComoInvitado()` y después, en el orden de `LoginScreen._login`:
  `NotificacionesService.registrarSiHayPermiso(forzar: true)`,
  `OrigenInstalacionService.enviarSiHaceFalta`, `sincronizarPreferenciasTrasEntrar`
  y `Equipamiento.cargarDeUsuarioSiSePuede`. Devuelve `(usuario, esNuevo, posee)`;
  sin red o con un 5xx lanza la `ApiException` y decide quien llama.
- `sincronizarPreferenciasTrasEntrar(usuarioId)` (mismo fichero) es el antiguo
  `LoginScreen._sincronizarPreferencias`, movido sin cambios.
- **«Ya tengo cuenta»**: `EleccionIdentidadScreen.alTenerCuenta` (opcional). Con
  él sale un `TextButton` apagado bajo «Elegir esta» que lo llama; sin él, la
  pantalla es la de siempre. Qué pasa al pulsarlo lo decide la app.
- **Perfil de un invitado** (`proveedorAuth` `INVITADO`): sin tarjeta de datos ni
  de contraseña; en su lugar la tarjeta «Guarda a Nori» con «Guardar mi cuenta»,
  que abre `GuardaANori.mostrar(origen: 'perfil')`; con `guardada` el Perfil
  recarga y sale como el de cualquier cuenta. La zona de peligro dice «Borrar
  mis datos» y sus diálogos hablan de datos, no de cuenta; hace lo mismo que
  siempre (`eliminarUsuario` y `LoginScreen`).

Tests: `entrar_invitado_app_test.dart`, `eleccion_identidad_tengo_cuenta_test.dart`,
`perfil_invitado_test.dart`.

## La bienvenida (D-99, T-169)

`BienvenidaScreen` (`screens/bienvenida_screen.dart`) es la primera pantalla sin
sesión: Nori y tres salidas, en este orden.

- **Continuar con Google**: `LoginScreen.entrarConGoogle` (el mismo seam que el
  login) y después `completarEntradaConGoogle` (`sesion_invitado.dart`), que
  también usa el login. Cancelado: aviso `loginCancelado`.
- **Entrar con mi correo**: `Navigator.push` de `LoginScreen`; atrás vuelve a la
  bienvenida.
- **Empezar sin cuenta**: `SesionInvitado.entrarComoInvitadoEnLaApp` (seam
  `BienvenidaScreen.entrarComoInvitado`) y `pushReplacement` a
  `destinoTrasInvitado(ctx, esNuevo, posee, usuarioId)`. Con `null`: con
  `posee == false`, `EleccionIdentidadScreen` y luego `destinoTrasLogin`; si no,
  `destinoTrasLogin`. Sin red o con un 5xx: aviso y se puede volver a tocar.
- Mientras algo está en marcha, los tres se desactivan.
- **Pie opcional** (`TextosApp.pieBienvenida`): un texto pequeño (`bodySmall`,
  `textMuted`, centrado) bajo las tres opciones y la nota, dentro del mismo
  desplazamiento. Sin registrar no sale nada. Focus lo usa para «¿Ya usas
  Norday Habits? Entra con la misma cuenta.».
- **Textos del invitado por app**: la hoja Guarda a Nori, el Perfil del invitado
  y «Borrar mis datos» leen `TextosApp.invitadoGuardarDe`, `invitadoPerfilDe` e
  `invitadoBorrarDe`. Sin registrar caen en `guardaTexto`,
  `perfilInvitadoTexto` y `perfilInvitadoBorrarCuerpo` (hablan de hábitos: una
  app sin hábitos pone los suyos).
- Eventos, sin usuario: `bienvenida_vista` (al abrir) y `bienvenida_opcion
  {opcion: google|correo|invitado}` (al tocar).
- Tras eliminar la cuenta, el Perfil lleva aquí.
- **La sesión caducada y «Guarda a Nori → Ya tengo cuenta» siguen yendo al
  login**, no a la bienvenida.

Test: `bienvenida_screen_test.dart`.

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
- `POST /usuarios/{id}/juntar` `{"email", "contrasena"}` y
  `/juntar-google` `{"idToken"}` (con la sesión del invitado) → 200 con la sesión
  de la otra cuenta; 400 si las credenciales no valen; 409 si la cuenta ya no es
  invitada.

Tests: `invitado_entrar_test.dart`, `invitado_caducidad_test.dart`,
`invitado_convertir_test.dart`.

## La contraseña y el correo de una cuenta (24-dic-2026)

- **Cambiar la contraseña** cierra en el backend todas las sesiones de la cuenta, en
  todos los móviles y apps. La respuesta trae una nueva y `cambiarContrasena` la
  guarda: quien la ha cambiado sigue dentro; las demás apps vuelven a pedir entrar. Una
  app con un core anterior a esto también vuelve a pedirlo.
- **Cambiar el correo** (Perfil) pide la contraseña actual. El backend hoy la comprueba
  si llega; la exigirá cuando todas las apps publicadas la manden
  (`norday.cuenta.correo-pide-contrasena`, en su `seguridad-cuenta.md`).

Tests: `cambiar_contrasena_sesion_test.dart` y `perfil_filas_test.dart`.
