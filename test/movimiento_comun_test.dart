import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Las transiciones usan `AppMovimiento`, no milisegundos sueltos.
void main() {
  const ficheros = [
    'lib/widgets/valoracion_sheet.dart',
    'lib/services/celebracion_service.dart',
    'lib/widgets/coach_mark.dart',
    'lib/widgets/campo_identidad.dart',
    'lib/widgets/ayuda_campo.dart',
    'lib/widgets/burbuja_flotante.dart',
    'lib/screens/mascota_screen.dart',
  ];

  // Líneas permitidas: son el ritmo de una pieza, no una transición.
  const permitidas = [
    // El ritmo de las caras de comer de Nori.
    'static const pasoCaraComer = Duration(milliseconds: 300);',
  ];

  final prohibido = RegExp(
    r'Duration\(\s*milliseconds:\s*(150|180|220|250|300)\b',
  );

  for (final f in ficheros) {
    test('$f no lleva duraciones sueltas', () {
      final lineas = File(f).readAsLinesSync();
      final malas = [
        for (final l in lineas)
          if (prohibido.hasMatch(l) && !permitidas.any(l.contains)) l.trim(),
      ];
      expect(malas, isEmpty);
    });
  }
}
