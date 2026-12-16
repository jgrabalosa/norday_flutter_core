import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:norday_flutter_core/l10n/norday_core_localizations.dart';
import 'package:norday_flutter_core/theme/identidades_paleta.dart';
import 'package:norday_flutter_core/widgets/panel_menu_norday.dart';

/// T-264: el Menú común es el de Habits: grupos, filo, entradas de 44 dp,
/// iconos en `points`, anclado abajo a la derecha.

Widget _app(Widget hijo, {double escala = 1}) => MaterialApp(
  localizationsDelegates: NordayCoreLocalizations.localizationsDelegates,
  supportedLocales: NordayCoreLocalizations.supportedLocales,
  locale: const Locale('es'),
  builder: (ctx, child) => MediaQuery(
    data: MediaQuery.of(ctx).copyWith(textScaler: TextScaler.linear(escala)),
    child: child!,
  ),
  home: Scaffold(body: Center(child: hijo)),
);

PanelMenuNorday _panel({VoidCallback? alPulsar, VoidCallback? alCerrar}) =>
    PanelMenuNorday(
      alCerrar: alCerrar,
      grupos: [
        [
          EntradaMenuNorday(
            icono: LucideIcons.heart,
            texto: 'Guarda a Nori',
            destacada: true,
            alPulsar: () {},
          ),
        ],
        const [],
        [
          EntradaMenuNorday(
            icono: LucideIcons.user,
            texto: 'Mi cuenta',
            alPulsar: alPulsar ?? () {},
          ),
          EntradaMenuNorday(
            icono: LucideIcons.settings,
            texto: 'Ajustes',
            alPulsar: () {},
          ),
        ],
      ],
    );

void main() {
  tearDown(() => aplicarIdentidadEquipada('TEMA_PROFUNDIDAD'));

  for (final tema in ['TEMA_PROFUNDIDAD', 'TEMA_NEOTOKYO', 'TEMA_DULCE']) {
    for (final escala in [1.0, 2.0]) {
      testWidgets('$tema x$escala: entradas ≥ 44 dp, iconos y filo', (
        tester,
      ) async {
        aplicarIdentidadEquipada(tema);
        await tester.pumpWidget(_app(_panel(), escala: escala));
        final t = identidadEquipadaNotifier.value.tokens;

        for (final texto in ['Guarda a Nori', 'Mi cuenta', 'Ajustes']) {
          final fila = find.ancestor(
            of: find.text(texto),
            matching: find.byType(InkWell),
          );
          expect(
            tester.getSize(fila.first).height,
            greaterThanOrEqualTo(PanelMenuNorday.altoMinimoEntrada),
            reason: texto,
          );
        }

        Color? colorIcono(IconData d) => tester
            .widget<Icon>(
              find.byWidgetPredicate((w) => w is Icon && w.icon == d),
            )
            .color;
        expect(colorIcono(LucideIcons.user), t.points);
        expect(colorIcono(LucideIcons.settings), t.points);
        expect(colorIcono(LucideIcons.heart), t.primaryTrazo);

        final textoDestacado = tester.widget<Text>(find.text('Guarda a Nori'));
        expect(textoDestacado.style?.color, t.successText);

        // Tres grupos, uno vacío: un solo hueco entre grupos con entradas.
        expect(find.byKey(const Key('panel_menu_filo')), findsOneWidget);
      });
    }
  }

  testWidgets('tocar una entrada llama primero a alCerrar y luego a alPulsar', (
    tester,
  ) async {
    final orden = <String>[];
    await tester.pumpWidget(
      _app(
        _panel(
          alCerrar: () => orden.add('cerrar'),
          alPulsar: () => orden.add('pulsar'),
        ),
      ),
    );
    await tester.tap(find.text('Mi cuenta'));
    await tester.pump();
    expect(orden, ['cerrar', 'pulsar']);
  });

  testWidgets('mostrar: anclado abajo a la derecha, ancho justo, y se cierra', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    var pulsadas = 0;
    await tester.pumpWidget(
      _app(
        Builder(
          builder: (ctx) => TextButton(
            onPressed: () => PanelMenuNorday.mostrar(
              ctx,
              alturaBarra: 80,
              grupos: [
                [
                  EntradaMenuNorday(
                    icono: LucideIcons.user,
                    texto: 'Mi cuenta',
                    alPulsar: () => pulsadas++,
                  ),
                ],
              ],
            ),
            child: const Text('abrir'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('abrir'));
    await tester.pumpAndSettle();

    final r = tester.getRect(find.byKey(const Key('panel_menu_norday')));
    expect(r.right, 400 - 8);
    expect(r.bottom, 800 - 80 - 8);
    expect(r.width, lessThan(400 - 16));

    await tester.tap(find.text('Mi cuenta'));
    await tester.pumpAndSettle();
    expect(pulsadas, 1);
    expect(find.text('Mi cuenta'), findsNothing);
  });
}
