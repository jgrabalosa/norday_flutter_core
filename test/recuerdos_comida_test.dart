import 'package:flutter_test/flutter_test.dart';
import 'package:norday_flutter_core/l10n/frases_comida.dart';
import 'package:norday_flutter_core/l10n/norday_core_localizations.dart';
import 'package:norday_flutter_core/l10n/norday_core_localizations_en.dart';
import 'package:norday_flutter_core/l10n/norday_core_localizations_es.dart';
import 'package:norday_flutter_core/l10n/norday_core_localizations_pt.dart';
import 'package:norday_flutter_core/theme/comidas.dart';

/// T-108b: cada comida tiene su frase de recuerdo, distinta de la de reacción.
void main() {
  final idiomas = <String, NordayCoreLocalizations>{
    'es': NordayCoreLocalizationsEs(),
    'en': NordayCoreLocalizationsEn(),
    'pt': NordayCoreLocalizationsPt(),
  };

  for (final MapEntry(key: idioma, value: l) in idiomas.entries) {
    for (final codigo in codigosComida) {
      test('$idioma: $codigo tiene recuerdo, distinto de la reacción', () {
        final recuerdo = recuerdoDeComida(l, codigo);
        expect(recuerdo, isNotNull);
        expect(recuerdo, isNotEmpty);
        expect(recuerdo, isNot(fraseDeComida(l, codigo)));
      });
    }

    test('$idioma: una comida desconocida o null no tiene recuerdo', () {
      expect(recuerdoDeComida(l, 'COMIDA_NUEVA'), isNull);
      expect(recuerdoDeComida(l, null), isNull);
    });
  }

  test('el recuerdo en castellano es el acordado', () {
    expect(
      recuerdoDeComida(idiomas['es']!, 'COMIDA_TURRON'),
      'El turrón sabe a mesa llena y risas.',
    );
  });
}
