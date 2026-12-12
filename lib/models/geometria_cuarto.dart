import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';

import 'cuarto_nori.dart';

/// Lo que asoma como mínimo de la hoja (su pestaña), en píxeles de la
/// pantalla de referencia. Con `hoja_desde_px` del JSON da el alto mínimo con
/// el que el cuarto cabe entero.
const double kPestanaMinimaHoja = 96.0;

/// Dónde cae cada pieza del cuarto en una pantalla concreta, en píxeles de esa
/// pantalla. Es una función pura de las casillas del JSON y del tamaño.
@immutable
class GeometriaCuarto {
  /// La pantalla para la que se calculó.
  final Size pantalla;

  /// Escala respecto a la pantalla de referencia: normalmente la fija el
  /// ancho; en una pantalla muy corta (tablet, plegable) la fija el alto.
  final double k;

  /// Cuánto se desplaza el cuarto a la derecha para quedar centrado (0 si el
  /// ancho manda).
  final double desplazamientoX;

  /// El cuarto entero (borde de arriba y tamaño del JSON, por `k`).
  final Rect cuarto;

  /// El rectángulo de cada casilla.
  final Map<String, Rect> casillas;

  /// Los rectángulos de `techo`, `pared` y `suelo`. Siempre llegan a los dos
  /// bordes de la pantalla.
  final Map<String, Rect> fondos;

  /// El hueco del cristal de la ventana (donde se ve el exterior), o `null`.
  final Rect? exterior;

  /// Dónde está la línea pared/suelo.
  final double lineaSuelo;

  /// La zona de los 5 botones redondos.
  final Rect botones;

  /// Desde el borde de arriba de la hoja hasta abajo.
  final Rect hoja;

  const GeometriaCuarto._({
    required this.pantalla,
    required this.k,
    required this.desplazamientoX,
    required this.cuarto,
    required this.casillas,
    required this.fondos,
    required this.exterior,
    required this.lineaSuelo,
    required this.botones,
    required this.hoja,
  });

  /// Calcula la geometría de [casillas] en una [pantalla].
  ///
  /// - `k = min(ancho / ancho_ref, alto / (hoja_desde + pestaña mínima))` y,
  ///   solo si [altoMinimoHoja] > 0, también `(alto − altoMinimoHoja) /
  ///   hoja_desde`: así la hoja asoma al menos [altoMinimoHoja] píxeles de
  ///   pantalla (los de la hoja plegada de la pestaña de Nori).
  /// - El cuarto se ancla arriba y, si manda el alto, queda centrado.
  /// - La hoja asoma siempre `alto_ref − hoja_desde` (·k) si sobra alto: su
  ///   borde sube, los botones suben con ella y el suelo la acompaña.
  /// - Si falta alto, la hoja asoma menos, nunca menos de su pestaña.
  /// - Con [altoHojaFijo] > 0 la hoja asoma exactamente eso (px de pantalla),
  ///   `k` se limita también a `(alto − altoHojaFijo) / hoja_desde`, y los
  ///   botones y el suelo bajan con ella. Con 0 todo sale como antes.
  static GeometriaCuarto calcular(
    CasillasCuarto casillas,
    Size pantalla, {
    double altoMinimoHoja = 0,
    double altoHojaFijo = 0,
  }) {
    final ancho = math.max(0.0, pantalla.width);
    final alto = math.max(0.0, pantalla.height);
    final refAncho = casillas.pantallaRef.width;
    final refAlto = casillas.pantallaRef.height;
    final desde = casillas.hojaDesdePx;

    var k = math.min(ancho / refAncho, alto / (desde + kPestanaMinimaHoja));
    if (altoMinimoHoja > 0) {
      k = math.min(k, (alto - altoMinimoHoja) / desde);
    }
    if (altoHojaFijo > 0) {
      k = math.min(k, math.max(0.0, alto - altoHojaFijo) / desde);
    }
    k = math.max(0.0, k);
    final despX = math.max(0.0, (ancho - refAncho * k) / 2);

    // La hoja asoma lo de la referencia si sobra alto; si no, desde su sitio.
    // Con [altoHojaFijo] asoma exactamente eso, en píxeles de pantalla.
    final hojaArriba = altoHojaFijo > 0
        ? math.max(desde * k, alto - altoHojaFijo)
        : math.max(desde * k, alto - (refAlto - desde) * k);
    final subida = hojaArriba - desde * k;

    final cuartoAncho = casillas.cuartoPx.width;
    final cuartoAlto = casillas.cuartoPx.height;
    final cuartoArriba = casillas.cuartoArribaPx;

    Rect casilla(CasillaCuarto c) => Rect.fromLTRB(
      despX + c.x0 * cuartoAncho * k,
      (cuartoArriba + c.y0 * cuartoAlto) * k,
      despX + c.x1 * cuartoAncho * k,
      (cuartoArriba + c.y1 * cuartoAlto) * k,
    );

    final rects = {for (final c in casillas.casillas.values) c.id: casilla(c)};

    final fondos = <String, Rect>{};
    for (final f in casillas.fondos.values) {
      final px = f.px;
      if (px == null) continue;
      // El suelo llega hasta la hoja más lo que el JSON pasa de su borde.
      final abajo = f.id == 'suelo'
          ? hojaArriba + math.max(0.0, px.bottom - desde) * k
          : px.bottom * k;
      fondos[f.id] = Rect.fromLTRB(
        0,
        px.top * k,
        ancho,
        math.max(px.top * k, abajo),
      );
    }

    Rect? exterior;
    final ventana = casillas.casillas['ventana'];
    final cristal = ventana?.cristalFraccion;
    if (ventana != null && cristal != null) {
      final r = rects[ventana.id]!;
      exterior = Rect.fromLTRB(
        r.left + cristal.left * r.width,
        r.top + cristal.top * r.height,
        r.left + cristal.right * r.width,
        r.top + cristal.bottom * r.height,
      );
    }

    return GeometriaCuarto._(
      pantalla: Size(ancho, alto),
      k: k,
      desplazamientoX: despX,
      cuarto: Rect.fromLTWH(
        despX,
        cuartoArriba * k,
        cuartoAncho * k,
        cuartoAlto * k,
      ),
      casillas: Map.unmodifiable(rects),
      fondos: Map.unmodifiable(fondos),
      exterior: exterior,
      lineaSuelo: (cuartoArriba + casillas.lineaParedSuelo * cuartoAlto) * k,
      botones: Rect.fromLTRB(
        0,
        casillas.botonesDesde * k + subida,
        ancho,
        casillas.botonesHasta * k + subida,
      ),
      hoja: Rect.fromLTRB(0, hojaArriba, ancho, math.max(hojaArriba, alto)),
    );
  }
}
