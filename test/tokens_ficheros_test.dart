import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Ficheros que ya no admiten números sueltos (T-187a). T-187b añadirá más.
const _ficheros = <String>[
  'lib/screens/tienda_screen.dart',
  'lib/screens/mascota_screen.dart',
];

final _prohibidos = <RegExp>[
  RegExp(r'EdgeInsets\w*(\.\w+)?\([^)]*\d'),
  RegExp(r'withValues\(alpha: \d'),
  RegExp(r'opacity: \d'),
  RegExp(r'opacidadSuperficie: \d'),
  RegExp(r'circular\(\d'),
];

void main() {
  for (final fichero in _ficheros) {
    test('$fichero no lleva espaciados, opacidades ni radios sueltos', () {
      final lineas = File(fichero).readAsLinesSync();
      final fallos = <String>[];
      for (var i = 0; i < lineas.length; i++) {
        final linea = lineas[i];
        if (linea.contains('// Sin token')) continue;
        if (_prohibidos.any((r) => r.hasMatch(linea))) {
          fallos.add('${i + 1}: ${linea.trim()}');
        }
      }
      expect(fallos, isEmpty, reason: fallos.join('\n'));
    });
  }
}
