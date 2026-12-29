import 'package:flutter/material.dart';

import '../l10n/norday_core_localizations.dart';
import '../services/como_nos_conociste.dart';
import '../theme/app_theme.dart';
import '../widgets/fondo_identidad.dart';
import '../widgets/nori_marca.dart';
import '../widgets/opcion_elegible.dart';

/// «¿Cómo me has encontrado?» (D-132): Nori, la pregunta, las nueve
/// opciones de un toque y «Saltar», siempre a la vista. Devuelve el código elegido
/// ([ComoNosConociste.opciones] o [ComoNosConociste.saltado]); volver atrás
/// devuelve `null`. No manda nada: lo hace [ComoNosConociste.preguntarSiToca].
class ComoNosConocisteScreen extends StatelessWidget {
  const ComoNosConocisteScreen({super.key});

  static String etiqueta(NordayCoreLocalizations l, String codigo) =>
      switch (codigo) {
        'INSTAGRAM' => l.comoNosConocisteInstagram,
        'TIKTOK' => l.comoNosConocisteTiktok,
        'YOUTUBE' => l.comoNosConocisteYoutube,
        'THREADS' => l.comoNosConocisteThreads,
        'PINTEREST' => l.comoNosConocistePinterest,
        'GOOGLE_PLAY' => l.comoNosConocisteGooglePlay,
        'RECOMENDACION' => l.comoNosConocisteRecomendacion,
        'LINKEDIN' => l.comoNosConocisteLinkedin,
        _ => l.comoNosConocisteOtro,
      };

  @override
  Widget build(BuildContext context) {
    final l = NordayCoreLocalizations.of(context)!;
    final t = tokens(context);
    final texto = Theme.of(context).textTheme;

    // Con su propio `ScaffoldMessenger`: un aviso de la pantalla de debajo
    // («sin conexión») taparía «Saltar».
    return ScaffoldMessenger(
      child: Scaffold(
        backgroundColor: t.bg,
        body: Stack(
          fit: StackFit.expand,
          children: [
            const FondoIdentidad.conTexto(),
            SafeArea(
              child: Column(
                children: [
                  Expanded(
                    child: Center(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.all(AppSpacing.lg),
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 460),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              const Center(
                                child: NoriMarca(
                                  tamano: 96,
                                  intensidadHalo: 0.5,
                                  vestida: true,
                                ),
                              ),
                              const SizedBox(height: AppSpacing.md),
                              Semantics(
                                header: true,
                                child: Text(
                                  l.comoNosConocisteTitulo,
                                  textAlign: TextAlign.center,
                                  style: texto.headlineSmall?.copyWith(
                                    color: t.text,
                                  ),
                                ),
                              ),
                              const SizedBox(height: AppSpacing.lg),
                              for (final codigo
                                  in ComoNosConociste.opciones) ...[
                                OpcionElegible(
                                  key: ValueKey('como_nos_conociste_$codigo'),
                                  titulo: etiqueta(l, codigo),
                                  elegida: false,
                                  alPulsar: () =>
                                      Navigator.of(context).pop(codigo),
                                ),
                                const SizedBox(height: AppSpacing.sm),
                              ],
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  // Fuera de lo que se desliza: a la vista también en un móvil bajo
                  // (P9, D-157).
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: AppSpacing.xs,
                    ),
                    child: TextButton(
                      onPressed: () =>
                          Navigator.of(context).pop(ComoNosConociste.saltado),
                      style: TextButton.styleFrom(
                        minimumSize: const Size(48, 48),
                      ),
                      child: Text(
                        l.comoNosConocisteSaltar,
                        style: texto.labelLarge?.copyWith(
                          color: t.text,
                          decoration: TextDecoration.underline,
                          decorationColor: t.text,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
