import 'package:flutter/material.dart';
import 'package:norday_flutter_core/theme/identidad_paleta.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:norday_flutter_core/theme/paleta_cuarto.dart';
import 'package:norday_flutter_core/theme/app_theme.dart';
import 'package:norday_flutter_core/theme/identidades_paleta.dart';
import 'package:norday_flutter_core/widgets/burbuja_contexto.dart';
import 'package:norday_flutter_core/widgets/fondo_identidad.dart';
import 'package:norday_flutter_core/widgets/superficie_identidad.dart';

/// Los primeros tests de widget del core.
///
/// `flutter analyze` no ve el layout: un `Stack` al que se le olvidó el
/// `StackFit.expand` colapsó el fondo a cero y pasó el analizador y los tests
/// unitarios sin decir nada. Esto cubre esa clase de fallo — que algo se
/// construya y ocupe sitio — no que sea bonito, que eso se mira en pantalla.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  // Sin esto, construir un tema en un test intenta bajar las fuentes por HTTP.
  GoogleFonts.config.allowRuntimeFetching = false;

  final identidadInicial = identidadEquipadaNotifier.value;
  tearDown(() => aplicarIdentidadEquipada(identidadInicial.codigo));

  Widget montar(Widget child) => MaterialApp(
    theme: AppTheme.deTema(temaEquipadoNotifier.value),
    home: Scaffold(body: child),
  );

  testWidgets(
    'la superficie construye y ocupa sitio en las cuatro identidades',
    (tester) async {
      for (final codigo in catalogoIdentidades.keys) {
        aplicarIdentidadEquipada(codigo);
        await tester.pumpWidget(
          montar(const SuperficieIdentidad(child: Text('contenido'))),
        );
        await tester.pump();

        expect(find.text('contenido'), findsOneWidget, reason: codigo);
        final tamano = tester.getSize(find.byType(SuperficieIdentidad));
        expect(tamano.width, greaterThan(0), reason: codigo);
        expect(tamano.height, greaterThan(0), reason: codigo);
      }
    },
  );

  group('superficie elegible', () {
    ShapeDecoration decoracion(WidgetTester tester) {
      final caja = tester.widget<Container>(
        find
            .descendant(
              of: find.byType(SuperficieIdentidad),
              matching: find.byType(Container),
            )
            .first,
      );
      return caja.decoration! as ShapeDecoration;
    }

    Future<ShapeDecoration> pinta(
      WidgetTester tester,
      String codigo, {
      required bool elegible,
    }) async {
      aplicarIdentidadEquipada(codigo);
      await tester.pumpWidget(
        montar(SuperficieIdentidad(elegible: elegible, child: const Text('x'))),
      );
      await tester.pump();
      return decoracion(tester);
    }

    testWidgets('en Profundidad pinta relleno surface a 0,5 y filo claro; '
        'sin el modo, nada', (tester) async {
      final sin = await pinta(tester, 'TEMA_PROFUNDIDAD', elegible: false);
      expect(sin.color, isNull);
      expect((sin.shape as RoundedRectangleBorder).side, BorderSide.none);

      final con = await pinta(tester, 'TEMA_PROFUNDIDAD', elegible: true);
      final t = tokens(tester.element(find.text('x')));
      expect(con.color, t.surface.withValues(alpha: 0.5));
      expect(
        (con.shape as RoundedRectangleBorder).side.color,
        Colors.white.withValues(alpha: 0.08),
      );
    });

    testWidgets('en Neotokyo+ y Dulce no cambia nada', (tester) async {
      for (final codigo in catalogoIdentidades.keys) {
        if (codigo == 'TEMA_PROFUNDIDAD') continue;
        final sin = await pinta(tester, codigo, elegible: false);
        final con = await pinta(tester, codigo, elegible: true);
        expect(con.color, sin.color, reason: codigo);
        expect(con.shape, sin.shape, reason: codigo);
      }
    });
  });

  testWidgets('la superficie protagonista traslúcida sigue pintando su hijo', (
    tester,
  ) async {
    // 0.75 es lo que usan el login, Tienda, Colección y Logros. Sólo tiene
    // efecto en glass, así que las otras tres pasan por el mismo camino sin
    // que cambie nada: eso es justo lo que hay que comprobar.
    for (final codigo in catalogoIdentidades.keys) {
      aplicarIdentidadEquipada(codigo);
      await tester.pumpWidget(
        montar(
          const SuperficieIdentidad(
            protagonista: true,
            opacidadSuperficie: 0.75,
            child: Text('contenido'),
          ),
        ),
      );
      await tester.pump();
      expect(find.text('contenido'), findsOneWidget, reason: codigo);
    }
  });

  testWidgets('la burbuja pinta texto en las cuatro formas', (tester) async {
    // Se busca el widget Text, no su contenido: Neotokyo+ pasa la frase a
    // mayúsculas y un find.text con el original fallaría sólo ahí.
    for (final codigo in catalogoIdentidades.keys) {
      aplicarIdentidadEquipada(codigo);
      await tester.pumpWidget(
        montar(const BurbujaContexto(texto: 'buen ritmo')),
      );
      await tester.pump();
      expect(find.byType(Text), findsOneWidget, reason: codigo);
    }
  });

  testWidgets('la burbuja del cuarto es una sola forma en las tres '
      'identidades (T-178a)', (tester) async {
    for (final codigo in catalogoIdentidades.keys) {
      aplicarIdentidadEquipada(codigo);
      await tester.pumpWidget(
        montar(const BurbujaContexto(texto: 'buen ritmo', enCuarto: true)),
      );
      await tester.pump();
      final texto = tester.widget<Text>(find.byType(Text));
      final base = PaletaCuarto.textoCuarto().bodyLarge!;
      expect(texto.style?.color, PaletaCuarto.tinta, reason: codigo);
      expect(texto.style?.fontFamily, base.fontFamily, reason: codigo);
      expect(texto.style?.fontSize, 16, reason: codigo);
      expect(find.text('buen ritmo'), findsOneWidget, reason: codigo);
      expect(
        find.byWidgetPredicate(
          (w) => w is Icon && w.icon == LucideIcons.rocket,
        ),
        findsNothing,
        reason: codigo,
      );
      final sombras = tester.widgetList<Container>(find.byType(Container)).any((
        c,
      ) {
        final d = c.decoration;
        return d is BoxDecoration && (d.boxShadow?.isNotEmpty ?? false);
      });
      expect(sombras, isFalse, reason: codigo);
      final pico = find.byKey(const ValueKey('burbuja_pico'));
      expect(pico, findsOneWidget, reason: codigo);
      expect(
        tester.getCenter(pico).dx,
        closeTo(tester.getCenter(find.byType(Text)).dx, 1),
        reason: codigo,
      );
    }
  });

  testWidgets('la burbuja sin enCuarto: 14 y textMuted, con degradado '
      '(T-160)', (tester) async {
    aplicarIdentidadEquipada('TEMA_PROFUNDIDAD');
    await tester.pumpWidget(montar(const BurbujaContexto(texto: 'buen ritmo')));
    await tester.pump();
    final ctx = tester.element(find.byType(BurbujaContexto));
    final texto = tester.widget<Text>(find.byType(Text));
    expect(texto.style?.fontSize, tamanoLectura(identidad(ctx), 14));
    expect(texto.style?.color, tokens(ctx).textMuted);
    expect(
      tester
          .widgetList<Container>(find.byType(Container))
          .any((c) => (c.decoration as BoxDecoration?)?.gradient != null),
      isTrue,
    );
  });

  testWidgets('la burbuja usa el color que le pasan, en las cuatro formas', (
    tester,
  ) async {
    // El dashboard lo necesita para marcar el día completado. Sin este test,
    // que una rama se dejara el `color ??` no lo vería nadie.
    const tinta = Color(0xFF123456);

    for (final codigo in catalogoIdentidades.keys) {
      aplicarIdentidadEquipada(codigo);
      await tester.pumpWidget(
        montar(const BurbujaContexto(texto: 'buen ritmo', color: tinta)),
      );
      await tester.pump();

      final texto = tester.widget<Text>(find.byType(Text));
      expect(texto.style?.color, tinta, reason: codigo);
    }
  });

  testWidgets('el fondo llena el Stack cuando el Stack se lo permite', (
    tester,
  ) async {
    for (final codigo in catalogoIdentidades.keys) {
      aplicarIdentidadEquipada(codigo);
      await tester.pumpWidget(
        montar(const Stack(fit: StackFit.expand, children: [FondoIdentidad()])),
      );
      await tester.pump();

      final tamano = tester.getSize(find.byType(FondoIdentidad));
      expect(tamano.width, greaterThan(0), reason: codigo);
      expect(tamano.height, greaterThan(0), reason: codigo);
    }
  });

  testWidgets('sin StackFit.expand el fondo colapsa a cero', (tester) async {
    // Este test afirma el fallo A PROPÓSITO, y es lo que hace que el de
    // arriba signifique algo: si `CustomPaint` sin hijo dejara de colapsar
    // con restricciones sueltas, el otro test pasaría por casualidad y nadie
    // se enteraría. Aquí está escrito el motivo por el que el `StackFit`
    // no es opcional.
    aplicarIdentidadEquipada('TEMA_PROFUNDIDAD');
    await tester.pumpWidget(montar(const Stack(children: [FondoIdentidad()])));
    await tester.pump();

    expect(tester.getSize(find.byType(FondoIdentidad)), Size.zero);
  });
}
