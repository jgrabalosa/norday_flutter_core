import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:norday_flutter_core/services/zona_service.dart';
import 'package:norday_flutter_core/theme/app_theme.dart';
import 'package:norday_flutter_core/widgets/fila_cuenta.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  GoogleFonts.config.allowRuntimeFetching = false;

  Future<void> montar(
    WidgetTester tester,
    Widget fila, {
    double ancho = 360,
    double letra = 1,
  }) {
    tester.view.physicalSize = Size(ancho, 640);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = letra;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    return tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.deTema(temaEquipadoNotifier.value),
        home: Scaffold(body: fila),
      ),
    );
  }

  /// El texto, tal como se ha pintado.
  RenderParagraph parrafo(WidgetTester tester, String texto) =>
      tester.renderObject<RenderParagraph>(
        find.descendant(of: find.text(texto), matching: find.byType(RichText)),
      );

  /// En cuántas líneas cae esa palabra: más de una es una palabra partida.
  int lineasDe(RenderParagraph p, String texto, String palabra) {
    final i = texto.indexOf(palabra);
    return p
        .getBoxesForSelection(
          TextSelection(baseOffset: i, extentOffset: i + palabra.length),
        )
        .map((c) => c.top)
        .toSet()
        .length;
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

  // En los tests cada letra mide un cuadrado: con ×2, 32 de ancho.
  group('el nombre, entero con la letra grande', () {
    testWidgets('sin valor se queda con toda la fila y pasa de línea', (
      tester,
    ) async {
      const nombre = 'Mis avisos del día';
      await montar(
        tester,
        FilaCuenta(icono: Icons.lock, etiqueta: nombre, alTocar: () {}),
        ancho: 320,
        letra: 2,
      );
      final p = parrafo(tester, nombre);
      expect(p.didExceedMaxLines, isFalse);
      expect(p.size.width, greaterThan(160));
      expect(lineasDe(p, nombre, 'avisos'), 1);
      final fila = tester.getRect(find.byType(FilaCuenta));
      expect(
        fila.bottom,
        greaterThanOrEqualTo(tester.getRect(find.text(nombre)).bottom),
      );
      expect(tester.takeException(), isNull);
      // La flecha, al borde, como siempre.
      expect(tester.getRect(find.byType(Icon).last).right, 320);
    });

    testWidgets('con un interruptor, también; y si a su lado se partiría una '
        'palabra, el interruptor va debajo', (tester) async {
      Future<(Rect, Rect)> poner(String nombre, String larga) async {
        await montar(
          tester,
          FilaCuenta(
            icono: Icons.notifications,
            etiqueta: nombre,
            control: Switch(value: true, onChanged: (_) {}),
          ),
          ancho: 320,
          letra: 2,
        );
        final p = parrafo(tester, nombre);
        expect(p.didExceedMaxLines, isFalse);
        expect(lineasDe(p, nombre, larga), 1);
        expect(tester.takeException(), isNull);
        return (
          tester.getRect(find.text(nombre)),
          tester.getRect(find.byType(Switch)),
        );
      }

      final (corto, alLado) = await poner('Un aviso al día', 'aviso');
      expect(alLado.left, greaterThan(corto.right));
      final (largo, debajo) = await poner('Un repasito', 'repasito');
      expect(debajo.top, greaterThanOrEqualTo(largo.bottom));
      expect(debajo.right, 320);
    });

    testWidgets('un valor que no cabe a su lado va debajo, y si cabe, no', (
      tester,
    ) async {
      Future<(Rect, Rect)> poner(String nombre, String valor) async {
        await montar(
          tester,
          FilaCuenta(
            icono: Icons.mail,
            etiqueta: nombre,
            valor: valor,
            alTocar: () {},
          ),
          ancho: 320,
          letra: 2,
        );
        expect(parrafo(tester, nombre).didExceedMaxLines, isFalse);
        expect(parrafo(tester, valor).didExceedMaxLines, isFalse);
        expect(tester.takeException(), isNull);
        return (
          tester.getRect(find.text(nombre)),
          tester.getRect(find.text(valor)),
        );
      }

      final (hora, ocho) = await poner('Hora', '8h');
      expect(ocho.left, greaterThan(hora.right));
      final (correo, dato) = await poner('El correo', 'a@b.es');
      expect(dato.top, greaterThanOrEqualTo(correo.bottom));
      expect(dato.left, correo.left);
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
