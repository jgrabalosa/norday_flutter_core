import 'package:flutter/foundation.dart';

/// Qué hoja de la pantalla de Nori abrir, con qué prueba puesta (T-069a2).
enum HojaPedida { vestir, decorar }

/// Una petición de la tienda a la pantalla de Nori: «Probar» de una prenda o de
/// un objeto (o fondo) que aún no es tuyo. La pantalla de Nori abre la hoja
/// [hoja], pone su pestaña en [sitio] y prueba el objeto con [codigo], sin
/// comprar nada: la franja de compra es la que compra.
@immutable
class PeticionHojaNori {
  final HojaPedida hoja;

  /// El sitio: la categoría del producto (`Cabeza`, `Cuerpo`, `Suelo`,
  /// `Fondo`…).
  final String sitio;
  final String codigo;
  final int productoId;

  /// El precio de hoy, para la franja.
  final int precio;
  final String nombre;

  const PeticionHojaNori({
    required this.hoja,
    required this.sitio,
    required this.codigo,
    required this.productoId,
    required this.precio,
    required this.nombre,
  });
}

/// La petición pendiente. La pone la tienda al tocar «Probar» (con el escaparate
/// y `alIrANori`), y la vacía la pantalla de Nori al atenderla. Solo hay una a
/// la vez: una nueva sustituye a la anterior.
final ValueNotifier<PeticionHojaNori?> peticionHojaNoriNotifier = ValueNotifier(
  null,
);
