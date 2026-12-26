import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:norday_flutter_core/services/zona_service.dart';
import 'package:norday_flutter_core/theme/app_theme.dart';
import 'package:norday_flutter_core/widgets/fila_cuenta.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  GoogleFonts.config.allowRuntimeFetching = false;

  Future<void> montar(WidgetTester tester, Widget fila, {double ancho = 360}) {
    tester.view.physicalSize = Size(ancho, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    return tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.deTema(temaEquipadoNotifier.value),
        home: Scaffold(body: fila),
      ),
    );
  }

  group('FilaCuenta', () {
    testWidgets('mide al menos 56 de alto', (tester) async {
      await montar(
        tester,
        const FilaCuenta(icono: Icons.access_time, etiqueta: 'A'),
      );
      expect(
        tester.getSize(find.byType(FilaCuenta)).height,
        greaterThanOrEqualTo(56),
      );
    });

    testWidgets('valor a la derecha, flecha al final y tocar llama', (
      tester,
    ) async {
      var toques = 0;
      await montar(
        tester,
        FilaCuenta(
          icono: Icons.language,
          etiqueta: 'Idioma',
          valor: 'Español',
          alTocar: () => toques++,
        ),
      );
      final valor = tester.getRect(find.text('Español'));
      final etiqueta = tester.getRect(find.text('Idioma'));
      expect(valor.left, greaterThan(etiqueta.right));
      expect(valor.right, greaterThan(300));
      final flecha = tester.getRect(find.byType(Icon).last);
      expect(flecha.left, greaterThanOrEqualTo(valor.right));
      await tester.tap(find.byType(FilaCuenta));
      expect(toques, 1);
    });

    testWidgets('con un interruptor, el nombre se queda con lo que sobra', (
      tester,
    ) async {
      await montar(
        tester,
        FilaCuenta(
          icono: Icons.notifications,
          etiqueta: 'Un nombre bastante largo',
          control: Switch(value: true, onChanged: (_) {}),
        ),
      );
      final nombre = tester.getRect(find.text('Un nombre bastante largo'));
      expect(nombre.width, greaterThan(180));
      expect(
        nombre.right,
        lessThanOrEqualTo(tester.getRect(find.byType(Switch)).left),
      );
    });

    testWidgets('un valor largo sale con «…» y la etiqueta entera', (
      tester,
    ) async {
      await montar(
        tester,
        FilaCuenta(
          icono: Icons.language,
          etiqueta: 'Zona',
          valor: 'Un valor larguísimo ' * 10,
          alTocar: () {},
        ),
      );
      final t = tester.widget<Text>(find.textContaining('Un valor'));
      expect(t.overflow, TextOverflow.ellipsis);
      expect(t.maxLines, 1);
      expect(tester.getSize(find.text('Zona')).height, lessThan(30));
      expect(find.text('Zona'), findsOneWidget);
    });

    testWidgets('«Zona horaria» a 360 cabe en una línea', (tester) async {
      await montar(
        tester,
        FilaCuenta(
          icono: Icons.language,
          etiqueta: 'Zona horaria',
          valor: 'Madrid',
          alTocar: () {},
        ),
      );
      expect(tester.getSize(find.text('Zona horaria')).height, lessThan(30));
    });

    testWidgets('la ayuda sale debajo, dentro de la fila', (tester) async {
      await montar(
        tester,
        FilaCuenta(
          icono: Icons.notifications,
          etiqueta: 'Avisos',
          ayuda: 'Como mucho dos a la semana',
          control: Switch(value: true, onChanged: (_) {}),
        ),
      );
      final ayuda = tester.getRect(find.text('Como mucho dos a la semana'));
      final fila = tester.getRect(find.byType(FilaCuenta));
      expect(
        ayuda.top,
        greaterThanOrEqualTo(tester.getRect(find.text('Avisos')).bottom),
      );
      expect(fila.contains(ayuda.center), isTrue);
      expect(fila.bottom, greaterThanOrEqualTo(ayuda.bottom));
    });
  });

  group('ZonaService.nombreCiudad', () {
    test('la última parte del id, con espacios', () {
      expect(ZonaService.nombreCiudad('Europe/Madrid'), 'Madrid');
      expect(ZonaService.nombreCiudad('America/Sao_Paulo'), 'Sao Paulo');
      expect(
        ZonaService.nombreCiudad('America/Argentina/Buenos_Aires'),
        'Buenos Aires',
      );
      expect(ZonaService.nombreCiudad('UTC_X'), 'UTC X');
    });
  });
}
