import 'dart:convert';
import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:norday_flutter_core/l10n/norday_core_localizations.dart';
import 'package:norday_flutter_core/theme/casa_nori.dart';

void main() {
  test(
    'cada casilla, salvo pared, suelo y techo, existe en el JSON del cuarto',
    () {
      final json =
          jsonDecode(
                File('assets/cuarto/casillas_nori_v1.json').readAsStringSync(),
              )
              as Map;
      final ids = (json['casillas'] as Map).keys.toSet();
      for (final c in casillasCasa) {
        if (const {'pared', 'suelo', 'techo'}.contains(c)) continue;
        expect(ids, contains(c), reason: c);
      }
    },
  );

  test('la ventana está en casillasCasa y tiene nombre', () async {
    expect(casillasCasa, contains('ventana'));
    final l = await NordayCoreLocalizations.delegate.load(const Locale('es'));
    expect(nombreCasilla(l, 'ventana'), 'Ventana');
  });

  test('casillaDisponible: el despertador necesita la mesilla (T-176)', () {
    expect(casillaNecesita, {'despertador': 'mesilla'});
    expect(casillaDisponible('despertador', const {}), isFalse);
    expect(
      casillaDisponible('despertador', {'despertador': 'OBJETO_DESPERTADOR_A'}),
      isFalse,
    );
    expect(
      casillaDisponible('despertador', {'mesilla': 'OBJETO_MESILLA_A'}),
      isTrue,
    );
    expect(casillaDisponible('mesilla', const {}), isTrue);
    expect(casillaDisponible('planta', const {}), isTrue);
  });

  test(
    'nombreCasilla: un texto por casilla; un id desconocido, tal cual',
    () async {
      final l = await NordayCoreLocalizations.delegate.load(const Locale('es'));
      for (final c in casillasCasa) {
        expect(nombreCasilla(l, c), isNot(c), reason: c);
      }
      expect(nombreCasilla(l, 'lampara_leer'), 'Lámpara de leer');
      expect(nombreCasilla(l, 'Suelo'), 'Suelo');
      expect(nombreCasilla(l, 'nevera'), 'nevera');
    },
  );
}
