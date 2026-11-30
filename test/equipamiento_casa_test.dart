import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:norday_flutter_core/theme/casa_nori.dart';
import 'package:norday_flutter_core/theme/equipamiento.dart';
import 'package:norday_flutter_core/theme/identidades_paleta.dart';
import 'package:norday_flutter_core/theme/prendas.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// T-067b: equipar la casa (fondos) con el mismo camino que las prendas.

Future<List<dynamic>> _sinRed(int usuarioId) =>
    Future.error(Exception('sin red'));

Map<String, dynamic> _item(
  int id,
  String codigo,
  String? categoria, {
  bool equipado = true,
}) => {
  'usuarioProductoId': id,
  'equipado': equipado,
  'producto': {'codigo': codigo, 'categoria': ?categoria},
};

Future<Map<String, String>?> _copiaCasa(int usuarioId) async {
  final prefs = await SharedPreferences.getInstance();
  final texto = prefs.getString('casa_equipada_$usuarioId');
  if (texto == null) return null;
  return Map<String, String>.from(jsonDecode(texto) as Map);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final llamadas = <String>[];

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    aplicarIdentidadEquipada(null);
    aplicarPrendasEquipadas(const {});
    aplicarCasaEquipada(const {});
    Equipamiento.reiniciarParaTest();
    llamadas.clear();
    Equipamiento.equiparEnBackend = (u, p) async {
      llamadas.add('equipar $u $p');
      return const [];
    };
    Equipamiento.desequiparEnBackend = (u, p) async {
      llamadas.add('desequipar $u $p');
    };
  });

  tearDown(Equipamiento.reiniciarParaTest);

  group('equipar y desequipar la casa', () {
    test(
      'equipar un fondo: llama al backend, lo publica y guarda la copia',
      () async {
        await Equipamiento.equiparCasa(7, 40, 'FONDO_LLUVIA', 'Fondo');

        expect(llamadas, ['equipar 7 40']);
        expect(casaEquipadaNotifier.value, {'Fondo': 'FONDO_LLUVIA'});
        expect(await _copiaCasa(7), {'Fondo': 'FONDO_LLUVIA'});
      },
    );

    test('poner otro fondo lo sustituye', () async {
      aplicarCasaEquipada({'Fondo': 'FONDO_ATARDECER'});

      await Equipamiento.equiparCasa(7, 41, 'FONDO_LLUVIA', 'Fondo');

      expect(casaEquipadaNotifier.value, {'Fondo': 'FONDO_LLUVIA'});
    });

    test('quitarlo deja el mapa vacío y borra la copia', () async {
      aplicarCasaEquipada({'Fondo': 'FONDO_ATARDECER'});
      await Equipamiento.equiparCasa(7, 40, 'FONDO_ATARDECER', 'Fondo');

      await Equipamiento.desequiparCasa(7, 40, 'Fondo');

      expect(llamadas.last, 'desequipar 7 40');
      expect(casaEquipadaNotifier.value, isEmpty);
      expect(await _copiaCasa(7), isNull);
    });

    test(
      'un sitio que no es de la casa se rechaza sin llamar al backend',
      () async {
        await expectLater(
          Equipamiento.equiparCasa(7, 30, 'PRENDA_GORRO_LANA', 'Cabeza'),
          throwsArgumentError,
        );
        await expectLater(
          Equipamiento.desequiparCasa(7, 30, 'Cabeza'),
          throwsArgumentError,
        );

        expect(llamadas, isEmpty);
        expect(casaEquipadaNotifier.value, isEmpty);
      },
    );

    test('si el backend falla al equipar, no cambia nada', () async {
      aplicarCasaEquipada({'Fondo': 'FONDO_ATARDECER'});
      Equipamiento.equiparEnBackend = (_, _) => Future.error(Exception('500'));

      await expectLater(
        Equipamiento.equiparCasa(7, 41, 'FONDO_LLUVIA', 'Fondo'),
        throwsException,
      );

      expect(casaEquipadaNotifier.value, {'Fondo': 'FONDO_ATARDECER'});
    });

    test('equipar un fondo no toca las prendas ni la identidad', () async {
      aplicarPrendasEquipadas({'Cabeza': 'PRENDA_GORRO_LANA'});
      aplicarIdentidadEquipada('TEMA_NEOTOKYO_PLUS');

      await Equipamiento.equiparCasa(7, 40, 'FONDO_LLUVIA', 'Fondo');

      expect(prendasEquipadasNotifier.value, {'Cabeza': 'PRENDA_GORRO_LANA'});
      expect(identidadEquipadaNotifier.value.codigo, 'TEMA_NEOTOKYO_PLUS');
    });
  });

  group('carga del inventario', () {
    test('una prenda y un fondo puestos: cada uno en su notifier, sin '
        'mezclarse', () async {
      Equipamiento.obtenerInventario = (_) async => [
        _item(2, 'PRENDA_GORRO_LANA', 'Cabeza'),
        _item(3, 'FONDO_LLUVIA', 'Fondo'),
        _item(4, 'TEMA_DULCE', 'Tema'),
      ];

      await Equipamiento.cargarDeUsuario(7);

      expect(prendasEquipadasNotifier.value, {'Cabeza': 'PRENDA_GORRO_LANA'});
      expect(casaEquipadaNotifier.value, {'Fondo': 'FONDO_LLUVIA'});
      expect(identidadEquipadaNotifier.value.codigo, 'TEMA_DULCE');
      expect(await _copiaCasa(7), {'Fondo': 'FONDO_LLUVIA'});
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString('prendas_equipadas_7'), isNotNull);
      expect(jsonDecode(prefs.getString('prendas_equipadas_7')!) as Map, {
        'Cabeza': 'PRENDA_GORRO_LANA',
      });
    });

    test('un fondo sin categoría de casa no se pone', () async {
      Equipamiento.obtenerInventario = (_) async => [
        _item(3, 'FONDO_LLUVIA', 'Otra'),
      ];

      await Equipamiento.cargarDeUsuario(7);

      expect(casaEquipadaNotifier.value, isEmpty);
    });

    test(
      'dos fondos equipados (datos rotos): gana el de id más alto',
      () async {
        Equipamiento.obtenerInventario = (_) async => [
          _item(9, 'FONDO_ATARDECER', 'Fondo'),
          _item(5, 'FONDO_LLUVIA', 'Fondo'),
        ];

        await Equipamiento.cargarDeUsuario(7);

        expect(casaEquipadaNotifier.value, {'Fondo': 'FONDO_ATARDECER'});
      },
    );
  });

  group('sin red', () {
    test('aplica la copia local de la casa', () async {
      SharedPreferences.setMockInitialValues({
        'casa_equipada_7': jsonEncode({'Fondo': 'FONDO_LLUVIA'}),
      });
      Equipamiento.obtenerInventario = _sinRed;

      await Equipamiento.cargarDeUsuarioSiSePuede(7);

      expect(casaEquipadaNotifier.value, {'Fondo': 'FONDO_LLUVIA'});
    });

    test('la copia de la casa no se mezcla con la de la ropa', () async {
      SharedPreferences.setMockInitialValues({
        'casa_equipada_7': jsonEncode({'Fondo': 'FONDO_LLUVIA'}),
        'prendas_equipadas_7': jsonEncode({'Cabeza': 'PRENDA_GORRO_LANA'}),
      });
      Equipamiento.obtenerInventario = _sinRed;

      await Equipamiento.cargarDeUsuarioSiSePuede(7);

      expect(casaEquipadaNotifier.value, {'Fondo': 'FONDO_LLUVIA'});
      expect(prendasEquipadasNotifier.value, {'Cabeza': 'PRENDA_GORRO_LANA'});
    });

    test('de la copia de la casa solo valen los sitios de la casa', () async {
      SharedPreferences.setMockInitialValues({
        'casa_equipada_7': jsonEncode({
          'Fondo': 'FONDO_LLUVIA',
          'Cabeza': 'PRENDA_GORRO_LANA',
        }),
      });
      Equipamiento.obtenerInventario = _sinRed;

      await Equipamiento.cargarDeUsuarioSiSePuede(7);

      expect(casaEquipadaNotifier.value, {'Fondo': 'FONDO_LLUVIA'});
    });

    test('sin copia de la casa, sin red: la casa queda sin nada', () async {
      aplicarCasaEquipada({'Fondo': 'FONDO_ATARDECER'});
      Equipamiento.obtenerInventario = _sinRed;

      await Equipamiento.cargarDeUsuarioSiSePuede(7);

      expect(casaEquipadaNotifier.value, isEmpty);
    });

    test('una copia de la casa de otro usuario no se aplica', () async {
      SharedPreferences.setMockInitialValues({
        'casa_equipada_8': jsonEncode({'Fondo': 'FONDO_LLUVIA'}),
      });
      Equipamiento.obtenerInventario = _sinRed;

      await Equipamiento.cargarDeUsuarioSiSePuede(7);

      expect(casaEquipadaNotifier.value, isEmpty);
    });
  });
}
