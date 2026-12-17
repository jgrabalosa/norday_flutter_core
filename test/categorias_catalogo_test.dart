import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:norday_flutter_core/l10n/catalogos_core.dart';
import 'package:norday_flutter_core/l10n/norday_core_localizations.dart';

/// T-280 (D-122): una sola lista de categorías de Norday, la misma en Habits
/// y en Focus. Las 10 de serie se traducen en el core por `codigo`, con los
/// nombres de Norday Habits (`habitos_app_mobile/lib/l10n/app_*.arb`, 16-dic-2026);
/// las propias (`codigo` `null`) y los códigos desconocidos caen al nombre
/// del backend.
void main() {
  late BuildContext contexto;

  Future<void> montar(WidgetTester tester, String idioma) async {
    await tester.pumpWidget(
      MaterialApp(
        locale: Locale(idioma),
        localizationsDelegates: const [
          NordayCoreLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: const [Locale('es'), Locale('en'), Locale('pt')],
        home: Builder(
          builder: (context) {
            contexto = context;
            return const SizedBox();
          },
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  const codigos = [
    'CAT_SALUD',
    'CAT_DEPORTE',
    'CAT_ALIMENTACION',
    'CAT_MENTE',
    'CAT_TRABAJO',
    'CAT_ESTUDIO',
    'CAT_FINANZAS',
    'CAT_SOCIAL',
    'CAT_CREATIVIDAD',
    'CAT_SUENO',
  ];

  // Los de Norday Habits, tal cual.
  const nombres = {
    'es': [
      'Salud',
      'Deporte',
      'Alimentación',
      'Mente',
      'Trabajo',
      'Estudio',
      'Finanzas',
      'Social',
      'Creatividad',
      'Sueño',
    ],
    'en': [
      'Health',
      'Exercise',
      'Nutrition',
      'Mind',
      'Work',
      'Study',
      'Finances',
      'Social',
      'Creativity',
      'Sleep',
    ],
    'pt': [
      'Saúde',
      'Desporto',
      'Alimentação',
      'Mente',
      'Trabalho',
      'Estudo',
      'Finanças',
      'Social',
      'Criatividade',
      'Sono',
    ],
  };

  for (final idioma in nombres.keys) {
    testWidgets('las 10 de serie, con los nombres de Habits, en $idioma', (
      tester,
    ) async {
      await montar(tester, idioma);
      for (var i = 0; i < codigos.length; i++) {
        expect(
          CatalogosCore.categoria(contexto, codigos[i], 'Del backend'),
          nombres[idioma]![i],
          reason: codigos[i],
        );
      }
    });
  }

  testWidgets('el core traduce exactamente esas 10', (tester) async {
    await montar(tester, 'es');
    expect(CatalogosCore.codigosCategoria(contexto).toSet(), codigos.toSet());
  });

  testWidgets('caída obligatoria: una propia (codigo null) o un código que '
      'no se conoce, el nombre del backend; nunca el código crudo', (
    tester,
  ) async {
    await montar(tester, 'en');
    expect(CatalogosCore.categoria(contexto, null, 'Guitarra'), 'Guitarra');
    expect(
      CatalogosCore.categoria(contexto, 'CAT_NUEVA', 'Lectura'),
      'Lectura',
    );
    expect(
      CatalogosCore.categoria(contexto, 'CAT_NUEVA', 'Lectura'),
      isNot('CAT_NUEVA'),
    );
  });
}
