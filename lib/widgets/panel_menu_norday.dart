import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../theme/identidades_paleta.dart';
import 'superficie_identidad.dart';

/// Una entrada del Menú: qué pone, qué dibuja y qué hace. El motor no sabe
/// qué entradas hay; las pone cada app.
class EntradaMenuNorday {
  final IconData icono;
  final String texto;
  final VoidCallback alPulsar;

  /// La entrada que merece destacar (p. ej. «Guarda a Nori»): icono en
  /// `primaryTrazo` y texto en `successText`.
  final bool destacada;

  const EntradaMenuNorday({
    required this.icono,
    required this.texto,
    required this.alPulsar,
    this.destacada = false,
  });
}

/// El Menú de las apps Norday: el de Norday Habits, hecho pieza común (F3,
/// 16-dic-2026; Quim: «me gusta el actual de Habits»).
///
/// - Se ancla abajo a la derecha, encima del botón que lo abre: sale donde ha
///   ido el dedo. Mide lo que mide su entrada más larga, nunca más que la
///   pantalla menos 8 a cada lado (con letra grande, una entrada parte en dos
///   líneas).
/// - La superficie de la identidad (`SuperficieIdentidad` protagonista), con
///   su forma.
/// - Entradas de 44 dp como mínimo, con el icono en el color de las monedas
///   (`points`).
/// - Las entradas van por grupos; entre grupo y grupo, un filo corto en el
///   color de las monedas que se desvanece por los lados. Un grupo vacío no
///   pinta nada.
///
/// «Cerrar sesión» no está aquí: va en el Perfil (`PerfilScreen.alCerrarSesion`).
class PanelMenuNorday extends StatelessWidget {
  /// Alto mínimo de una entrada.
  static const double altoMinimoEntrada = 44;

  /// El velo que atenúa lo de detrás mientras está abierto.
  static const double velo = 0.35;

  final List<List<EntradaMenuNorday>> grupos;

  /// Se llama antes de ejecutar la acción de una entrada, para que quien abre
  /// el panel lo cierre. [mostrar] lo conecta con `Navigator.pop`.
  final VoidCallback? alCerrar;

  const PanelMenuNorday({super.key, required this.grupos, this.alCerrar});

  /// Abre el panel encima de la barra de abajo. [alturaBarra] es su alto real,
  /// con el margen del sistema; sin él, el de una `NavigationBar` estándar.
  static Future<void> mostrar(
    BuildContext context, {
    required List<List<EntradaMenuNorday>> grupos,
    double? alturaBarra,
  }) {
    final alto = alturaBarra ?? MediaQuery.paddingOf(context).bottom + 80;
    return showDialog<void>(
      context: context,
      // Sin SafeArea: el alto de la barra ya incluye el margen del sistema y
      // el panel cuenta desde el borde de la pantalla.
      useSafeArea: false,
      barrierColor: Colors.black.withValues(alpha: velo),
      builder: (hoja) => Align(
        alignment: Alignment.bottomRight,
        child: Padding(
          padding: EdgeInsets.only(
            right: AppSpacing.sm,
            bottom: alto + AppSpacing.sm,
            left: AppSpacing.sm,
          ),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: MediaQuery.sizeOf(context).width - 2 * AppSpacing.sm,
            ),
            child: PanelMenuNorday(
              grupos: grupos,
              alCerrar: () => Navigator.of(hoja).pop(),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final id = identidad(context);
    final t = id.tokens;
    final llenos = [
      for (final g in grupos)
        if (g.isNotEmpty) g,
    ];
    final filas = <Widget>[
      for (var i = 0; i < llenos.length; i++) ...[
        if (i > 0) _Filo(t: t),
        for (final e in llenos[i])
          _FilaMenu(
            icono: e.icono,
            texto: e.texto,
            destacada: e.destacada,
            t: t,
            alPulsar: () {
              // Se cierra ANTES de navegar: si no, la ruta nueva se empuja
              // debajo del panel y queda tapada.
              alCerrar?.call();
              e.alPulsar();
            },
          ),
      ],
    ];
    return SuperficieIdentidad(
      key: const Key('panel_menu_norday'),
      protagonista: true,
      relleno: EdgeInsets.zero,
      child: ClipPath(
        clipper: ShapeBorderClipper(
          shape: formaIdentidad(id, radio: id.radioHero),
        ),
        child: Material(
          type: MaterialType.transparency,
          child: IntrinsicWidth(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: filas,
            ),
          ),
        ),
      ),
    );
  }
}

/// Separa un grupo del siguiente: lo que uno abre por gusto de lo que uno
/// abre por necesidad (H37 de Habits).
class _Filo extends StatelessWidget {
  final TokensContextuales t;

  const _Filo({required this.t});

  @override
  Widget build(BuildContext context) {
    return Padding(
      key: const Key('panel_menu_filo'),
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Center(
        child: Container(
          height: 1,
          width: 64,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                t.points.withValues(alpha: 0.0),
                t.points.withValues(alpha: 0.6),
                t.points.withValues(alpha: 0.0),
              ],
            ),
          ),
        ),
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
    required this.icono,
    required this.texto,
    required this.t,
    required this.alPulsar,
    this.destacada = false,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      excludeSemantics: true,
      label: texto,
      onTap: alPulsar,
      child: InkWell(
        onTap: alPulsar,
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: PanelMenuNorday.altoMinimoEntrada,
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
            child: Row(
              children: [
                Icon(
                  icono,
                  size: 18,
                  color: destacada ? t.primaryTrazo : t.points,
                ),
                const SizedBox(width: AppSpacing.ms),
                Flexible(
                  child: Text(
                    texto,
                    softWrap: true,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: destacada ? t.successText : t.text,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
