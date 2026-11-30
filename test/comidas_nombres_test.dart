import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:norday_flutter_core/l10n/catalogos_core.dart';
import 'package:norday_flutter_core/l10n/norday_core_localizations.dart';

/// T-079a: los nombres de las seis comidas en los tres idiomas, y la caída al
/// nombre del backend para una que no se conoce.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const nombres = {
    'COMIDA_BASICA': ['Bayas del bosque', 'Forest berries', 'Bagas do bosque'],
    'COMIDA_AGUA_FRESCA': ['Agua fresca', 'Fresh water', 'Água fresca'],
    'COMIDA_CHOCOLATE': [
      'Chocolate caliente',
      'Hot chocolate',
      'Chocolate quente',
    ],
    'COMIDA_TURRON': ['Turrón', 'Turrón', 'Torrão'],
    'COMIDA_AGUA_GAS': ['Agua con gas', 'Sparkling water', 'Água com gás'],
    'COMIDA_MIEL': ['Miel de flor', 'Blossom honey', 'Mel de flor'],
  };

  for (final idioma in const ['es', 'en', 'pt']) {
    final indice = idioma == 'es' ? 0 : (idioma == 'en' ? 1 : 2);
    testWidgets('las seis comidas, en $idioma', (tester) async {
      late BuildContext contexto;
      await tester.pumpWidget(
        MaterialApp(
          locale: Locale(idioma),
          localizationsDelegates:
              NordayCoreLocalizations.localizationsDelegates,
          supportedLocales: NordayCoreLocalizations.supportedLocales,
          home: Builder(
            builder: (context) {
              contexto = context;
              return const SizedBox();
            },
          ),
        ),
      );
      for (final entrada in nombres.entries) {
        expect(
          CatalogosCore.producto(contexto, entrada.key, ''),
          entrada.value[indice],
          reason: entrada.key,
        );
      }
    });
  }

  testWidgets('una comida que no se conoce sale con el nombre del backend', (
    tester,
  ) async {
    late BuildContext contexto;
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('es'),
        localizationsDelegates: NordayCoreLocalizations.localizationsDelegates,
        supportedLocales: NordayCoreLocalizations.supportedLocales,
        home: Builder(
          builder: (context) {
            contexto = context;
            return const SizedBox();
          },
        ),
      ),
    );
    expect(
      CatalogosCore.producto(contexto, 'COMIDA_NUEVA', 'Pastel de nube'),
      'Pastel de nube',
    );
  });
}
