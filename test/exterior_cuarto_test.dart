import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:norday_flutter_core/norday_flutter_core.dart';

/// T-111b: la regla del exterior del cuarto de Nori y su reloj.
///
/// Cifras de referencia del sol en Madrid (40,4168 N, 3,7038 O), de
/// timeanddate.com (hora local de Madrid, con refracción): 21-jun-2026 sale
/// 6:44 y se pone 21:48 (CEST = 04:44 y 19:48 UTC); 21-dic-2026 sale 8:34 y se
/// pone 17:51 (CET = 07:34 y 16:51 UTC).
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const madridLat = 40.4168;
  const madridLon = -3.7038;

  /// Minutos UTC desde la medianoche de [d].
  double minutosUtc(DateTime h, DateTime d) =>
      h.difference(DateTime.utc(d.year, d.month, d.day)).inSeconds / 60;

  group('solDelDia', () {
    test(
      'Madrid, 21-jun-2026: sale ≈ 04:44 y se pone ≈ 19:48 UTC (±3 min)',
      () {
        final s = solDelDia(DateTime(2026, 6, 21), madridLat, madridLon)!;
        expect(s.salida.isUtc, isTrue);
        expect(s.puesta.isUtc, isTrue);
        expect(
          minutosUtc(s.salida, DateTime(2026, 6, 21)),
          closeTo(4 * 60 + 44, 3),
        );
        expect(
          minutosUtc(s.puesta, DateTime(2026, 6, 21)),
          closeTo(19 * 60 + 48, 3),
        );
      },
    );

    test(
      'Madrid, 21-dic-2026: sale ≈ 07:34 y se pone ≈ 16:51 UTC (±3 min)',
      () {
        final s = solDelDia(DateTime(2026, 12, 21), madridLat, madridLon)!;
        expect(
          minutosUtc(s.salida, DateTime(2026, 12, 21)),
          closeTo(7 * 60 + 34, 3),
        );
        expect(
          minutosUtc(s.puesta, DateTime(2026, 12, 21)),
          closeTo(16 * 60 + 51, 3),
        );
      },
    );

    test(
      'Svalbard (78 N): el 21-jun no se pone y el 21-dic no sale → null',
      () {
        expect(solDelDia(DateTime(2026, 6, 21), 78, 15), isNull);
        expect(solDelDia(DateTime(2026, 12, 21), 78, 15), isNull);
      },
    );

    test('coordenadas absurdas → null, sin lanzar', () {
      expect(solDelDia(DateTime(2026, 6, 21), 200, 0), isNull);
      expect(solDelDia(DateTime(2026, 6, 21), 0, 500), isNull);
      expect(solDelDia(DateTime(2026, 6, 21), double.nan, 0), isNull);
    });

    test('la hora (UTC o local) del argumento no cambia el día', () {
      final a = solDelDia(DateTime(2026, 6, 21, 23, 59), madridLat, madridLon);
      final b = solDelDia(
        DateTime.utc(2026, 6, 21, 0, 1),
        madridLat,
        madridLon,
      );
      expect(a, b);
    });
  });

  group('estadoExterior con sol (Madrid, 21-jun-2026)', () {
    final s = solDelDia(DateTime(2026, 6, 21), madridLat, madridLon)!;
    EstadoExterior en(DateTime utc, {bool llueve = false}) => estadoExterior(
      utc,
      latitud: madridLat,
      longitud: madridLon,
      lloviendo: llueve,
    );
    const un = Duration(seconds: 1);
    final amanecerDesde = s.salida.subtract(antelacionAmanecer);
    final amanecerHasta = s.salida.add(duracionAmanecerTrasSalida);
    final nocheDesde = s.puesta.add(retrasoNocheTrasPuesta);

    test('las constantes de la regla: 45 min, 1 h, 45 min', () {
      expect(antelacionAmanecer, const Duration(minutes: 45));
      expect(duracionAmanecerTrasSalida, const Duration(hours: 1));
      expect(retrasoNocheTrasPuesta, const Duration(minutes: 45));
    });

    test('antes del amanecer, noche; en el límite, amanecer', () {
      expect(en(amanecerDesde.subtract(un)), EstadoExterior.noche);
      expect(en(amanecerDesde), EstadoExterior.amanecer);
    });

    test('amanecer hasta 1 h después de la salida; luego, tarde', () {
      expect(en(amanecerHasta.subtract(un)), EstadoExterior.amanecer);
      expect(en(amanecerHasta), EstadoExterior.tarde);
    });

    test('tarde hasta 45 min después de la puesta; luego, noche', () {
      expect(en(nocheDesde.subtract(un)), EstadoExterior.tarde);
      expect(en(nocheDesde), EstadoExterior.noche);
    });

    test(
      'la noche llega hasta pasada la medianoche y el amanecer siguiente',
      () {
        expect(en(DateTime.utc(2026, 6, 21, 23, 30)), EstadoExterior.noche);
        expect(en(DateTime.utc(2026, 6, 22, 1, 0)), EstadoExterior.noche);
        expect(en(DateTime.utc(2026, 6, 21, 12)), EstadoExterior.tarde);
      },
    );

    test('invierno: 06:40 UTC aún noche y 07:00 UTC ya amanecer', () {
      // 21-dic: sale 07:34 UTC → el amanecer empieza a las 06:49.
      expect(
        estadoExterior(
          DateTime.utc(2026, 12, 21, 6, 40),
          latitud: madridLat,
          longitud: madridLon,
        ),
        EstadoExterior.noche,
      );
      expect(
        estadoExterior(
          DateTime.utc(2026, 12, 21, 7, 0),
          latitud: madridLat,
          longitud: madridLon,
        ),
        EstadoExterior.amanecer,
      );
    });

    test('con lluvia, de día lluvia y de noche noche', () {
      expect(
        en(DateTime.utc(2026, 6, 21, 12), llueve: true),
        EstadoExterior.lluvia,
      );
      expect(en(amanecerDesde, llueve: true), EstadoExterior.lluvia);
      expect(
        en(DateTime.utc(2026, 6, 21, 23, 30), llueve: true),
        EstadoExterior.noche,
      );
    });

    test('un instante en hora local da lo mismo que en UTC', () {
      final utc = DateTime.utc(2026, 6, 21, 12);
      expect(
        estadoExterior(utc.toLocal(), latitud: madridLat, longitud: madridLon),
        estadoExterior(utc, latitud: madridLat, longitud: madridLon),
      );
    });
  });

  group('estadoExterior sin sol: horas fijas en hora local', () {
    EstadoExterior a(int h, int m, {bool llueve = false}) =>
        estadoExterior(DateTime(2026, 6, 21, h, m), lloviendo: llueve);

    test('las horas fijas son constantes con nombre', () {
      expect(minutoFijoAmanecer, 7 * 60);
      expect(minutoFijoTarde, 9 * 60);
      expect(minutoFijoNoche, 20 * 60 + 30);
    });

    test('los bordes de cada tramo', () {
      expect(a(0, 0), EstadoExterior.noche);
      expect(a(6, 59), EstadoExterior.noche);
      expect(a(7, 0), EstadoExterior.amanecer);
      expect(a(8, 59), EstadoExterior.amanecer);
      expect(a(9, 0), EstadoExterior.tarde);
      expect(a(20, 29), EstadoExterior.tarde);
      expect(a(20, 30), EstadoExterior.noche);
      expect(a(23, 59), EstadoExterior.noche);
    });

    test('con solo la latitud (o solo la longitud) también horas fijas', () {
      expect(
        estadoExterior(DateTime(2026, 6, 21, 12), latitud: madridLat),
        EstadoExterior.tarde,
      );
      expect(
        estadoExterior(DateTime(2026, 6, 21, 3), longitud: madridLon),
        EstadoExterior.noche,
      );
    });

    test('latitud polar (sin salida ni puesta): horas fijas', () {
      for (final dia in [DateTime(2026, 6, 21), DateTime(2026, 12, 21)]) {
        EstadoExterior p(int h, int m) => estadoExterior(
          DateTime(dia.year, dia.month, dia.day, h, m),
          latitud: 78,
          longitud: 15,
        );
        expect(p(6, 59), EstadoExterior.noche);
        expect(p(7, 0), EstadoExterior.amanecer);
        expect(p(9, 0), EstadoExterior.tarde);
        expect(p(20, 30), EstadoExterior.noche);
      }
    });

    test('coordenadas absurdas o NaN: horas fijas, nunca un error', () {
      expect(
        estadoExterior(
          DateTime(2026, 6, 21, 12),
          latitud: double.nan,
          longitud: 0,
        ),
        EstadoExterior.tarde,
      );
      expect(
        estadoExterior(DateTime(2026, 6, 21, 22), latitud: 999, longitud: 999),
        EstadoExterior.noche,
      );
    });

    test('lluvia: de día lluvia (también al amanecer); de noche, noche', () {
      expect(a(12, 0, llueve: true), EstadoExterior.lluvia);
      expect(a(7, 30, llueve: true), EstadoExterior.lluvia);
      expect(a(20, 29, llueve: true), EstadoExterior.lluvia);
      expect(a(20, 30, llueve: true), EstadoExterior.noche);
      expect(a(3, 0, llueve: true), EstadoExterior.noche);
    });
  });

  // Sin `fake_async` (no es dependencia del core): `testWidgets` corre con el
  // mismo reloj falso, y `tester.pump(duración)` hace avanzar los Timer.
  group('RelojExterior', () {
    late DateTime ahora;
    late RelojExterior reloj;
    late int avisos;

    RelojExterior crear() {
      final r = RelojExterior(ahora: () => ahora);
      r.addListener(() => avisos++);
      return r;
    }

    setUp(() {
      avisos = 0;
    });

    testWidgets('calcula el estado al crearse', (tester) async {
      ahora = DateTime(2026, 6, 21, 12);
      reloj = crear();
      expect(reloj.value, EstadoExterior.tarde);
      reloj.dispose();
    });

    testWidgets('avisa al cruzar un límite con el Timer de 15 min, y solo '
        'entonces', (tester) async {
      ahora = DateTime(2026, 6, 21, 6, 50);
      reloj = crear();
      expect(reloj.value, EstadoExterior.noche);

      // 14 min: el Timer aún no ha saltado.
      ahora = DateTime(2026, 6, 21, 7, 4);
      await tester.pump(const Duration(minutes: 14));
      expect(avisos, 0);
      expect(reloj.value, EstadoExterior.noche);

      // A los 15 min recalcula y cruza las 7:00.
      await tester.pump(const Duration(minutes: 1));
      expect(reloj.value, EstadoExterior.amanecer);
      expect(avisos, 1);

      // Otros 15 min sin cruzar nada: no avisa.
      ahora = DateTime(2026, 6, 21, 7, 20);
      await tester.pump(const Duration(minutes: 15));
      expect(avisos, 1);

      // Cruza las 9:00.
      ahora = DateTime(2026, 6, 21, 9, 5);
      await tester.pump(const Duration(minutes: 15));
      expect(reloj.value, EstadoExterior.tarde);
      expect(avisos, 2);
      reloj.dispose();
    });

    testWidgets('al volver a primer plano recalcula; con otro estado del '
        'ciclo, no', (tester) async {
      ahora = DateTime(2026, 6, 21, 12);
      reloj = crear();
      ahora = DateTime(2026, 6, 21, 21);

      reloj.didChangeAppLifecycleState(AppLifecycleState.paused);
      reloj.didChangeAppLifecycleState(AppLifecycleState.inactive);
      expect(avisos, 0);
      expect(reloj.value, EstadoExterior.tarde);

      reloj.didChangeAppLifecycleState(AppLifecycleState.resumed);
      expect(reloj.value, EstadoExterior.noche);
      expect(avisos, 1);

      // Volver otra vez sin cambio de estado: no avisa.
      reloj.didChangeAppLifecycleState(AppLifecycleState.resumed);
      expect(avisos, 1);
      reloj.dispose();
    });

    testWidgets('lo engancha el binding: resumed llega por el observador', (
      tester,
    ) async {
      ahora = DateTime(2026, 6, 21, 12);
      reloj = crear();
      ahora = DateTime(2026, 6, 21, 22);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      expect(reloj.value, EstadoExterior.noche);
      expect(avisos, 1);
      reloj.dispose();
    });

    testWidgets('dispose para el Timer y el observador: no avisa más', (
      tester,
    ) async {
      ahora = DateTime(2026, 6, 21, 12);
      reloj = crear();
      reloj.dispose();

      ahora = DateTime(2026, 6, 21, 22);
      await tester.pump(const Duration(hours: 1));
      reloj.didChangeAppLifecycleState(AppLifecycleState.resumed);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      expect(avisos, 0);
      // Si quedara el Timer periódico, testWidgets fallaría al acabar.
    });

    testWidgets('con lluvia pasada al constructor, la usa', (tester) async {
      ahora = DateTime(2026, 6, 21, 12);
      final r = RelojExterior(ahora: () => ahora, lloviendo: true);
      expect(r.value, EstadoExterior.lluvia);
      r.dispose();
    });
  });

  test('los cinco estados y su orden', () {
    expect(EstadoExterior.values, [
      EstadoExterior.amanecer,
      EstadoExterior.tarde,
      EstadoExterior.noche,
      EstadoExterior.lluvia,
      EstadoExterior.nieve,
    ]);
  });

  group('nieve (T-112g)', () {
    EstadoExterior a(int h, int m, {bool nieva = false, bool llueve = false}) =>
        estadoExterior(
          DateTime(2026, 6, 21, h, m),
          nevando: nieva,
          lloviendo: llueve,
        );

    test('de día (también al amanecer), nieve', () {
      expect(a(12, 0, nieva: true), EstadoExterior.nieve);
      expect(a(7, 30, nieva: true), EstadoExterior.nieve);
    });

    test('de noche, noche', () {
      expect(a(3, 0, nieva: true), EstadoExterior.noche);
      expect(a(20, 30, nieva: true), EstadoExterior.noche);
    });

    test('nevando y lloviendo, nieve', () {
      expect(a(12, 0, nieva: true, llueve: true), EstadoExterior.nieve);
    });

    test('sin nevar, lo de hoy', () {
      expect(a(12, 0), EstadoExterior.tarde);
      expect(a(12, 0, llueve: true), EstadoExterior.lluvia);
    });

    testWidgets('RelojExterior con nevando', (tester) async {
      final r = RelojExterior(
        ahora: () => DateTime(2026, 6, 21, 12),
        nevando: true,
      );
      expect(r.value, EstadoExterior.nieve);
      r.dispose();
    });
  });
}
