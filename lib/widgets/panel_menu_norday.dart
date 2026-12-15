import 'dart:math';

import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../l10n/norday_core_localizations.dart';
import '../theme/app_theme.dart';
import '../theme/identidad_paleta.dart';
import '../theme/identidades_paleta.dart';
import 'superficie_identidad.dart';

/// Una entrada del Menú: qué pone, qué dibuja y qué hace. El motor no sabe
/// qué entradas hay; las pone cada app.
class EntradaMenuNorday {
  final IconData icono;
  final String texto;
  final VoidCallback alPulsar;

  /// La entrada que merece destacar (p. ej. «Guarda a Nori»): fondo de
  /// seleccionado y letra en negrita. El icono sigue en `textMuted`.
  final bool destacada;

  const EntradaMenuNorday({
    required this.icono,
    required this.texto,
    required this.alPulsar,
    this.destacada = false,
  });
}

/// El Menú como panel sobre la barra de abajo (D-107, D-108: se queda como
/// panel, mejorado).
///
/// - Entradas de 48 dp como mínimo (crecen con la letra), con el icono en
///   `textMuted`.
/// - Forma de la identidad. En Dulce, sin sombra y con filo a lápiz; en las
///   demás, la elevación de siempre ([elevacion]).
/// - «Cerrar sesión» es la última entrada, aparte, y pide confirmar antes de
///   llamar a [cerrarSesion].
///
/// [PanelMenuNorday.mostrar] lo abre con el velo (`AppOpacidad.velo`) y la
/// entrada y salida de `AppMovimiento`, sin movimiento con «reducir
/// movimiento».
class PanelMenuNorday extends StatelessWidget {
  /// Alto mínimo de una entrada.
  static const double altoMinimoEntrada = 48;

  /// La elevación del panel en las identidades que proyectan sombra.
  static const double elevacion = 8;

  final List<EntradaMenuNorday> entradas;

  /// Sin él no hay entrada de salida. Se llama sólo tras confirmar.
  final VoidCallback? cerrarSesion;

  /// Se llama antes de ejecutar la acción de una entrada, para que quien abre
  /// el panel lo cierre. [mostrar] lo conecta con `Navigator.pop`.
  final VoidCallback? alCerrar;

  const PanelMenuNorday({
    super.key,
    required this.entradas,
    this.cerrarSesion,
    this.alCerrar,
  });

  /// Abre el panel sobre lo que haya, pegado abajo y por encima de una barra
  /// de [alturaBarra].
  static Future<void> mostrar(
    BuildContext context, {
    required List<EntradaMenuNorday> entradas,
    VoidCallback? cerrarSesion,
    double alturaBarra = 0,
  }) {
    final sinMovimiento = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    return showGeneralDialog<void>(
      context: context,
      barrierDismissible: true,
      barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
      barrierColor: Colors.black.withValues(alpha: AppOpacidad.velo),
      transitionDuration: sinMovimiento ? Duration.zero : AppMovimiento.medio,
      pageBuilder: (ctx, _, _) => SafeArea(
        child: Align(
          alignment: Alignment.bottomCenter,
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              AppSpacing.md,
              AppSpacing.md,
              AppSpacing.md,
              AppSpacing.sm + max(0.0, alturaBarra),
            ),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: PanelMenuNorday(
                entradas: entradas,
                cerrarSesion: cerrarSesion,
                alCerrar: () => Navigator.of(ctx).pop(),
              ),
            ),
          ),
        ),
      ),
      transitionBuilder: (ctx, anim, _, child) {
        if (sinMovimiento) return child;
        final curva = CurvedAnimation(
          parent: anim,
          curve: AppMovimiento.curva,
          reverseCurve: Curves.easeInCubic,
        );
        return FadeTransition(
          opacity: curva,
          child: SlideTransition(
            position: Tween(
              begin: const Offset(0, 0.08),
              end: Offset.zero,
            ).animate(curva),
            child: child,
          ),
        );
      },
    );
  }

  Future<void> _pedirConfirmacion(BuildContext context) async {
    final confirmado = await showDialog<bool>(
      context: context,
      builder: (ctx) => _DialogoCerrarSesion(id: identidad(ctx)),
    );
    if (confirmado != true) return;
    alCerrar?.call();
    cerrarSesion?.call();
  }

  @override
  Widget build(BuildContext context) {
    final id = identidad(context);
    final t = id.tokens;
    final l = NordayCoreLocalizations.of(context)!;
    final dulce = id.forma == FormaIdentidad.pill;

    final filas = <Widget>[
      for (final e in entradas)
        _FilaMenu(
          icono: e.icono,
          texto: e.texto,
          destacada: e.destacada,
          t: t,
          alPulsar: () {
            alCerrar?.call();
            e.alPulsar();
          },
        ),
      if (cerrarSesion != null) ...[
        Divider(
          height: 1,
          color: t.textMuted.withValues(alpha: AppOpacidad.bordeSuave),
        ),
        _FilaMenu(
          key: const Key('menu_cerrar_sesion'),
          icono: LucideIcons.logOut,
          texto: l.menuCerrarSesionAccion,
          t: t,
          alPulsar: () => _pedirConfirmacion(context),
        ),
      ],
    ];

    return Material(
      key: const Key('panel_menu_norday'),
      color: t.surface,
      // Dulce no proyecta sombra de Material: su filo es el lápiz.
      elevation: dulce ? 0 : elevacion,
      shadowColor: dulce ? Colors.transparent : null,
      clipBehavior: Clip.antiAlias,
      shape: formaIdentidad(
        id,
        radio: id.radioHero,
        lado: dulce
            ? BorderSide(color: t.primaryTrazo, width: 1.6)
            : BorderSide.none,
      ),
      child: SingleChildScrollView(
        child: Column(mainAxisSize: MainAxisSize.min, children: filas),
      ),
    );
  }
}

class _FilaMenu extends StatelessWidget {
  final IconData icono;
  final String texto;
  final bool destacada;
  final TokensContextuales t;
  final VoidCallback alPulsar;

  const _FilaMenu({
    super.key,
    required this.icono,
    required this.texto,
    required this.t,
    required this.alPulsar,
    this.destacada = false,
  });

  @override
  Widget build(BuildContext context) {
    final estilo = Theme.of(context).textTheme.bodyMedium;
    return Semantics(
      button: true,
      excludeSemantics: true,
      label: texto,
      onTap: alPulsar,
      child: Material(
        color: destacada
            ? t.primary.withValues(alpha: AppOpacidad.seleccion)
            : Colors.transparent,
        child: InkWell(
          onTap: alPulsar,
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              minHeight: PanelMenuNorday.altoMinimoEntrada,
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: AppSpacing.ms,
              ),
              child: Row(
                children: [
                  Icon(icono, size: 20, color: t.textMuted),
                  const SizedBox(width: AppSpacing.ms),
                  Expanded(
                    child: Text(
                      texto,
                      style: estilo?.copyWith(
                        color: t.text,
                        fontWeight: destacada ? FontWeight.w700 : null,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DialogoCerrarSesion extends StatelessWidget {
  final IdentidadPaleta id;

  const _DialogoCerrarSesion({required this.id});

  @override
  Widget build(BuildContext context) {
    final t = id.tokens;
    final l = NordayCoreLocalizations.of(context)!;
    final dulce = id.forma == FormaIdentidad.pill;
    return AlertDialog(
      backgroundColor: t.surface,
      shape: formaIdentidad(
        id,
        radio: id.radioHero,
        lado: dulce
            ? BorderSide(color: t.primaryTrazo, width: 1.6)
            : BorderSide(color: t.primary.withValues(alpha: AppOpacidad.filo)),
      ),
      title: Text(l.menuCerrarSesionTitulo),
      titleTextStyle: Theme.of(
        context,
      ).textTheme.titleMedium?.copyWith(color: t.text),
      actions: [
        TextButton(
          key: const Key('menu_cerrar_sesion_cancelar'),
          style: TextButton.styleFrom(foregroundColor: t.text),
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(l.cancelar),
        ),
        TextButton(
          key: const Key('menu_cerrar_sesion_confirmar'),
          style: TextButton.styleFrom(
            foregroundColor: t.text,
            textStyle: const TextStyle(fontWeight: FontWeight.w700),
          ),
          onPressed: () => Navigator.of(context).pop(true),
          child: Text(l.menuCerrarSesionAccion),
        ),
      ],
    );
  }
}
