import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:norday_flutter_core/l10n/norday_core_localizations.dart';
import 'package:norday_flutter_core/screens/como_nos_conociste_screen.dart';
import 'package:norday_flutter_core/services/como_nos_conociste.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// «¿Cómo nos conociste?» (D-132): un toque al final de la bienvenida, una vez
/// por móvil y app, suelta (sin el usuario) y con «Saltar» guardado.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  GoogleFonts.config.allowRuntimeFetching = false;

  final l = lookupNordayCoreLocalizations(const Locale('es'));
  late List<String> enviados;
  late int vueltas;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    enviados = [];
    vueltas = 0;
    ComoNosConociste.enviarAlBackend = (opcion) async => enviados.add(opcion);
  });

  tearDown(ComoNosConociste.reiniciarParaTest);

  /// Una pantalla con un botón que pregunta; cuenta las vueltas.
  Future<void> montar(WidgetTester tester) async {
    tester.view.physicalSize = const Size(800, 1800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('es'),
        localizationsDelegates: NordayCoreLocalizations.localizationsDelegates,
        supportedLocales: NordayCoreLocalizations.supportedLocales,
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () async {
                await ComoNosConociste.preguntarSiToca(context);
                vueltas++;
              },
              child: const Text('preguntar'),
            ),
          ),
        ),
      ),
    );
  }

  /// Toca «preguntar» y espera a la pantalla (Nori se anima sin fin: nada de
  /// pumpAndSettle).
  Future<void> preguntar(WidgetTester tester) async {
    await tester.tap(find.text('preguntar'));
    for (var i = 0; i < 10; i++) {
      await tester.runAsync(() => Future<void>.delayed(Duration.zero));
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  Future<void> esperarVuelta(WidgetTester tester) async {
    for (var i = 0; i < 20 && vueltas == 0; i++) {
      await tester.runAsync(() => Future<void>.delayed(Duration.zero));
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(vueltas, 1);
    // Lo que tarda en irse la pantalla (la transición de la ruta).
    await tester.pump(const Duration(milliseconds: 500));
  }

  testWidgets('enseña la pregunta, las 9 opciones en orden y «Saltar»', (
    tester,
  ) async {
    await montar(tester);
    await preguntar(tester);

    expect(find.byType(ComoNosConocisteScreen), findsOneWidget);
    expect(find.text(l.comoNosConocisteTitulo), findsOneWidget);
    final textos = [
      l.comoNosConocisteInstagram,
      l.comoNosConocisteTiktok,
      l.comoNosConocisteYoutube,
      l.comoNosConocisteThreads,
      l.comoNosConocistePinterest,
      l.comoNosConocisteGooglePlay,
      l.comoNosConocisteRecomendacion,
      l.comoNosConocisteLinkedin,
      l.comoNosConocisteOtro,
    ];
    final alturas = [
      for (final t in textos) tester.getTopLeft(find.text(t)).dy,
    ];
    for (var i = 1; i < alturas.length; i++) {
      expect(alturas[i] > alturas[i - 1], isTrue, reason: textos[i]);
    }
    final saltar = tester.getTopLeft(find.text(l.comoNosConocisteSaltar)).dy;
    expect(saltar > alturas.last, isTrue);
  });

  testWidgets('un toque en una opción la manda, cierra y no vuelve a salir', (
    tester,
  ) async {
    await montar(tester);
    await preguntar(tester);
    await tester.tap(find.text(l.comoNosConocisteGooglePlay));
    await esperarVuelta(tester);

    expect(find.byType(ComoNosConocisteScreen), findsNothing);
    expect(enviados, ['GOOGLE_PLAY']);

    await preguntar(tester);
    expect(find.byType(ComoNosConocisteScreen), findsNothing);
    expect(vueltas, 2);
    expect(enviados, ['GOOGLE_PLAY']);
  });

  testWidgets('«Saltar» se guarda como SALTADO', (tester) async {
    await montar(tester);
    await preguntar(tester);
    await tester.tap(find.text(l.comoNosConocisteSaltar));
    await esperarVuelta(tester);

    expect(enviados, [ComoNosConociste.saltado]);
    expect(await ComoNosConociste.yaPreguntado(), isTrue);
  });

  testWidgets('volver atrás cuenta como saltar', (tester) async {
    await montar(tester);
    await preguntar(tester);
    final navegador = tester.state<NavigatorState>(find.byType(Navigator));
    navegador.pop();
    await esperarVuelta(tester);

    expect(enviados, [ComoNosConociste.saltado]);
  });

  testWidgets('si el envío falla, la respuesta espera y se manda después', (
    tester,
  ) async {
    ComoNosConociste.enviarAlBackend = (_) async => throw Exception('sin red');
    await montar(tester);
    await preguntar(tester);
    await tester.tap(find.text(l.comoNosConocisteInstagram));
    await esperarVuelta(tester);

    expect(enviados, isEmpty);
    expect(await ComoNosConociste.yaPreguntado(), isTrue);

    ComoNosConociste.enviarAlBackend = (opcion) async => enviados.add(opcion);
    await tester.runAsync(ComoNosConociste.enviarPendiente);
    await tester.runAsync(ComoNosConociste.enviarPendiente);
    expect(enviados, ['INSTAGRAM']);
  });

  testWidgets('«Saltar» se ve sin deslizar en un móvil de 360 × 780, también '
      'con la letra al doble (P9)', (tester) async {
    await montar(tester);
    tester.view.physicalSize = const Size(360, 780);
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await preguntar(tester);

    final saltar = find.text(l.comoNosConocisteSaltar);
    expect(tester.getBottomLeft(saltar).dy, lessThanOrEqualTo(780));
    expect(saltar.hitTestable(), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('un aviso de la pantalla de debajo no tapa «Saltar» (P9)', (
    tester,
  ) async {
    await montar(tester);
    ScaffoldMessenger.of(
      tester.element(find.text('preguntar')),
    ).showSnackBar(const SnackBar(content: Text('sin conexión')));
    await tester.pump(const Duration(milliseconds: 750));
    ComoNosConociste.preguntarSiToca(
      tester.element(find.text('preguntar')),
    ).ignore();
    for (var i = 0; i < 10; i++) {
      await tester.runAsync(() => Future<void>.delayed(Duration.zero));
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(find.text(l.comoNosConocisteSaltar).hitTestable(), findsOneWidget);
    await tester.pump(const Duration(seconds: 5));
    await tester.pump(const Duration(seconds: 1));
  });

  group('desde el segundo día (P9, D-157)', () {
    late DateTime ahora;
    late BuildContext contexto;

    Future<bool> llamar(WidgetTester tester) async {
      bool? sale;
      ComoNosConociste.ahora = () => ahora;
      ComoNosConociste.preguntarDesdeElSegundoDia(
        contexto,
      ).then((v) => sale = v).ignore();
      for (var i = 0; i < 10; i++) {
        await tester.runAsync(() => Future<void>.delayed(Duration.zero));
        await tester.pump(const Duration(milliseconds: 100));
      }
      // Con la pregunta a la vista aún no ha vuelto.
      return sale ?? true;
    }

    testWidgets('el primer día no sale; al siguiente, sí', (tester) async {
      await montar(tester);
      contexto = tester.element(find.text('preguntar'));
      ahora = DateTime(2026, 12, 25, 9);
      expect(await llamar(tester), isFalse);
      ahora = DateTime(2026, 12, 25, 23, 59);
      expect(await llamar(tester), isFalse);
      expect(find.byType(ComoNosConocisteScreen), findsNothing);

      ahora = DateTime(2026, 12, 26, 0, 5);
      expect(await llamar(tester), isTrue);
      expect(find.byType(ComoNosConocisteScreen), findsOneWidget);
    });

    testWidgets('a quien ya contestó no se le vuelve a preguntar', (
      tester,
    ) async {
      SharedPreferences.setMockInitialValues({
        ComoNosConociste.claveHecho: true,
        ComoNosConociste.clavePrimerDia: '2026-01-01',
      });
      await montar(tester);
      contexto = tester.element(find.text('preguntar'));
      ahora = DateTime(2026, 12, 26);
      expect(await llamar(tester), isFalse);
      expect(find.byType(ComoNosConocisteScreen), findsNothing);
    });
  });

  test('sin respuesta pendiente, enviarPendiente no manda nada', () async {
    await ComoNosConociste.enviarPendiente();
    expect(enviados, isEmpty);
  });

  test('las opciones son las del backend (OpcionComoConocio), en el orden '
      'de marketing', () {
    expect(ComoNosConociste.opciones, [
      'INSTAGRAM',
      'TIKTOK',
      'YOUTUBE',
      'THREADS',
      'PINTEREST',
      'GOOGLE_PLAY',
      'RECOMENDACION',
      'LINKEDIN',
      'OTRO',
    ]);
    expect(ComoNosConociste.saltado, 'SALTADO');
  });
}
