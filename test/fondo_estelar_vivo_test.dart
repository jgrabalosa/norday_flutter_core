import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:norday_flutter_core/theme/app_theme.dart';
import 'package:norday_flutter_core/theme/identidad_paleta.dart';
import 'package:norday_flutter_core/widgets/fondo_burbujas.dart';
import 'package:norday_flutter_core/widgets/fondo_ciudad.dart';
import 'package:norday_flutter_core/widgets/fondo_estelar.dart';

/// H38: el cielo de Profundidad parpadea y cruza una fugaz; la nebulosa ya no
/// es la del `primary`; el nivel habitación llega a 0,8 en los tres fondos.

const TokensContextuales _tokens = tokensProfundidad;

/// Los mismos tokens con otro `primary`.
const TokensContextuales _otroPrimary = TokensContextuales(
  primary: Color(0xFFFF00FF),
  success: Color(0xFF27C76F),
  streak: Color(0xFFFFB020),
  points: Color(0xFFFFB020),
  bg: Color(0xFF070D19),
  surface: Color(0xFF1E2E4C),
  surface2: Color(0xFF101B2F),
  text: Color(0xFFEEF2F6),
  textMuted: Color(0xFFA3B3C9),
);

Widget _envuelto(Widget hijo, {bool sinAnimaciones = false}) => MaterialApp(
  home: MediaQuery(
    data: MediaQueryData(disableAnimations: sinAnimaciones),
    child: RepaintBoundary(
      key: const ValueKey('captura'),
      child: SizedBox(width: 400, height: 800, child: hijo),
    ),
  ),
);

double _atenuacionDe(WidgetTester tester, Type tipo) {
  final custom = tester.widget<CustomPaint>(
    find.descendant(of: find.byType(tipo), matching: find.byType(CustomPaint)),
  );
  return (custom.painter as dynamic).atenuacion as double;
}

/// Un resumen de los píxeles del cielo, para comparar dos montajes.
Future<int> _huella(WidgetTester tester, TokensContextuales tokens) async {
  await tester.pumpWidget(
    _envuelto(
      FondoEstelar(tokens: tokens, nivel: NivelFondo.mundo),
      sinAnimaciones: true,
    ),
  );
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

void main() {
  testWidgets('animado: hay un ticker activo', (tester) async {
    await tester.pumpWidget(
      _envuelto(FondoEstelar(tokens: _tokens, nivel: NivelFondo.mundo)),
    );
    await tester.pump(const Duration(milliseconds: 100));
    expect(tester.binding.transientCallbackCount, greaterThan(0));
  });

  testWidgets('reducir movimiento: ningún ticker activo', (tester) async {
    await tester.pumpWidget(
      _envuelto(
        FondoEstelar(tokens: _tokens, nivel: NivelFondo.mundo),
        sinAnimaciones: true,
      ),
    );
    await tester.pump(const Duration(milliseconds: 100));
    expect(tester.binding.transientCallbackCount, 0);
    expect(tester.binding.hasScheduledFrame, isFalse);
  });

  testWidgets('la nebulosa ya no usa el primary', (tester) async {
    final a = await _huella(tester, _tokens);
    await tester.pumpWidget(const SizedBox());
    final b = await _huella(tester, _otroPrimary);
    expect(a, b);
  });

  testWidgets('habitación: 0,8 en los tres fondos', (tester) async {
    final fondos = <Type, Widget>{
      FondoEstelar: FondoEstelar(tokens: _tokens, nivel: NivelFondo.habitacion),
      FondoCiudad: FondoCiudad(tokens: _tokens, nivel: NivelFondo.habitacion),
      FondoBurbujas: FondoBurbujas(
        tokens: _tokens,
        nivel: NivelFondo.habitacion,
      ),
    };
    for (final e in fondos.entries) {
      await tester.pumpWidget(_envuelto(e.value, sinAnimaciones: true));
      expect(_atenuacionDe(tester, e.key), 0.8, reason: '${e.key}');
    }
  });

  testWidgets('las estrellas son las mismas en dos montajes', (tester) async {
    final a = await _huella(tester, _tokens);
    await tester.pumpWidget(const SizedBox());
    final b = await _huella(tester, _tokens);
    expect(a, b);
  });
}
