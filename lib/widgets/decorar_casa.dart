import 'package:flutter/widgets.dart';

import '../models/precio_tienda.dart';
import '../theme/casa_nori.dart';
import 'hoja_nori.dart';

/// La pestaña Fondo de Decorar: una función pura, sin BuildContext, sin
/// notifiers ni backend. Quien monta la hoja le pasa los datos y los textos.
///
/// Tarjetas, en este orden (la hoja ordena después «Nada», lo tuyo y la
/// tienda):
/// - «Noche», la noche de serie (código vacío): puesta si no hay fondo.
/// - Los fondos del inventario, en su orden: puesta si es el puesto; si no, tuya.
/// - Los fondos del catálogo que no tiene y están a la venta hoy: lo que se
///   prueba, o en tienda con su precio.
///
/// Lo mal formado (sin código, sin productoId) se salta sin lanzar.
PestanaHoja pestanaFondo({
  required List<dynamic> inventario,
  required List<dynamic> catalogo,
  required String? puesto, // casaEquipadaNotifier.value['Fondo']
  required String? probando, // el código que se prueba, o null
  required DateTime ahora,
  required String nombrePestana, // l.casaSitioFondo
  required String nombreNoche, // l.casaFondoNoche
  required String Function(String codigo, String nombreBackend) nombre,
  required Widget Function(String? codigo) dibujo, // null = Noche
  required VoidCallback alQuitar,
  required void Function(int productoId, String codigo) alPoner,
  required void Function(int productoId, String codigo, int precio) alProbar,
}) {
  final tarjetas = <TarjetaHoja>[
    TarjetaHoja(
      codigo: '',
      nombre: nombreNoche,
      dibujo: dibujo(null),
      estado: puesto == null ? EstadoTarjeta.puesta : EstadoTarjeta.tuya,
      alTocar: puesto == null ? null : alQuitar,
    ),
  ];

  // Los códigos que ya tiene el usuario (de cualquier categoría): lo que está
  // en el inventario no se ofrece como tienda.
  final tenidos = <String>{};
  for (final up in inventario) {
    final producto = _mapa(up)?['producto'];
    final codigo = _mapa(producto)?['codigo'];
    if (codigo is String) tenidos.add(codigo);
  }

  for (final up in inventario) {
    final producto = _mapa(_mapa(up)?['producto']);
    if (producto == null || producto['categoria'] != sitioFondo) continue;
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
    if (producto == null || producto['categoria'] != sitioFondo) continue;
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

  return PestanaHoja(id: sitioFondo, nombre: nombrePestana, tarjetas: tarjetas);
}

/// Un elemento como mapa, o null si no lo es (lo mal formado se salta).
Map<dynamic, dynamic>? _mapa(Object? valor) => valor is Map ? valor : null;

String _nombreDe(Map<dynamic, dynamic> producto) {
  final nombre = producto['nombre'];
  return nombre is String ? nombre : '';
}
