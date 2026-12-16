import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import '../models/manifiesto_arte.dart';
import '../theme/app_theme.dart';
import '../theme/mascota_refresh.dart';
import 'nori_vestida.dart';

/// Gris neutro detrás de Nori: el círculo solo la separa del fondo de la
/// tarjeta.
const Color _fondoAvatar = Color(0x339CA3AF);

/// La cara del usuario: tu Nori en un círculo (T-032). Los avatares de
/// animales se retiraron (15-sep-2026, T-263).
class AvatarUsuario extends StatelessWidget {
  final double radius;

  /// Para los tests, como en [NoriVestida]: lo puesto, el manifiesto y de
  /// dónde sale el fichero de una prenda. Por defecto, los de toda la app.
  final ValueListenable<Map<String, String>>? prendas;
  final ValueListenable<ManifiestoArte>? manifiesto;
  final Future<File?> Function(String ruta)? imagenPrenda;

  const AvatarUsuario({
    super.key,
    this.radius = 18,
    this.prendas,
    this.manifiesto,
    this.imagenPrenda,
  });

  @override
  Widget build(BuildContext context) {
    final t = tokens(context);
    // Es TU Nori (T-032): su fase (la elegida, de `faseMascotaNotifier`, que
    // llenan quienes leen la mascota; sin saberla, la cría) y lo que lleva
    // puesto. Siempre feliz: es una cara, no el ánimo del día. Descodificada
    // a su tamaño (N-3).
    final lado = radius * 1.5;
    return Container(
      width: radius * 2,
      height: radius * 2,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: _fondoAvatar,
        border: Border.all(
          color: t.primary.withValues(alpha: 0.35),
          width: 1.5,
        ),
      ),
      // El PNG cuadrado no llena el círculo: se deja aire alrededor.
      child: Center(
        child: ValueListenableBuilder<String?>(
          valueListenable: faseMascotaNotifier,
          builder: (context, fase, _) => NoriVestida(
            fase: fase ?? 'CRIA',
            estado: 'feliz',
            tamano: lado,
            prendas: prendas,
            manifiesto: manifiesto,
            imagen: imagenPrenda,
          ),
        ),
      ),
    );
  }
}
