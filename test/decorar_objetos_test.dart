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

Widget _dibujo(String? codigo) =>
    SizedBox(key: ValueKey('dibujo_${codigo ?? 'nada'}'), width: 8, height: 8);

String _nombre(String codigo, String nombreBackend) =>
    'N[$codigo|$nombreBackend]';

PestanaHoja _pestana({
  String sitio = 'Suelo',
  List<dynamic> inventario = const [],
  String? puesto,
  VoidCallback? alQuitar,
  void Function(int, String)? alPoner,
  TarjetaATienda? tienda,
}) => pestanaObjetosCasa(
  sitio: sitio,
  inventario: inventario,
  puesto: puesto,
  nombrePestana: sitio,
  nombreNada: 'Nada',
  nombre: _nombre,
  dibujo: _dibujo,
  alQuitar: alQuitar ?? () {},
  alPoner: alPoner ?? (_, _) {},
  tienda: tienda,
);

TarjetaHoja _tarjeta(PestanaHoja p, String codigo) =>
    p.tarjetas.firstWhere((t) => t.codigo == codigo);

void main() {
  group('pestanaObjetosCasa: no disponible (T-176)', () {
    test('con aviso, las tarjetas no se pueden tocar y «Nada» sigue igual', () {
      var avisos = 0;
      final p = pestanaObjetosCasa(
        sitio: 'despertador',
        inventario: [_enInventario(30, 'OBJETO_DESPERTADOR_A', 'despertador')],
        puesto: 'OBJETO_DESPERTADOR_A',
        nombrePestana: 'Despertador',
        nombreNada: 'Nada',
        nombre: _nombre,
        dibujo: _dibujo,
        alQuitar: () {},
        alPoner: (_, _) {},
        aviso: AvisoPestana(
          texto: 'Necesita una mesilla',
          enlace: 'Ir a Mesilla',
          alTocarEnlace: () => avisos++,
        ),
      );
      expect(p.aviso, isNotNull);
      expect(p.aviso!.texto, 'Necesita una mesilla');
      expect(_tarjeta(p, 'OBJETO_DESPERTADOR_A').alTocar, isNull);
      expect(p.tarjetas.first.alTocar, isNotNull);
      p.aviso!.alTocarEnlace();
      expect(avisos, 1);
    });

    test('un despertador tuyo sin aviso se puede poner', () {
      final p = _pestana(
        sitio: 'despertador',
        inventario: [_enInventario(30, 'OBJETO_DESPERTADOR_A', 'despertador')],
      );
      expect(p.aviso, isNull);
      expect(_tarjeta(p, 'OBJETO_DESPERTADOR_A').alTocar, isNotNull);
    });
  });

  group('pestanaObjetosCasa: conNada (H30)', () {
    test('con false no hay «Nada» y el inventario sigue', () {
      final p = pestanaObjetosCasa(
        sitio: 'suelo',
        inventario: [_enInventario(30, 'OBJETO_SUELO_A', 'suelo')],
        puesto: null,
        nombrePestana: 'Suelo',
        nombreNada: 'Nada',
        nombre: _nombre,
        dibujo: _dibujo,
        alQuitar: () {},
        alPoner: (_, _) {},
        conNada: false,
      );
      expect(p.tarjetas.where((t) => t.estado == EstadoTarjeta.nada), isEmpty);
      expect(p.tarjetas.map((t) => t.codigo), ['OBJETO_SUELO_A']);
    });

    test('por defecto «Nada» sí está', () {
      final p = _pestana(sitio: 'suelo');
      expect(
        p.tarjetas.where((t) => t.estado == EstadoTarjeta.nada),
        hasLength(1),
      );
    });
  });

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

    test('solo sale lo tuyo, cada cosa una vez', () {
      final p = _pestana(
        inventario: [
          _enInventario(30, 'OBJETO_COJIN_GRANDE', 'Suelo'),
          _enInventario(40, 'OBJETO_BONSAI', 'Suelo'),
        ],
      );
      expect(p.tarjetas.map((t) => t.codigo), [
        '',
        'OBJETO_COJIN_GRANDE',
        'OBJETO_BONSAI',
      ]);
      expect(
        p.tarjetas.skip(1).map((t) => t.estado),
        everyElement(EstadoTarjeta.tuya),
      );
    });

    test('«tienda» llega a la pestaña; sin ella, no hay', () {
      var toques = 0;
      final con = _pestana(
        tienda: TarjetaATienda(
          texto: 'Más en la tienda',
          alTocar: () => toques++,
        ),
      );
      expect(con.tienda?.texto, 'Más en la tienda');
      con.tienda!.alTocar();
      expect(toques, 1);
      expect(_pestana().tienda, isNull);
    });

    test('un objeto de otro sitio nunca sale, ni una prenda', () {
      final p = _pestana(
        inventario: [
          _enInventario(30, 'OBJETO_LAMPARA_PIE', 'Derecha'),
          _enInventario(31, 'PRENDA_GORRO_LANA', 'Cabeza'),
        ],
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
          42,
        ],
      );
      expect(p.tarjetas.map((t) => t.codigo), ['', 'OBJETO_ALFOMBRA_REDONDA']);
    });
  });
}
