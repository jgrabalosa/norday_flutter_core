import 'package:flutter/material.dart';

import '../l10n/norday_core_localizations.dart';
import '../theme/app_theme.dart';
import '../theme/identidad_paleta.dart';
import '../theme/identidades_paleta.dart';
import 'superficie_identidad.dart';

/// Pregunta antes de cerrar sesión, con la forma de la identidad (en Dulce,
/// filo a lápiz). `true` solo si se confirmó: atrás o tocar fuera es `false`.
/// Lo usa el Perfil (`PerfilScreen.alCerrarSesion`).
Future<bool> confirmarCerrarSesion(BuildContext context) async {
  final confirmado = await showDialog<bool>(
    context: context,
    builder: (ctx) => _DialogoCerrarSesion(id: identidad(ctx)),
  );
  return confirmado ?? false;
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
          key: const Key('cerrar_sesion_cancelar'),
          style: TextButton.styleFrom(foregroundColor: t.text),
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(l.cancelar),
        ),
        TextButton(
          key: const Key('cerrar_sesion_confirmar'),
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
