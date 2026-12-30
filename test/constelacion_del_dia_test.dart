import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:norday_flutter_core/l10n/norday_core_localizations.dart';
import 'package:norday_flutter_core/theme/app_theme.dart';
import 'package:norday_flutter_core/theme/identidades_paleta.dart';
import 'package:norday_flutter_core/theme/progreso_dia.dart';
import 'package:norday_flutter_core/widgets/cierre_del_dia.dart';
import 'package:norday_flutter_core/widgets/constelacion_del_dia.dart';

/// La constelación del día de Profundidad en su sitio de la lista de Hoy
/// (D-166): una estrella por hábito hecho. Cómo se ve, en el móvil; aquí, qué
/// se pinta y cuándo.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  GoogleFonts.config.allowRuntimeFetching = false;

  final identidadInicial = identidadEquipadaNotifier.value;
  tearDown(() {
    aplicarIdentidadEquipada(identidadInicial.codigo);
    limpiarProgresoDia();
  });

  final dia = DateTime(2026, 12, 29);
  const alto = 144.0;

  Future<void> montar(
    WidgetTester tester, {
    bool sinMovimiento = false,
    VoidCallback? alTocar,
  }) async {
    addTearDown(() async {
      await tester.pumpWidget(const SizedBox());
      await tester.pump();
    });
    aplicarIdentidadEquipada('TEMA_PROFUNDIDAD');
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: NordayCoreLocalizations.localizationsDelegates,
        supportedLocales: NordayCoreLocalizations.supportedLocales,
        locale: const Locale('es'),
        theme: AppTheme.deTema(temaEquipadoNotifier.value),
        home: MediaQuery(
          data: MediaQueryData(disableAnimations: sinMovimiento),
          child: Scaffold(
            body: Stack(
              fit: StackFit.expand,
              children: [
                TextButton(onPressed: alTocar, child: const Text('debajo')),
                const Align(
                  alignment: Alignment.bottomCenter,
                  child: ConstelacionDelDia(alto: alto),
                ),
                const CapaCierreDelDia(),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pump();
  }

  PintorConstelacion pintor(WidgetTester tester) =>
      tester
              .widget<CustomPaint>(
                find.descendant(
                  of: find.byType(ConstelacionDelDia),
                  matching: find.byType(CustomPaint),
                ),
              )
              .painter!
          as PintorConstelacion;

  void publicar(int hechos, {int total = 4, DateTime? fecha}) =>
      publicarProgresoDia(hechos: hechos, total: total, fecha: fecha ?? dia);

  testWidgets('ocupa su alto, a todo el ancho, y pinta la figura en el '
      'cuadrado del centro', (tester) async {
    publicar(1);
    await montar(tester);
    final caja = tester.getSize(find.byType(ConstelacionDelDia));
    expect(caja, const Size(800, alto));
    final cuadro = pintor(tester).cuadro(caja);
    expect(cuadro.center.dx, closeTo(400, 1e-9));
    expect(cuadro.center.dy, closeTo(alto / 2, 1e-9));
    expect(cuadro.width, closeTo(cuadro.height, 1e-9));
    expect(cuadro.height, lessThan(alto));
    expect(pintor(tester).escala, ConstelacionDelDia.escalaEstrellas);
  });

  testWidgets('al marcar, la estrella nueva entra volando; al desmarcar, se '
      'apaga', (tester) async {
    publicar(1);
    await montar(tester);
    expect(pintor(tester).vuelos, isEmpty, reason: 'al montar, quieta');

    publicar(2);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(pintor(tester).progreso.completas, 2);
    expect(pintor(tester).vuelos[1], inExclusiveRange(0, 1));
    await tester.pump(const Duration(milliseconds: 700));
    expect(pintor(tester).vuelos[1], 1);

    publicar(1);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    expect(pintor(tester).vuelos, isEmpty);
    expect(pintor(tester).apagados[1], inExclusiveRange(0, 1));
    await tester.pump(const Duration(milliseconds: 300));
    expect(pintor(tester).apagados[1], 1);
  });

  testWidgets('al cambiar de día o de número de hábitos, quieta', (
    tester,
  ) async {
    publicar(1);
    await montar(tester);
    publicar(3, fecha: DateTime(2026, 12, 30));
    await tester.pump();
    expect(pintor(tester).vuelos, isEmpty);
    publicar(4, total: 6, fecha: DateTime(2026, 12, 30));
    await tester.pump();
    expect(pintor(tester).vuelos, isEmpty);
    expect(pintor(tester).progreso.completas, 4);
  });

  testWidgets('con «reducir movimiento», todo de golpe', (tester) async {
    publicar(1);
    await montar(tester, sinMovimiento: true);
    publicar(4);
    marcarDiaCerrado(true);
    await tester.pump();
    expect(pintor(tester).vuelos, isEmpty);
    expect(pintor(tester).realce, 1);
  });

  testWidgets('con el día cerrado brilla más, y al reabrirlo vuelve', (
    tester,
  ) async {
    publicar(4);
    await montar(tester);
    expect(pintor(tester).realce, 0);
    marcarDiaCerrado(true);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(pintor(tester).realce, inExclusiveRange(0, 1));
    await tester.pump(const Duration(milliseconds: 400));
    expect(pintor(tester).realce, 1);
    marcarDiaCerrado(false);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 700));
    expect(pintor(tester).realce, 0);
  });

  testWidgets('en la ceremonia se va con el velo y vuelve con él, para que no '
      'se vea doble', (tester) async {
    publicar(4);
    await montar(tester);
    expect(pintor(tester).alfa, 1);

    var acabada = false;
    unawaited(
      mostrarCierreDelDia(
        titulo: 'T',
        despedida: 'D',
      ).then((_) => acabada = true),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 250));
    expect(pintor(tester).alfa, inExclusiveRange(0, 1));
    await tester.pump(duracionConstelacionCierre(4));
    await tester.pump();
    expect(pintor(tester).alfa, 0, reason: 'la grande la pinta la ceremonia');

    await tester.pump(const Duration(milliseconds: 3000));
    await tester.tapAt(const Offset(30, 30));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 250));
    expect(pintor(tester).alfa, inExclusiveRange(0, 1));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump();
    expect(acabada, isTrue);
    expect(pintor(tester).alfa, 1);
    expect(pintor(tester).realce, 1);
  });

  testWidgets('no se come los toques de debajo ni se lee', (tester) async {
    final semantica = tester.ensureSemantics();
    publicar(2);
    var toques = 0;
    await montar(tester, alTocar: () => toques++);
    await tester.tapAt(tester.getCenter(find.byType(ConstelacionDelDia)));
    expect(toques, 1);
    expect(
      find.descendant(
        of: find.byType(ConstelacionDelDia),
        matching: find.byType(ExcludeSemantics),
      ),
      findsOneWidget,
    );
    semantica.dispose();
  });

  testWidgets('se pinta sin errores de 0 a 9 elementos, a medias y cerrada', (
    tester,
  ) async {
    await montar(tester);
    for (var total = 0; total <= 9; total++) {
      for (final avance in [0.0, 0.4, 1.0]) {
        publicarProgresoDia(
          hechos: (total * avance).floor(),
          total: total,
          fecha: dia,
          avance: avance,
        );
        marcarDiaCerrado(avance == 1);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 120));
        expect(tester.takeException(), isNull, reason: '$total $avance');
      }
    }
  });
}
