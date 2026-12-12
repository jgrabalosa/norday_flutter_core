import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:norday_flutter_core/l10n/norday_core_localizations.dart';
import 'package:norday_flutter_core/theme/identidades_paleta.dart';
import 'package:norday_flutter_core/widgets/panel_menu_norday.dart';

/// T-226a: el Menú común. Entradas de 48 dp, iconos en `textMuted`, Dulce sin
/// sombra y «Cerrar sesión» con confirmación.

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

PanelMenuNorday _panel({VoidCallback? cerrarSesion, VoidCallback? alPulsar}) =>
    PanelMenuNorday(
      cerrarSesion: cerrarSesion,
      entradas: [
        EntradaMenuNorday(
          icono: LucideIcons.user,
          texto: 'Mi cuenta',
          alPulsar: alPulsar ?? () {},
        ),
        EntradaMenuNorday(
          icono: LucideIcons.heart,
          texto: 'Guarda a Nori',
          destacada: true,
          alPulsar: () {},
        ),
      ],
    );

void main() {
  tearDown(() => aplicarIdentidadEquipada('TEMA_PROFUNDIDAD'));

  for (final escala in [1.0, 2.0]) {
    testWidgets('las entradas miden al menos 48 dp con la letra x$escala', (
      tester,
    ) async {
      await tester.pumpWidget(
        _app(_panel(cerrarSesion: () {}), escala: escala),
      );
      for (final texto in ['Mi cuenta', 'Guarda a Nori', 'Cerrar sesión']) {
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
    });
  }

  testWidgets('los iconos van en textMuted', (tester) async {
    await tester.pumpWidget(_app(_panel(cerrarSesion: () {})));
    final t = identidadEquipadaNotifier.value.tokens;
    final iconos = tester.widgetList<Icon>(find.byType(Icon)).toList();
    expect(iconos, hasLength(3));
    for (final i in iconos) {
      expect(i.color, t.textMuted);
    }
  });

  testWidgets('en Dulce el panel no tiene sombra y lleva filo a lápiz', (
    tester,
  ) async {
    aplicarIdentidadEquipada('TEMA_DULCE');
    await tester.pumpWidget(_app(_panel()));
    final m = tester.widget<Material>(
      find.byKey(const Key('panel_menu_norday')),
    );
    expect(m.elevation, 0);
    expect((m.shape as OutlinedBorder).side.width, greaterThan(0));
  });

  testWidgets('en Profundidad el panel conserva la elevación', (tester) async {
    await tester.pumpWidget(_app(_panel()));
    final m = tester.widget<Material>(
      find.byKey(const Key('panel_menu_norday')),
    );
    expect(m.elevation, PanelMenuNorday.elevacion);
  });

  testWidgets('sin cerrarSesion no hay entrada de salida', (tester) async {
    await tester.pumpWidget(_app(_panel()));
    expect(find.text('Cerrar sesión'), findsNothing);
  });

  testWidgets('cerrar sesión pide confirmar y cancelar no llama', (
    tester,
  ) async {
    var llamadas = 0;
    await tester.pumpWidget(_app(_panel(cerrarSesion: () => llamadas++)));
    await tester.tap(find.byKey(const Key('menu_cerrar_sesion')));
    await tester.pumpAndSettle();
    expect(find.text('¿Cerrar sesión?'), findsOneWidget);
    expect(llamadas, 0);

    await tester.tap(find.byKey(const Key('menu_cerrar_sesion_cancelar')));
    await tester.pumpAndSettle();
    expect(find.text('¿Cerrar sesión?'), findsNothing);
    expect(llamadas, 0);
  });

  testWidgets('confirmar llama a cerrarSesion una vez', (tester) async {
    var llamadas = 0;
    await tester.pumpWidget(_app(_panel(cerrarSesion: () => llamadas++)));
    await tester.tap(find.byKey(const Key('menu_cerrar_sesion')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('menu_cerrar_sesion_confirmar')));
    await tester.pumpAndSettle();
    expect(llamadas, 1);
  });

  testWidgets(
    'mostrar abre el panel con el velo y una entrada llama y cierra',
    (tester) async {
      var pulsadas = 0;
      await tester.pumpWidget(
        _app(
          Builder(
            builder: (ctx) => TextButton(
              onPressed: () => PanelMenuNorday.mostrar(
                ctx,
                entradas: [
                  EntradaMenuNorday(
                    icono: LucideIcons.user,
                    texto: 'Mi cuenta',
                    alPulsar: () => pulsadas++,
                  ),
                ],
              ),
              child: const Text('abrir'),
            ),
          ),
        ),
      );
      await tester.tap(find.text('abrir'));
      await tester.pumpAndSettle();
      expect(find.text('Mi cuenta'), findsOneWidget);
      await tester.tap(find.text('Mi cuenta'));
      await tester.pumpAndSettle();
      expect(pulsadas, 1);
      expect(find.text('Mi cuenta'), findsNothing);
    },
  );
}
