import 'package:flutter/material.dart';

import 'nori_marca.dart';
import 'wordmark_identidad.dart';

/// Splash genérico y exportable al ecosistema Norday: fondo de marca +
/// símbolo + wordmark, con una duración mínima y la posibilidad de esperar
/// una tarea real (sesión, tema...). El punto 6.5 (Estados de carga) ampliará
/// `tarea` para que también espere los datos del Dashboard.
///
/// El símbolo es Nori respirando, con el halo de la identidad equipada detrás
/// ([NoriMarca]): la pantalla tenía la espera bien resuelta pero no se movía
/// nada en ella. La espera no ha cambiado — sigue siendo exactamente
/// [duracionMinima].
///
/// Con [rutaMarca], la imagen de marca va abajo, como la `branding` de
/// `flutter_native_splash`, para que la pantalla de carga y la del sistema se
/// vean igual al pasar de una a otra. El símbolo sigue en el centro de la
/// pantalla: la marca no lo empuja.
class SplashGenerico<T> extends StatefulWidget {
  /// Símbolo propio de la app, si lo tiene y prefiere ése. Sin él —el caso
  /// normal— manda Nori, que además es lo único de las dos pantallas de
  /// entrada que está vivo.
  final String? rutaImagen;

  final Color colorFondo;
  final Duration duracionMinima;
  final Future<T> Function() tarea;
  final void Function(BuildContext context, T resultado) onListo;
  final String? wordmark;

  /// Ancho del símbolo en dp. Cada app del ecosistema tiene su propio
  /// logo, así que el tamaño es del consumidor, no del motor.
  final double anchoImagen;

  /// Tamaño de fuente del wordmark en dp, acompañando a [anchoImagen].
  final double tamanoWordmark;

  /// Imagen de marca abajo, centrada (T-145). Asset de la APP, como
  /// [rutaImagen]: va sin `package:`. Sin ella, la pantalla es la de siempre.
  final String? rutaMarca;

  /// Ancho y alto de la marca en dp. Por defecto, la caja en la que Android
  /// 12+ pinta la `windowSplashScreenBrandingImage` (200 × 80 dp,
  /// `starting_surface_brand_image_width/height` de AOSP).
  final double anchoMarca;
  final double altoMarca;

  /// Distancia en dp del borde de abajo de la pantalla al de la marca. Por
  /// defecto, los 60 dp que deja Android 12+ (`layout_marginBottom` de la
  /// marca en `splash_screen_view.xml` de AOSP). No sale de `AppSpacing`: es
  /// del sistema, y la app la repite en `branding_bottom_padding` para
  /// Android 7-11.
  final double margenInferiorMarca;

  const SplashGenerico({
    super.key,
    this.rutaImagen,
    required this.colorFondo,
    required this.tarea,
    required this.onListo,
    this.duracionMinima = const Duration(milliseconds: 1200),
    this.wordmark,
    this.anchoImagen = 180,
    this.tamanoWordmark = 26,
    this.rutaMarca,
    this.anchoMarca = 200,
    this.altoMarca = 80,
    this.margenInferiorMarca = 60,
  });

  @override
  State<SplashGenerico<T>> createState() => _SplashGenericoState<T>();
}

class _SplashGenericoState<T> extends State<SplashGenerico<T>> {
  @override
  void initState() {
    super.initState();
    _ejecutar();
  }

  Future<void> _ejecutar() async {
    final inicio = DateTime.now();
    final resultado = await widget.tarea();
    final transcurrido = DateTime.now().difference(inicio);
    final restante = widget.duracionMinima - transcurrido;
    if (restante > Duration.zero) {
      await Future.delayed(restante);
    }
    if (mounted) widget.onListo(context, resultado);
  }

  @override
  Widget build(BuildContext context) {
    final ruta = widget.rutaImagen;
    final marca = widget.rutaMarca;

    final centro = Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (ruta != null)
            Image.asset(ruta, width: widget.anchoImagen)
          else
            NoriMarca(tamano: widget.anchoImagen),
          if (widget.wordmark != null) ...[
            const SizedBox(height: 20),
            WordmarkIdentidad(
              texto: widget.wordmark!,
              tamano: widget.tamanoWordmark,
              // El fondo lo elige la app y es de marca (Azul Noche), así que
              // el wordmark va en blanco y no en el color de la identidad:
              // aquí manda el contraste contra ese fondo, no la paleta.
              color: Colors.white,
            ),
          ],
        ],
      ),
    );

    return Scaffold(
      backgroundColor: widget.colorFondo,
      body: marca == null
          ? centro
          // En un Stack, la marca no ocupa sitio en la columna: el símbolo
          // queda en el centro de la pantalla, como en la del sistema.
          : Stack(
              fit: StackFit.expand,
              children: [
                centro,
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: widget.margenInferiorMarca,
                  child: Center(
                    child: Image.asset(
                      marca,
                      width: widget.anchoMarca,
                      height: widget.altoMarca,
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}
