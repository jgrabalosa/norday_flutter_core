import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../theme/mascota_refresh.dart';
import 'nori_vestida.dart';

/// El vacío de una pantalla que cargó bien pero no tiene nada (T-180a): una
/// ilustración (por defecto, Nori contenta), un [titulo], un [texto] y, si se
/// dan [textoAccion] **y** [alAccion], un botón. Sin superficie propia.
class EstadoVacio extends StatelessWidget {
  /// Por defecto, `NoriVestida` en estado `feliz`.
  final Widget? ilustracion;
  final String titulo;
  final String texto;
  final String? textoAccion;
  final VoidCallback? alAccion;

  const EstadoVacio({
    super.key,
    this.ilustracion,
    required this.titulo,
    required this.texto,
    this.textoAccion,
    this.alAccion,
  });

  @override
  Widget build(BuildContext context) {
    final t = tokens(context);
    final estilos = Theme.of(context).textTheme;
    final accion = textoAccion;
    final alTocar = alAccion;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: ConstrainedBox(
          key: const ValueKey('estado_vacio'),
          constraints: const BoxConstraints(maxWidth: 360),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ExcludeSemantics(
                child:
                    ilustracion ??
                    NoriVestida(
                      fase: faseMascotaNotifier.value ?? 'CRIA',
                      estado: 'feliz',
                      tamano: 96,
                    ),
              ),
              const SizedBox(height: AppSpacing.md),
              Semantics(
                header: true,
                child: Text(
                  titulo,
                  textAlign: TextAlign.center,
                  style: estilos.titleLarge?.copyWith(color: t.text),
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                texto,
                textAlign: TextAlign.center,
                style: estilos.bodyMedium?.copyWith(color: t.textMuted),
              ),
              if (accion != null && alTocar != null) ...[
                const SizedBox(height: AppSpacing.lg),
                FilledButton(
                  key: const ValueKey('estado_vacio_accion'),
                  onPressed: alTocar,
                  child: Text(accion),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
