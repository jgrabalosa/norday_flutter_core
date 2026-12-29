import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:norday_flutter_core/l10n/norday_core_localizations.dart';
import 'package:norday_flutter_core/services/api_service_core.dart';
import 'package:norday_flutter_core/theme/mascota_refresh.dart';
import 'package:norday_flutter_core/widgets/mascota_animada_viva.dart';
import 'package:norday_flutter_core/widgets/mini_mascota.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// La Nori pequeña, en su fila (D-158). Va sola, como
/// `mini_mascota_fase_test.dart`: el cliente HTTP se crea dentro de
/// `http.runWithClient`.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  GoogleFonts.config.allowRuntimeFetching = false;

  var peticiones = 0;
  var codigo = 200;
  Completer<void>? espera;
  final falso = MockClient((_) async {
    peticiones++;
    await espera?.future;
    return http.Response(
      jsonEncode({
        'nombre': 'Pipa',
        'fase': 'CRIA',
        'faseReal': 'CRIA',
        'estado': 'feliz',
      }),
      codigo,
    );
  });
  http.runWithClient(() => ApiServiceCore.cliente, () => falso);

  setUp(() {
    peticiones = 0;
    codigo = 200;
    espera = null;
    SharedPreferences.setMockInitialValues({});
    FlutterSecureStorage.setMockInitialValues({'token': 'tok'});
    faseMascotaNotifier.value = null;
    nombreMascotaNotifier.value = null;
  });
  tearDown(() {
    faseMascotaNotifier.value = null;
    nombreMascotaNotifier.value = null;
  });

  Future<void> montar(WidgetTester tester, Widget hijo) async {
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: NordayCoreLocalizations.localizationsDelegates,
        supportedLocales: NordayCoreLocalizations.supportedLocales,
        home: MediaQuery(
          data: const MediaQueryData(
            size: Size(400, 800),
            disableAnimations: true,
          ),
          child: Material(child: hijo),
        ),
      ),
    );
    for (var i = 0; i < 5; i++) {
      await tester.pump();
    }
  }

  testWidgets('guarda su sitio mientras llega y no enseña otra Nori', (
    tester,
  ) async {
    espera = Completer<void>();
    await montar(tester, const Center(child: MiniMascota(usuarioId: 7)));
    expect(tester.getSize(find.byType(MiniMascota)), const Size(56, 56));
    expect(find.byType(MascotaAnimadaViva), findsNothing);

    espera!.complete();
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    for (var i = 0; i < 5; i++) {
      await tester.pump();
    }
    expect(find.byType(MascotaAnimadaViva), findsOneWidget);
    expect(tester.getSize(find.byType(MiniMascota)), const Size(56, 56));
  });

  testWidgets('si la lectura falla, su hueco: no un huevo que no es tuyo', (
    tester,
  ) async {
    codigo = 500;
    await montar(tester, const Center(child: MiniMascota(usuarioId: 7)));
    expect(tester.getSize(find.byType(MiniMascota)), const Size(56, 56));
    expect(find.byType(MascotaAnimadaViva), findsNothing);

    // Con el siguiente aviso, si va bien, sale.
    codigo = 200;
    solicitarRefrescoMascota();
    for (var i = 0; i < 5; i++) {
      await tester.pump();
    }
    expect(find.byType(MascotaAnimadaViva), findsOneWidget);

    // Y un fallo posterior no se la lleva.
    codigo = 500;
    solicitarRefrescoMascota();
    for (var i = 0; i < 5; i++) {
      await tester.pump();
    }
    expect(
      tester.widget<MascotaAnimadaViva>(find.byType(MascotaAnimadaViva)).fase,
      'CRIA',
    );
  });

  testWidgets('se toca, y el lector la llama por su nombre', (tester) async {
    final semantica = tester.ensureSemantics();
    var toques = 0;
    await montar(
      tester,
      Center(child: MiniMascota(usuarioId: 7, alTocar: () => toques++)),
    );
    await tester.tap(find.byType(MiniMascota));
    expect(toques, 1);
    expect(
      tester.getSemantics(find.bySemanticsLabel('Pipa')),
      matchesSemantics(label: 'Pipa', isButton: true, hasTapAction: true),
    );
    semantica.dispose();
  });

  testWidgets('sin «alTocar», el lector no la lee', (tester) async {
    final semantica = tester.ensureSemantics();
    await montar(tester, const Center(child: MiniMascota(usuarioId: 7)));
    expect(find.semantics.byLabel('Pipa'), findsNothing);
    semantica.dispose();
  });

  testWidgets('en una lista, irse y volver no la pide otra vez', (
    tester,
  ) async {
    final scroll = ScrollController();
    addTearDown(scroll.dispose);
    await montar(
      tester,
      ListView(
        controller: scroll,
        children: [
          const Align(child: MiniMascota(usuarioId: 7)),
          for (var i = 0; i < 40; i++) const SizedBox(height: 100),
        ],
      ),
    );
    final antes = peticiones;
    expect(antes, greaterThan(0));
    scroll.jumpTo(3000);
    await tester.pump();
    scroll.jumpTo(0);
    await tester.pump();
    await tester.pump();
    expect(find.byType(MascotaAnimadaViva), findsOneWidget);
    expect(peticiones, antes);
  });

  testWidgets('quien la escondió en una versión vieja sigue sin verla', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({'mini_mascota_oculta': true});
    await montar(tester, const Center(child: MiniMascota(usuarioId: 7)));
    expect(tester.getSize(find.byType(MiniMascota)), Size.zero);
  });
}
