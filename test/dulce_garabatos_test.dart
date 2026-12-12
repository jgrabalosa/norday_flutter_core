import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:norday_flutter_core/theme/app_theme.dart';
import 'package:norday_flutter_core/theme/identidad_paleta.dart';
import 'package:norday_flutter_core/theme/identidades_paleta.dart';
import 'package:norday_flutter_core/theme/progreso_dia.dart';
import 'package:norday_flutter_core/widgets/fondo_burbujas.dart';
import 'package:norday_flutter_core/widgets/fondo_identidad.dart';
import 'package:norday_flutter_core/widgets/lapiz.dart';

/// H38: Dulce lleva ocho garabatos a lápiz en los márgenes, quietos.

Widget _envuelto(Widget hijo) => MaterialApp(
  home: RepaintBoundary(
    key: const ValueKey('captura'),
    child: SizedBox(width: 400, height: 800, child: hijo),
  ),
);

Future<int> _huella(WidgetTester tester, NivelFondo nivel) async {
  final t = catalogoIdentidades['TEMA_DULCE']!.tokens;
  await tester.pumpWidget(_envuelto(FondoBurbujas(tokens: t, nivel: nivel)));
  return (await tester.runAsync(() async {
    final r = tester.renderObject<RenderRepaintBoundary>(
      find.byKey(const ValueKey('captura')),
    );
    final img = await r.toImage();
    final bytes = await img.toByteData();
    return bytes!.buffer.asUint8List().fold<int>(
      0,
      (a, b) => (a * 31 + b) & 0x3FFFFFFF,
    );
  }))!;
}

RenderObject _pintado(WidgetTester tester) => tester.renderObject(
  find.descendant(
    of: find.byType(FondoBurbujas),
    matching: find.byType(CustomPaint),
  ),
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  GoogleFonts.config.allowRuntimeFetching = false;

  final identidadInicial = identidadEquipadaNotifier.value;
  tearDown(() {
    aplicarIdentidadEquipada(identidadInicial.codigo);
    limpiarProgresoDia();
    usarCacheLapiz = true;
  });

  testWidgets('en Dulce se pintan los garabatos, también sin progreso', (
    tester,
  ) async {
    usarCacheLapiz = false;
    aplicarIdentidadEquipada('TEMA_DULCE');
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.deTema(temaEquipadoNotifier.value),
        home: const Scaffold(
          body: Stack(fit: StackFit.expand, children: [FondoIdentidad()]),
        ),
      ),
    );
    await tester.pump();
    final t = temaEquipadoNotifier.value;
    final pintado = _pintado(tester);
    expect(
      pintado,
      paints..something(
        (n, a) =>
            n == #drawLine &&
            ((a[2] as Paint).color.toARGB32() & 0xFFFFFF) ==
                (t.textMuted.toARGB32() & 0xFFFFFF),
      ),
    );
    expect(garabatosDeDulce.length, 8);
    final formas = garabatosDeDulce.map((g) => g.forma).toList();
    expect(formas.where((f) => f == 'estrella').length, 3);
    expect(formas.where((f) => f == 'corazon').length, 2);
    expect(formas.where((f) => f == 'espiral').length, 1);
    expect(formas.where((f) => f == 'nube').length, 1);
    expect(formas.where((f) => f == 'flecha').length, 1);
    for (final g in garabatosDeDulce) {
      expect(g.lado, inInclusiveRange(18, 30));
      final enMargen = g.x <= 0.12 || g.x >= 0.88 || g.y <= 0.08;
      expect(enMargen, isTrue, reason: '${g.forma} cae en el centro');
    }
  });

  testWidgets('las otras identidades no montan FondoBurbujas', (tester) async {
    for (final codigo in ['TEMA_PROFUNDIDAD', 'TEMA_NEOTOKYO']) {
      aplicarIdentidadEquipada(codigo);
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.deTema(temaEquipadoNotifier.value),
          home: const Scaffold(
            body: Stack(fit: StackFit.expand, children: [FondoIdentidad()]),
          ),
        ),
      );
      await tester.pump();
      expect(find.byType(FondoBurbujas), findsNothing, reason: codigo);
    }
  });

  testWidgets('son los mismos en dos montajes', (tester) async {
    final a = await _huella(tester, NivelFondo.mundo);
    await tester.pumpWidget(const SizedBox());
    final b = await _huella(tester, NivelFondo.mundo);
    expect(a, b);
  });

  testWidgets('en habitación llevan la atenuación de 0,8', (tester) async {
    usarCacheLapiz = false;
    final t = catalogoIdentidades['TEMA_DULCE']!.tokens;
    await tester.pumpWidget(
      _envuelto(FondoBurbujas(tokens: t, nivel: NivelFondo.habitacion)),
    );
    expect(
      _pintado(tester),
      paints..something(
        (n, a) =>
            n == #saveLayer &&
            ((a[1] as Paint).color.a - 0.18 * atenuacionFondoHabitacion).abs() <
                0.01,
      ),
    );
  });

  testWidgets('no programan fotogramas', (tester) async {
    final t = catalogoIdentidades['TEMA_DULCE']!.tokens;
    await tester.pumpWidget(
      _envuelto(FondoBurbujas(tokens: t, nivel: NivelFondo.mundo)),
    );
    await tester.pump();
    expect(tester.binding.hasScheduledFrame, isFalse);
  });
}
