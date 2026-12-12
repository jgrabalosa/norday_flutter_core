import 'package:flutter/material.dart';

import '../theme/identidades_paleta.dart';
import 'logo_google.dart';
import 'superficie_identidad.dart';

/// El botón «Continuar con Google», el único del core.
///
/// Sigue las guías de marca de Google (tema claro): fondo blanco, borde de
/// 1 dp `#747775`, texto `#1F1F1F` y la «G» a la izquierda. Es igual en las
/// tres identidades salvo la forma ([formaBotonIdentidad]); en Dulce lleva el
/// borde gris, no el trazo rosa.
class BotonGoogle extends StatelessWidget {
  final VoidCallback? alPulsar;
  final String texto;

  /// Con `true`, un indicador de carga en lugar del texto.
  final bool cargando;

  const BotonGoogle({
    super.key,
    required this.alPulsar,
    required this.texto,
    this.cargando = false,
  });

  static const Color fondo = Color(0xFFFFFFFF);
  static const Color borde = Color(0xFF747775);
  static const Color tinta = Color(0xFF1F1F1F);

  @override
  Widget build(BuildContext context) {
    final id = identidad(context);
    return SizedBox(
      width: double.infinity,
      child: OutlinedButton(
        onPressed: alPulsar,
        style: OutlinedButton.styleFrom(
          backgroundColor: fondo,
          foregroundColor: tinta,
          disabledBackgroundColor: fondo,
          minimumSize: const Size(48, 48),
          side: const BorderSide(color: borde),
          shape: formaBotonIdentidad(id),
          textStyle: Theme.of(context).textTheme.labelLarge,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const LogoGoogle(lado: 20),
            const SizedBox(width: 12),
            if (cargando)
              const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2, color: tinta),
              )
            else
              Flexible(child: Text(texto, textAlign: TextAlign.center)),
          ],
        ),
      ),
    );
  }
}
