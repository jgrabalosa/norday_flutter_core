import 'package:flutter/widgets.dart';

import 'hoja_nori.dart';

/// La pestaña de una casilla de objetos de Decorar (T-068b2): una función pura,
/// sin BuildContext, sin notifiers ni backend. Quien monta la hoja le pasa los
/// datos y los textos.
///
/// Tarjetas, en este orden (la hoja ordena después «Nada» y lo tuyo):
/// - «Nada», siempre `nada`: si hay algo puesto en el sitio, tocarla lo quita.
/// - Los objetos del inventario de ese sitio, en su orden: puesta si es el
///   puesto; si no, tuya (tocarla la pone).
///
/// Lo que no tienes no sale (T-155): se compra en la Tienda. Con [tienda], la
/// pestaña acaba en la tarjeta que lleva a ella.
///
/// Lo mal formado (sin código, sin productoId) se salta sin lanzar. Un objeto
/// de otro sitio nunca sale.
PestanaHoja pestanaObjetosCasa({
  required String sitio, // una casilla de casillasCasa
  required List<dynamic> inventario,
  required String? puesto, // casaEquipadaNotifier.value[sitio]
  required String nombrePestana, // nombreCasilla(l, sitio)
  required String nombreNada, // l.hojaNada
  required String Function(String codigo, String nombreBackend) nombre,
  required Widget Function(String? codigo) dibujo, // null = «Nada»
  required VoidCallback alQuitar,
  required void Function(int productoId, String codigo) alPoner,
  TarjetaATienda? tienda,
  AvisoPestana? aviso, // no disponible (T-176): sin aviso, se puede poner
  // Con false no sale la tarjeta «Nada» (pared, suelo y techo, H30).
  bool conNada = true,
}) {
  final tarjetas = <TarjetaHoja>[
    if (conNada)
      TarjetaHoja(
        codigo: '',
        nombre: nombreNada,
        dibujo: dibujo(null),
        estado: EstadoTarjeta.nada,
        alTocar: puesto == null ? null : alQuitar,
      ),
  ];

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
        alTocar: puesta || aviso != null
            ? null
            : () => alPoner(productoId, codigo),
      ),
    );
  }

  return PestanaHoja(
    id: sitio,
    nombre: nombrePestana,
    tarjetas: tarjetas,
    tienda: tienda,
    aviso: aviso,
  );
}

/// Un elemento como mapa, o null si no lo es (lo mal formado se salta).
Map<dynamic, dynamic>? _mapa(Object? valor) => valor is Map ? valor : null;

String _nombreDe(Map<dynamic, dynamic> producto) {
  final nombre = producto['nombre'];
  return nombre is String ? nombre : '';
}
