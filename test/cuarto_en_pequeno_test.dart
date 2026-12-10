import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:norday_flutter_core/l10n/norday_core_localizations.dart';
import 'package:norday_flutter_core/models/cuarto_nori.dart';
import 'package:norday_flutter_core/services/arte_prendas_service.dart';
import 'package:norday_flutter_core/services/manifiesto_compartido.dart';
import 'package:norday_flutter_core/theme/app_theme.dart';
import 'package:norday_flutter_core/theme/exterior_cuarto.dart';
import 'package:norday_flutter_core/theme/mascota_refresh.dart';
import 'package:norday_flutter_core/widgets/cuarto_en_pequeno.dart';
import 'package:norday_flutter_core/widgets/cuarto_nori.dart';
import 'package:norday_flutter_core/widgets/nori_vestida.dart';
import 'package:norday_flutter_core/widgets/objeto_casa.dart';

/// D-98: el cuarto en pequeño de la ficha de la Tienda.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  GoogleFonts.config.allowRuntimeFetching = false;

  late CasillasCuarto casillas;

  setUpAll(() async {
    casillas = await CasillasCuarto.cargar();
  });

  setUp(() {
    reiniciarManifiestoParaTest();
    servicioManifiesto = () => ArtePrendasService(
      cliente: MockClient(
        (_) async => http.Response(
          jsonEncode({'version': 1, 'prendas': <String, dynamic>{}}),
          200,
        ),
      ),
      urlBase: 'https://servidor.test/api',
    );
  });

  tearDown(reiniciarManifiestoParaTest);

  Future<void> montar(WidgetTester tester, Widget hijo) async {
    tester.view.physicalSize = const Size(400, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('es'),
        localizationsDelegates: NordayCoreLocalizations.localizationsDelegates,
        supportedLocales: NordayCoreLocalizations.supportedLocales,
        theme: AppTheme.deTema(temaEquipadoNotifier.value),
        home: Scaffold(body: SingleChildScrollView(child: hijo)),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
  }

  testWidgets('pinta lo puesto y la pieza a prueba, con Nori y el filo '
      'discontinuo en su casilla', (tester) async {
    await montar(
      tester,
      CuartoEnPequeno(
        casa: const {'cama': 'OBJETO_CAMA_RARA', 'alfombra': 'OBJETO_ALF'},
        casillaProbando: 'cama',
        cargarCasillas: () async => casillas,
        imagen: (_) async => null,
      ),
    );

    final cuarto = tester.widget<CuartoNori>(find.byType(CuartoNori));
    expect(cuarto.casillaProbando, 'cama');
    expect(cuarto.piezas.keys, containsAll(<String>['cama', 'alfombra']));
    expect(cuarto.botones, isNull);
    expect(cuarto.hoja, isNull);
    expect(find.byType(NoriVestida), findsOneWidget);
    expect(find.byKey(const ValueKey('probando_cama')), findsOneWidget);
    expect(
      find.byWidgetPredicate(
        (w) => w is ObjetoCasa && w.codigo == 'OBJETO_CAMA_RARA',
      ),
      findsOneWidget,
    );
  });

  testWidgets('cabe en su ancho máximo y se recorta por debajo del cuarto', (
    tester,
  ) async {
    await montar(
      tester,
      CuartoEnPequeno(
        casa: const {},
        anchoMaximo: 300,
        cargarCasillas: () async => casillas,
        imagen: (_) async => null,
      ),
    );

    final caja = tester.getSize(
      find.byKey(const ValueKey('cuarto_en_pequeno')),
    );
    expect(caja.width, 300);
    expect(caja.height, lessThan(300 * 2340 / 1080));
    expect(caja.height, greaterThan(300));
    expect(find.byKey(const ValueKey('probando_cama')), findsNothing);
  });

  // T-153a: lo que usa la postal de Nori.
  Future<void> montarUnPump(WidgetTester tester, Widget hijo) async {
    tester.view.physicalSize = const Size(400, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('es'),
        localizationsDelegates: NordayCoreLocalizations.localizationsDelegates,
        supportedLocales: NordayCoreLocalizations.supportedLocales,
        theme: AppTheme.deTema(temaEquipadoNotifier.value),
        home: Scaffold(body: Align(child: hijo)),
      ),
    );
  }

  testWidgets('con las casillas ya leídas, hay cuarto en el primer pump', (
    tester,
  ) async {
    await montarUnPump(
      tester,
      CuartoEnPequeno(casa: const {}, casillas: casillas),
    );
    expect(find.byType(CuartoNori), findsOneWidget);
  });

  testWidgets('con ficheros, las piezas son Image y no ObjetoCasa', (
    tester,
  ) async {
    await montarUnPump(
      tester,
      CuartoEnPequeno(
        casa: const {'cama': 'OBJETO_CAMA_X', 'alfombra': 'OBJETO_ALF'},
        casillas: casillas,
        ficheros: {'cama': File('/no/existe/cama.png')},
      ),
    );
    final cuarto = tester.widget<CuartoNori>(find.byType(CuartoNori));
    expect(cuarto.piezas.keys, ['cama']);
    expect(find.byType(ObjetoCasa), findsNothing);
    expect(
      find.descendant(
        of: find.byType(CuartoNori),
        matching: find.byType(Image),
      ),
      findsWidgets,
    );
  });

  testWidgets('la fase y el exterior llegan a CuartoNori y a NoriVestida', (
    tester,
  ) async {
    faseMascotaNotifier.value = 'CRIA';
    addTearDown(() => faseMascotaNotifier.value = null);
    await montarUnPump(
      tester,
      CuartoEnPequeno(
        casa: const {},
        casillas: casillas,
        fase: 'ADULTO',
        exterior: EstadoExterior.noche,
      ),
    );
    expect(
      tester.widget<CuartoNori>(find.byType(CuartoNori)).exterior,
      EstadoExterior.noche,
    );
    expect(tester.widget<NoriVestida>(find.byType(NoriVestida)).fase, 'ADULTO');
  });

  testWidgets('a sangre: sin ClipRRect y mide lo que le den', (tester) async {
    await montarUnPump(
      tester,
      SizedBox(
        width: 360,
        height: 360,
        child: CuartoEnPequeno(
          casa: const {},
          casillas: casillas,
          aSangre: true,
        ),
      ),
    );
    final caja = find.byKey(const ValueKey('cuarto_en_pequeno'));
    expect(tester.getSize(caja), const Size(360, 360));
    expect(
      find.descendant(of: caja, matching: find.byType(ClipRRect)),
      findsNothing,
    );
  });
}
