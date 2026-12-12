import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:norday_flutter_core/l10n/norday_core_localizations.dart';
import 'package:norday_flutter_core/theme/app_theme.dart';
import 'package:norday_flutter_core/theme/identidad_paleta.dart';
import 'package:norday_flutter_core/theme/identidades_paleta.dart';
import 'package:norday_flutter_core/widgets/objeto/pestanas_botones.dart';
import 'package:norday_flutter_core/widgets/objeto/pestanas_objeto.dart';

/// H43 (T-246): las pestañas de la Tienda como cuatro botones con icono.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  GoogleFonts.config.allowRuntimeFetching = false;

  const pestanas = [
    PestanaObjeto(id: 'a', nombre: 'Nori', icono: LucideIcons.shirt),
    PestanaObjeto(
      id: 'b',
      nombre: 'Casa',
      icono: LucideIcons.sofa,
      hayNuevas: true,
    ),
    PestanaObjeto(id: 'c', nombre: 'Identidades', icono: LucideIcons.palette),
    PestanaObjeto(id: 'd', nombre: 'Comida y pausas', icono: LucideIcons.apple),
  ];

  Future<void> montar(
    WidgetTester tester, {
    String elegida = 'a',
    required ValueChanged<String> alElegir,
    IdentidadPaleta? identidad,
    double escala = 1.0,
    double ancho = 360,
  }) async {
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('es'),
        localizationsDelegates: NordayCoreLocalizations.localizationsDelegates,
        supportedLocales: NordayCoreLocalizations.supportedLocales,
        theme: AppTheme.deTema(
          (identidad ?? catalogoIdentidades.values.first).tokens,
        ),
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: TextScaler.linear(escala)),
          child: child!,
        ),
        home: Scaffold(
          body: Align(
            alignment: Alignment.topLeft,
            child: SizedBox(
              width: ancho,
              child: PestanasBotones(
                prefijoClave: 'tienda_',
                elegida: elegida,
                alElegir: alElegir,
                pestanas: pestanas,
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  ShapeDecoration decoracion(WidgetTester tester, String id) {
    final caja = find.ancestor(
      of: find.byKey(ValueKey('tienda_pestana_$id')),
      matching: find.byType(AnimatedContainer),
    );
    return tester
            .widget<Container>(
              find.descendant(of: caja, matching: find.byType(Container)).first,
            )
            .decoration!
        as ShapeDecoration;
  }

  testWidgets('en las tres identidades: relleno, texto y forma', (
    tester,
  ) async {
    final inicial = identidadEquipadaNotifier.value.codigo;
    addTearDown(() => aplicarIdentidadEquipada(inicial));
    for (final id in catalogoIdentidades.values) {
      aplicarIdentidadEquipada(id.codigo);
      await montar(tester, identidad: id, alElegir: (_) {});
      final t = id.tokens;

      final elegido = decoracion(tester, 'a');
      expect(elegido.color, t.primary, reason: id.codigo);
      final otro = decoracion(tester, 'c');
      expect(otro.color, t.surface2, reason: id.codigo);

      final nori = tester.widget<Text>(find.text('Nori')).style!;
      final casa = tester.widget<Text>(find.text('Casa')).style!;
      expect(nori.color, t.tinta, reason: id.codigo);
      expect(casa.color, t.text, reason: id.codigo);

      if (id.forma == FormaIdentidad.chamfer) {
        expect(elegido.shape, isA<BeveledRectangleBorder>());
        expect(otro.shape, isA<BeveledRectangleBorder>());
      } else {
        expect(elegido.shape, isA<RoundedRectangleBorder>());
        expect(otro.shape, isA<RoundedRectangleBorder>());
      }
    }
  });

  testWidgets('cuatro del mismo ancho, 68 de alto mínimo, 12 y 8 de margen', (
    tester,
  ) async {
    await montar(tester, alElegir: (_) {});
    final rects = [
      for (final id in ['a', 'b', 'c', 'd'])
        tester.getRect(
          find.ancestor(
            of: find.byKey(ValueKey('tienda_pestana_$id')),
            matching: find.byType(AnimatedContainer),
          ),
        ),
    ];
    for (final r in rects) {
      expect(r.width, rects.first.width);
      expect(r.height, greaterThanOrEqualTo(68));
    }
    expect(rects.first.left, 12);
    expect(rects[1].left - rects[0].right, 8);
    expect(rects.last.right, 348);
  });

  testWidgets('tocar otro llama a alElegir con su id; el elegido, no', (
    tester,
  ) async {
    final elegidas = <String>[];
    await montar(tester, alElegir: elegidas.add);
    await tester.tap(find.byKey(const ValueKey('tienda_pestana_a')));
    expect(elegidas, isEmpty);
    await tester.tap(find.byKey(const ValueKey('tienda_pestana_c')));
    expect(elegidas, ['c']);
  });

  testWidgets('el punto sale solo con hayNuevas y el Semantics dice Nuevo', (
    tester,
  ) async {
    final semantica = tester.ensureSemantics();
    await montar(tester, alElegir: (_) {});
    expect(find.byKey(const ValueKey('tienda_punto_b')), findsOneWidget);
    expect(find.byKey(const ValueKey('tienda_punto_a')), findsNothing);
    expect(
      tester.getSize(find.byKey(const ValueKey('tienda_punto_b'))),
      const Size(8, 8),
    );
    expect(
      tester.getSemantics(find.byKey(const ValueKey('tienda_pestana_b'))),
      matchesSemantics(
        label: 'Casa, Nuevo',
        isButton: true,
        isSelected: false,
        hasSelectedState: true,
      ),
    );
    expect(
      tester.getSemantics(find.byKey(const ValueKey('tienda_pestana_a'))),
      matchesSemantics(
        label: 'Nori',
        isButton: true,
        isSelected: true,
        hasSelectedState: true,
      ),
    );
    semantica.dispose();
  });

  testWidgets('con letra ×2 no hay desbordes y el nombre largo se ve entero', (
    tester,
  ) async {
    await montar(tester, escala: 2.0, alElegir: (_) {});
    expect(tester.takeException(), isNull);
    final texto = tester.widget<Text>(find.text('Comida y pausas'));
    expect(texto.maxLines, isNull);
    final caja = tester.renderObject<RenderParagraph>(
      find.text('Comida y pausas'),
    );
    expect(caja.didExceedMaxLines, isFalse);
    expect(find.textContaining('…'), findsNothing);
  });

  final nombres = [for (final p in pestanas) p.nombre];

  int lineasDe(WidgetTester tester, String nombre) {
    final caja = tester.renderObject<RenderParagraph>(find.text(nombre));
    final cajas = caja.getBoxesForSelection(
      TextSelection(baseOffset: 0, extentOffset: nombre.length),
    );
    return {for (final b in cajas) b.top.round()}.length;
  }

  /// Ninguna palabra queda partida entre dos líneas.
  void sinPalabrasPartidas(WidgetTester tester, String nombre, String r) {
    final caja = tester.renderObject<RenderParagraph>(find.text(nombre));
    expect(
      lineasDe(tester, nombre),
      lessThanOrEqualTo(nombre.split(' ').length),
      reason: '$r $nombre',
    );
    // Cada palabra, sola, ocupa una única caja (una línea): no está partida.
    var pos = 0;
    for (final palabra in nombre.split(' ')) {
      final cajas = caja.getBoxesForSelection(
        TextSelection(baseOffset: pos, extentOffset: pos + palabra.length),
      );
      final tops = {for (final b in cajas) b.top.round()};
      expect(tops.length, 1, reason: '$r «$palabra» partida');
      pos += palabra.length + 1;
    }
  }

  testWidgets('el nombre no se parte por dentro de una palabra', (
    tester,
  ) async {
    final inicial = identidadEquipadaNotifier.value.codigo;
    addTearDown(() => aplicarIdentidadEquipada(inicial));
    for (final id in catalogoIdentidades.values) {
      aplicarIdentidadEquipada(id.codigo);
      // En test no hay fuente real: Ahem mide 12 px por letra, ~1,75 veces la
      // de la app. 560 y 676 equivalen a 320 y 386 dp con la letra real.
      // A ×2 ni el suelo del 60 % basta (tampoco con la letra real a 320):
      // solo se exige que no desborde.
      for (final ancho in [560.0, 676.0]) {
        for (final escala in [1.0, 1.3, 2.0]) {
          await montar(
            tester,
            identidad: id,
            escala: escala,
            ancho: ancho,
            alElegir: (_) {},
          );
          final r = '${id.codigo} $ancho x$escala';
          expect(tester.takeException(), isNull, reason: r);
          // Si ni con el suelo del 60 % cabe, no se fuerza (se queda la letra
          // de hoy): solo se exige no partir cuando la función encogió.
          final tam = tester
              .widget<Text>(find.text('Identidades'))
              .style!
              .fontSize!;
          final encogida = tam < tamanoLectura(id, 12) - 0.001;
          if (escala == 1.0 && ancho == 560) {
            expect(encogida, isTrue, reason: r);
          }
          if (!encogida) continue;
          for (final n in nombres) {
            sinPalabrasPartidas(tester, n, r);
          }
          expect(lineasDe(tester, 'Identidades'), 1, reason: r);
        }
      }
    }
  });

  testWidgets('Comida y pausas entera y en dos líneas con letra 1', (
    tester,
  ) async {
    await montar(tester, ancho: 676, alElegir: (_) {});
    expect(lineasDe(tester, 'Comida y pausas'), lessThanOrEqualTo(2));
    expect(find.textContaining('…'), findsNothing);
  });

  testWidgets('un nombre que cabe no cambia de tamaño de letra', (
    tester,
  ) async {
    await montar(tester, ancho: 560, alElegir: (_) {});
    final id = catalogoIdentidades.values.first;
    expect(
      tester.widget<Text>(find.text('Casa')).style!.fontSize,
      tamanoLectura(id, 12),
    );
    expect(
      tester.widget<Text>(find.text('Identidades')).style!.fontSize,
      lessThan(tamanoLectura(id, 12)),
    );
  });

  test('escalaParaPalabras: 1 si cabe, menos si no, nunca bajo 0,6', () {
    const estilo = TextStyle(fontSize: 12, fontWeight: FontWeight.w700);
    const lineal = TextScaler.noScaling;
    expect(escalaParaPalabras('Casa', estilo, lineal, 200), 1.0);
    final f = escalaParaPalabras('Identidades', estilo, lineal, 100);
    expect(f, lessThan(1.0));
    expect(f, greaterThanOrEqualTo(0.6));
    expect(escalaParaPalabras('Identidades', estilo, lineal, 5), 1.0);
    expect(escalaParaPalabras('Identidades', estilo, lineal, 0), 1.0);
  });
}
