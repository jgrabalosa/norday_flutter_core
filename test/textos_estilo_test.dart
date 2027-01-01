import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Cómo se dicen las cosas en castellano (Quim, 1-ene-2027; D-170).
void main() {
  Map<String, dynamic> arb(String idioma) =>
      jsonDecode(File('lib/l10n/core_$idioma.arb').readAsStringSync())
          as Map<String, dynamic>;

  Map<String, String> textos(String idioma) => {
    for (final e in arb(idioma).entries)
      if (!e.key.startsWith('@')) e.key: e.value as String,
  };

  const malos = {
    r'\bno se pud(o|ieron)\b|\berror al\b|\bno hemos podido\b':
        'los errores, «No se ha podido…»',
    r'\be-?mail\b': 'correo',
    r'mascota': 'Nori',
    r'completamente seguro': '¿Seguro que quieres borrarla?',
  };

  for (final MapEntry(key: malo, value: bueno) in malos.entries) {
    test('no dice «$malo»: $bueno', () {
      final exp = RegExp(malo, caseSensitive: false);
      final quedan = [
        for (final e in textos('es').entries)
          if (exp.hasMatch(e.value)) '${e.key}: ${e.value}',
      ];
      expect(quedan, isEmpty);
    });
  }

  test('ningún texto lleva el apóstrofo doble, que se ve tal cual', () {
    for (final idioma in ['es', 'en', 'pt']) {
      final quedan = [
        for (final e in textos(idioma).entries)
          if (e.value.contains("''")) e.key,
      ];
      expect(quedan, isEmpty, reason: idioma);
    }
  });
}
