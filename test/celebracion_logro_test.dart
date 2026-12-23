import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:norday_flutter_core/l10n/norday_core_localizations.dart';
import 'package:norday_flutter_core/models/logros_progreso.dart';
import 'package:norday_flutter_core/navegacion.dart';
import 'package:norday_flutter_core/services/api_service_core.dart';
import 'package:norday_flutter_core/services/celebracion_service.dart';
import 'package:norday_flutter_core/services/sonido_service.dart';
import 'package:norday_flutter_core/widgets/medalla_logro.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  // `ApiServiceCore.cliente` es un `static final`: se crea una vez, dentro de
  // `runWithClient`.
  final falso = MockClient(
    (_) async => http.Response(
      '[{"codigo":"zz_a","nombre":"Logro A","descripcion":"Desc A","puntos":40},'
      '{"codigo":"zz_b","nombre":"Logro B","descripcion":"Desc B","puntos":25,'
      '"serie":"S","escalon":3,"medalla":"PLATA"}]',
      200,
      headers: {'content-type': 'application/json; charset=utf-8'},
    ),
  );
  http.runWithClient(() => ApiServiceCore.cliente, () => falso);

  setUp(() {
    SonidoService.activado = false;
  });

  tearDown(() {
    CelebracionService.alVerLogros = null;
    CelebracionService.alVerLogro = null;
  });

  Future<NordayCoreLocalizations> montar(WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        navigatorKey: nordayNavigatorKey,
        locale: const Locale('es'),
        localizationsDelegates: const [
          NordayCoreLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: NordayCoreLocalizations.supportedLocales,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(disableAnimations: true),
          child: child!,
        ),
        home: const Scaffold(body: SizedBox.shrink()),
      ),
    );
    return NordayCoreLocalizations.of(nordayNavigatorKey.currentContext!)!;
  }

  Future<void> esperar(WidgetTester tester) async {
    // La lectura del token y la petición del catálogo corren en tiempo real.
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 200)),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump(const Duration(milliseconds: 400));
  }

  testWidgets('enseña las monedas que da el logro', (tester) async {
    final l = await montar(tester);
    CelebracionService.mostrar(['zz_a']);
    await esperar(tester);

    expect(find.text(l.logrosPuntos(40)), findsOneWidget);

    await tester.tap(find.text(l.celGenial));
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 500));
  });

  testWidgets('el de una serie sale con su medalla; el suelto, con el trofeo', (
    tester,
  ) async {
    final l = await montar(tester);
    CelebracionService.mostrar(['zz_b', 'zz_a']);
    await esperar(tester);
    expect(
      tester.widget<MedallaLogro>(find.byType(MedallaLogro)).medalla,
      Medalla.plata,
    );
    expect(find.byIcon(LucideIcons.trophy), findsNothing);

    await tester.tap(find.text(l.celGenial));
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Logro A'), findsOneWidget);
    expect(find.byType(MedallaLogro), findsNothing);
    expect(find.byIcon(LucideIcons.trophy), findsOneWidget);

    await tester.tap(find.text(l.celGenial));
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 500));
  });

  testWidgets('sin alVerLogros no sale «Ver mis logros»', (tester) async {
    final l = await montar(tester);
    CelebracionService.mostrar(['zz_a']);
    await esperar(tester);

    expect(find.text(l.celVerLogros), findsNothing);

    await tester.tap(find.text(l.celGenial));
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 500));
  });

  testWidgets('«Ver mis logros» vacía la cola y abre Logros una vez', (
    tester,
  ) async {
    var llamadas = 0;
    CelebracionService.alVerLogros = () => llamadas++;
    final l = await montar(tester);
    CelebracionService.mostrar(['zz_a', 'zz_b']);
    await esperar(tester);

    expect(find.text('Logro A'), findsOneWidget);
    await tester.tap(find.text(l.celVerLogros));
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 500));

    expect(llamadas, 1);
    expect(find.text('Logro A'), findsNothing);
    expect(find.text('Logro B'), findsNothing);
  });

  testWidgets('con alVerLogro, abre ese logro y manda sobre alVerLogros', (
    tester,
  ) async {
    final abiertos = <String>[];
    var sinCodigo = 0;
    CelebracionService.alVerLogros = () => sinCodigo++;
    CelebracionService.alVerLogro = abiertos.add;
    final l = await montar(tester);
    CelebracionService.mostrar(['zz_a', 'zz_b']);
    await esperar(tester);
    await tester.tap(find.text(l.celGenial));
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 500));
    await tester.tap(find.text(l.celVerLogros));
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 500));

    expect(abiertos, ['zz_b']);
    expect(sinCodigo, 0);
  });

  testWidgets('«¡Genial!» con dos en cola enseña el segundo', (tester) async {
    var llamadas = 0;
    CelebracionService.alVerLogros = () => llamadas++;
    final l = await montar(tester);
    CelebracionService.mostrar(['zz_a', 'zz_b']);
    await esperar(tester);

    expect(find.text('Logro A'), findsOneWidget);
    await tester.tap(find.text(l.celGenial));
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('Logro B'), findsOneWidget);
    expect(llamadas, 0);

    await tester.tap(find.text(l.celGenial));
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 500));
  });
}
