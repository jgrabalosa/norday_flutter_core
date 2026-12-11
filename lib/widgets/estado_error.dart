import 'package:flutter/material.dart';

import '../l10n/norday_core_localizations.dart';
import '../theme/app_theme.dart';
import '../theme/mascota_refresh.dart';
import 'nori_vestida.dart';

/// El error de una pantalla que no llegó a cargar (T-180a): Nori dormida, el
/// [texto] y «Reintentar». Sin superficie propia: va sobre el fondo de la
/// pantalla, centrado y con scroll si no cabe. Solo para una pantalla que
/// nunca cargó; si ya había datos, se dejan y se avisa con un `SnackBar`.
class EstadoError extends StatelessWidget {
  /// Lo que se le dice a la persona (ya traducido).
  final String texto;

  /// Lo que pasa al tocar «Reintentar».
  final VoidCallback alReintentar;

  const EstadoError({
    super.key,
    required this.texto,
    required this.alReintentar,
  });

  @override
  Widget build(BuildContext context) {
    final l = NordayCoreLocalizations.of(context)!;
    final t = tokens(context);
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: ConstrainedBox(
          key: const ValueKey('estado_error'),
          constraints: const BoxConstraints(maxWidth: 360),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ExcludeSemantics(
                child: NoriVestida(
                  fase: faseMascotaNotifier.value ?? 'CRIA',
                  estado: 'dormida',
                  tamano: 96,
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Semantics(
                liveRegion: true,
                child: Text(
                  texto,
                  textAlign: TextAlign.center,
                  style: Theme.of(
                    context,
                  ).textTheme.bodyLarge?.copyWith(color: t.text),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              FilledButton(
                key: const ValueKey('estado_error_reintentar'),
                onPressed: alReintentar,
                child: Text(l.reintentar),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
