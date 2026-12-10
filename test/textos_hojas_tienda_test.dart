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
        'hojaComprar': ((l) => l.hojaComprar, ['Comprar', 'Buy', 'Comprar']),
        'hojaTienda': ((l) => l.hojaTienda, ['Tienda', 'Shop', 'Loja']),
        'hojaSinComida': (
          (l) => l.hojaSinComida,
          [
            'No te queda comida. Hay más en la tienda.',
            "You're out of food. There's more in the shop.",
            'Já não tens comida. Há mais na loja.',
          ],
        ),
        // T-159: la bandeja de Comer y el libro de comidas.
        'recetarioTitulo': (
          (l) => l.recetarioTitulo,
          [
            'El libro de comidas de Nori',
            "Nori's food book",
            'O livro de comidas da Nori',
          ],
        ),
        'recetarioNuevo': (
          (l) => l.recetarioNuevo,
          [
            '¡Nuevo en el libro de comidas!',
            'New in the food book!',
            'Novo no livro de comidas!',
          ],
        ),
        'comerProbadas': (
          (l) => l.comerProbadas(2, 6),
          ['2 de 6 probadas', '2 of 6 tried', '2 de 6 provadas'],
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
