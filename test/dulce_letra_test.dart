import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:norday_flutter_core/theme/app_theme.dart';
import 'package:norday_flutter_core/theme/identidad_paleta.dart';
import 'package:norday_flutter_core/theme/identidades_paleta.dart';

/// Dulce escribe a mano (Caveat, un 25 % más grande) solo los nombres de ítem y
/// los botones; lo que se lee y los titulares, en Quicksand (D-158). Profundidad
/// y Neotokyo+ no tienen letra aparte para los nombres.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  GoogleFonts.config.allowRuntimeFetching = false;

  final identidadInicial = identidadEquipadaNotifier.value;
  tearDown(() => aplicarIdentidadEquipada(identidadInicial.codigo));

  /// Familia y tamaño de un rol de la escala de la identidad [codigo]. La
  /// familia llega como `Caveat_regular` o `Quicksand_700`: se compara por
  /// prefijo.
  TextStyle rol(String codigo, TextStyle? Function(TextTheme t) elegir) {
    aplicarIdentidadEquipada(codigo);
    final tt = AppTheme.deTema(temaEquipadoNotifier.value).textTheme;
    return elegir(tt)!;
  }

  test('en Dulce, lo que se lee va en la redonda: párrafos y datos', () {
    final esperados = <(String, TextStyle? Function(TextTheme), double)>[
      ('bodyLarge', (t) => t.bodyLarge, 16),
      ('bodyMedium', (t) => t.bodyMedium, 14),
      ('bodySmall', (t) => t.bodySmall, 12),
      ('labelMedium', (t) => t.labelMedium, 12),
      ('labelSmall', (t) => t.labelSmall, 11),
    ];
    for (final (nombre, elegir, tamano) in esperados) {
      final estilo = rol('TEMA_DULCE', elegir);
      expect(estilo.fontFamily, startsWith('Quicksand'), reason: nombre);
      expect(estilo.fontSize, closeTo(tamano, 1e-9), reason: nombre);
      if (nombre.startsWith('body')) {
        expect(estilo.fontWeight, FontWeight.w500, reason: nombre);
      }
    }
  });

  test('en Dulce, los nombres y los botones siguen a mano', () {
    final nombre = rol('TEMA_DULCE', (t) => t.titleMedium);
    expect(nombre.fontFamily, startsWith('Caveat'));
    expect(nombre.fontSize, closeTo(20, 1e-9));

    final boton = rol('TEMA_DULCE', (t) => t.labelLarge);
    expect(boton.fontFamily, startsWith('Caveat'));
    expect(boton.fontSize, closeTo(17.5, 1e-9));
  });

  test('en Dulce, los titulares siguen en Quicksand con su tamaño', () {
    final esperados = <String, double>{
      'headlineMedium': 24,
      'headlineSmall': 20,
      'titleLarge': 16,
      'titleSmall': 12,
    };
    for (final entrada in esperados.entries) {
      final estilo = rol(
        'TEMA_DULCE',
        (t) => switch (entrada.key) {
          'headlineMedium' => t.headlineMedium,
          'headlineSmall' => t.headlineSmall,
          'titleLarge' => t.titleLarge,
          _ => t.titleSmall,
        },
      );
      expect(estilo.fontFamily, startsWith('Quicksand'), reason: entrada.key);
      expect(
        estilo.fontSize,
        closeTo(entrada.value, 1e-9),
        reason: entrada.key,
      );
    }
  });

  test(
    'Profundidad y Neotokyo+ no cambian: nombres en titulares, cuerpo sin escalar',
    () {
      final profundidad = rol('TEMA_PROFUNDIDAD', (t) => t.titleMedium);
      expect(profundidad.fontFamily, startsWith('SpaceGrotesk'));
      expect(profundidad.fontSize, closeTo(16, 1e-9));

      final profundidadCuerpo = rol('TEMA_PROFUNDIDAD', (t) => t.bodyLarge);
      expect(profundidadCuerpo.fontFamily, startsWith('Manrope'));
      expect(profundidadCuerpo.fontSize, closeTo(16, 1e-9));

      final neotokyo = rol('TEMA_NEOTOKYO_PLUS', (t) => t.titleMedium);
      expect(neotokyo.fontFamily, startsWith('ChakraPetch'));
      expect(neotokyo.fontSize, closeTo(16, 1e-9));

      final neotokyoCuerpo = rol('TEMA_NEOTOKYO_PLUS', (t) => t.bodyLarge);
      expect(neotokyoCuerpo.fontFamily, startsWith('IBMPlexSans'));
      expect(neotokyoCuerpo.fontSize, closeTo(16, 1e-9));
    },
  );

  testWidgets('estiloDato: el tamaño de un botón, en la letra que se lee', (
    tester,
  ) async {
    for (final (codigo, familia) in [
      ('TEMA_DULCE', 'Quicksand'),
      ('TEMA_PROFUNDIDAD', 'Manrope'),
      ('TEMA_NEOTOKYO_PLUS', 'IBMPlexSans'),
    ]) {
      aplicarIdentidadEquipada(codigo);
      late TextStyle estilo;
      await tester.pumpWidget(
        MaterialApp(
          key: ValueKey(codigo),
          theme: AppTheme.deTema(temaEquipadoNotifier.value),
          home: Builder(
            builder: (context) {
              estilo = estiloDato(context)!;
              return const SizedBox();
            },
          ),
        ),
      );
      expect(estilo.fontFamily, startsWith(familia), reason: codigo);
      expect(estilo.fontSize, closeTo(14, 1e-9), reason: codigo);
      expect(estilo.fontWeight, FontWeight.w600, reason: codigo);
    }
  });

  test('tamanoNombres solo agranda si hay letra para los nombres', () {
    expect(
      tamanoNombres(catalogoIdentidades['TEMA_DULCE']!, 16),
      closeTo(20, 1e-9),
    );
    expect(tamanoNombres(catalogoIdentidades['TEMA_PROFUNDIDAD']!, 16), 16);
    expect(tamanoNombres(catalogoIdentidades['TEMA_NEOTOKYO_PLUS']!, 16), 16);
  });

  test('los tokens de Dulce son el rosa de relleno y el rosa de texto', () {
    final dulce = catalogoIdentidades['TEMA_DULCE']!.tokens;
    expect(dulce.streak, const Color(0xFFE53F80));
    expect(dulce.streakText, const Color(0xFFB01E5A));
  });
}
