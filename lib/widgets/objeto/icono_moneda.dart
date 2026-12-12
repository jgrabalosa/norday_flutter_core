import 'package:flutter/material.dart';

/// La moneda de Norday, el dibujo de marketing (`assets/tienda/moneda.png`).
/// A todo color: no se tiñe. No lleva etiqueta de accesibilidad; quien la usa
/// ya describe el precio o el saldo.
class IconoMoneda extends StatelessWidget {
  final double lado;

  const IconoMoneda({super.key, this.lado = 16});

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      'assets/tienda/moneda.png',
      package: 'norday_flutter_core',
      width: lado,
      height: lado,
      filterQuality: FilterQuality.medium,
      excludeFromSemantics: true,
    );
  }
}
