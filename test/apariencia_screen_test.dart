import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:norday_flutter_core/l10n/norday_core_localizations.dart';
import 'package:norday_flutter_core/models/escaparate_tienda.dart';
import 'package:norday_flutter_core/screens/apariencia_screen.dart';
import 'package:norday_flutter_core/screens/tienda_screen.dart';
import 'package:norday_flutter_core/services/api_error.dart';
import 'package:norday_flutter_core/theme/app_theme.dart';
import 'package:norday_flutter_core/theme/equipamiento.dart';
import 'package:norday_flutter_core/theme/identidades_paleta.dart';
import 'package:norday_flutter_core/widgets/skeleton.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// T-070a: Apariencia, la pantalla para cambiar de identidad.

Map<String, dynamic> _tema(int id, String codigo) => {
  'productoId': id,
  'codigo': codigo,
  'nombre': codigo,
  'descripcion': '',
  'tipo': 'EQUIPABLE',
  'categoria': 'Tema',
  'precio': 1000,
};

Map<String, dynamic> _enInventario(int id) => {
  'producto': {'productoId': id},
  'cantidad': 1,
  'equipado': false,
};

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  GoogleFonts.config.allowRuntimeFetching = false;

  final identidadInicial = identidadEquipadaNotifier.value;

  late List<dynamic> catalogo;
  late List<dynamic> inventario;
  late List<int> equipados;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    aplicarIdentidadEquipada('TEMA_PROFUNDIDAD');
    Equipamiento.reiniciarParaTest();
    equipados = [];
    Equipamiento.equiparEnBackend = (u, p) async {
      equipados.add(p);
      return const [];
    };
    Equipamiento.desequiparEnBackend = (u, p) async {};
    catalogo = [
      _tema(20, 'TEMA_PROFUNDIDAD'),
      _tema(21, 'TEMA_DULCE'),
      _tema(22, 'TEMA_NEOTOKYO_PLUS'),
    ];
    inventario = [_enInventario(20), _enInventario(21)];
    AparienciaScreen.obtenerCatalogo = () async => catalogo;
    AparienciaScreen.obtenerInventario = (_) async => inventario;
    TiendaScreen.obtenerSaldo = (_) async => 0;
    TiendaScreen.obtenerCatalogo = () async => [];
    TiendaScreen.obtenerInventario = (_) async => [];
  });

  tearDown(() {
    AparienciaScreen.reiniciarParaTest();
    TiendaScreen.reiniciarParaTest();
    Equipamiento.reiniciarParaTest();
    aplicarIdentidadEquipada(identidadInicial.codigo);
  });

  /// Deja acabar las cargas. No `pumpAndSettle`: el fondo anima sin parar.
  Future<void> asentar(WidgetTester tester) async {
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  Future<void> montar(
    WidgetTester tester, {
    Size pantalla = const Size(400, 900),
  }) async {
    tester.view.physicalSize = pantalla;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('es'),
        localizationsDelegates: NordayCoreLocalizations.localizationsDelegates,
        supportedLocales: NordayCoreLocalizations.supportedLocales,
        theme: AppTheme.deTema(temaEquipadoNotifier.value),
        home: const AparienciaScreen(usuarioId: 7),
      ),
    );
    await asentar(tester);
  }

  Finder tarjeta(int id) => find.byKey(ValueKey('apariencia_$id'));

  String textoVerMas() => 'Ver más identidades en la tienda';

  testWidgets('mientras carga: esqueleto, sin spinner; al llegar, las tarjetas '
      'con el alto del esqueleto', (tester) async {
    final puerta = Completer<List<dynamic>>();
    AparienciaScreen.obtenerCatalogo = () => puerta.future;
    await montar(tester);
    expect(find.byKey(const Key('esqueleto_apariencia')), findsOneWidget);
    expect(find.byType(SkeletonPulso), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(tarjeta(20), findsNothing);

    // Las cajas de las tarjetas del esqueleto, con el alto de una de verdad
    // (356 desde T-184b: la maqueta va a su alto natural).
    final cajas = tester
        .widgetList<SkeletonBox>(find.byType(SkeletonBox))
        .where((c) => c.radius == AppRadius.lg);
    expect(cajas.map((c) => c.height), everyElement(356));

    puerta.complete(catalogo);
    await asentar(tester);
    expect(find.byKey(const Key('esqueleto_apariencia')), findsNothing);
    expect(tarjeta(20), findsOneWidget);
    // El esqueleto imita el alto de una tarjeta de verdad.
    expect(tester.getSize(tarjeta(20)).height, 356);
  });

  testWidgets('enseña las que tienes, no las que no, y «Equipado» en la '
      'equipada', (tester) async {
    await montar(tester);

    expect(tarjeta(20), findsOneWidget);
    expect(tarjeta(21), findsOneWidget);
    expect(tarjeta(22), findsNothing);
    expect(
      find.descendant(of: tarjeta(20), matching: find.text('Equipado')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: tarjeta(21), matching: find.text('Equipado')),
      findsNothing,
    );
  });

  testWidgets('tocar otra la equipa UNA vez; un segundo toque no llama otra', (
    tester,
  ) async {
    await montar(tester);

    await tester.tap(tarjeta(21));
    await tester.tap(tarjeta(21));
    await asentar(tester);

    expect(equipados, [21]);
    expect(identidadEquipadaNotifier.value.codigo, 'TEMA_DULCE');
    expect(
      find.descendant(of: tarjeta(21), matching: find.text('Equipado')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: tarjeta(20), matching: find.text('Equipado')),
      findsNothing,
    );
  });

  testWidgets('con todas las identidades, no hay enlace a la tienda', (
    tester,
  ) async {
    inventario = [_enInventario(20), _enInventario(21), _enInventario(22)];
    await montar(tester);

    expect(find.text(textoVerMas()), findsNothing);
  });

  testWidgets('sin alguna, el enlace abre el escaparate en Identidades', (
    tester,
  ) async {
    await montar(tester);

    await tester.ensureVisible(find.text(textoVerMas()));
    await tester.tap(find.text(textoVerMas()));
    await asentar(tester);

    final tienda = tester.widget<TiendaScreen>(find.byType(TiendaScreen));
    expect(tienda.escaparate, isTrue);
    expect(tienda.pestanaInicial, PestanaTienda.identidades);
  });

  testWidgets('si la carga falla, no lanza', (tester) async {
    AparienciaScreen.obtenerCatalogo = () async => throw Exception('sin red');
    await montar(tester);

    expect(tester.takeException(), isNull);
    expect(find.byType(AparienciaScreen), findsOneWidget);
  });

  testWidgets('si la carga falla: estado de error y «Reintentar» enseña las '
      'tarjetas', (tester) async {
    final bueno = AparienciaScreen.obtenerCatalogo;
    AparienciaScreen.obtenerCatalogo = () async => throw Exception('sin red');
    await montar(tester);

    expect(find.byKey(const ValueKey('estado_error')), findsOneWidget);
    expect(tarjeta(20), findsNothing);

    AparienciaScreen.obtenerCatalogo = bueno;
    await tester.tap(find.byKey(const ValueKey('estado_error_reintentar')));
    await asentar(tester);

    expect(find.byKey(const ValueKey('estado_error')), findsNothing);
    expect(tarjeta(20), findsOneWidget);
  });

  testWidgets('en 360 × 640, sin desbordes ni excepciones', (tester) async {
    await montar(tester, pantalla: const Size(360, 640));

    expect(tester.takeException(), isNull);
    expect(tarjeta(20), findsOneWidget);
  });

  group('quien aún no tiene ninguna identidad', () {
    late List<int> elegidas;
    setUp(() {
      inventario = [];
      elegidas = [];
      AparienciaScreen.elegirPrimera = (u, p) async {
        elegidas.add(p);
        inventario = [_enInventario(p)];
        return const [];
      };
    });

    testWidgets('las ve todas, ninguna «Equipada» y sin enlace a la tienda', (
      tester,
    ) async {
      await montar(tester);
      for (final id in [20, 21, 22]) {
        expect(tarjeta(id), findsOneWidget);
      }
      expect(find.text('Equipado'), findsNothing);
      expect(find.text(textoVerMas()), findsNothing);
    });

    testWidgets('tocar una es su elección gratuita, una sola vez', (
      tester,
    ) async {
      await montar(tester, pantalla: const Size(400, 1600));
      await tester.tap(tarjeta(21));
      await tester.tap(tarjeta(21));
      await asentar(tester);

      expect(elegidas, [21]);
      expect(equipados, isEmpty);
      expect(identidadEquipadaNotifier.value.codigo, 'TEMA_DULCE');
      expect(tarjeta(21), findsOneWidget);
      expect(tarjeta(20), findsNothing);
      expect(find.text('Equipado'), findsOneWidget);
      expect(find.text(textoVerMas()), findsOneWidget);
    });

    testWidgets('si falla, avisa y se puede volver a tocar', (tester) async {
      AparienciaScreen.elegirPrimera = (u, p) async =>
          throw const ApiException(TipoErrorApi.sinConexion);
      await montar(tester, pantalla: const Size(400, 1600));
      await tester.tap(tarjeta(21));
      await asentar(tester);
      expect(find.byType(SnackBar), findsOneWidget);
      expect(identidadEquipadaNotifier.value.codigo, 'TEMA_PROFUNDIDAD');
      expect(tarjeta(21), findsOneWidget);
    });
  });
}
