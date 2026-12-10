import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../l10n/textos_app.dart';
import '../theme/app_theme.dart';
import '../theme/identidad_paleta.dart';
import '../theme/tono_error.dart';
import 'nori_marca.dart';
import 'superficie_identidad.dart';
import 'wordmark_identidad.dart';

/// Piezas comunes de las pantallas sin sesión (`LoginScreen` y
/// `BienvenidaScreen`).

/// La forma de los botones, del mismo lenguaje que la tarjeta: sería raro un
/// panel achaflanado con los botones redondeados.
OutlinedBorder formaBoton(IdentidadPaleta id) => switch (id.forma) {
  FormaIdentidad.glass => RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(id.radioSecundario),
  ),
  FormaIdentidad.chamfer => BordeChaflan(chaflan: id.chaflan),
  FormaIdentidad.pill => const StadiumBorder(),
};

/// Nori de [lado], el nombre y el lema de la app (ver `TextosApp`).
class CabeceraEntrada extends StatelessWidget {
  final double lado;
  const CabeceraEntrada({super.key, required this.lado});

  @override
  Widget build(BuildContext context) {
    final t = tokens(context);
    return Column(
      children: [
        NoriMarca(tamano: lado, intensidadHalo: 0.7, vestida: true),
        const SizedBox(height: 8),
        WordmarkIdentidad(
          texto: TextosApp.nombreDe(context),
          tamano: 26,
          color: t.text,
        ),
        const SizedBox(height: 6),
        Text(
          TextosApp.lemaLoginDe(context),
          textAlign: TextAlign.center,
          style: Theme.of(
            context,
          ).textTheme.bodyMedium?.copyWith(color: t.textMuted),
        ),
      ],
    );
  }
}

/// El aviso de que algo ha ido mal, con el tono de la identidad equipada —
/// nunca un rojo fijo. Ver `tonoError`.
Widget banderaError(BuildContext context, IdentidadPaleta id, String mensaje) {
  final tono = tonoError(context);
  final texto = Text(
    mensaje,
    style: Theme.of(
      context,
    ).textTheme.bodySmall?.copyWith(color: tono.texto, height: 1.35),
  );
  final icono = Icon(LucideIcons.circleAlert, size: 18, color: tono.borde);
  final fila = Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      icono,
      const SizedBox(width: 10),
      Expanded(child: texto),
    ],
  );
  const relleno = EdgeInsets.all(12);

  return switch (id.forma) {
    FormaIdentidad.glass => Container(
      width: double.infinity,
      padding: relleno,
      decoration: BoxDecoration(
        color: tono.fondo,
        borderRadius: BorderRadius.circular(id.radioSecundario),
        border: Border.all(color: tono.borde.withValues(alpha: 0.55)),
      ),
      child: fila,
    ),

    FormaIdentidad.chamfer => Container(
      width: double.infinity,
      padding: relleno,
      decoration: ShapeDecoration(
        color: tono.fondo,
        shape: BordeChaflan(
          chaflan: id.chaflan,
          side: BorderSide(color: tono.borde),
        ),
      ),
      child: fila,
    ),

    FormaIdentidad.pill => Container(
      width: double.infinity,
      padding: relleno,
      decoration: BoxDecoration(
        color: tono.fondo,
        borderRadius: BorderRadius.circular(id.radioSecundario),
      ),
      child: fila,
    ),
  };
}
