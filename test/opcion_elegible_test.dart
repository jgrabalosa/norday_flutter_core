import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:norday_flutter_core/theme/app_theme.dart';
import 'package:norday_flutter_core/theme/identidades_paleta.dart';
import 'package:norday_flutter_core/widgets/opcion_elegible.dart';
import 'package:norday_flutter_core/widgets/lapiz.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  GoogleFonts.config.allowRuntimeFetching = false;

  final inicial = identidadEquipadaNotifier.value;
  tearDown(() => aplicarIdentidadEquipada(inicial.codigo));

  Widget montar({
    required bool elegida,
    bool habilitada = true,
    double escala = 1.0,
    VoidCallback? alPulsar,
  }) => MaterialApp(
    theme: AppTheme.deTema(temaEquipadoNotifier.value),
    home: MediaQuery(
      data: MediaQueryData(textScaler: TextScaler.linear(escala)),
      child: Scaffold(
        body: SizedBox(
          width: 280,
          child: OpcionElegible(
            titulo: 'Sonido de campana',
            subtitulo: 'Suena al terminar la sesión',
            inicio: const Icon(Icons.circle, size: 16),
            fin: const Icon(Icons.check, size: 16),
            elegida: elegida,
            habilitada: habilitada,
            alPulsar: alPulsar ?? () {},
          ),
        ),
      ),
    ),
  );

  ShapeDecoration decoracion(WidgetTester tester) {
    final caja = tester.widget<Container>(
      find
          .descendant(
            of: find.byType(OpcionElegible),
            matching: find.byType(Container),
          )
          .first,
    );
    return caja.decoration! as ShapeDecoration;
  }

  for (final codigo in catalogoIdentidades.keys) {
    group(codigo, () {
      testWidgets('la elegida se distingue de la no elegida', (tester) async {
        aplicarIdentidadEquipada(codigo);
        await tester.pumpWidget(montar(elegida: false));
        final sin = decoracion(tester);
        await tester.pumpWidget(montar(elegida: true));
        final con = decoracion(tester);
        final t = tokens(tester.element(find.byType(OpcionElegible)));

        expect(con.color, t.primary.withValues(alpha: AppOpacidad.seleccion));
        expect(con.color, isNot(sin.color));
        final filo = (con.shape as OutlinedBorder).side;
        expect(filo.color, t.primaryTrazo);

        final titulo = tester.widget<Text>(find.text('Sonido de campana'));
        expect(titulo.style!.color, t.successText);
      });

      testWidgets('Semantics.selected y 48 dp', (tester) async {
        aplicarIdentidadEquipada(codigo);
        for (final elegida in [true, false]) {
          await tester.pumpWidget(montar(elegida: elegida));
          final nodo = tester.getSemantics(find.byType(OpcionElegible));
          expect(nodo.flagsCollection.isSelected.toBoolOrNull(), elegida);
          expect(
            tester.getSize(find.byType(OpcionElegible)).height,
            greaterThanOrEqualTo(48),
          );
        }
      });

      testWidgets('letra x2 sin desbordes', (tester) async {
        aplicarIdentidadEquipada(codigo);
        for (final elegida in [true, false]) {
          await tester.pumpWidget(montar(elegida: elegida, escala: 2.0));
          expect(tester.takeException(), isNull);
        }
      });
    });
  }

  testWidgets('en Dulce la elegida no lleva rayas: filo a lápiz más grueso '
      '(F6)', (tester) async {
    aplicarIdentidadEquipada('TEMA_DULCE');
    await tester.pumpWidget(montar(elegida: true));
    final t = tokens(tester.element(find.byType(OpcionElegible)));
    final forma = decoracion(tester).shape as BordeLapiz;
    expect(forma.rayas, isNull);
    expect(forma.side.width, OpcionElegible.grosorLapiz);
    expect(forma.side.color, t.primaryTrazo);
  });

  testWidgets('deshabilitada no responde al toque', (tester) async {
    var toques = 0;
    await tester.pumpWidget(
      montar(elegida: false, habilitada: false, alPulsar: () => toques++),
    );
    await tester.tap(find.text('Sonido de campana'));
    expect(toques, 0);
  });

  // T-269 (A7): la opción centrada, el chip de técnica de Focus.
  Widget montarCentrada({required bool elegida, double escala = 1.0}) =>
      MaterialApp(
        theme: AppTheme.deTema(temaEquipadoNotifier.value),
        home: MediaQuery(
          data: MediaQueryData(textScaler: TextScaler.linear(escala)),
          child: Scaffold(
            body: Center(
              child: SizedBox(
                width: 80,
                child: OpcionElegible(
                  titulo: 'Cronómetro',
                  subtitulo: 'sin límite',
                  centrada: true,
                  elegida: elegida,
                  alPulsar: () {},
                ),
              ),
            ),
          ),
        ),
      );

  for (final codigo in catalogoIdentidades.keys) {
    group('$codigo centrada', () {
      testWidgets('la elegida lleva relleno, filo y título como en fila', (
        tester,
      ) async {
        aplicarIdentidadEquipada(codigo);
        await tester.pumpWidget(montarCentrada(elegida: true));
        final t = tokens(tester.element(find.byType(OpcionElegible)));
        final con = decoracion(tester);
        expect(con.color, t.primary.withValues(alpha: AppOpacidad.seleccion));
        expect((con.shape as OutlinedBorder).side.color, t.primaryTrazo);
        final titulo = tester.widget<Text>(find.text('Cronómetro'));
        expect(titulo.style!.color, t.successText);
      });

      testWidgets('textos centrados, Semantics.selected y 48 dp', (
        tester,
      ) async {
        aplicarIdentidadEquipada(codigo);
        for (final elegida in [true, false]) {
          await tester.pumpWidget(montarCentrada(elegida: elegida));
          expect(
            tester.widget<Text>(find.text('Cronómetro')).textAlign,
            TextAlign.center,
          );
          expect(
            tester.widget<Text>(find.text('sin límite')).textAlign,
            TextAlign.center,
          );
          final centro = tester.getCenter(find.byType(OpcionElegible)).dx;
          expect(
            (tester.getCenter(find.text('Cronómetro')).dx - centro).abs(),
            lessThan(1),
          );
          expect(
            (tester.getCenter(find.text('sin límite')).dx - centro).abs(),
            lessThan(1),
          );
          final nodo = tester.getSemantics(find.byType(OpcionElegible));
          expect(nodo.flagsCollection.isSelected.toBoolOrNull(), elegida);
          expect(
            tester.getSize(find.byType(OpcionElegible)).height,
            greaterThanOrEqualTo(48),
          );
        }
      });

      testWidgets('letra x2 sin desbordes', (tester) async {
        // Un móvil de alto real: a ×2, en 80 dp, el título se parte letra a
        // letra y en Dulce pasa de los 600 dp de la pantalla de test.
        tester.view.physicalSize = const Size(400, 800);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);
        aplicarIdentidadEquipada(codigo);
        for (final elegida in [true, false]) {
          await tester.pumpWidget(
            montarCentrada(elegida: elegida, escala: 2.0),
          );
          expect(tester.takeException(), isNull);
        }
      });
    });
  }

  testWidgets('en Dulce la elegida centrada no lleva rayas y su filo es el '
      'del lápiz', (tester) async {
    aplicarIdentidadEquipada('TEMA_DULCE');
    await tester.pumpWidget(montarCentrada(elegida: true));
    final forma = decoracion(tester).shape as BordeLapiz;
    expect(forma.rayas, isNull);
    expect(forma.side.width, OpcionElegible.grosorLapiz);
  });

  test('centrada con inicio o con fin lanza AssertionError', () {
    expect(
      () => OpcionElegible(
        titulo: 'a',
        centrada: true,
        inicio: const Icon(Icons.circle),
        elegida: false,
        alPulsar: () {},
      ),
      throwsAssertionError,
    );
    expect(
      () => OpcionElegible(
        titulo: 'a',
        centrada: true,
        fin: const Icon(Icons.check),
        elegida: false,
        alPulsar: () {},
      ),
      throwsAssertionError,
    );
  });
}
