import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:norday_flutter_core/l10n/norday_core_localizations.dart';
import 'package:norday_flutter_core/widgets/objeto/icono_moneda.dart';
import 'package:norday_flutter_core/widgets/objeto/linea_ganado.dart';

/// Lo ganado (D-126, D-127): «+25», la moneda del core y «· +5 XP»; TalkBack
/// lee la frase entera, con la palabra «monedas».
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  GoogleFonts.config.allowRuntimeFetching = false;
  late NordayCoreLocalizations l;

  setUpAll(() async {
    l = await NordayCoreLocalizations.delegate.load(const Locale('es'));
  });

  Future<void> pintar(WidgetTester tester, Widget hijo) async {
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('es'),
        localizationsDelegates: NordayCoreLocalizations.localizationsDelegates,
        supportedLocales: NordayCoreLocalizations.supportedLocales,
        home: Scaffold(body: Center(child: hijo)),
      ),
    );
    await tester.pump(const Duration(milliseconds: 50));
  }

  testWidgets('con monedas y XP: «+25», la moneda y «· +5 XP»', (tester) async {
    final semantica = tester.ensureSemantics();
    await pintar(tester, const LineaGanado(monedas: 25, xp: 5));
    expect(find.text('+25'), findsOneWidget);
    expect(find.byType(IconoMoneda), findsOneWidget);
    expect(find.text('· +5 XP'), findsOneWidget);
    expect(find.bySemanticsLabel(l.ganadoPremio(25, 5)), findsOneWidget);
    expect(l.ganadoPremio(25, 5), '+25 monedas · +5 XP');
    // Lo de dentro no se lee aparte.
    expect(find.semantics.byLabel('+25'), findsNothing);
    semantica.dispose();
  });

  testWidgets('sin XP: solo «+25» y la moneda; TalkBack, las monedas', (
    tester,
  ) async {
    final semantica = tester.ensureSemantics();
    await pintar(tester, const LineaGanado(monedas: 25, xp: 0));
    expect(find.text('+25'), findsOneWidget);
    expect(find.byType(IconoMoneda), findsOneWidget);
    expect(find.textContaining('XP'), findsNothing);
    expect(find.bySemanticsLabel(l.monedasGanadas(25)), findsOneWidget);
    semantica.dispose();
  });

  testWidgets('solo XP: «+5 XP» sin moneda', (tester) async {
    await pintar(tester, const LineaGanado(monedas: 0, xp: 5));
    expect(find.byType(IconoMoneda), findsNothing);
    expect(find.textContaining('+5 XP'), findsOneWidget);
  });

  testWidgets('con los dos a 0, nada', (tester) async {
    await pintar(tester, const LineaGanado(monedas: 0, xp: 0));
    expect(find.byType(IconoMoneda), findsNothing);
    expect(find.byType(Text), findsNothing);
  });

  testWidgets('la moneda lleva el lado que se le pide', (tester) async {
    await pintar(tester, const LineaGanado(monedas: 25, xp: 5, ladoMoneda: 20));
    expect(tester.getSize(find.byType(IconoMoneda)), const Size(20, 20));
  });

  testWidgets('TalkBack: «+1 moneda» en singular, y solo XP se lee «+5 XP»', (
    tester,
  ) async {
    final semantica = tester.ensureSemantics();
    await pintar(tester, const LineaGanado(monedas: 1, xp: 5));
    expect(find.semantics.byLabel('+1 moneda · +5 XP'), findsOneWidget);
    expect(find.semantics.byLabel('+1'), findsNothing);

    await pintar(tester, const LineaGanado(monedas: 0, xp: 5));
    expect(find.semantics.byLabel('+5 XP'), findsOneWidget);
    semantica.dispose();
  });
}
