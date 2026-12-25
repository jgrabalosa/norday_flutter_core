import 'package:flutter/material.dart';

import '../theme/mascota_assets.dart';
import '../theme/mascota_refresh.dart';
import 'imagen_mascota.dart';

/// Nori exultante, la insignia de un logro que no es medalla de ninguna serie
/// (P9, D-157): la cara de Norday es Nori (D-133), no un trofeo cualquiera. En
/// la fase del usuario si ya se sabe; si no, el huevo de la marca. Sin
/// semántica: el logro ya se lee.
class NoriLogro extends StatelessWidget {
  const NoriLogro({super.key, required this.tamano});

  final double tamano;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: ImagenMascota(
      asset: assetMascota(
        fase: faseMascotaNotifier.value ?? 'huevo',
        estado: 'exultante',
      ),
      tamano: tamano,
    ),
  );
}
