import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:norday_flutter_core/l10n/norday_core_localizations.dart';
import 'package:norday_flutter_core/theme/app_theme.dart';
import 'package:norday_flutter_core/theme/identidades_paleta.dart';
import 'package:norday_flutter_core/theme/paleta_cuarto.dart';
import 'package:norday_flutter_core/widgets/objeto/pastilla_saldo.dart';

/// T-127: la pastilla del saldo, en las tres identidades.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  GoogleFonts.config.allowRuntimeFetching = false;

  final identidadInicial = identidadEquipadaNotifier.value;
  tearDown(() => aplicarIdentidadEquipada(identidadInicial.codigo));

  const codigos = ['TEMA_PROFUNDIDAD', 'TEMA_NEOTOKYO_PLUS', 'TEMA_DULCE'];

  Future<void> montar(
    WidgetTester tester,
    PastillaSaldo pastilla, {
    String idioma = 'es',
  }) async {
    await tester.pumpWidget(
      MaterialApp(
        locale: Locale(idioma),
        localizationsDelegates: NordayCoreLocalizations.localizationsDelegates,
        supportedLocales: NordayCoreLocalizations.supportedLocales,
        theme: AppTheme.deTema(temaEquipadoNotifier.value),
        home: Scaffold(body: Center(child: pastilla)),
      ),
    );
  }

  Color? colorCifra(WidgetTester tester, String texto) =>
      tester.widget<Text>(find.text(texto)).style?.color;

  for (final codigo in codigos) {
    group(codigo, () {
      setUp(() => aplicarIdentidadEquipada(codigo));

      testWidgets('la cifra lleva el separador de miles del idioma', (
        tester,
      ) async {
        await montar(tester, const PastillaSaldo(saldo: 1240));
        expect(find.text('1.240'), findsOneWidget);
      });

      testWidgets('sin colores, la cifra lleva pointsText de la identidad', (
        tester,
      ) async {
        await montar(tester, const PastillaSaldo(saldo: 1240));
        final t = tokens(tester.element(find.byType(PastillaSaldo)));
        expect(colorCifra(tester, '1.240'), t.pointsText);
      });

      testWidgets('con enCuarto, sin forma ni fondo y la cifra en la tinta', (
        tester,
      ) async {
        await montar(tester, const PastillaSaldo(saldo: 1240, enCuarto: true));
        final dentro = find.descendant(
          of: find.byType(PastillaSaldo),
          matching: find.byType(DecoratedBox),
        );
        expect(dentro, findsNothing);
        expect(
          find.descendant(
            of: find.byType(PastillaSaldo),
            matching: find.byType(Container),
          ),
          findsNothing,
        );
        expect(colorCifra(tester, '1.240'), PaletaCuarto.tinta);
      });

      testWidgets('TalkBack lee el precio en monedas', (tester) async {
        final handle = tester.ensureSemantics();
        await montar(tester, const PastillaSaldo(saldo: 1240));
        final l = NordayCoreLocalizations.of(
          tester.element(find.byType(PastillaSaldo)),
        )!;
        expect(find.bySemanticsLabel(l.objetoPrecio(1240)), findsOneWidget);
        handle.dispose();
      });
    });
  }
}
