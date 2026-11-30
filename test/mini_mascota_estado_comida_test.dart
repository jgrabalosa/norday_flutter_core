import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:norday_flutter_core/l10n/norday_core_localizations.dart';
import 'package:norday_flutter_core/services/api_service_core.dart';
import 'package:norday_flutter_core/theme/estado_comida.dart';
import 'package:norday_flutter_core/widgets/mascota_animada_viva.dart';
import 'package:norday_flutter_core/widgets/mini_mascota.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// T-080: la mini Nori lleva el estado de la comida (hipo o mimoso) a su
/// `MascotaAnimadaViva`. Como `mini_mascota_fase_test.dart`, va solo: el
/// cliente HTTP se crea dentro de `http.runWithClient`.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  GoogleFonts.config.allowRuntimeFetching = false;

  final falso = MockClient(
    (_) async => http.Response(
      jsonEncode({'fase': 'CRIA', 'faseReal': 'CRIA', 'estado': 'feliz'}),
      200,
    ),
  );
  http.runWithClient(() => ApiServiceCore.cliente, () => falso);

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    FlutterSecureStorage.setMockInitialValues({'token': 'tok'});
    reiniciarEstadoComidaParaTest();
  });
  tearDown(() => reiniciarEstadoComidaParaTest());

  Future<void> montar(WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: NordayCoreLocalizations.localizationsDelegates,
        supportedLocales: NordayCoreLocalizations.supportedLocales,
        home: const MediaQuery(
          data: MediaQueryData(size: Size(400, 800), disableAnimations: true),
          child: Stack(
            children: [MiniMascota(usuarioId: 7, areaSize: Size(400, 800))],
          ),
        ),
      ),
    );
    for (var i = 0; i < 5; i++) {
      await tester.pump();
    }
  }

  Future<void> desmontar(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 5));
  }

  testWidgets('con hipo, su Nori lo recibe', (tester) async {
    await montar(tester);
    estadoComidaNotifier.value = EstadoComida.hipo;
    await tester.pump();

    expect(
      tester
          .widget<MascotaAnimadaViva>(find.byType(MascotaAnimadaViva))
          .estadoComida,
      EstadoComida.hipo,
    );
    reiniciarEstadoComidaParaTest();
    await desmontar(tester);
  });

  testWidgets('sin estado, su Nori no lo tiene', (tester) async {
    await montar(tester);

    expect(
      tester
          .widget<MascotaAnimadaViva>(find.byType(MascotaAnimadaViva))
          .estadoComida,
      isNull,
    );
    await desmontar(tester);
  });
}
