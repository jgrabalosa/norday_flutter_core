import 'package:flutter_test/flutter_test.dart';
import 'package:norday_flutter_core/models/escaparate_tienda.dart';

/// T-069a1: la regla del escaparate (pestañas y franja), pura.
final DateTime _ahora = DateTime(2026, 12, 10, 23, 30);

Map<String, dynamic> _producto(
  int id,
  String codigo,
  String categoria, {
  String? coleccion,
  int precio = 300,
  String? fechaAlta,
  List<Map<String, dynamic>>? ofertas,
}) => {
  'productoId': id,
  'codigo': codigo,
  'categoria': categoria,
  'precio': precio,
  'coleccion': ?coleccion,
  'fechaAlta': ?fechaAlta,
  'ofertas': ?ofertas,
};

Map<String, dynamic> _oferta(String desde, String hasta, int precio) => {
  'desde': desde,
  'hasta': hasta,
  'precio': precio,
};

List<int> _ids(List<Map> ps) => [for (final p in ps) p['productoId'] as int];

void main() {
  group('pestanaDe', () {
    test('las prendas van a Nori', () {
      expect(
        pestanaDe(_producto(1, 'PRENDA_GORRO_LANA', 'Cabeza')),
        PestanaTienda.nori,
      );
      expect(
        pestanaDe(_producto(2, 'PRENDA_BUFANDA', 'Cuerpo')),
        PestanaTienda.nori,
      );
    });

    test('los objetos de una casilla van a Casa', () {
      expect(
        pestanaDe(_producto(3, 'OBJETO_CORTINA', 'cortina')),
        PestanaTienda.casa,
      );
      expect(
        pestanaDe(_producto(4, 'OBJETO_BONSAI', 'planta')),
        PestanaTienda.casa,
      );
      expect(
        pestanaDe(_producto(5, 'OBJETO_COJIN', 'alfombra')),
        PestanaTienda.casa,
      );
    });

    test('temas y avatares van a Identidades', () {
      expect(
        pestanaDe(_producto(6, 'TEMA_DULCE', 'Tema')),
        PestanaTienda.identidades,
      );
      expect(
        pestanaDe(_producto(7, 'AVATAR_GATO', 'Avatar')),
        PestanaTienda.identidades,
      );
    });

    test('lo demás, incluida una categoría desconocida, va a Comida', () {
      expect(
        pestanaDe(_producto(8, 'COMIDA_BASICA', 'Consumible')),
        PestanaTienda.comida,
      );
      expect(
        pestanaDe(_producto(9, 'ESCUDO_RACHA', 'Protección')),
        PestanaTienda.comida,
      );
      expect(
        pestanaDe(_producto(10, 'COSA', 'Nueva categoría')),
        PestanaTienda.comida,
      );
    });
  });

  test('esDeCasa: las casillas sí; sitios viejos, prendas y comida no', () {
    expect(esDeCasa(_producto(1, 'F', 'cama')), isTrue);
    expect(esDeCasa(_producto(2, 'O', 'lampara_techo')), isTrue);
    expect(esDeCasa(_producto(5, 'V', 'Suelo')), isFalse);
    expect(esDeCasa(_producto(6, 'V', 'Fondo')), isFalse);
    expect(esDeCasa(_producto(3, 'P', 'Cabeza')), isFalse);
    expect(esDeCasa(_producto(4, 'C', 'Consumible')), isFalse);
  });

  group('franjaEscaparate: temporada', () {
    test('la colección cuya oferta vigente acaba antes gana', () {
      final catalogo = [
        _producto(
          1,
          'A1',
          'Cabeza',
          coleccion: 'COL_A',
          ofertas: [_oferta('2026-12-01', '2026-12-20', 100)],
        ),
        _producto(
          2,
          'B1',
          'Cuerpo',
          coleccion: 'COL_B',
          ofertas: [_oferta('2026-12-05', '2026-12-15', 100)],
        ),
        _producto(
          3,
          'B2',
          'cama',
          coleccion: 'COL_B',
          ofertas: [_oferta('2026-12-05', '2026-12-15', 50)],
        ),
      ];
      final f = franjaEscaparate(catalogo, _ahora);
      expect(f.coleccion, 'COL_B');
      expect(f.hasta, DateTime(2026, 12, 15));
      expect(_ids(f.deTemporada), [2, 3]);
    });

    test('sin ninguna oferta vigente, no hay temporada', () {
      final catalogo = [
        _producto(1, 'A1', 'Cabeza', coleccion: 'COL_A'),
        _producto(
          2,
          'A2',
          'Cabeza',
          coleccion: 'COL_A',
          ofertas: [_oferta('2026-12-20', '2026-12-30', 100)],
        ),
      ];
      final f = franjaEscaparate(catalogo, _ahora);
      expect(f.coleccion, isNull);
      expect(f.hasta, isNull);
      expect(f.deTemporada, isEmpty);
    });

    test('una oferta vigente sin colección no es temporada', () {
      final f = franjaEscaparate([
        _producto(
          1,
          'A1',
          'cama',
          ofertas: [_oferta('2026-12-01', '2026-12-20', 100)],
        ),
      ], _ahora);
      expect(f.coleccion, isNull);
      expect(f.deTemporada, isEmpty);
    });
  });

  group('franjaEscaparate: novedades', () {
    test('una de hace 9 días sale; una de hace 39, no', () {
      final f = franjaEscaparate([
        _producto(1, 'NUEVA', 'Cabeza', fechaAlta: '2026-12-01'),
        _producto(2, 'VIEJA', 'Cabeza', fechaAlta: '2026-11-01'),
      ], _ahora);
      expect(_ids(f.novedades), [1]);
    });

    test('hace exactamente 30 días, sí; 31, no', () {
      final f = franjaEscaparate([
        _producto(1, 'EN_EL_LIMITE', 'Cabeza', fechaAlta: '2026-11-10'),
        _producto(2, 'FUERA', 'Cabeza', fechaAlta: '2026-11-09'),
      ], _ahora);
      expect(_ids(f.novedades), [1]);
    });

    test('una oferta vigente que empezó hace 9 días sale; hace 40, no', () {
      final f = franjaEscaparate([
        _producto(
          1,
          'A',
          'cama',
          ofertas: [_oferta('2026-12-01', '2026-12-31', 0)],
        ),
        _producto(
          2,
          'B',
          'cama',
          ofertas: [_oferta('2026-10-31', '2026-12-31', 0)],
        ),
      ], _ahora);
      expect(_ids(f.novedades), [1]);
    });

    test('sin fecha de alta, o mal escrita, no es novedad', () {
      final f = franjaEscaparate([
        _producto(1, 'SIN', 'Cabeza'),
        _producto(2, 'MAL', 'Cabeza', fechaAlta: 'ayer'),
        _producto(3, 'MAL2', 'Cabeza', fechaAlta: '2026-12-1'),
      ], _ahora);
      expect(f.novedades, isEmpty);
    });

    test('una fecha de alta futura no es novedad', () {
      final f = franjaEscaparate([
        _producto(1, 'FUTURA', 'Cabeza', fechaAlta: '2026-12-20'),
      ], _ahora);
      expect(f.novedades, isEmpty);
    });

    test('lo de la temporada no se repite entre las novedades', () {
      final f = franjaEscaparate([
        _producto(
          1,
          'T',
          'Cabeza',
          coleccion: 'COL',
          fechaAlta: '2026-12-01',
          ofertas: [_oferta('2026-12-01', '2026-12-20', 100)],
        ),
        _producto(2, 'N', 'Cabeza', fechaAlta: '2026-12-01'),
      ], _ahora);
      expect(_ids(f.deTemporada), [1]);
      expect(_ids(f.novedades), [2]);
    });

    test('lo que no está a la venta hoy no sale', () {
      final f = franjaEscaparate([
        _producto(
          1,
          'PASADA',
          'Cabeza',
          fechaAlta: '2026-12-01',
          ofertas: [_oferta('2026-11-01', '2026-11-30', 0)],
        ),
      ], _ahora);
      expect(f.novedades, isEmpty);
    });
  });
}
