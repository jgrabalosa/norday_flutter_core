import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:norday_flutter_core/norday_flutter_core.dart';

/// La barra de abajo, la misma en las tres apps: la pestaña elegida, con
/// pastilla (D-158).
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  GoogleFonts.config.allowRuntimeFetching = false;
  tearDown(() => aplicarIdentidadEquipada(null));

  test('la pastilla, con la forma y el color de cada identidad', () {
    for (final id in catalogoIdentidades.values) {
      final b = barraNavegacionIdentidad(id, id.tokens, null);
      switch (id.forma) {
        case FormaIdentidad.pill:
          expect(b.indicatorShape, isA<BordeLapiz>(), reason: id.codigo);
        case FormaIdentidad.chamfer:
          expect(b.indicatorShape, isA<BordeChaflan>(), reason: id.codigo);
          expect(b.indicatorColor!.a, greaterThan(0), reason: id.codigo);
        case FormaIdentidad.glass:
          expect(b.indicatorColor!.a, greaterThan(0), reason: id.codigo);
      }
      final elegida = {WidgetState.selected};
      expect(b.iconTheme!.resolve(elegida)!.color, id.tokens.primaryTrazo);
      expect(b.iconTheme!.resolve({})!.color, id.tokens.textMuted);
      expect(b.labelTextStyle!.resolve(elegida)!.color, id.tokens.successText);
    }
  });

  test('el peso de la elegida lo pone quien llama', () {
    final id = catalogoIdentidades['TEMA_PROFUNDIDAD']!;
    final b = barraNavegacionIdentidad(
      id,
      id.tokens,
      const TextStyle(fontWeight: FontWeight.w600),
      pesoElegida: FontWeight.w700,
    );
    expect(
      b.labelTextStyle!.resolve({WidgetState.selected})!.fontWeight,
      FontWeight.w700,
    );
    expect(b.labelTextStyle!.resolve({})!.fontWeight, FontWeight.w600);
  });

  testWidgets('a 320 y con un nombre largo de Nori, sin desbordes', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    for (final codigo in catalogoIdentidades.keys) {
      aplicarIdentidadEquipada(codigo);
      final id = identidadEquipadaNotifier.value;
      final tema = AppTheme.deTema(temaEquipadoNotifier.value);
      await tester.pumpWidget(
        MaterialApp(
          theme: tema,
          home: Scaffold(
            bottomNavigationBar: NavigationBarTheme(
              data: barraNavegacionIdentidad(
                id,
                id.tokens,
                tema.textTheme.labelMedium,
              ),
              child: NavigationBar(
                destinations: const [
                  NavigationDestination(icon: Icon(Icons.home), label: 'Hoy'),
                  NavigationDestination(
                    icon: Icon(Icons.pets),
                    label: 'Maximiliana del Mar',
                  ),
                  NavigationDestination(icon: Icon(Icons.list), label: 'Menú'),
                ],
              ),
            ),
          ),
        ),
      );
      await tester.pump(const Duration(seconds: 1));
      expect(tester.takeException(), isNull, reason: codigo);
    }
  });
}
