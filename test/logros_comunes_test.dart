import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:norday_flutter_core/l10n/catalogos_core.dart';
import 'package:norday_flutter_core/l10n/norday_core_localizations.dart';

/// T-088: los textos de los logros de Habits y de Focus viven en el core, así
/// que cada app los nombra también los de la otra sin registrar nada. Y el
/// origen de cada logro (`origenApp`) se lee del JSON y se muestra con su
/// etiqueta («Habits», «Focus» o «Las dos»).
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

  group('textos de los logros de las apps, sin registrar nada', () {
    testWidgets('un logro de Habits se nombra y se describe en es', (
      tester,
    ) async {
      await montar(tester, 'es');
      expect(
        CatalogosCore.logro(contexto, 'PRIMER_HABITO', 'Backend'),
        'Tu primer hábito propio',
      );
      expect(
        CatalogosCore.logroDescripcion(contexto, 'PRIMER_HABITO', 'Backend'),
        'Crea tu primer hábito personalizado',
      );
    });

    testWidgets('y en en', (tester) async {
      await montar(tester, 'en');
      expect(
        CatalogosCore.logro(contexto, 'PRIMER_HABITO', 'Backend'),
        'Your first own habit',
      );
      expect(
        CatalogosCore.logroDescripcion(contexto, 'PRIMER_HABITO', 'Backend'),
        'Create your first custom habit',
      );
    });

    testWidgets('y en pt', (tester) async {
      await montar(tester, 'pt');
      expect(
        CatalogosCore.logro(contexto, 'PRIMER_HABITO', 'Backend'),
        'O teu primeiro hábito',
      );
      expect(
        CatalogosCore.logroDescripcion(contexto, 'PRIMER_HABITO', 'Backend'),
        'Cria o teu primeiro hábito personalizado',
      );
    });

    testWidgets('un logro de Focus se nombra y se describe en es, en y pt', (
      tester,
    ) async {
      await montar(tester, 'es');
      expect(
        CatalogosCore.logro(contexto, 'ENFOQUE_CON_DESTINO', 'Backend'),
        'Minutos con destino',
      );
      expect(
        CatalogosCore.logroDescripcion(
          contexto,
          'ENFOQUE_CON_DESTINO',
          'Backend',
        ),
        'Envía una sesión a un hábito de Norday Habits',
      );

      await montar(tester, 'en');
      expect(
        CatalogosCore.logro(contexto, 'ENFOQUE_CON_DESTINO', 'Backend'),
        'Minutes with a goal',
      );
      expect(
        CatalogosCore.logroDescripcion(
          contexto,
          'ENFOQUE_CON_DESTINO',
          'Backend',
        ),
        'Send a session to a habit in Norday Habits',
      );

      await montar(tester, 'pt');
      expect(
        CatalogosCore.logro(contexto, 'ENFOQUE_CON_DESTINO', 'Backend'),
        'Minutos com destino',
      );
      expect(
        CatalogosCore.logroDescripcion(
          contexto,
          'ENFOQUE_CON_DESTINO',
          'Backend',
        ),
        'Envia uma sessão para um hábito do Norday Habits',
      );
    });

    testWidgets('ENFOQUE_TOPE dice «monedas», «coins» y «moedas»', (
      tester,
    ) async {
      await montar(tester, 'es');
      expect(
        CatalogosCore.logroDescripcion(contexto, 'ENFOQUE_TOPE', 'Backend'),
        'Llega al tope de monedas de las sesiones en un día',
      );

      await montar(tester, 'en');
      expect(
        CatalogosCore.logroDescripcion(contexto, 'ENFOQUE_TOPE', 'Backend'),
        'Reach the daily coin limit from sessions',
      );

      await montar(tester, 'pt');
      expect(
        CatalogosCore.logroDescripcion(contexto, 'ENFOQUE_TOPE', 'Backend'),
        'Chega ao limite diário de moedas das sessões',
      );
    });

    testWidgets('RACHA_150 y RACHA_300 (T-121d) salen de la tabla en es, en y '
        'pt', (tester) async {
      const esperado = {
        'es': {
          'RACHA_150': [
            'Ciento cincuenta',
            'Completa un mismo hábito 150 veces',
          ],
          'RACHA_300': ['Trescientas', 'Completa un mismo hábito 300 veces'],
        },
        'en': {
          'RACHA_150': [
            'A hundred and fifty',
            'Complete the same habit 150 times',
          ],
          'RACHA_300': ['Three hundred', 'Complete the same habit 300 times'],
        },
        'pt': {
          'RACHA_150': [
            'Cento e cinquenta',
            'Completa o mesmo hábito 150 vezes',
          ],
          'RACHA_300': ['Trezentas', 'Completa o mesmo hábito 300 vezes'],
        },
      };
      for (final idioma in esperado.keys) {
        await montar(tester, idioma);
        for (final e in esperado[idioma]!.entries) {
          expect(
            CatalogosCore.logro(contexto, e.key, 'Backend'),
            e.value[0],
            reason: '$idioma ${e.key} nombre',
          );
          expect(
            CatalogosCore.logroDescripcion(contexto, e.key, 'Backend'),
            e.value[1],
            reason: '$idioma ${e.key} descripción',
          );
        }
      }
    });

    testWidgets('un código desconocido sigue cayendo al nombre del backend', (
      tester,
    ) async {
      await montar(tester, 'es');
      expect(
        CatalogosCore.logro(contexto, 'CODIGO_INVENTADO', 'Nombre backend'),
        'Nombre backend',
      );
    });
  });

  group('el core manda sobre lo que registre la app', () {
    testWidgets('con registrarLogrosDeDominio con otro texto, gana el del '
        'core', (tester) async {
      CatalogosCore.registrarLogrosDeDominio(
        nombres: (_) => {'PRIMER_HABITO': 'Otro nombre'},
        descripciones: (_) => {'PRIMER_HABITO': 'Otra descripción'},
      );
      await montar(tester, 'en');
      expect(
        CatalogosCore.logro(contexto, 'PRIMER_HABITO', 'Backend'),
        'Your first own habit',
      );
      expect(
        CatalogosCore.logroDescripcion(contexto, 'PRIMER_HABITO', 'Backend'),
        'Create your first custom habit',
      );
    });

    testWidgets('un código que el core no conoce sí lo nombra la app', (
      tester,
    ) async {
      CatalogosCore.registrarLogrosDeDominio(
        nombres: (_) => {'SOLO_APP': 'Solo de la app'},
        descripciones: (_) => {'SOLO_APP': 'Descripción de la app'},
      );
      await montar(tester, 'es');
      expect(
        CatalogosCore.logro(contexto, 'SOLO_APP', 'Backend'),
        'Solo de la app',
      );
    });
  });

  group('origenApp', () {
    test('se lee del JSON del logro', () {
      expect(CatalogosCore.origenDeLogro({'origenApp': 'habitos'}), 'habitos');
      expect(CatalogosCore.origenDeLogro({'origenApp': 'enfoque'}), 'enfoque');
      expect(CatalogosCore.origenDeLogro({'origenApp': null}), isNull);
    });

    test('un logro sin el campo no tiene origen', () {
      expect(CatalogosCore.origenDeLogro({'codigo': 'X'}), isNull);
    });
  });

  group('origenesDeLogro y etiquetaApp', () {
    test('origenesDeLogro', () {
      expect(CatalogosCore.origenesDeLogro({'origenApp': 'habitos'}), [
        'habitos',
      ]);
      expect(CatalogosCore.origenesDeLogro({'origenApp': null}), [
        'habitos',
        'enfoque',
      ]);
      expect(CatalogosCore.origenesDeLogro({'origenApp': 'otra'}), isEmpty);
    });

    testWidgets('etiquetaApp en es, en y pt', (tester) async {
      await montar(tester, 'es');
      expect(CatalogosCore.etiquetaApp(contexto, 'habitos'), 'Habits');
      expect(CatalogosCore.etiquetaApp(contexto, 'enfoque'), 'Focus');
      expect(
        CatalogosCore.etiquetaApp(contexto, 'conocimiento'),
        'Conocimiento',
      );
      expect(CatalogosCore.etiquetaApp(contexto, 'otra'), isNull);
      await montar(tester, 'en');
      expect(CatalogosCore.etiquetaApp(contexto, 'conocimiento'), 'Knowledge');
      await montar(tester, 'pt');
      expect(
        CatalogosCore.etiquetaApp(contexto, 'conocimiento'),
        'Conhecimiento',
      );
    });
  });

  group('etiqueta de origen', () {
    testWidgets('en es: Habits, Focus y Las dos; un valor desconocido no tiene '
        'etiqueta', (tester) async {
      await montar(tester, 'es');
      expect(CatalogosCore.etiquetaOrigenLogro(contexto, 'habitos'), 'Habits');
      expect(CatalogosCore.etiquetaOrigenLogro(contexto, 'enfoque'), 'Focus');
      expect(CatalogosCore.etiquetaOrigenLogro(contexto, null), 'Las dos');
      expect(CatalogosCore.etiquetaOrigenLogro(contexto, 'otra'), isNull);
    });

    testWidgets('en en: Both', (tester) async {
      await montar(tester, 'en');
      expect(CatalogosCore.etiquetaOrigenLogro(contexto, null), 'Both');
      expect(CatalogosCore.etiquetaOrigenLogro(contexto, 'habitos'), 'Habits');
    });

    testWidgets('en pt: Ambas', (tester) async {
      await montar(tester, 'pt');
      expect(CatalogosCore.etiquetaOrigenLogro(contexto, null), 'Ambas');
      expect(CatalogosCore.etiquetaOrigenLogro(contexto, 'enfoque'), 'Focus');
    });
  });
}
