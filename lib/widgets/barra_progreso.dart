import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../theme/paleta_cuarto.dart';

/// La barra de progreso de todo el paquete (T-182b): 6 dp de alto, radio 3, la
/// parte hecha en `success` sobre la pista `inactivo`.
///
/// No usa `LinearProgressIndicator` (el de Material 3 deja un hueco y un punto
/// al final). [BarraProgreso.cuarto] es la variante del cuarto de Nori
/// (D-107): `PaletaCuarto.verde` sobre `PaletaCuarto.pista`, igual en las tres
/// identidades.
class BarraProgreso extends StatelessWidget {
  /// Barra normal: relleno `success`, pista `inactivo`.
  const BarraProgreso({super.key, required this.valor, this.etiquetaSemantica})
    : _cuarto = false;

  /// Barra del cuarto: relleno `PaletaCuarto.verde`, pista `PaletaCuarto.pista`.
  const BarraProgreso.cuarto({
    super.key,
    required this.valor,
    this.etiquetaSemantica,
  }) : _cuarto = true;

  /// Alto de la barra.
  static const double alto = 6;

  /// Radio de la pista y del relleno.
  static const double radio = 3;

  /// Lo hecho, de 0 a 1 (fuera de ese rango se limita).
  final double valor;

  /// Etiqueta para lectores de pantalla; el valor se lee en %.
  final String? etiquetaSemantica;

  final bool _cuarto;

  @override
  Widget build(BuildContext context) {
    final Color relleno;
    final Color pista;
    if (_cuarto) {
      relleno = PaletaCuarto.verde;
      pista = PaletaCuarto.pista;
    } else {
      final t = tokens(context);
      relleno = t.success;
      pista = t.inactivo;
    }
    final v = valor.isNaN ? 0.0 : valor.clamp(0.0, 1.0).toDouble();
    final borde = BorderRadius.circular(radio);
    return Semantics(
      label: etiquetaSemantica,
      value: '${(v * 100).round()} %',
      child: ExcludeSemantics(
        child: SizedBox(
          height: alto,
          width: double.infinity,
          child: DecoratedBox(
            decoration: BoxDecoration(color: pista, borderRadius: borde),
            child: Align(
              alignment: Alignment.centerLeft,
              child: FractionallySizedBox(
                key: const ValueKey('barra_progreso_relleno'),
                widthFactor: v,
                heightFactor: 1,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: relleno,
                    borderRadius: borde,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
