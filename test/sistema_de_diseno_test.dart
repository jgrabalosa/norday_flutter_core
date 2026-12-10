import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:norday_flutter_core/norday_flutter_core.dart';

/// T-168: la base del sistema de diseño (paleta del cuarto, tokens, una forma
/// de botón por identidad y un solo botón de Google).

double _luminancia(Color c) {
  double canal(double v) =>
      v <= 0.03928 ? v / 12.92 : math.pow((v + 0.055) / 1.055, 2.4).toDouble();
  return 0.2126 * canal(c.r) + 0.7152 * canal(c.g) + 0.0722 * canal(c.b);
}

double _contraste(Color a, Color b) {
  final la = _luminancia(a), lb = _luminancia(b);
  return (math.max(la, lb) + 0.05) / (math.min(la, lb) + 0.05);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  GoogleFonts.config.allowRuntimeFetching = false;

  final identidadInicial = identidadEquipadaNotifier.value;
  tearDown(() => aplicarIdentidadEquipada(identidadInicial.codigo));

  group('PaletaCuarto', () {
    test('los valores', () {
      expect(PaletaCuarto.crema, const Color(0xFFFAF5EE));
      expect(PaletaCuarto.barra, const Color(0x99FAF5EE));
      expect(PaletaCuarto.cremaOpaca, const Color(0xEBFAF5EE));
      expect(PaletaCuarto.borde, const Color(0xFFE6D6C2));
      expect(PaletaCuarto.hueco, const Color(0xFFF1E4D2));
      expect(PaletaCuarto.pista, const Color(0xFFEADCCB));
      expect(PaletaCuarto.discontinuo, const Color(0xFFD9C6AE));
      expect(PaletaCuarto.tinta, const Color(0xFF3C2A1E));
      expect(PaletaCuarto.tintaSuave, const Color(0xFF6E5A48));
      expect(PaletaCuarto.verde, const Color(0xFF22B064));
      expect(PaletaCuarto.verdeTexto, const Color(0xFF167841));
      expect(PaletaCuarto.pared, const Color(0xFFF3E7CF));
      expect(PaletaCuarto.suelo, const Color(0xFFD9B98A));
      expect(PaletaCuarto.techo, const Color(0xFFF7EFE0));
      expect(PaletaCuarto.radio, 20);
    });

    test('contraste AA', () {
      expect(
        _contraste(PaletaCuarto.verdeTexto, PaletaCuarto.crema),
        greaterThanOrEqualTo(4.5),
      );
      expect(
        _contraste(PaletaCuarto.tinta, PaletaCuarto.crema),
        greaterThanOrEqualTo(4.5),
      );
      expect(
        _contraste(PaletaCuarto.crema, PaletaCuarto.verdeTexto),
        greaterThanOrEqualTo(4.5),
      );
    });

    test('estiloBoton', () {
      final s = PaletaCuarto.estiloBoton();
      expect(s.backgroundColor?.resolve({}), PaletaCuarto.verdeTexto);
      expect(s.foregroundColor?.resolve({}), PaletaCuarto.crema);
      expect(s.minimumSize?.resolve({}), const Size(48, 48));
      expect(
        s.shape?.resolve({}),
        RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      );
      expect(
        s.textStyle?.resolve({})?.fontFamily,
        PaletaCuarto.textoCuarto().labelLarge?.fontFamily,
      );
    });

    test('textoCuarto es la letra de Profundidad en cualquier identidad', () {
      aplicarIdentidadEquipada('TEMA_DULCE');
      final t = PaletaCuarto.textoCuarto();
      final profundidad = AppTheme.tipografiaDe(fuentesProfundidad);
      expect(
        t.headlineSmall?.fontFamily,
        profundidad.headlineSmall?.fontFamily,
      );
      expect(t.bodyMedium?.fontFamily, profundidad.bodyMedium?.fontFamily);
      expect(t.bodyMedium?.color, PaletaCuarto.tinta);
    });
  });

  test('tokens de opacidad, movimiento y radio', () {
    expect(AppOpacidad.apagado, 0.4);
    expect(AppOpacidad.deshabilitado, 0.5);
    expect(AppOpacidad.bordeSuave, 0.12);
    expect(AppOpacidad.seleccion, 0.16);
    expect(AppOpacidad.filo, 0.45);
    expect(AppOpacidad.velo, 0.54);
    expect(AppMovimiento.corto, const Duration(milliseconds: 200));
    expect(AppMovimiento.medio, const Duration(milliseconds: 280));
    expect(AppMovimiento.curva, Curves.easeOutCubic);
    expect(AppRadius.capsula, 999);
  });

  for (final codigo in [
    'TEMA_PROFUNDIDAD',
    'TEMA_NEOTOKYO_PLUS',
    'TEMA_DULCE',
  ]) {
    group(codigo, () {
      setUp(() => aplicarIdentidadEquipada(codigo));

      Future<void> montar(WidgetTester tester, Widget hijo) async {
        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.deTema(temaEquipadoNotifier.value),
            home: Scaffold(body: Center(child: hijo)),
          ),
        );
      }

      testWidgets('los botones de Material siguen la identidad', (
        tester,
      ) async {
        final id = identidadEquipadaNotifier.value;
        final t = temaEquipadoNotifier.value;
        final pill = id.forma == FormaIdentidad.pill;
        final esperada = formaBotonIdentidad(
          id,
          lado: pill
              ? BorderSide(color: t.primaryTrazo, width: 1.4)
              : BorderSide.none,
        );
        await montar(
          tester,
          Column(
            children: [
              ElevatedButton(onPressed: () {}, child: const Text('uno')),
              FilledButton(onPressed: () {}, child: const Text('dos')),
              OutlinedButton(onPressed: () {}, child: const Text('tres')),
            ],
          ),
        );
        for (final (tipo, texto) in [
          (ElevatedButton, 'uno'),
          (FilledButton, 'dos'),
          (OutlinedButton, 'tres'),
        ]) {
          final boton = find.byType(tipo);
          final material = tester.widget<Material>(
            find.descendant(of: boton, matching: find.byType(Material)).first,
          );
          // Sin el trazo: el OutlinedButton de Material pone el suyo.
          expect(
            (material.shape as OutlinedBorder).copyWith(side: BorderSide.none),
            esperada.copyWith(side: BorderSide.none),
            reason: '$tipo',
          );
          expect(tester.getSize(boton).height, greaterThanOrEqualTo(48));
          final ctx = tester.element(find.text(texto));
          expect(
            DefaultTextStyle.of(ctx).style.fontFamily,
            Theme.of(ctx).textTheme.labelLarge?.fontFamily,
            reason: '$tipo',
          );
        }
      });

      testWidgets('BotonGoogle: blanco, borde gris, texto casi negro', (
        tester,
      ) async {
        await montar(
          tester,
          BotonGoogle(alPulsar: () {}, texto: 'Continuar con Google'),
        );
        final boton = tester.widget<OutlinedButton>(
          find.byType(OutlinedButton),
        );
        expect(
          boton.style?.backgroundColor?.resolve({}),
          const Color(0xFFFFFFFF),
        );
        expect(boton.style?.side?.resolve({})?.color, const Color(0xFF747775));
        expect(boton.style?.side?.resolve({})?.width, 1);
        expect(
          boton.style?.foregroundColor?.resolve({}),
          const Color(0xFF1F1F1F),
        );
        expect(find.text('Continuar con Google'), findsOneWidget);
        expect(find.byType(LogoGoogle), findsOneWidget);
        expect(
          tester.getSize(find.byType(OutlinedButton)).height,
          greaterThanOrEqualTo(48),
        );
      });

      testWidgets('BotonGoogle cargando: indicador y sin texto', (
        tester,
      ) async {
        await montar(
          tester,
          BotonGoogle(
            alPulsar: () {},
            texto: 'Continuar con Google',
            cargando: true,
          ),
        );
        expect(find.byType(CircularProgressIndicator), findsOneWidget);
        expect(find.text('Continuar con Google'), findsNothing);
      });
    });
  }
}
