import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:norday_flutter_core/models/manifiesto_arte.dart';
import 'package:norday_flutter_core/theme/app_theme.dart';
import 'package:norday_flutter_core/theme/comidas.dart';
import 'package:norday_flutter_core/widgets/dibujo_comida.dart';

/// T-079a: el apartado `comidas` del manifiesto y el dibujo de una comida.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('ManifiestoArte.comidas', () {
    test('sin el apartado, vacío', () {
      expect(ManifiestoArte.fromJson({'version': 1}).comidas, isEmpty);
    });

    test('lee la imagen de cada comida; sin imagen, se ignora; lo que no es '
        'un mapa, también', () {
      final m = ManifiestoArte.fromJson({
        'version': 1,
        'comidas': {
          'COMIDA_MIEL': {'imagen': 'comidas/miel.webp'},
          'COMIDA_TURRON': {'sin': 'imagen'},
          'COMIDA_BASICA': 'roto',
        },
      });
      expect(m.comidas.keys, ['COMIDA_MIEL']);
      expect(m.comidas['COMIDA_MIEL']!.imagen, 'comidas/miel.webp');
    });

    test('un apartado que no es un mapa no lanza', () {
      expect(
        () => ManifiestoArte.fromJson({'version': 1, 'comidas': 'roto'}),
        returnsNormally,
      );
    });
  });

  group('DibujoComida', () {
    late Directory carpeta;
    late List<String> pedidas;
    late ValueNotifier<ManifiestoArte> manifiesto;

    setUp(() {
      carpeta = Directory.systemTemp.createTempSync('dibujo_comida_');
      pedidas = [];
      manifiesto = ValueNotifier(
        ManifiestoArte.fromJson({
          'version': 1,
          'comidas': {
            'COMIDA_MIEL': {'imagen': 'comidas/miel.webp'},
          },
        }),
      );
    });

    tearDown(() {
      if (carpeta.existsSync()) carpeta.deleteSync(recursive: true);
    });

    Future<File?> imagen(String ruta) async {
      pedidas.add(ruta);
      final f = File('${carpeta.path}/${ruta.replaceAll('/', '_')}');
      f.writeAsBytesSync(const [0, 1, 2, 3]);
      return f;
    }

    Future<void> montar(
      WidgetTester tester,
      String codigo, {
      bool silueta = false,
    }) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Center(
            child: DibujoComida(
              codigo: codigo,
              tamano: 40,
              manifiesto: manifiesto,
              imagen: imagen,
              silueta: silueta,
            ),
          ),
        ),
      );
      await tester.pump();
      await tester.pump();
    }

    testWidgets('con imagen en el manifiesto, pinta la imagen', (tester) async {
      await montar(tester, 'COMIDA_MIEL');
      expect(pedidas, ['comidas/miel.webp']);
      expect(
        find.descendant(
          of: find.byType(DibujoComida),
          matching: find.byType(Image),
        ),
        findsOneWidget,
      );
    });

    testWidgets('sin imagen, pinta el icono de la comida', (tester) async {
      await montar(tester, 'COMIDA_BASICA');
      expect(pedidas, isEmpty);
      final icono = tester.widget<Icon>(
        find.descendant(
          of: find.byType(DibujoComida),
          matching: find.byType(Icon),
        ),
      );
      expect(icono.icon, iconoComida('COMIDA_BASICA'));
    });

    testWidgets('pide la imagen una sola vez, aunque se reconstruya', (
      tester,
    ) async {
      await montar(tester, 'COMIDA_MIEL');
      await montar(tester, 'COMIDA_MIEL');
      await montar(tester, 'COMIDA_MIEL');
      expect(pedidas, ['comidas/miel.webp']);
    });
    // T-133: la silueta del recetario con el arte de verdad (T-135 lo sube).
    Finder filtro() => find.descendant(
      of: find.byType(DibujoComida),
      matching: find.byType(ColorFiltered),
    );

    testWidgets('en silueta y con imagen, la imagen va teñida de textMuted '
        '(srcIn)', (tester) async {
      await montar(tester, 'COMIDA_MIEL', silueta: true);
      expect(filtro(), findsOneWidget);
      final f = tester.widget<ColorFiltered>(filtro());
      final t = tokens(tester.element(find.byType(DibujoComida)));
      expect(f.colorFilter, ColorFilter.mode(t.textMuted, BlendMode.srcIn));
      expect(
        find.descendant(of: filtro(), matching: find.byType(Image)),
        findsOneWidget,
      );
    });

    testWidgets('sin silueta, la imagen va sin filtro', (tester) async {
      await montar(tester, 'COMIDA_MIEL');
      expect(filtro(), findsNothing);
    });

    testWidgets('en silueta y sin imagen, el icono en textMuted y sin '
        'filtro', (tester) async {
      await montar(tester, 'COMIDA_BASICA', silueta: true);
      expect(filtro(), findsNothing);
      final icono = tester.widget<Icon>(
        find.descendant(
          of: find.byType(DibujoComida),
          matching: find.byType(Icon),
        ),
      );
      final t = tokens(tester.element(find.byType(DibujoComida)));
      expect(icono.color, t.textMuted);
    });
  });
}
