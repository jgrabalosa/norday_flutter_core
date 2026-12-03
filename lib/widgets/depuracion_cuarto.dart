import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../models/cuarto_nori.dart';
import '../models/geometria_cuarto.dart';

/// El modo depuración del cuarto: una maqueta encima y/o los bordes de cada
/// casilla. Solo hace algo en modo debug ([kDebugMode]); en release se ignora.
@immutable
class DepuracionCuarto {
  /// Imagen de la pantalla de referencia (la maqueta) que se pinta encima de
  /// todo, escalada por `k` y con el mismo desplazamiento horizontal.
  final ImageProvider? superposicion;

  /// Opacidad de la superposición.
  final double opacidad;

  /// Si se pinta el contorno de cada casilla con su id y su tamaño en H.
  final bool bordes;

  const DepuracionCuarto({
    this.superposicion,
    this.opacidad = 0.5,
    this.bordes = false,
  });

  /// Si hay algo que pintar (solo en debug).
  bool get activa => kDebugMode && (superposicion != null || bordes);
}

/// La capa de depuración, para poner encima de todo el cuarto. No recibe
/// toques.
class CapaDepuracionCuarto extends StatelessWidget {
  final DepuracionCuarto depuracion;
  final CasillasCuarto casillas;
  final GeometriaCuarto geometria;

  const CapaDepuracionCuarto({
    super.key,
    required this.depuracion,
    required this.casillas,
    required this.geometria,
  });

  @override
  Widget build(BuildContext context) {
    if (!depuracion.activa) return const SizedBox.shrink();
    final k = geometria.k;
    final imagen = depuracion.superposicion;
    final h = casillas.hPx * k;
    return IgnorePointer(
      child: ExcludeSemantics(
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (imagen != null)
              Positioned(
                left: geometria.desplazamientoX,
                top: 0,
                width: casillas.pantallaRef.width * k,
                height: casillas.pantallaRef.height * k,
                child: Opacity(
                  opacity: depuracion.opacidad.clamp(0.0, 1.0),
                  child: Image(image: imagen, fit: BoxFit.fill),
                ),
              ),
            if (depuracion.bordes)
              for (final e in geometria.casillas.entries)
                Positioned.fromRect(
                  rect: e.value,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      border: Border.all(
                        color: const Color(0xFFE53935),
                        width: 1,
                      ),
                    ),
                    child: Align(
                      alignment: Alignment.topLeft,
                      child: Text(
                        '${e.key} ${(e.value.width / (h > 0 ? h : 1)).toStringAsFixed(2)} × '
                        '${(e.value.height / (h > 0 ? h : 1)).toStringAsFixed(2)} H',
                        style: const TextStyle(
                          color: Color(0xFFE53935),
                          fontSize: 9,
                          height: 1,
                          decoration: TextDecoration.none,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ),
          ],
        ),
      ),
    );
  }
}
