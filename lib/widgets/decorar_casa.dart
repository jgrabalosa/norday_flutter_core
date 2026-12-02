import 'package:flutter/widgets.dart';

import '../models/precio_tienda.dart';
import 'hoja_nori.dart';

/// La pestaña de una casilla de objetos de Decorar (T-068b2): una función pura,
/// sin BuildContext, sin notifiers ni backend. Quien monta la hoja le pasa los
/// datos y los textos.
///
/// Tarjetas, en este orden (la hoja ordena después «Nada», lo tuyo y la
/// tienda):
/// - «Nada», siempre `nada`: si hay algo puesto en el sitio, tocarla lo quita.
/// - Los objetos del inventario de ese sitio, en su orden: puesta si es el
///   puesto; si no, tuya (tocarla la pone).
/// - Los objetos del catálogo de ese sitio que no tiene y están a la venta
///   hoy: lo que se prueba, o en tienda con su precio (tocarla la prueba).
///
/// Lo mal formado (sin código, sin productoId) se salta sin lanzar. Un objeto
/// de otro sitio nunca sale.
PestanaHoja pestanaObjetosCasa({
  required String sitio, // una casilla de casillasCasa
  required List<dynamic> inventario,
  required List<dynamic> catalogo,
  required String? puesto, // casaEquipadaNotifier.value[sitio]
  required String? probando, // el código que se prueba en este sitio, o null
  required DateTime ahora,
  required String nombrePestana, // nombreCasilla(l, sitio)
  required String nombreNada, // l.hojaNada
  required String Function(String codigo, String nombreBackend) nombre,
  required Widget Function(String? codigo) dibujo, // null = «Nada»
  required VoidCallback alQuitar,
  required void Function(int productoId, String codigo) alPoner,
  required void Function(int productoId, String codigo, int precio) alProbar,
}) {
  final tarjetas = <TarjetaHoja>[
    TarjetaHoja(
      codigo: '',
      nombre: nombreNada,
      dibujo: dibujo(null),
      estado: EstadoTarjeta.nada,
      alTocar: puesto == null ? null : alQuitar,
    ),
  ];

  final tenidos = <String>{};
  for (final up in inventario) {
    final codigo = _mapa(_mapa(up)?['producto'])?['codigo'];
    if (codigo is String) tenidos.add(codigo);
  }

  for (final up in inventario) {
    final producto = _mapa(_mapa(up)?['producto']);
    if (producto == null || producto['categoria'] != sitio) continue;
    final productoId = producto['productoId'];
    final codigo = producto['codigo'];
    if (productoId is! int || codigo is! String) continue;
    final puesta = codigo == puesto;
    tarjetas.add(
      TarjetaHoja(
        codigo: codigo,
        nombre: nombre(codigo, _nombreDe(producto)),
        dibujo: dibujo(codigo),
        estado: puesta ? EstadoTarjeta.puesta : EstadoTarjeta.tuya,
        alTocar: puesta ? null : () => alPoner(productoId, codigo),
      ),
    );
  }

  for (final p in catalogo) {
    final producto = _mapa(p);
    if (producto == null || producto['categoria'] != sitio) continue;
    final productoId = producto['productoId'];
    final codigo = producto['codigo'];
    if (productoId is! int || codigo is! String) continue;
    if (tenidos.contains(codigo)) continue;
    final precio = precioEnTienda(producto, ahora);
    if (precio == null) continue;
    if (codigo == probando) {
      tarjetas.add(
        TarjetaHoja(
          codigo: codigo,
          nombre: nombre(codigo, _nombreDe(producto)),
          dibujo: dibujo(codigo),
          estado: EstadoTarjeta.probando,
        ),
      );
    } else {
      tarjetas.add(
        TarjetaHoja(
          codigo: codigo,
          nombre: nombre(codigo, _nombreDe(producto)),
          dibujo: dibujo(codigo),
          estado: EstadoTarjeta.enTienda,
          precio: precio.precio,
          alTocar: () => alProbar(productoId, codigo, precio.precio),
        ),
      );
    }
  }

  return PestanaHoja(id: sitio, nombre: nombrePestana, tarjetas: tarjetas);
}

/// Un elemento como mapa, o null si no lo es (lo mal formado se salta).
Map<dynamic, dynamic>? _mapa(Object? valor) => valor is Map ? valor : null;

String _nombreDe(Map<dynamic, dynamic> producto) {
  final nombre = producto['nombre'];
  return nombre is String ? nombre : '';
}
