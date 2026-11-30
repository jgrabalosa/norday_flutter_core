import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:norday_flutter_core/l10n/frases_comida.dart';
import 'package:norday_flutter_core/l10n/norday_core_localizations.dart';

/// T-079b: la frase de Nori al dar cada comida, en los tres idiomas.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const frases = {
    'COMIDA_BASICA': [
      'Bayas del bosque… saben a paseo.',
      'Forest berries… they taste like a walk in the woods.',
      'Bagas do bosque… sabem a passeio.',
    ],
    'COMIDA_AGUA_FRESCA': [
      '¡Fresquita! Mis hojas lo agradecen.',
      'So fresh! My leaves say thank you.',
      'Fresquinha! As minhas folhas agradecem.',
    ],
    'COMIDA_CHOCOLATE': [
      'Calentito por dentro, como una manta.',
      'Warm inside, like a blanket.',
      'Quentinho por dentro, como uma manta.',
    ],
    'COMIDA_TURRON': [
      '¡Turrón! Ya huele a Navidad.',
      'Turrón! It already smells like Christmas.',
      'Torrão! Já cheira a Natal.',
    ],
    'COMIDA_AGUA_GAS': [
      '¡Burbujas! Creo que… ¡hip!',
      'Bubbles! I think… hic!',
      'Bolhas! Acho que… hic!',
    ],
    'COMIDA_MIEL': [
      'Miel de flor… qué dulce eres conmigo.',
      'Blossom honey… you are so sweet to me.',
      'Mel de flor… és tão doce comigo.',
    ],
  };

  for (final idioma in const ['es', 'en', 'pt']) {
    final indice = idioma == 'es' ? 0 : (idioma == 'en' ? 1 : 2);
    testWidgets('las seis frases, en $idioma', (tester) async {
      late NordayCoreLocalizations l;
      await tester.pumpWidget(
        MaterialApp(
          locale: Locale(idioma),
          localizationsDelegates:
              NordayCoreLocalizations.localizationsDelegates,
          supportedLocales: NordayCoreLocalizations.supportedLocales,
          home: Builder(
            builder: (context) {
              l = NordayCoreLocalizations.of(context)!;
              return const SizedBox();
            },
          ),
        ),
      );
      for (final entrada in frases.entries) {
        expect(
          fraseDeComida(l, entrada.key),
          entrada.value[indice],
          reason: entrada.key,
        );
      }
      expect(fraseDeComida(l, 'COMIDA_NUEVA'), isNull);
      expect(fraseDeComida(l, null), isNull);
    });
  }
}
