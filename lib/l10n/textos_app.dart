import 'package:flutter/widgets.dart';

import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'norday_core_localizations.dart';

/// Un texto que pone la app, ya traducido al idioma de [context].
typedef TextoDeApp = String Function(BuildContext context);

/// Una pestaña de la barra de abajo de la app: icono y texto.
typedef PestanaDeApp = ({IconData icono, TextoDeApp texto});

/// Los textos del core que dependen de qué app es: su nombre, el lema del
/// login, la explicación de la actualización obligatoria y lo que se pierde
/// al borrar la cuenta.
///
/// El core no sabe de qué va cada app, así que estos textos los pone ella en
/// `main()`, antes de `runApp`, igual que fija `ApiServiceCore.appId`:
///
/// ```dart
/// TextosApp.registrar(
///   nombre: (c) => AppLocalizations.of(c)!.appNombre,
///   lemaLogin: (c) => AppLocalizations.of(c)!.loginLema,
///   actualizacionObligatoria: (c) => AppLocalizations.of(c)!.actualizacion,
///   eliminarCuenta: (c) => AppLocalizations.of(c)!.eliminarCuentaCuerpo,
/// );
/// ```
///
/// Lo que la app no registre cae en el texto neutro del core
/// (`appTitulo`, `loginTagline`, `actualizacionTexto` y
/// `perfilEliminarCuerpo` de `core_*.arb`): «Norday» y frases que no hablan
/// de ningún dominio.
abstract final class TextosApp {
  /// El nombre visible de la app (wordmark del login). Caída: «Norday».
  static TextoDeApp? nombre;

  /// La frase bajo el nombre en el login. Caída: un lema genérico.
  static TextoDeApp? lemaLogin;

  /// El cuerpo de `ActualizacionObligatoriaScreen`. Caída: «Para seguir
  /// usando Norday, actualiza la app…» sin nombrar qué se guarda.
  static TextoDeApp? actualizacionObligatoria;

  /// El cuerpo de la primera confirmación de borrado de cuenta en
  /// `PerfilScreen`. Caída: todos los datos de todas las apps de Norday, que
  /// es lo que de verdad se borra: la cuenta es una sola.
  static TextoDeApp? eliminarCuenta;

  /// Las pestañas de la barra de abajo de la app, en orden; las enseña la vista
  /// previa de las identidades. Caída: las de Habits.
  static List<PestanaDeApp>? pestanas;

  /// La línea del widget grande (4×2) en la hoja que lo ofrece. Caída: «Tu
  /// lista de hoy. Márcala sin abrir la app.», sin nombrar ningún dominio.
  static TextoDeApp? widgetGrande;

  /// Fija los textos de una vez. Lo que se pase a `null` (o no se
  /// pase) vuelve a la caída del core: registrar sustituye, no mezcla.
  static void registrar({
    TextoDeApp? nombre,
    TextoDeApp? lemaLogin,
    TextoDeApp? actualizacionObligatoria,
    TextoDeApp? eliminarCuenta,
    List<PestanaDeApp>? pestanas,
    TextoDeApp? widgetGrande,
  }) {
    TextosApp.widgetGrande = widgetGrande;
    TextosApp.pestanas = pestanas;
    TextosApp.nombre = nombre;
    TextosApp.lemaLogin = lemaLogin;
    TextosApp.actualizacionObligatoria = actualizacionObligatoria;
    TextosApp.eliminarCuenta = eliminarCuenta;
  }

  /// Vuelve a las caídas del core. Para tests.
  static void reiniciar() => registrar();

  static NordayCoreLocalizations _l(BuildContext context) =>
      NordayCoreLocalizations.of(context)!;

  /// El nombre de la app, o «Norday».
  static String nombreDe(BuildContext context) =>
      nombre?.call(context) ?? _l(context).appTitulo;

  /// El lema del login de la app, o el genérico.
  static String lemaLoginDe(BuildContext context) =>
      lemaLogin?.call(context) ?? _l(context).loginTagline;

  /// El texto de la actualización obligatoria de la app, o el genérico.
  static String actualizacionObligatoriaDe(BuildContext context) =>
      actualizacionObligatoria?.call(context) ?? _l(context).actualizacionTexto;

  /// Las pestañas de la app, ya traducidas. Sin registrar, las de Habits:
  /// Hoy, Nori, Hábitos y Menú.
  static List<({IconData icono, String texto})> pestanasDe(
    BuildContext context,
  ) {
    final registradas = pestanas;
    if (registradas != null) {
      return [
        for (final p in registradas) (icono: p.icono, texto: p.texto(context)),
      ];
    }
    final l = _l(context);
    return [
      (icono: LucideIcons.house, texto: l.navHoy),
      (icono: LucideIcons.pawPrint, texto: l.tiendaPreviewNavNori),
      (icono: LucideIcons.listChecks, texto: l.tiendaPreviewNavHabitos),
      (icono: LucideIcons.menu, texto: l.tiendaPreviewNavMenu),
    ];
  }

  /// La línea del widget grande de la app, o la neutra.
  static String widgetGrandeDe(BuildContext context) =>
      widgetGrande?.call(context) ?? _l(context).hojaWidgetLineaGrande;

  /// Lo que se borra con la cuenta, según la app, o el genérico.
  static String eliminarCuentaDe(BuildContext context) =>
      eliminarCuenta?.call(context) ?? _l(context).perfilEliminarCuerpo;
}
