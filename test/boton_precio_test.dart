import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:norday_flutter_core/l10n/norday_core_localizations.dart';
import 'package:norday_flutter_core/theme/app_theme.dart';
import 'package:norday_flutter_core/theme/identidades_paleta.dart';
import 'package:norday_flutter_core/widgets/objeto/boton_precio.dart';

/// T-128: el botón de precio, en las tres identidades.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  GoogleFonts.config.allowRuntimeFetching = false;

  final identidadInicial = identidadEquipadaNotifier.value;
  tearDown(() => aplicarIdentidadEquipada(identidadInicial.codigo));

  const codigos = ['TEMA_PROFUNDIDAD', 'TEMA_NEOTOKYO_PLUS', 'TEMA_DULCE'];

  Future<void> montar(WidgetTester tester, BotonPrecio boton) async {
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('es'),
        localizationsDelegates: NordayCoreLocalizations.localizationsDelegates,
        supportedLocales: NordayCoreLocalizations.supportedLocales,
        theme: AppTheme.deTema(temaEquipadoNotifier.value),
        home: Scaffold(body: Center(child: boton)),
      ),
    );
  }

  NordayCoreLocalizations loc(WidgetTester tester) =>
      NordayCoreLocalizations.of(tester.element(find.byType(BotonPrecio)))!;

  FilledButton boton(WidgetTester tester) =>
      tester.widget<FilledButton>(find.byType(FilledButton));

  for (final codigo in codigos) {
    group(codigo, () {
      setUp(() => aplicarIdentidadEquipada(codigo));

      testWidgets('con saldo: icono, cifra y se puede tocar', (tester) async {
        var llamadas = 0;
        await montar(
          tester,
          BotonPrecio(precio: 350, saldo: 400, alComprar: () => llamadas++),
        );
        expect(find.text('350'), findsOneWidget);
        expect(
          find.byWidgetPredicate(
            (w) =>
                w is Image &&
                w.image is AssetImage &&
                (w.image as AssetImage).assetName == 'assets/tienda/moneda.png',
          ),
          findsOneWidget,
        );
        await tester.tap(find.byType(FilledButton));
        expect(llamadas, 1);
      });

      testWidgets('la cifra lleva el separador de miles', (tester) async {
        await montar(
          tester,
          BotonPrecio(precio: 1240, saldo: 2000, alComprar: () {}),
        );
        expect(find.text('1.240'), findsOneWidget);
      });

      testWidgets('gratis: «Gratis» y se puede tocar', (tester) async {
        var llamadas = 0;
        await montar(
          tester,
          BotonPrecio(precio: 0, saldo: 0, alComprar: () => llamadas++),
        );
        expect(find.text(loc(tester).objetoGratis), findsOneWidget);
        await tester.tap(find.byType(FilledButton));
        expect(llamadas, 1);
      });

      testWidgets('no llega: «Te faltan 60» y apagado', (tester) async {
        var llamadas = 0;
        await montar(
          tester,
          BotonPrecio(precio: 350, saldo: 290, alComprar: () => llamadas++),
        );
        expect(find.text(loc(tester).objetoTeFaltanCorto(60)), findsOneWidget);
        expect(boton(tester).onPressed, isNull);
        await tester.tap(find.byType(FilledButton), warnIfMissed: false);
        expect(llamadas, 0);
      });

      testWidgets('comprando: ruedecita y apagado', (tester) async {
        await montar(
          tester,
          BotonPrecio(
            precio: 350,
            saldo: 400,
            alComprar: () {},
            comprando: true,
          ),
        );
        expect(find.byType(CircularProgressIndicator), findsOneWidget);
        expect(find.text('350'), findsNothing);
        expect(boton(tester).onPressed, isNull);
      });

      testWidgets('el relleno es primary de la identidad', (tester) async {
        await montar(
          tester,
          BotonPrecio(precio: 350, saldo: 400, alComprar: () {}),
        );
        final t = tokens(tester.element(find.byType(BotonPrecio)));
        final estilo = boton(tester).style!;
        expect(estilo.backgroundColor!.resolve({}), t.primary);
        expect(estilo.foregroundColor!.resolve({}), t.tinta);
      });

      testWidgets('TalkBack dice lo que hace en los tres estados', (
        tester,
      ) async {
        final handle = tester.ensureSemantics();
        await montar(
          tester,
          BotonPrecio(precio: 350, saldo: 400, alComprar: () {}),
        );
        final l = loc(tester);
        expect(
          find.bySemanticsLabel(l.objetoComprarPor(l.objetoPrecio(350))),
          findsOneWidget,
        );
        expect(
          l.objetoComprarPor(l.objetoPrecio(350)),
          'Comprar por 350 monedas',
        );

        await montar(
          tester,
          BotonPrecio(precio: 0, saldo: 0, alComprar: () {}),
        );
        expect(find.bySemanticsLabel(l.objetoConseguirGratis), findsOneWidget);

        await montar(
          tester,
          BotonPrecio(precio: 350, saldo: 290, alComprar: () {}),
        );
        expect(find.bySemanticsLabel(l.objetoTeFaltan(60)), findsOneWidget);
        handle.dispose();
      });

      testWidgets('TalkBack puede pulsarlo si está activo, y no si no', (
        tester,
      ) async {
        final handle = tester.ensureSemantics();
        var llamadas = 0;
        await montar(
          tester,
          BotonPrecio(precio: 350, saldo: 400, alComprar: () => llamadas++),
        );
        final l = loc(tester);
        final activo = find.bySemanticsLabel(
          l.objetoComprarPor(l.objetoPrecio(350)),
        );
        expect(
          tester.getSemantics(activo),
          matchesSemantics(
            label: l.objetoComprarPor(l.objetoPrecio(350)),
            isButton: true,
            hasEnabledState: true,
            isEnabled: true,
            hasTapAction: true,
          ),
        );
        tester.semantics.tap(
          find.semantics.byLabel(l.objetoComprarPor(l.objetoPrecio(350))),
        );
        expect(llamadas, 1);

        await montar(
          tester,
          BotonPrecio(precio: 350, saldo: 290, alComprar: () => llamadas++),
        );
        expect(
          tester.getSemantics(find.bySemanticsLabel(l.objetoTeFaltan(60))),
          matchesSemantics(
            label: l.objetoTeFaltan(60),
            isButton: true,
            hasEnabledState: true,
            isEnabled: false,
            hasTapAction: false,
          ),
        );
        handle.dispose();
      });
    });
  }
}
