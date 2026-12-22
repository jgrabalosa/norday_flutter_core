import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:norday_flutter_core/l10n/norday_core_localizations.dart';
import 'package:norday_flutter_core/screens/mascota_screen.dart';
import 'package:norday_flutter_core/services/api_service_core.dart';
import 'package:norday_flutter_core/theme/app_theme.dart';
import 'package:norday_flutter_core/theme/identidades_paleta.dart';
import 'package:norday_flutter_core/theme/paleta_cuarto.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// T-219 (H-30): la barra de la pantalla de Nori abierta como pantalla (sin
/// `embebida`) con `disenoZona` va con la tinta del cuarto, no con `t.text`
/// (blanco sobre la pared crema en Profundidad y Neotokyo+).
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  GoogleFonts.config.allowRuntimeFetching = false;

  // Un backend que siempre cae: la barra se pinta igual mientras carga.
  final falso = MockClient((_) async => http.Response('', 500));
  http.runWithClient(() => ApiServiceCore.cliente, () => falso);

  final identidadInicial = identidadEquipadaNotifier.value;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    FlutterSecureStorage.setMockInitialValues({'token': 'tok'});
  });

  tearDown(() => aplicarIdentidadEquipada(identidadInicial.codigo));

  Future<void> montar(
    WidgetTester tester, {
    required String identidad,
    required bool disenoZona,
    bool embebida = false,
  }) async {
    aplicarIdentidadEquipada(identidad);
    tester.view.physicalSize = const Size(520, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        key: ValueKey('$identidad$disenoZona$embebida'),
        theme: AppTheme.deTema(temaEquipadoNotifier.value),
        locale: const Locale('es'),
        localizationsDelegates: NordayCoreLocalizations.localizationsDelegates,
        supportedLocales: NordayCoreLocalizations.supportedLocales,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(disableAnimations: true),
          child: child!,
        ),
        home: Scaffold(
          body: MascotaScreen(
            usuarioId: 7,
            embebida: embebida,
            disenoZona: disenoZona,
          ),
        ),
      ),
    );
    for (var i = 0; i < 5; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  testWidgets(
    'como pantalla, la flecha y el título llevan la tinta del cuarto',
    (tester) async {
      for (final codigo in catalogoIdentidades.keys) {
        await montar(tester, identidad: codigo, disenoZona: true);
        final barra = find.byType(AppBar);
        expect(barra, findsOneWidget, reason: codigo);

        final titulo = find.descendant(of: barra, matching: find.text('Nori'));
        expect(titulo, findsOneWidget, reason: codigo);
        final estilo = tester.widget<Text>(titulo).style!;
        expect(estilo.color, PaletaCuarto.tinta, reason: codigo);

        // La flecha de volver sale de `iconTheme`/`foregroundColor` de la
        // barra (aquí no hay ruta a la que volver, así que no se pinta).
        final tema = tester.widget<AppBar>(barra);
        expect(tema.iconTheme?.color, PaletaCuarto.tinta, reason: codigo);
        expect(tema.foregroundColor, PaletaCuarto.tinta, reason: codigo);
      }
    },
  );

  testWidgets('la hora se lee: oscura en el cuarto y, en las demás barras, '
      'según el fondo de la identidad', (tester) async {
    for (final codigo in catalogoIdentidades.keys) {
      for (final disenoZona in [true, false]) {
        await montar(tester, identidad: codigo, disenoZona: disenoZona);
        final region = tester.widget<AnnotatedRegion<SystemUiOverlayStyle>>(
          find.descendant(
            of: find.byType(AppBar),
            matching: find.byType(AnnotatedRegion<SystemUiOverlayStyle>),
          ),
        );
        final oscura = disenoZona || codigo == 'TEMA_DULCE';
        expect(
          region.value.statusBarIconBrightness,
          oscura ? Brightness.dark : Brightness.light,
          reason: '$codigo, cuarto: $disenoZona',
        );
      }
    }
  });

  testWidgets('sin disenoZona la barra sigue como estaba: «Mascota»', (
    tester,
  ) async {
    await montar(tester, identidad: 'TEMA_PROFUNDIDAD', disenoZona: false);
    expect(
      find.descendant(of: find.byType(AppBar), matching: find.text('Mascota')),
      findsOneWidget,
    );
    expect(tester.widget<AppBar>(find.byType(AppBar)).foregroundColor, isNull);
  });

  testWidgets('embebida, sin barra', (tester) async {
    await montar(
      tester,
      identidad: 'TEMA_PROFUNDIDAD',
      disenoZona: true,
      embebida: true,
    );
    expect(find.byType(AppBar), findsNothing);
  });
}
