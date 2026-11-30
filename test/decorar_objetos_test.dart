import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:norday_flutter_core/widgets/decorar_casa.dart';
import 'package:norday_flutter_core/widgets/hoja_nori.dart';

/// T-068b2: la pestaña de un sitio de objetos de Decorar (`pestanaObjetosCasa`).
/// Función pura: aquí se prueba con listas a mano, sin BuildContext ni backend.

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
}) => {
  'productoId': productoId,
  'codigo': codigo,
  'categoria': ?categoria,
  'nombre': 'Nombre $codigo',
  'precio': precio,
};

final DateTime _hoy = DateTime(2026, 11, 30, 12);

Widget _dibujo(String? codigo) =>
    SizedBox(key: ValueKey('dibujo_${codigo ?? 'nada'}'), width: 8, height: 8);

String _nombre(String codigo, String nombreBackend) =>
    'N[$codigo|$nombreBackend]';

PestanaHoja _pestana({
  String sitio = 'Suelo',
  List<dynamic> inventario = const [],
  List<dynamic> catalogo = const [],
  String? puesto,
  String? probando,
  VoidCallback? alQuitar,
  void Function(int, String)? alPoner,
  void Function(int, String, int)? alProbar,
}) => pestanaObjetosCasa(
  sitio: sitio,
  inventario: inventario,
  catalogo: catalogo,
  puesto: puesto,
  probando: probando,
  ahora: _hoy,
  nombrePestana: sitio,
  nombreNada: 'Nada',
  nombre: _nombre,
  dibujo: _dibujo,
  alQuitar: alQuitar ?? () {},
  alPoner: alPoner ?? (_, _) {},
  alProbar: alProbar ?? (_, _, _) {},
);

TarjetaHoja _tarjeta(PestanaHoja p, String codigo) =>
    p.tarjetas.firstWhere((t) => t.codigo == codigo);

void main() {
  group('pestanaObjetosCasa', () {
    test('«Nada» va primera, siempre en estado nada', () {
      final p = _pestana(
        inventario: [_enInventario(30, 'OBJETO_COJIN_GRANDE', 'Suelo')],
        puesto: 'OBJETO_COJIN_GRANDE',
      );
      expect(p.tarjetas.first.codigo, '');
      expect(p.tarjetas.first.estado, EstadoTarjeta.nada);
    });

    test('«Nada» toca alQuitar solo si hay algo puesto', () {
      var quitados = 0;
      final vacia = _pestana(alQuitar: () => quitados++);
      expect(vacia.tarjetas.first.alTocar, isNull);

      final conAlgo = _pestana(
        puesto: 'OBJETO_COJIN_GRANDE',
        alQuitar: () => quitados++,
      );
      conAlgo.tarjetas.first.alTocar!();
      expect(quitados, 1);
    });

    test('lo tuyo del sitio: puesta si es el puesto, tuya si no', () {
      final p = _pestana(
        inventario: [
          _enInventario(30, 'OBJETO_COJIN_GRANDE', 'Suelo'),
          _enInventario(31, 'OBJETO_ALFOMBRA_REDONDA', 'Suelo'),
        ],
        puesto: 'OBJETO_COJIN_GRANDE',
      );
      expect(_tarjeta(p, 'OBJETO_COJIN_GRANDE').estado, EstadoTarjeta.puesta);
      expect(_tarjeta(p, 'OBJETO_COJIN_GRANDE').alTocar, isNull);
      expect(_tarjeta(p, 'OBJETO_ALFOMBRA_REDONDA').estado, EstadoTarjeta.tuya);
    });

    test('tocar uno tuyo lo pone con su productoId y su código', () {
      int? id;
      String? codigo;
      final p = _pestana(
        inventario: [_enInventario(31, 'OBJETO_ALFOMBRA_REDONDA', 'Suelo')],
        alPoner: (productoId, c) {
          id = productoId;
          codigo = c;
        },
      );
      _tarjeta(p, 'OBJETO_ALFOMBRA_REDONDA').alTocar!();
      expect(id, 31);
      expect(codigo, 'OBJETO_ALFOMBRA_REDONDA');
    });

    test('lo de la tienda va al final, con su precio; tocarla la prueba', () {
      int? id;
      int? precio;
      final p = _pestana(
        inventario: [_enInventario(30, 'OBJETO_COJIN_GRANDE', 'Suelo')],
        catalogo: [_enCatalogo(40, 'OBJETO_BONSAI', 'Suelo', precio: 250)],
        alProbar: (productoId, _, pr) {
          id = productoId;
          precio = pr;
        },
      );
      expect(p.tarjetas.last.codigo, 'OBJETO_BONSAI');
      expect(p.tarjetas.last.estado, EstadoTarjeta.enTienda);
      expect(p.tarjetas.last.precio, 250);
      p.tarjetas.last.alTocar!();
      expect(id, 40);
      expect(precio, 250);
    });

    test('lo que se prueba sale sin precio y sin tocar', () {
      final p = _pestana(
        catalogo: [_enCatalogo(40, 'OBJETO_BONSAI', 'Suelo', precio: 250)],
        probando: 'OBJETO_BONSAI',
      );
      final t = _tarjeta(p, 'OBJETO_BONSAI');
      expect(t.estado, EstadoTarjeta.probando);
      expect(t.alTocar, isNull);
    });

    test('un objeto ya tenido no sale como tienda', () {
      final p = _pestana(
        inventario: [_enInventario(40, 'OBJETO_BONSAI', 'Suelo')],
        catalogo: [_enCatalogo(40, 'OBJETO_BONSAI', 'Suelo')],
      );
      expect(
        p.tarjetas.where((t) => t.codigo == 'OBJETO_BONSAI'),
        hasLength(1),
      );
      expect(_tarjeta(p, 'OBJETO_BONSAI').estado, EstadoTarjeta.tuya);
    });

    test('un objeto de otro sitio nunca sale, ni una prenda', () {
      final p = _pestana(
        inventario: [
          _enInventario(30, 'OBJETO_LAMPARA_PIE', 'Derecha'),
          _enInventario(31, 'PRENDA_GORRO_LANA', 'Cabeza'),
        ],
        catalogo: [_enCatalogo(40, 'OBJETO_MONSTERA', 'Izquierda')],
      );
      expect(p.tarjetas.map((t) => t.codigo), ['']);
    });

    test('lo mal formado se salta sin lanzar', () {
      final p = _pestana(
        inventario: [
          {'producto': 'roto'},
          {
            'producto': {'codigo': 'OBJETO_BONSAI', 'categoria': 'Suelo'},
          },
          _enInventario(31, 'OBJETO_ALFOMBRA_REDONDA', 'Suelo'),
        ],
        catalogo: [
          {'codigo': 'OBJETO_X', 'categoria': 'Suelo'},
          42,
        ],
      );
      expect(p.tarjetas.map((t) => t.codigo), ['', 'OBJETO_ALFOMBRA_REDONDA']);
    });
  });
}
