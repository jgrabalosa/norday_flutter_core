import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../theme/app_theme.dart';
import '../theme/identidades_paleta.dart';
import 'superficie_identidad.dart';

/// Un apartado que se despliega al tocar su título: la tarjeta de la
/// identidad con el título y un chevrón en el color de las monedas; abierto,
/// enseña [cuerpo] debajo (A12, T-269; sale de «Cómo funciona» de Habits).
///
/// No guarda estado: quien lo monta lleva [abierto] y atiende [alPulsar].
/// Así la pantalla decide si se abre uno a la vez (como «Cómo funciona») o
/// varios.
///
/// - La tarjeta es [SuperficieIdentidad] (en Dulce, con su filo a lápiz) y va
///   en modo `elegible`: sin él, en Profundidad no pinta ni fondo ni filo y los
///   apartados salían sueltos sobre el cielo. El toque es solo de la cabecera, de [altoMinimoCabecera] como mínimo y con
///   la forma de la tarjeta.
/// - Abre y cierra con `AnimatedSize` ([AppMovimiento.corto]). Con «reducir
///   movimiento», de golpe y **sin** `AnimatedSize`: con duración cero se
///   marca a sí mismo durante su layout y salta una aserción.
/// - TalkBack: la cabecera es un botón con el título y su estado
///   desplegado o plegado (`expanded`).
class ApartadoDesplegable extends StatelessWidget {
  final String titulo;

  /// Lo que se ve abierto, con el relleno del apartado (16 a los lados y
  /// abajo). Un `Text` sin estilo sale en `bodyMedium` y en el color del
  /// texto.
  final Widget cuerpo;

  final bool abierto;
  final VoidCallback alPulsar;

  const ApartadoDesplegable({
    super.key,
    required this.titulo,
    required this.cuerpo,
    required this.abierto,
    required this.alPulsar,
  });

  /// Alto mínimo de la cabecera, la parte que se toca.
  static const double altoMinimoCabecera = 48;

  @override
  Widget build(BuildContext context) {
    final t = tokens(context);
    final id = identidad(context);
    final tema = Theme.of(context).textTheme;
    final reducir = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final Widget contenido = abierto
        ? Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.md,
              0,
              AppSpacing.md,
              AppSpacing.md,
            ),
            child: DefaultTextStyle.merge(
              style: tema.bodyMedium?.copyWith(color: t.text),
              child: cuerpo,
            ),
          )
        : const SizedBox(width: double.infinity);

    return SuperficieIdentidad(
      relleno: EdgeInsets.zero,
      elegible: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Nodo propio (`container`): si no, abierto, TalkBack juntaría el
          // título con el cuerpo en una sola etiqueta.
          Semantics(
            container: true,
            button: true,
            expanded: abierto,
            label: titulo,
            onTap: alPulsar,
            excludeSemantics: true,
            child: Material(
              type: MaterialType.transparency,
              child: InkWell(
                onTap: alPulsar,
                customBorder: formaIdentidad(id, radio: id.radioSecundario),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    minHeight: altoMinimoCabecera,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            titulo,
                            style: tema.titleMedium?.copyWith(color: t.text),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Icon(
                          abierto
                              ? LucideIcons.chevronUp
                              : LucideIcons.chevronDown,
                          size: 20,
                          color: t.points,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          if (reducir)
            contenido
          else
            AnimatedSize(
              duration: AppMovimiento.corto,
              alignment: Alignment.topCenter,
              child: contenido,
            ),
        ],
      ),
    );
  }
}
