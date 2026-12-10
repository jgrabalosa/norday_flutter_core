import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:norday_flutter_core/l10n/norday_core_localizations.dart';

/// Los textos de las hojas de Nori que llevan a la Tienda (T-155).
void main() {
  // [es, en, pt].
  const idiomas = ['es', 'en', 'pt'];
  final textos =
      <String, (String Function(NordayCoreLocalizations), List<String>)>{
        'hojaMasEnTienda': (
          (l) => l.hojaMasEnTienda,
          ['Más en la tienda', 'More in the shop', 'Mais na loja'],
        ),
        'hojaComprarComida': (
          (l) => l.hojaComprarComida,
          ['Comprar comida', 'Buy food', 'Comprar comida'],
        ),
        'hojaSinComida': (
          (l) => l.hojaSinComida,
          [
            'No te queda comida. Hay más en la tienda.',
            "You're out of food. There's more in the shop.",
            'Já não tens comida. Há mais na loja.',
          ],
        ),
      };

  for (final MapEntry(key: clave, value: (texto, esperados))
      in textos.entries) {
    for (var i = 0; i < idiomas.length; i++) {
      test('$clave en ${idiomas[i]}', () {
        final l = lookupNordayCoreLocalizations(Locale(idiomas[i]));
        expect(texto(l), esperados[i]);
      });
    }
  }
}
