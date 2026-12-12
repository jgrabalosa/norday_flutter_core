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
}
