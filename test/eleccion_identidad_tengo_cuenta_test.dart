import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:norday_flutter_core/l10n/norday_core_localizations.dart';
import 'package:norday_flutter_core/screens/eleccion_identidad_screen.dart';
import 'package:norday_flutter_core/services/api_service_core.dart';
import 'package:norday_flutter_core/widgets/skeleton.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// «Ya tengo cuenta» en la elección de identidad (T-107f).
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  GoogleFonts.config.allowRuntimeFetching = false;

  // Si hay puerta, la respuesta espera a que se complete (carga en curso).
  Completer<void>? puerta;
  final falso = MockClient((p) async {
    if (puerta != null) await puerta!.future;
    if (p.method == 'POST') {
      return http.Response(
        jsonEncode({
          'logrosNuevos': ['IDENTIDAD_ELEGIDA'],
        }),
        200,
      );
    }
    final catalogo = [
      for (final c in ['TEMA_PROFUNDIDAD', 'TEMA_NEOTOKYO_PLUS', 'TEMA_DULCE'])
        {'codigo': c, 'productoId': c.length, 'activo': true},
    ];
    return http.Response(jsonEncode(catalogo), 200);
  });
  http.runWithClient(() => ApiServiceCore.cliente, () => falso);

  setUp(() {
    puerta = null;
    SharedPreferences.setMockInitialValues({});
    FlutterSecureStorage.setMockInitialValues({'token': 'tok'});
  });

  Future<void> montar(
    WidgetTester tester, {
    VoidCallback? alTenerCuenta,
    VoidCallback? alElegir,
  }) async {
    // Un móvil de verdad: la superficie por defecto de los tests es baja.
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('es'),
        localizationsDelegates: NordayCoreLocalizations.localizationsDelegates,
        supportedLocales: NordayCoreLocalizations.supportedLocales,
        home: EleccionIdentidadScreen(
          usuarioId: 1,
          alElegir: alElegir ?? () {},
          alTenerCuenta: alTenerCuenta,
        ),
      ),
    );
    for (var i = 0; i < 6; i++) {
      await tester.runAsync(() => Future<void>.delayed(Duration.zero));
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  testWidgets(
    'mientras carga: esqueleto, sin spinner; al llegar, el carrusel',
    (tester) async {
      puerta = Completer<void>();
      await montar(tester);
      expect(find.byKey(const Key('esqueleto_eleccion')), findsOneWidget);
      expect(find.byType(SkeletonPulso), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsNothing);
      expect(find.text('Elegir esta'), findsNothing);

      puerta!.complete();
      for (var i = 0; i < 6; i++) {
        await tester.runAsync(() => Future<void>.delayed(Duration.zero));
        await tester.pump(const Duration(milliseconds: 100));
      }
      expect(find.byKey(const Key('esqueleto_eleccion')), findsNothing);
      expect(find.text('Elegir esta'), findsOneWidget);
    },
  );

  testWidgets('sin alTenerCuenta no sale «Ya tengo cuenta»', (tester) async {
    await montar(tester);
    expect(find.text('Elegir esta'), findsOneWidget);
    expect(find.text('Ya tengo cuenta'), findsNothing);
  });

  testWidgets('con alTenerCuenta sale y al pulsarlo se llama', (tester) async {
    var llamado = 0;
    await montar(tester, alTenerCuenta: () => llamado++);
    expect(find.text('Ya tengo cuenta'), findsOneWidget);
    await tester.tap(find.text('Ya tengo cuenta'));
    expect(llamado, 1);
  });

  testWidgets('elegir entra directo: sin la ventana del logro, y la identidad '
      'queda guardada en el móvil (P9, D-157)', (tester) async {
    var elegida = 0;
    await montar(tester, alElegir: () => elegida++);
    await tester.tap(find.text('Elegir esta'));
    for (var i = 0; i < 10; i++) {
      await tester.runAsync(() => Future<void>.delayed(Duration.zero));
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(elegida, 1);
    expect(find.byType(Dialog), findsNothing);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('identidad_equipada_1'), 'TEMA_PROFUNDIDAD');
  });
}
