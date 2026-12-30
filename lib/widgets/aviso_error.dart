import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../theme/tono_error.dart';

/// Un error dentro de una hoja o un formulario, donde se está mirando (T-396).
/// Un `SnackBar` sale en la pantalla de debajo, y con una hoja abierta no se ve.
/// TalkBack lo lee al aparecer.
class AvisoError extends StatelessWidget {
  const AvisoError(this.texto, {super.key});

  final String texto;

  @override
  Widget build(BuildContext context) {
    final tono = tonoError(context);
    return Semantics(
      liveRegion: true,
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.ms),
        decoration: BoxDecoration(
          color: tono.fondo,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          texto,
          style: Theme.of(
            context,
          ).textTheme.bodyMedium?.copyWith(color: tono.texto),
        ),
      ),
    );
  }
}
