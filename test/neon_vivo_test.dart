import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:norday_flutter_core/theme/app_theme.dart';
import 'package:norday_flutter_core/theme/identidades_paleta.dart';
import 'package:norday_flutter_core/theme/identidad_paleta.dart';
import 'package:norday_flutter_core/widgets/fondo_ciudad.dart';
import 'package:norday_flutter_core/widgets/superficie_identidad.dart';

/// T-236 (H38): el resplandor del neón en las superficies de Neotokyo+ y las
/// ventanas de ambiente de la ciudad.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  GoogleFonts.config.allowRuntimeFetching = false;

  final identidadInicial = identidadEquipadaNotifier.value;
  final relojReal = relojFilo;
  tearDown(() {
    relojFilo = relojReal;
    aplicarIdentidadEquipada(identidadInicial.codigo);
  });

  Widget montar(Widget child, {bool reducirMovimiento = false}) => MaterialApp(
    theme: AppTheme.deTema(temaEquipadoNotifier.value),
    builder: (context, app) => MediaQuery(
      data: MediaQuery.of(
        context,
      ).copyWith(disableAnimations: reducirMovimiento),
      child: app!,
    ),
    home: Scaffold(body: Center(child: child)),
  );

  double? alfaResplandor(WidgetTester tester) {
    final encontrados = find.byKey(claveResplandorNeon);
    if (encontrados.evaluate().isEmpty) return null;
    final c = tester.widget<CustomPaint>(encontrados);
    return (c.painter! as ResplandorNeonPainter).alfa;
  }

  group('resplandor del neón', () {
    testWidgets('fijo 0,35 y encendido 0,55 en Neotokyo+', (tester) async {
      aplicarIdentidadEquipada('TEMA_NEOTOKYO_PLUS');

      await tester.pumpWidget(
        montar(const SuperficieIdentidad(child: Text('x'))),
      );
      expect(alfaResplandor(tester), closeTo(0.35, 1e-9));

      await tester.pumpWidget(
        montar(
          const SuperficieIdentidad(
            filoNeon: FiloNeon.encendido,
            child: Text('x'),
          ),
        ),
      );
      expect(alfaResplandor(tester), closeTo(0.55, 1e-9));
    });

    testWidgets('no está en Profundidad ni en Dulce', (tester) async {
      for (final codigo in ['TEMA_PROFUNDIDAD', 'TEMA_DULCE']) {
        aplicarIdentidadEquipada(codigo);
        await tester.pumpWidget(
          montar(const SuperficieIdentidad(child: Text('x'))),
        );
        expect(alfaResplandor(tester), isNull, reason: codigo);
      }
    });

    testWidgets('latiendo respira entre 0,35 y 0,55', (tester) async {
      aplicarIdentidadEquipada('TEMA_NEOTOKYO_PLUS');
      relojFilo = () => 0;
      await tester.pumpWidget(
        montar(
          const SuperficieIdentidad(
            filoNeon: FiloNeon.latiendo,
            child: Text('x'),
          ),
        ),
      );
      await tester.pump();
      final muestras = <double>[];
      for (var i = 0; i < 24; i++) {
        await tester.pump(const Duration(milliseconds: 100));
        muestras.add(alfaResplandor(tester)!);
      }
      expect(muestras.toSet().length, greaterThan(1));
      for (final a in muestras) {
        expect(a, inInclusiveRange(0.35 - 1e-9, 0.55 + 1e-9));
      }
    });

    testWidgets('no cambia el tamaño de la superficie', (tester) async {
      aplicarIdentidadEquipada('TEMA_NEOTOKYO_PLUS');
      await tester.pumpWidget(
        montar(const SuperficieIdentidad(child: Text('x'))),
      );
      final conResplandor = tester.getSize(find.byType(SuperficieIdentidad));
      await tester.pumpWidget(
        montar(
          const SuperficieIdentidad(
            filo: BorderSide(color: Colors.red, width: 1.2),
            child: Text('x'),
          ),
        ),
      );
      expect(alfaResplandor(tester), isNull);
      expect(tester.getSize(find.byType(SuperficieIdentidad)), conResplandor);
    });
  });

  group('ciudad viva', () {
    final tokens = tokensProfundidad;

    Widget ciudad({bool sinAnimaciones = false}) => MaterialApp(
      home: MediaQuery(
        data: MediaQueryData(disableAnimations: sinAnimaciones),
        child: RepaintBoundary(
          key: const ValueKey('captura'),
          child: SizedBox(
            width: 400,
            height: 800,
            child: FondoCiudad(tokens: tokens, nivel: NivelFondo.mundo),
          ),
        ),
      ),
    );

    Future<int> huella(WidgetTester tester) async {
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

    testWidgets('con reducir movimiento no programa fotogramas', (
      tester,
    ) async {
      await tester.pumpWidget(ciudad(sinAnimaciones: true));
      await tester.pump(const Duration(seconds: 3));
      expect(tester.binding.transientCallbackCount, 0);
      expect(tester.binding.hasScheduledFrame, isFalse);
    });

    testWidgets('animada, el bucle corre y la imagen cambia con el tiempo', (
      tester,
    ) async {
      await tester.pumpWidget(ciudad());
      await tester.pump();
      final antes = await huella(tester);
      expect(tester.binding.transientCallbackCount, greaterThan(0));
      await tester.pump(const Duration(seconds: 3));
      final despues = await huella(tester);
      expect(despues, isNot(antes));
    });

    testWidgets('quieta, es siempre la misma', (tester) async {
      await tester.pumpWidget(ciudad(sinAnimaciones: true));
      final a = await huella(tester);
      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(ciudad(sinAnimaciones: true));
      expect(await huella(tester), a);
    });
  });
}
