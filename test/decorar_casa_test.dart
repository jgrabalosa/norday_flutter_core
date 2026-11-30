import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:norday_flutter_core/theme/casa_nori.dart';
import 'package:norday_flutter_core/widgets/decorar_casa.dart';
import 'package:norday_flutter_core/widgets/hoja_nori.dart';

/// T-067b: la pestaña Fondo de Decorar. Es una función pura: aquí se prueba
/// con listas a mano, sin BuildContext ni backend.

Map<String, dynamic> _enInventario(
  int productoId,
  String codigo,
  String? categoria,
) => {
  'usuarioProductoId': productoId * 10,
  'equipado': false,
  'producto': {
    'productoId': productoId,
    'codigo': codigo,
    'categoria': ?categoria,
    'nombre': 'Nombre $codigo',
  },
};

Map<String, dynamic> _enCatalogo(
  int productoId,
  String codigo,
  String? categoria, {
  int precio = 1000,
  List<Map<String, dynamic>>? ofertas,
}) => {
  'productoId': productoId,
  'codigo': codigo,
  'categoria': ?categoria,
  'nombre': 'Nombre $codigo',
  'precio': precio,
  'ofertas': ?ofertas,
};

final DateTime _hoy = DateTime(2026, 11, 30, 12);

Widget _dibujo(String? codigo) =>
    SizedBox(key: ValueKey('dibujo_${codigo ?? 'noche'}'), width: 8, height: 8);

String _nombre(String codigo, String nombreBackend) =>
    'N[$codigo|$nombreBackend]';

PestanaHoja _pestana({
  List<dynamic> inventario = const [],
  List<dynamic> catalogo = const [],
  String? puesto,
  String? probando,
  VoidCallback? alQuitar,
  void Function(int, String)? alPoner,
  void Function(int, String, int)? alProbar,
}) => pestanaFondo(
  inventario: inventario,
  catalogo: catalogo,
  puesto: puesto,
  probando: probando,
  ahora: _hoy,
  nombrePestana: 'Fondo',
  nombreNoche: 'Noche',
  nombre: _nombre,
  dibujo: _dibujo,
  alQuitar: alQuitar ?? () {},
  alPoner: alPoner ?? (_, _) {},
  alProbar: alProbar ?? (_, _, _) {},
);

TarjetaHoja _tarjeta(PestanaHoja p, String codigo) =>
    p.tarjetas.firstWhere((t) => t.codigo == codigo);

void main() {
  group('pestanaFondo', () {
    test('id y nombre de la pestaña', () {
      final p = _pestana();
      expect(p.id, sitioFondo);
      expect(p.nombre, 'Fondo');
    });

    test('sin nada puesto: Noche es puesta y va primera', () {
      final p = _pestana(
        inventario: [_enInventario(40, 'FONDO_ATARDECER', 'Fondo')],
      );
      final noche = _tarjeta(p, '');
      expect(noche.estado, EstadoTarjeta.puesta);
      expect(noche.nombre, 'Noche');
      expect(p.ordenadas.first.codigo, '');
    });

    test('con Atardecer puesto (en el inventario): Noche es tuya y '
        'Atardecer, puesta', () {
      final p = _pestana(
        inventario: [_enInventario(40, 'FONDO_ATARDECER', 'Fondo')],
        puesto: 'FONDO_ATARDECER',
      );
      expect(_tarjeta(p, '').estado, EstadoTarjeta.tuya);
      expect(_tarjeta(p, 'FONDO_ATARDECER').estado, EstadoTarjeta.puesta);
      expect(_tarjeta(p, 'FONDO_ATARDECER').alTocar, isNull);
    });

    test('Lluvia en el catálogo y no en el inventario sale enTienda con '
        'su precio, al final', () {
      final p = _pestana(
        inventario: [_enInventario(40, 'FONDO_ATARDECER', 'Fondo')],
        puesto: 'FONDO_ATARDECER',
        catalogo: [_enCatalogo(41, 'FONDO_LLUVIA', 'Fondo')],
      );
      final lluvia = _tarjeta(p, 'FONDO_LLUVIA');
      expect(lluvia.estado, EstadoTarjeta.enTienda);
      expect(lluvia.precio, 1000);
      expect(p.ordenadas.last.codigo, 'FONDO_LLUVIA');
    });

    test('con probando: el fondo que se prueba sale probando, no enTienda', () {
      final p = _pestana(
        catalogo: [_enCatalogo(41, 'FONDO_LLUVIA', 'Fondo')],
        probando: 'FONDO_LLUVIA',
      );
      expect(_tarjeta(p, 'FONDO_LLUVIA').estado, EstadoTarjeta.probando);
    });

    test('un fondo de la tienda que hoy no está a la venta no sale', () {
      final p = _pestana(
        catalogo: [
          _enCatalogo(
            41,
            'FONDO_LLUVIA',
            'Fondo',
            ofertas: [
              {'desde': '2027-01-01', 'hasta': '2027-02-01', 'precio': 500},
            ],
          ),
        ],
      );
      expect(p.tarjetas.map((t) => t.codigo), ['']);
    });

    test('los callbacks reciben los datos correctos', () {
      final quitados = <int>[];
      final puestos = <(int, String)>[];
      final probados = <(int, String, int)>[];
      final p = _pestana(
        inventario: [
          _enInventario(40, 'FONDO_ATARDECER', 'Fondo'),
          _enInventario(42, 'FONDO_NOCHE_ESTRELLADA', 'Fondo'),
        ],
        catalogo: [_enCatalogo(41, 'FONDO_LLUVIA', 'Fondo', precio: 700)],
        puesto: 'FONDO_ATARDECER',
        alQuitar: () => quitados.add(1),
        alPoner: (id, c) => puestos.add((id, c)),
        alProbar: (id, c, precio) => probados.add((id, c, precio)),
      );

      _tarjeta(p, '').alTocar!();
      expect(quitados, [1]);
      expect(_tarjeta(p, 'FONDO_ATARDECER').alTocar, isNull);
      _tarjeta(p, 'FONDO_NOCHE_ESTRELLADA').alTocar!();
      expect(puestos, [(42, 'FONDO_NOCHE_ESTRELLADA')]);
      _tarjeta(p, 'FONDO_LLUVIA').alTocar!();
      expect(probados, [(41, 'FONDO_LLUVIA', 700)]);
    });

    test('Noche puesta no tiene acción de quitar', () {
      final p = _pestana();
      expect(_tarjeta(p, '').alTocar, isNull);
    });

    test('una prenda del inventario o del catálogo no sale', () {
      final p = _pestana(
        inventario: [
          _enInventario(2, 'PRENDA_GORRO_LANA', 'Cabeza'),
          _enInventario(40, 'FONDO_ATARDECER', 'Fondo'),
        ],
        catalogo: [
          _enCatalogo(3, 'PRENDA_BUFANDA', 'Cuerpo'),
          _enCatalogo(41, 'FONDO_LLUVIA', 'Fondo'),
        ],
      );
      expect(p.tarjetas.map((t) => t.codigo), [
        '',
        'FONDO_ATARDECER',
        'FONDO_LLUVIA',
      ]);
    });

    test('lo mal formado se salta sin lanzar', () {
      final p = _pestana(
        inventario: [
          {
            'producto': {'productoId': 40, 'categoria': 'Fondo'},
          },
          {
            'producto': {'codigo': 'FONDO_ATARDECER', 'categoria': 'Fondo'},
          },
          {'producto': 'basura'},
          'basura',
          _enInventario(43, 'FONDO_BUENO', 'Fondo'),
        ],
        catalogo: [
          {'codigo': 'FONDO_SIN_ID', 'categoria': 'Fondo', 'precio': 1},
          {'productoId': 44, 'categoria': 'Fondo', 'precio': 1},
          'basura',
        ],
      );
      expect(p.tarjetas.map((t) => t.codigo), ['', 'FONDO_BUENO']);
    });

    test('el orden es Noche, tuyos y luego la tienda', () {
      final p = _pestana(
        inventario: [
          _enInventario(40, 'FONDO_ATARDECER', 'Fondo'),
          _enInventario(42, 'FONDO_NOCHE_ESTRELLADA', 'Fondo'),
        ],
        catalogo: [
          _enCatalogo(41, 'FONDO_LLUVIA', 'Fondo'),
          _enCatalogo(43, 'FONDO_NIEBLA', 'Fondo'),
        ],
        puesto: 'FONDO_NOCHE_ESTRELLADA',
      );
      expect(p.ordenadas.map((t) => t.codigo), [
        '',
        'FONDO_ATARDECER',
        'FONDO_NOCHE_ESTRELLADA',
        'FONDO_LLUVIA',
        'FONDO_NIEBLA',
      ]);
    });
  });
}
