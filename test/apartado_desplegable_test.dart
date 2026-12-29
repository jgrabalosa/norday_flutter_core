import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:norday_flutter_core/theme/app_theme.dart';
import 'package:norday_flutter_core/theme/identidades_paleta.dart';
import 'package:norday_flutter_core/widgets/apartado_desplegable.dart';
import 'package:norday_flutter_core/widgets/superficie_identidad.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  GoogleFonts.config.allowRuntimeFetching = false;

  final inicial = identidadEquipadaNotifier.value;
  tearDown(() => aplicarIdentidadEquipada(inicial.codigo));

  const cuerpo = 'Cada sesión terminada suma monedas y XP para Nori.';

  Widget montar({
    required bool abierto,
    VoidCallback? alPulsar,
    double escala = 1.0,
    bool reducir = false,
  }) => MaterialApp(
    theme: AppTheme.deTema(temaEquipadoNotifier.value),
    home: MediaQuery(
      data: MediaQueryData(
        textScaler: TextScaler.linear(escala),
        disableAnimations: reducir,
      ),
      child: Scaffold(
        body: SingleChildScrollView(
          child: SizedBox(
            width: 320,
            child: ApartadoDesplegable(
              titulo: 'Cómo se gana',
              cuerpo: const Text(cuerpo),
              abierto: abierto,
              alPulsar: alPulsar ?? () {},
            ),
          ),
        ),
      ),
    ),
  );

  final cabecera = find.descendant(
    of: find.byType(ApartadoDesplegable),
    matching: find.byType(InkWell),
  );

  for (final codigo in catalogoIdentidades.keys) {
    group(codigo, () {
      testWidgets('superficie, chevrón en points y cuerpo según abierto', (
        tester,
      ) async {
        aplicarIdentidadEquipada(codigo);
        for (final abierto in [false, true]) {
          await tester.pumpWidget(montar(abierto: abierto));
          expect(
            find.descendant(
              of: find.byType(ApartadoDesplegable),
              matching: find.byType(SuperficieIdentidad),
            ),
            findsOneWidget,
          );
          final t = tokens(tester.element(find.byType(ApartadoDesplegable)));
          final icono = tester.widget<Icon>(
            find.byIcon(
              abierto ? LucideIcons.chevronUp : LucideIcons.chevronDown,
            ),
          );
          expect(icono.color, t.points);
          expect(find.text(cuerpo), abierto ? findsOneWidget : findsNothing);
        }
      });

      testWidgets('letra x2 sin excepción', (tester) async {
        aplicarIdentidadEquipada(codigo);
        for (final abierto in [false, true]) {
          await tester.pumpWidget(montar(abierto: abierto, escala: 2.0));
          expect(tester.takeException(), isNull);
        }
      });
    });
  }

  testWidgets('en Profundidad tiene tarjeta: fondo y filo', (tester) async {
    aplicarIdentidadEquipada('TEMA_PROFUNDIDAD');
    await tester.pumpWidget(montar(abierto: false));
    final caja =
        tester
                .widget<Container>(
                  find
                      .descendant(
                        of: find.byType(SuperficieIdentidad),
                        matching: find.byType(Container),
                      )
                      .first,
                )
                .decoration!
            as ShapeDecoration;
    expect(caja.color, isNotNull);
    expect((caja.shape as OutlinedBorder).side.style, BorderStyle.solid);
  });

  testWidgets('tocar el título llama a alPulsar; el cuerpo no', (tester) async {
    var veces = 0;
    await tester.pumpWidget(montar(abierto: false, alPulsar: () => veces++));
    await tester.tap(find.text('Cómo se gana'));
    expect(veces, 1);

    await tester.pumpWidget(montar(abierto: true, alPulsar: () => veces++));
    // Sobre el primer renglón del texto: el centro de su caja puede caer en
    // un hueco.
    await tester.tapAt(
      tester.getTopLeft(find.text(cuerpo)) + const Offset(8, 8),
    );
    expect(veces, 1);
  });

  testWidgets('la cabecera mide al menos altoMinimoCabecera', (tester) async {
    await tester.pumpWidget(montar(abierto: false));
    expect(
      tester.getSize(cabecera).height,
      greaterThanOrEqualTo(ApartadoDesplegable.altoMinimoCabecera),
    );
  });

  testWidgets('con reducir movimiento no hay AnimatedSize y abre de golpe', (
    tester,
  ) async {
    final animado = find.descendant(
      of: find.byType(ApartadoDesplegable),
      matching: find.byType(AnimatedSize),
    );
    await tester.pumpWidget(montar(abierto: false, reducir: true));
    expect(animado, findsNothing);
    await tester.pumpWidget(montar(abierto: true, reducir: true));
    await tester.pump();
    expect(find.text(cuerpo), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.pumpWidget(montar(abierto: false));
    expect(animado, findsOneWidget);
  });

  testWidgets('TalkBack: botón con título y estado expandido', (tester) async {
    final handle = tester.ensureSemantics();
    for (final abierto in [false, true]) {
      await tester.pumpWidget(montar(abierto: abierto));
      expect(
        tester.getSemantics(cabecera),
        isSemantics(
          label: 'Cómo se gana',
          isButton: true,
          hasExpandedState: true,
          isExpanded: abierto,
          hasTapAction: true,
        ),
      );
    }
    handle.dispose();
  });
}
