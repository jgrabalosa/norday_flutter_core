import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:norday_flutter_core/l10n/norday_core_localizations.dart';
import 'package:norday_flutter_core/screens/recetario_screen.dart';
import 'package:norday_flutter_core/services/analytics_service.dart';
import 'package:norday_flutter_core/services/api_service_core.dart';
import 'package:norday_flutter_core/widgets/barra_progreso.dart';
import 'package:norday_flutter_core/widgets/skeleton.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// T-108b: la pantalla del recetario de Nori.
Map<String, dynamic> _entrada(
  String codigo,
  String nombre, {
  bool probada = false,
  int veces = 0,
  bool aLaVenta = true,
}) => {
  'codigo': codigo,
  'nombre': nombre,
  'probada': probada,
  'primeraVez': probada ? '2026-12-03T12:00:00Z' : null,
  'veces': veces,
  'aLaVenta': aLaVenta,
};

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  GoogleFonts.config.allowRuntimeFetching = false;

  var estado = 200;
  var lista = <Map<String, dynamic>>[];
  var llamadas = 0;
  // Si hay puerta, la respuesta espera a que se complete (carga en curso).
  Completer<void>? puerta;
  final falso = MockClient((peticion) async {
    llamadas++;
    if (puerta != null) await puerta!.future;
    return http.Response(
      estado == 200 ? jsonEncode(lista) : '',
      estado,
      headers: {'content-type': 'application/json; charset=utf-8'},
    );
  });
  http.runWithClient(() => ApiServiceCore.cliente, () => falso);

  final eventos = <String>[];
  final enviarOriginal = AnalyticsCore.enviarEvento;

  setUp(() {
    estado = 200;
    puerta = null;
    llamadas = 0;
    eventos.clear();
    SharedPreferences.setMockInitialValues({});
    FlutterSecureStorage.setMockInitialValues({'token': 'tok'});
    AnalyticsCore.enviarEvento = (nombre, _) async => eventos.add(nombre);
    lista = [
      _entrada('COMIDA_BASICA', 'Bayas', probada: true, veces: 12),
      _entrada('COMIDA_AGUA_FRESCA', 'Agua', probada: true, veces: 1),
      _entrada('COMIDA_TURRON', 'Turrón'),
      _entrada('COMIDA_MIEL', 'Miel', aLaVenta: false),
      _entrada('COMIDA_CHOCOLATE', 'Chocolate'),
      _entrada('COMIDA_RARA', 'Pastel raro'),
    ];
  });
  tearDown(() => AnalyticsCore.enviarEvento = enviarOriginal);

  Future<void> montar(WidgetTester tester) async {
    tester.view.physicalSize = const Size(520, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('es'),
        localizationsDelegates: NordayCoreLocalizations.localizationsDelegates,
        supportedLocales: NordayCoreLocalizations.supportedLocales,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(disableAnimations: true),
          child: child!,
        ),
        home: const RecetarioScreen(usuarioId: 7),
      ),
    );
    for (var i = 0; i < 5; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  testWidgets(
    'mientras carga: esqueleto, sin spinner; al llegar, el contenido',
    (tester) async {
      puerta = Completer<void>();
      await montar(tester);
      expect(find.byKey(const Key('esqueleto_recetario')), findsOneWidget);
      expect(find.byType(SkeletonPulso), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsNothing);
      expect(find.text('2 de 6'), findsNothing);

      puerta!.complete();
      for (var i = 0; i < 5; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      expect(find.byKey(const Key('esqueleto_recetario')), findsNothing);
      expect(find.text('2 de 6'), findsOneWidget);
    },
  );

  testWidgets('título, «2 de 6», barra de progreso y evento de apertura', (
    tester,
  ) async {
    await montar(tester);
    expect(find.text('El libro de comidas de Nori'), findsOneWidget);
    expect(find.text('2 de 6'), findsOneWidget);
    expect(find.byType(BarraProgreso), findsOneWidget);
    expect(find.byType(LinearProgressIndicator), findsNothing);
    expect(eventos, contains('recetario_abierto'));
  });

  testWidgets('una probada: recuerdo, fecha y veces (con plural)', (
    tester,
  ) async {
    await montar(tester);
    expect(
      find.text('Las bayas del bosque saben a paseo largo.'),
      findsOneWidget,
    );
    expect(find.text('La probó el 3 dic'), findsNWidgets(2));
    expect(find.text('Se la ha comido 12 veces'), findsOneWidget);
    expect(find.text('Se la ha comido 1 vez'), findsOneWidget);
  });

  testWidgets('una no probada: «???» y la pista de tienda o de temporada', (
    tester,
  ) async {
    await montar(tester);
    expect(find.text('???'), findsNWidgets(4));
    expect(find.text('En la tienda'), findsNWidgets(3));
    expect(find.text('Vuelve en su temporada'), findsOneWidget);
  });

  testWidgets('una comida que el core no conoce sale con el nombre del '
      'backend', (tester) async {
    lista = [_entrada('COMIDA_RARA', 'Pastel raro', probada: true, veces: 2)];
    await montar(tester);
    expect(find.text('Pastel raro'), findsOneWidget);
    expect(find.text('1 de 1'), findsOneWidget);
  });

  testWidgets('con error: aviso y «Reintentar», que vuelve a pedir', (
    tester,
  ) async {
    estado = 500;
    await montar(tester);
    expect(find.byKey(const ValueKey('estado_error')), findsOneWidget);
    expect(find.byType(ElevatedButton), findsNothing);
    expect(find.text('Reintentar'), findsOneWidget);
    final antes = llamadas;

    estado = 200;
    await tester.tap(find.byKey(const ValueKey('estado_error_reintentar')));
    for (var i = 0; i < 5; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(llamadas, greaterThan(antes));
    expect(find.text('2 de 6'), findsOneWidget);
  });

  testWidgets('jerarquía: el nombre probado pesa más que «???»', (
    tester,
  ) async {
    await montar(tester);
    final nombre = tester
        .widget<Text>(find.textContaining('Bayas'))
        .style!
        .fontSize!;
    final sin = tester.widget<Text>(find.text('???').first).style!.fontSize!;
    expect(nombre, greaterThan(sin));
  });

  testWidgets('sin los 56 de arriba: el progreso pega con la barra de la app', (
    tester,
  ) async {
    await montar(tester);
    final finBarra = tester.getBottomLeft(find.byType(AppBar)).dy;
    final arriba = tester
        .getTopLeft(find.byKey(const ValueKey('recetario_progreso')))
        .dy;
    expect(arriba - finBarra, lessThan(9));
  });

  testWidgets('una fila probada + no probada: celdas iguales y menos de 232', (
    tester,
  ) async {
    await montar(tester);
    final a = tester.getSize(
      find.byKey(const ValueKey('recetario_COMIDA_BASICA')),
    );
    final b = tester.getSize(
      find.byKey(const ValueKey('recetario_COMIDA_AGUA_FRESCA')),
    );
    expect(a.height, b.height);
    expect(a.height, lessThan(232));
    final c = tester.getSize(
      find.byKey(const ValueKey('recetario_COMIDA_TURRON')),
    );
    final d = tester.getSize(
      find.byKey(const ValueKey('recetario_COMIDA_MIEL')),
    );
    expect(c.height, d.height);
  });

  testWidgets('letra ×2 en 360 × 640: sin excepciones', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2.0;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await montar(tester);
    tester.view.physicalSize = const Size(360, 640);
    await tester.pump(const Duration(milliseconds: 100));
    expect(tester.takeException(), isNull);
    expect(find.byKey(const ValueKey('recetario_progreso')), findsOneWidget);
  });

  testWidgets('sin entradas: estado vacío, sin barra ni rejilla', (
    tester,
  ) async {
    lista = [];
    await montar(tester);
    expect(find.byKey(const ValueKey('estado_vacio')), findsOneWidget);
    expect(find.text('Aún no hay comidas'), findsOneWidget);
    expect(find.byKey(const ValueKey('estado_vacio_accion')), findsNothing);
    expect(find.byType(LinearProgressIndicator), findsNothing);
    expect(find.byKey(const ValueKey('recetario_progreso')), findsNothing);
  });
}
