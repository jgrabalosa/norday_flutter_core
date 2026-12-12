import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:norday_flutter_core/l10n/norday_core_localizations.dart';
import 'package:norday_flutter_core/widgets/animacion_puntos.dart';

Map<String, dynamic> _arb(String idioma) =>
    jsonDecode(File('lib/l10n/core_$idioma.arb').readAsStringSync())
        as Map<String, dynamic>;

Map<String, String> _valores(String idioma) => {
  for (final e in _arb(idioma).entries)
    if (!e.key.startsWith('@') && e.value is String) e.key: e.value as String,
};

void main() {
  group('textos de la moneda', () {
    final esperado = <String, Map<String, String>>{
      'es': {
        'puntos': 'monedas',
        'precio120': '120 monedas',
        'precio1': '1 moneda',
        'faltan1': 'Te falta 1 moneda',
        'faltan60': 'Te faltan 60 monedas',
        'quedaria1': 'Te quedaría 1 moneda',
        'logros25': '+25 monedas',
        'ganadas1': '+1 moneda',
      },
      'en': {
        'puntos': 'coins',
        'precio120': '120 coins',
        'precio1': '1 coin',
        'faltan1': 'You need 1 more coin',
        'faltan60': 'You need 60 more coins',
        'quedaria1': 'You would have 1 coin left',
        'logros25': '+25 coins',
        'ganadas1': '+1 coin',
      },
      'pt': {
        'puntos': 'moedas',
        'precio120': '120 moedas',
        'precio1': '1 moeda',
        'faltan1': 'Falta-te 1 moeda',
        'faltan60': 'Faltam-te 60 moedas',
        'quedaria1': 'Ficarias com 1 moeda',
        'logros25': '+25 moedas',
        'ganadas1': '+1 moeda',
      },
    };

    for (final idioma in ['es', 'en', 'pt']) {
      test('en $idioma, las claves dan el texto de la tabla', () async {
        final l = await NordayCoreLocalizations.delegate.load(Locale(idioma));
        final e = esperado[idioma]!;
        expect(l.puntos, e['puntos']);
        expect(l.tiendaPrecio(120), e['precio120']);
        expect(l.tiendaPrecio(1), e['precio1']);
        expect(l.tiendaTeFaltan(1), e['faltan1']);
        expect(l.tiendaTeFaltan(60), e['faltan60']);
        expect(l.hojaPruebaQuedarian(1), e['quedaria1']);
        expect(l.logrosPuntos(25), e['logros25']);
        expect(l.monedasGanadas(1), e['ganadas1']);
      });

      test('en $idioma, ningún valor del .arb lleva «pts»', () {
        final pts = RegExp(r'\bpts\b');
        final con = _valores(
          idioma,
        ).entries.where((e) => pts.hasMatch(e.value)).map((e) => e.key);
        expect(con, isEmpty);
      });
    }

    test('en es, los textos de la moneda no dicen «puntos»', () {
      final v = _valores('es');
      const claves = [
        'puntos',
        'hojaPrecio',
        'hojaPruebaPrecio',
        'hojaPruebaQuedarian',
        'tiendaPrecio',
        'tiendaPrecioConCantidad',
        'tiendaTeFaltan',
        'logrosPuntos',
        'tiendaAyuda',
        'tiendaPista',
        'perfilEliminarCuerpo',
        'logroDescEnfoqueTope',
        'monedasGanadas',
      ];
      for (final k in claves) {
        expect(v[k], isNotNull, reason: k);
        expect(v[k]!.contains('puntos'), isFalse, reason: k);
      }
    });
  });

  group('AnimacionPuntos.mostrar', () {
    Future<void> lanzar(WidgetTester tester, {String? simbolo}) async {
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('es'),
          localizationsDelegates: const [
            NordayCoreLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: const [Locale('es')],
          home: Builder(
            builder: (context) => TextButton(
              onPressed: () =>
                  AnimacionPuntos.mostrar(context, 25, simbolo: simbolo),
              child: const Text('ir'),
            ),
          ),
        ),
      );
      await tester.tap(find.text('ir'));
      await tester.pump();
    }

    testWidgets('sin símbolo pinta «+25 monedas»', (tester) async {
      await lanzar(tester);
      expect(find.text('+25 monedas'), findsOneWidget);
      await tester.pump(const Duration(seconds: 2));
    });

    testWidgets('con simbolo XP pinta «+25 XP»', (tester) async {
      await lanzar(tester, simbolo: 'XP');
      expect(find.text('+25 XP'), findsOneWidget);
      expect(find.text('+25 monedas'), findsNothing);
      await tester.pump(const Duration(seconds: 2));
    });
  });
}
