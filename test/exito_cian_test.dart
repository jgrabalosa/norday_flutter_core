import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:norday_flutter_core/theme/app_theme.dart';
import 'package:norday_flutter_core/theme/identidades_paleta.dart';
import 'package:norday_flutter_core/widgets/check_circular.dart';

double _luminancia(Color c) {
  double canal(double v) =>
      v <= 0.03928 ? v / 12.92 : math.pow((v + 0.055) / 1.055, 2.4).toDouble();
  return 0.2126 * canal(c.r) + 0.7152 * canal(c.g) + 0.0722 * canal(c.b);
}

double _contraste(Color a, Color b) {
  final la = _luminancia(a), lb = _luminancia(b);
  return (math.max(la, lb) + 0.05) / (math.min(la, lb) + 0.05);
}

/// T-251: en Neotokyo+ lo hecho va en cian y lo semanal en rosa, sin tocar
/// `streak` (la decoración) ni `primary`.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  GoogleFonts.config.allowRuntimeFetching = false;

  final identidadInicial = identidadEquipadaNotifier.value;
  tearDown(() => aplicarIdentidadEquipada(identidadInicial.codigo));

  TokensContextuales tokens(String codigo) =>
      catalogoIdentidades[codigo]!.tokens;

  test('Neotokyo+: lo hecho en cian, lo semanal en rosa, el resto igual', () {
    final t = tokens('TEMA_NEOTOKYO_PLUS');
    expect(t.success, const Color(0xFF00E5FF));
    expect(t.semanal, const Color(0xFFFF2E88));
    expect(t.semanalText, const Color(0xFFFF2E88));
    expect(t.tintaExito, const Color(0xFF00141A));
    expect(t.streak, const Color(0xFF00E5FF));
    expect(t.primary, const Color(0xFFFF2E88));
  });

  test('Profundidad y Dulce no cambian: semanal sigue a streak', () {
    for (final codigo in ['TEMA_PROFUNDIDAD', 'TEMA_DULCE']) {
      final t = tokens(codigo);
      expect(t.semanal, t.streak, reason: codigo);
      expect(t.semanalText, t.streakText, reason: codigo);
      expect(t.tintaExito, Colors.white, reason: codigo);
    }
  });

  test('contraste: la tinta sobre el éxito y el éxito sobre los fondos', () {
    for (final e in catalogoIdentidades.entries) {
      final t = e.value.tokens;
      // La tinta sobre el éxito sólo se mide en Neotokyo+: en Profundidad el
      // blanco sobre su verde da 2.21 y en Dulce el check no usa la tinta (va
      // en `text`); ambas deben quedarse como estaban.
      if (e.key == 'TEMA_NEOTOKYO_PLUS') {
        expect(
          _contraste(t.tintaExito, t.success),
          greaterThanOrEqualTo(4.5),
          reason: '${e.key} tintaExito sobre success',
        );
      }
      for (final fondo in [t.bg, t.surface, t.surface2]) {
        expect(
          _contraste(t.success, fondo),
          greaterThanOrEqualTo(3.0),
          reason: '${e.key} success sobre fondo',
        );
      }
    }
  });

  testWidgets('CheckCircular hecho en Neotokyo+ pinta el check en tintaExito', (
    tester,
  ) async {
    aplicarIdentidadEquipada('TEMA_NEOTOKYO_PLUS');
    final t = temaEquipadoNotifier.value;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.deTema(t),
        builder: (context, app) => MediaQuery(
          data: MediaQuery.of(context).copyWith(disableAnimations: true),
          child: app!,
        ),
        home: Scaffold(
          body: Center(
            child: CheckCircular(hecho: true, onTap: () {}, color: t.success),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final pintado = tester.renderObject(
      find
          .descendant(
            of: find.byType(CheckCircular),
            matching: find.byType(CustomPaint),
          )
          .first,
    );
    expect(
      pintado,
      paints..something((nombre, args) {
        if (nombre != #drawPath) return false;
        final p = args[1] as Paint;
        return p.style == PaintingStyle.stroke &&
            p.color.toARGB32() == 0xFF00141A;
      }),
    );
  });
}
