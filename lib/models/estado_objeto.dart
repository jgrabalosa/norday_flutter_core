import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../l10n/norday_core_localizations.dart';
import '../theme/app_theme.dart';

/// Los estados en que puede estar un objeto (prenda, fondo, comida, tema).
enum TipoEstadoObjeto { nada, equipado, probando, tuyo, aLaVenta, teFaltan }

/// El estado de un objeto: una sola lista, con un solo texto y un solo color
/// cada uno, para la tienda, las hojas del cuarto y Apariencia (D-95).
@immutable
class EstadoObjeto {
  final TipoEstadoObjeto tipo;

  /// Con aLaVenta y teFaltan: el precio (0 = gratis).
  final int precio;

  /// Con tuyo: cuántos tiene (con 1 o más, «×N»; el lector dice «Tienes N»).
  final int cantidad;

  /// Con teFaltan: cuántas monedas faltan.
  final int faltan;

  /// Con aLaVenta (y teFaltan): hasta cuándo está a la venta (temporada).
  final DateTime? hasta;

  const EstadoObjeto(
    this.tipo, {
    this.precio = 0,
    this.cantidad = 0,
    this.faltan = 0,
    this.hasta,
  });

  /// El estado de un objeto a partir de lo que se sabe de él. Por orden:
  /// probando > equipado > tuyo > a la venta (si llega el saldo o es gratis)
  /// > te faltan.
  factory EstadoObjeto.de({
    required int precio,
    required int saldo,
    bool tuyo = false,
    bool equipado = false,
    bool probando = false,
    int cantidad = 0,
    DateTime? hasta,
  }) {
    if (probando) return const EstadoObjeto(TipoEstadoObjeto.probando);
    if (equipado) return const EstadoObjeto(TipoEstadoObjeto.equipado);
    if (tuyo) return EstadoObjeto(TipoEstadoObjeto.tuyo, cantidad: cantidad);
    if (precio == 0 || saldo >= precio) {
      return EstadoObjeto(
        TipoEstadoObjeto.aLaVenta,
        precio: precio,
        hasta: hasta,
      );
    }
    return EstadoObjeto(
      TipoEstadoObjeto.teFaltan,
      precio: precio,
      faltan: precio - saldo,
      hasta: hasta,
    );
  }

  /// El texto del estado, en el idioma [locale].
  String texto(NordayCoreLocalizations l, String locale) =>
      _texto(l, locale, lector: false);

  /// El texto para el lector de pantalla: igual que [texto], pero con una
  /// cantidad dice «Tienes N» (un «por dos» no se entiende).
  String textoLector(NordayCoreLocalizations l, String locale) =>
      _texto(l, locale, lector: true);

  /// Igual que [texto], pero sin la fecha («hasta el…»).
  String textoCorto(NordayCoreLocalizations l, String locale) =>
      _texto(l, locale, lector: false, conFecha: false);

  String _texto(
    NordayCoreLocalizations l,
    String locale, {
    required bool lector,
    bool conFecha = true,
  }) {
    final base = switch (tipo) {
      TipoEstadoObjeto.nada => l.objetoNada,
      TipoEstadoObjeto.equipado => l.objetoEquipado,
      TipoEstadoObjeto.probando => l.objetoProbando,
      TipoEstadoObjeto.tuyo =>
        cantidad >= 1
            ? (lector ? l.objetoTienes(cantidad) : l.objetoPor(cantidad))
            : l.objetoTuyo,
      TipoEstadoObjeto.aLaVenta =>
        precio == 0 ? l.objetoGratis : l.objetoPrecio(precio),
      TipoEstadoObjeto.teFaltan => l.objetoTeFaltan(faltan),
    };
    final h = hasta;
    final llevaFecha =
        conFecha &&
        h != null &&
        (tipo == TipoEstadoObjeto.aLaVenta ||
            tipo == TipoEstadoObjeto.teFaltan);
    return llevaFecha
        ? l.objetoConFecha(base, DateFormat.MMMd(locale).format(h))
        : base;
  }

  /// El color del texto del estado.
  Color color(TokensContextuales t) => switch (tipo) {
    TipoEstadoObjeto.equipado || TipoEstadoObjeto.probando => t.successText,
    TipoEstadoObjeto.aLaVenta => precio > 0 ? t.pointsText : t.successText,
    TipoEstadoObjeto.tuyo ||
    TipoEstadoObjeto.teFaltan ||
    TipoEstadoObjeto.nada => t.textMuted,
  };

  /// Equipado o probando: la tarjeta lleva el filo de color.
  bool get destacado =>
      tipo == TipoEstadoObjeto.equipado || tipo == TipoEstadoObjeto.probando;

  /// Solo probando: su filo es discontinuo (se dibuja en `TarjetaObjeto`).
  bool get filoDiscontinuo => tipo == TipoEstadoObjeto.probando;

  /// Va con el icono de monedas.
  bool get conMoneda =>
      (tipo == TipoEstadoObjeto.aLaVenta && precio > 0) ||
      tipo == TipoEstadoObjeto.teFaltan;

  @override
  bool operator ==(Object other) =>
      other is EstadoObjeto &&
      other.tipo == tipo &&
      other.precio == precio &&
      other.cantidad == cantidad &&
      other.faltan == faltan &&
      other.hasta == hasta;

  @override
  int get hashCode => Object.hash(tipo, precio, cantidad, faltan, hasta);
}
