import 'package:flutter/material.dart';

import '../../l10n/norday_core_localizations.dart';
import '../../models/estado_objeto.dart';
import '../../theme/app_theme.dart';
import '../../theme/identidades_paleta.dart';
import '../superficie_identidad.dart';

/// La tarjeta de un objeto (D-95): dibujo, nombre, estado y, si hay, detalle.
/// Hoy solo el tamaño [TarjetaObjeto.compacta], el de las hojas del cuarto; el
/// de rejilla llegará cuando lo use la Tienda.
///
/// Equipado lleva el filo continuo de color; probando, el mismo filo pero
/// discontinuo, siguiendo la forma de la identidad (redondeada, achaflanada o
/// en píldora).
class TarjetaObjeto extends StatelessWidget {
  /// Con ella se forman las claves `tarjeta_$clave` y `punto_$clave`.
  final String clave;
  final String nombre;
  final Widget dibujo;
  final EstadoObjeto estado;
  final String? detalle;

  /// Si viene, TalkBack lo lee en lugar de [detalle].
  final String? detalleLector;

  /// Lleva el punto de «nuevo».
  final bool nueva;

  /// Una acción en curso: no deja tocar y muestra el progreso.
  final bool ocupada;
  final VoidCallback? alTocar;

  const TarjetaObjeto.compacta({
    super.key,
    required this.clave,
    required this.nombre,
    required this.dibujo,
    required this.estado,
    this.detalle,
    this.detalleLector,
    this.nueva = false,
    this.ocupada = false,
    this.alTocar,
  });

  @override
  Widget build(BuildContext context) {
    final l = NordayCoreLocalizations.of(context)!;
    final t = tokens(context);
    final id = identidad(context);
    final estilo = Theme.of(context).textTheme;
    final textoEstado = estado.texto(
      l,
      Localizations.localeOf(context).toString(),
    );
    final textoLector = estado.textoLector(
      l,
      Localizations.localeOf(context).toString(),
    );
    final destacada = estado.destacado;
    final discontinuo = estado.filoDiscontinuo;
    final toque = ocupada ? null : alTocar;
    final etiqueta = [
      nombre,
      textoLector,
      ?(detalleLector ?? detalle),
      if (nueva) l.hojaNuevo,
    ].join(', ');
    return Semantics(
      button: true,
      enabled: toque != null,
      selected: destacada,
      label: etiqueta,
      onTap: toque,
      child: ExcludeSemantics(
        child: ConstrainedBox(
          constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
          child: Stack(
            fit: StackFit.expand,
            children: [
              SuperficieIdentidad(
                key: ValueKey('tarjeta_$clave'),
                onTap: toque,
                relleno: const EdgeInsets.all(6),
                filo: destacada && !discontinuo
                    ? BorderSide(color: t.primaryTrazo, width: 2)
                    : null,
                child: Column(
                  children: [
                    Expanded(child: Center(child: dibujo)),
                    Text(
                      nombre,
                      style: estilo.labelMedium,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      textoEstado,
                      style: estilo.labelSmall?.copyWith(
                        color: estado.color(t),
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (detalle != null)
                      Text(
                        detalle!,
                        style: estilo.labelSmall?.copyWith(color: t.textMuted),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                  ],
                ),
              ),
              if (discontinuo)
                Positioned.fill(
                  child: IgnorePointer(
                    child: CustomPaint(
                      key: ValueKey('filo_discontinuo_$clave'),
                      painter: PintorFiloDiscontinuo(
                        forma: formaIdentidad(id, radio: id.radioSecundario),
                        color: t.primaryTrazo,
                      ),
                    ),
                  ),
                ),
              if (nueva)
                Positioned(
                  top: 6,
                  right: 6,
                  child: Container(
                    key: ValueKey('punto_$clave'),
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: t.primaryTrazo,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
              if (ocupada)
                const Positioned.fill(
                  child: Center(
                    child: SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Pinta el contorno de una forma de identidad a trazos de 6 con huecos de 4,
/// de grosor 2, dentro de la caja.
class PintorFiloDiscontinuo extends CustomPainter {
  final ShapeBorder forma;
  final Color color;
  static const double trazo = 6;
  static const double hueco = 4;
  static const double grosor = 2;

  const PintorFiloDiscontinuo({required this.forma, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    // Medio grosor hacia dentro, como el filo continuo.
    final caja = (Offset.zero & size).deflate(grosor / 2);
    if (caja.isEmpty) return;
    final contorno = forma.getOuterPath(caja);
    final pincel = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = grosor;
    for (final m in contorno.computeMetrics()) {
      var d = 0.0;
      while (d < m.length) {
        final fin = d + trazo < m.length ? d + trazo : m.length;
        canvas.drawPath(m.extractPath(d, fin), pincel);
        d += trazo + hueco;
      }
    }
  }

  @override
  bool shouldRepaint(PintorFiloDiscontinuo viejo) =>
      viejo.forma != forma || viejo.color != color;
}
