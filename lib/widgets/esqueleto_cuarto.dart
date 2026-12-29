import 'package:flutter/material.dart';

import '../l10n/norday_core_localizations.dart';
import '../theme/app_theme.dart';
import '../theme/mascota_refresh.dart';
import '../theme/paleta_cuarto.dart';
import 'nori_vestida.dart';
import 'skeleton.dart';

/// El fondo liso del cuarto sin cargar: la pared hasta [lineaSuelo] (si es
/// null, el 45 % del alto) y el suelo hasta abajo. Sin pulso.
class _FondoCuarto extends StatelessWidget {
  final double? lineaSuelo;
  const _FondoCuarto({this.lineaSuelo});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, restricciones) {
        final alto = restricciones.maxHeight.isFinite
            ? restricciones.maxHeight
            : MediaQuery.sizeOf(context).height;
        final linea = (lineaSuelo ?? alto * 0.45).clamp(0.0, alto).toDouble();
        return Column(
          children: [
            Container(height: linea, color: PaletaCuarto.pared),
            Expanded(child: Container(color: PaletaCuarto.suelo)),
          ],
        );
      },
    );
  }
}

/// El esqueleto del cuarto de Nori mientras carga (T-179): la pared y el suelo
/// lisos, la barra y los botones en esqueleto crema. A pantalla completa y
/// igual en las tres identidades.
class EsqueletoCuarto extends StatelessWidget {
  final double? lineaSuelo;
  final int botones;

  const EsqueletoCuarto({super.key, this.lineaSuelo, this.botones = 4});

  Widget _pieza(double ancho, double alto) => Container(
    width: ancho,
    height: alto,
    decoration: BoxDecoration(
      color: PaletaCuarto.barra,
      borderRadius: BorderRadius.circular(PaletaCuarto.radio),
    ),
  );

  @override
  Widget build(BuildContext context) {
    // El core no tiene un texto de carga: sin etiqueta, y no se añaden textos.
    return Semantics(
      child: Stack(
        key: const ValueKey('esqueleto_cuarto'),
        fit: StackFit.expand,
        children: [
          Positioned.fill(child: _FondoCuarto(lineaSuelo: lineaSuelo)),
          Positioned.fill(
            child: SkeletonPulso(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  SafeArea(
                    bottom: false,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
                      child: Align(
                        alignment: Alignment.topCenter,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [_pieza(120, 48), _pieza(88, 48)],
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: MediaQuery.paddingOf(context).bottom + 8,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        for (var i = 0; i < botones; i++) _pieza(60, 60),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// El error del cuarto de Nori (T-179): el mismo fondo y, en el centro, Nori,
/// el [texto] y «Reintentar». Nunca datos falsos. Si no cabe (una pantalla
/// baja, la letra grande), se desplaza.
class ErrorCuarto extends StatelessWidget {
  final String texto;
  final VoidCallback alReintentar;

  const ErrorCuarto({
    super.key,
    required this.texto,
    required this.alReintentar,
  });

  @override
  Widget build(BuildContext context) {
    final l = NordayCoreLocalizations.of(context)!;
    final letra = PaletaCuarto.textoCuarto();
    return Stack(
      fit: StackFit.expand,
      children: [
        const Positioned.fill(child: _FondoCuarto()),
        SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 320),
                child: Container(
                  key: const ValueKey('error_cuarto'),
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  decoration: BoxDecoration(
                    color: PaletaCuarto.cremaOpaca,
                    border: Border.all(color: PaletaCuarto.borde),
                    borderRadius: BorderRadius.circular(PaletaCuarto.radio),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Center(
                        child: ExcludeSemantics(
                          child: NoriVestida(
                            fase: faseMascotaNotifier.value ?? 'CRIA',
                            estado: 'dormida',
                            tamano: 96,
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      Semantics(
                        liveRegion: true,
                        child: Text(
                          texto,
                          textAlign: TextAlign.center,
                          style: letra.bodyLarge?.copyWith(
                            color: PaletaCuarto.tinta,
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      FilledButton(
                        key: const ValueKey('error_cuarto_reintentar'),
                        style: PaletaCuarto.estiloBoton(),
                        onPressed: alReintentar,
                        child: Text(l.reintentar),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
