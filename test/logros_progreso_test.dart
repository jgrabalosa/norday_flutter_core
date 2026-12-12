import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:norday_flutter_core/models/logros_progreso.dart';
import 'package:norday_flutter_core/theme/medallas.dart';

const _json = '''
[{"serie": "DIAS_HABITO", "app": "habitos", "valor": 42, "medalla": "ORO",
  "siguiente": {"codigo": "RACHA_45", "escalon": 45, "medalla": "ORO", "faltan": 3}},
 {"serie": "RITMO", "app": "habitos", "valor": 2, "medalla": "PLATA",
  "siguiente": {"codigo": "RITMO_IMPARABLE", "escalon": 3, "medalla": "ORO", "faltan": null}},
 {"serie": "CATEGORIAS", "app": "habitos", "valor": 2, "medalla": null,
  "siguiente": {"codigo": "CATEGORIAS_3", "escalon": 3, "medalla": "BRONCE", "faltan": 1}},
 {"serie": "HABITOS_ACTIVOS", "app": "habitos", "valor": 6, "medalla": "PLATA", "siguiente": null}]
''';

Map<String, dynamic> _c(String id, [String? fecha]) => {
  'id': id,
  'fechaConseguido': ?fecha,
};

List<String> _ids(List<dynamic> l) => [for (final e in l) e['id'] as String];

void main() {
  group('ProgresoSerie.fromJson', () {
    final series = [
      for (final e in jsonDecode(_json) as List)
        ProgresoSerie.fromJson(e as Map<String, dynamic>),
    ];

    test('con medalla y siguiente', () {
      final s = series[0];
      expect(s.serie, 'DIAS_HABITO');
      expect(s.app, 'habitos');
      expect(s.valor, 42);
      expect(s.medalla, Medalla.oro);
      expect(s.siguiente!.codigo, 'RACHA_45');
      expect(s.siguiente!.escalon, 45);
      expect(s.siguiente!.medalla, Medalla.oro);
      expect(s.siguiente!.faltan, 3);
      expect(s.completa, isFalse);
    });

    test('faltan null', () {
      expect(series[1].siguiente!.faltan, isNull);
      expect(series[1].medalla, Medalla.plata);
    });

    test('medalla null', () {
      expect(series[2].medalla, isNull);
      expect(series[2].siguiente!.medalla, Medalla.bronce);
    });

    test('siguiente null: completa', () {
      expect(series[3].siguiente, isNull);
      expect(series[3].completa, isTrue);
    });
  });

  test('Medalla.deCodigo: desconocido o null → null', () {
    expect(Medalla.deCodigo('DIAMANTE'), Medalla.diamante);
    expect(Medalla.deCodigo('PLATINO'), isNull);
    expect(Medalla.deCodigo(null), isNull);
  });

  test('ColoresMedalla: fijos', () {
    expect(ColoresMedalla.de(Medalla.oro).fondo.toARGB32(), 0xFFFAC775);
    expect(ColoresMedalla.de(Medalla.diamante).texto.toARGB32(), 0xFF0C447C);
    expect(ColoresMedalla.barra(Medalla.bronce).toARGB32(), 0xFFD85A30);
  });

  group('agruparConseguidos (jueves 17-dic-2026 12:00)', () {
    final ahora = DateTime(2026, 12, 17, 12);

    test('reparte por semana, mes y antes', () {
      final g = agruparConseguidos([
        _c('semana', '2026-12-15T10:00:00'),
        _c('mes13', '2026-12-13T23:59:00'),
        _c('mes1', '2026-12-01T08:00:00'),
        _c('nov', '2026-11-30T23:00:00'),
        _c('sin'),
        _c('basura', 'no es fecha'),
      ], ahora);
      expect(_ids(g.semana), ['semana']);
      expect(_ids(g.mes), ['mes13', 'mes1']);
      expect(_ids(g.antes), ['nov', 'sin', 'basura']);
    });

    test('el lunes a las 00:00 ya es de la semana', () {
      final g = agruparConseguidos([_c('lunes', '2026-12-14T00:00:00')], ahora);
      expect(_ids(g.semana), ['lunes']);
    });

    test('orden: del más reciente al más antiguo, sin fecha al final', () {
      final g = agruparConseguidos([
        _c('s1', '2026-12-14T09:00:00'),
        _c('s3', '2026-12-16T09:00:00'),
        _c('s2', '2026-12-15T09:00:00'),
        _c('m1', '2026-12-02T09:00:00'),
        _c('m2', '2026-12-10T09:00:00'),
        _c('a1', '2025-01-01T09:00:00'),
        _c('sin'),
        _c('a2', '2026-11-01T09:00:00'),
      ], ahora);
      expect(_ids(g.semana), ['s3', 's2', 's1']);
      expect(_ids(g.mes), ['m2', 'm1']);
      expect(_ids(g.antes), ['a2', 'a1', 'sin']);
    });
  });

  group('diasNaturales', () {
    test('mismo día, ayer y hace una semana', () {
      final ahora = DateTime(2026, 12, 17, 12);
      expect(diasNaturales(DateTime(2026, 12, 17, 0, 1), ahora), 0);
      expect(diasNaturales(DateTime(2026, 12, 16, 23, 59), ahora), 1);
      expect(diasNaturales(DateTime(2026, 12, 10, 9), ahora), 7);
    });

    // Con la hora de España (y cualquier zona con cambio de hora), entre las
    // dos medianoches de estos días hay 23 y 25 horas.
    test('el día después de los cambios de hora, ayer sigue siendo 1', () {
      expect(diasNaturales(DateTime(2027, 3, 28), DateTime(2027, 3, 29)), 1);
      expect(diasNaturales(DateTime(2027, 3, 28), DateTime(2027, 3, 30)), 2);
      expect(diasNaturales(DateTime(2026, 10, 25), DateTime(2026, 10, 26)), 1);
    });
  });
}
