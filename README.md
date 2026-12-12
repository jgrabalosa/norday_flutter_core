# norday_flutter_core

Motor compartido del ecosistema Norday: red, sesión, temas y tokens de diseño,
gamificación, mascota, onboarding y preferencias.

Casi nada de lo que hay aquí sabe de un dominio concreto (las excepciones
conocidas, en `CLAUDE.md`) — ni de hábitos, ni de lecciones. Eso lo pone
cada app encima.

## Uso

```yaml
dependencies:
  norday_flutter_core:
    git:
      url: https://github.com/jgrabalosa/norday_flutter_core.git
      ref: vX.Y.Z
```

Siempre por tag, nunca por `main`: cada build de la app tiene que llevar
un core fijo y conocido. `vX.Y.Z` es el tag que toque; los que hay salen
con `git tag`.

```dart
import 'package:norday_flutter_core/norday_flutter_core.dart';
```

Un solo import: el paquete exporta todo por su fichero barril.

## Lo que hay que enchufar desde la app

```dart
// 0. Antes de runApp: qué app es y sus textos en las pantallas del core.
//    appId es la cabecera X-Norday-App ('habitos', 'enfoque'…); sin él no se
//    manda y la versión mínima no se pregunta. Sin TextosApp, el login, la
//    actualización obligatoria y el borrado de cuenta dicen «Norday» y
//    frases neutras.
ApiServiceCore.appId = '<app>';
TextosApp.registrar(
  nombre: (context) => ...,
  lemaLogin: (context) => ...,
  actualizacionObligatoria: (context) => ...,
  eliminarCuenta: (context) => ...,
  // Opcionales: las pestañas de la vista previa de identidades y la línea
  // del widget grande en la hoja del widget.
  // pestanas: [...], widgetGrande: (context) => ...,
);

// 1. El navigator del motor, en vez de uno propio.
MaterialApp(
  navigatorKey: nordayNavigatorKey,
  localizationsDelegates: const [
    AppLocalizations.delegate,          // los textos de la app
    NordayCoreLocalizations.delegate,   // los del motor
    GlobalMaterialLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
  ],
)

// 2. Adónde va el login cuando la sesión ya es buena.
LoginScreen(destinoTrasLogin: (context, mostrarOnboarding) =>
    MiPantallaPrincipal(mostrarOnboarding: mostrarOnboarding))

// 3. Los logros propios, para que LogrosScreen y las celebraciones los
//    traduzcan. Una vez, antes de runApp.
CatalogosCore.registrarLogrosDeDominio(nombres: ..., descripciones: ...);
// Y los productos propios, si los hay (en Norday Habits, la pausa).
CatalogosCore.registrarProductosDeDominio(
    nombres: ..., descripciones: ..., usos: ...);
```

Y tras el login (o tras el splash con sesión guardada), el aspecto que el
usuario lleve puesto según el backend:

```dart
await Equipamiento.cargarDeUsuarioSiSePuede(usuarioId);
```

Con el cuarto de Nori (modo zona), la app puede dejar resueltos los ficheros
del cuarto mientras el usuario está en otra pestaña:

```dart
unawaited(precargarCuarto(context, usuarioId: usuarioId));
```

Y con el widget de Nori, `WidgetNori.iniciar(nombresAndroid: …,
receptoresPorTamano: …)` antes de `runApp` (ver
`docs/funcionamiento/widget-nori.md`).

## Desarrollo

Tras tocar un `.arb`:

```bash
flutter gen-l10n
```

Los ficheros generados se versionan a propósito — `flutter pub get` no ejecuta
`gen-l10n` sobre una dependencia Git.

Ver [CLAUDE.md](CLAUDE.md) para el reparto completo motor/disparadores.
