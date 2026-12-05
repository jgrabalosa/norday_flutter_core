import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:norday_flutter_core/l10n/norday_core_localizations.dart';
import 'package:norday_flutter_core/models/escaparate_tienda.dart';
import 'package:norday_flutter_core/screens/tienda_screen.dart';
import 'package:norday_flutter_core/services/arte_prendas_service.dart';
import 'package:norday_flutter_core/services/manifiesto_compartido.dart';
import 'package:norday_flutter_core/theme/app_theme.dart';
import 'package:norday_flutter_core/theme/equipamiento.dart';
import 'package:norday_flutter_core/theme/identidades_paleta.dart';
import 'package:norday_flutter_core/theme/peticion_hoja_nori.dart';
import 'package:norday_flutter_core/theme/prendas.dart';
import 'package:norday_flutter_core/widgets/objeto/pastilla_saldo.dart';
import 'package:norday_flutter_core/widgets/objeto_casa.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

/// T-069a1: el escaparate de la tienda (cabecera, franja y pestañas) y la
/// tienda de siempre sin fondos ni objetos. Los códigos son inventados a
/// propósito: sin traducción, la tarjeta enseña el nombre del backend.

Map<String, dynamic> _producto(
  int id,
  String codigo,
  String nombre,
  String categoria, {
  String tipo = 'EQUIPABLE',
  int precio = 300,
  String? fechaAlta,
  String? coleccion,
  List<Map<String, dynamic>>? ofertas,
}) => {
  'productoId': id,
  'codigo': codigo,
  'nombre': nombre,
  'descripcion': '',
  'tipo': tipo,
  'categoria': categoria,
  'precio': precio,
  'fechaAlta': ?fechaAlta,
  'coleccion': ?coleccion,
  'ofertas': ?ofertas,
};

Map<String, dynamic> _inv(int productoId) => {
  'producto': {'productoId': productoId},
  'cantidad': 1,
  'equipado': false,
};

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  GoogleFonts.config.allowRuntimeFetching = false;

  final identidadInicial = identidadEquipadaNotifier.value;

  late List<dynamic> catalogo;
  late List<dynamic> inventario;
  late int saldo;
  late List<int> comprados;

  setUp(() {
    SharedPreferences.setMockInitialValues({'pista_vista_tienda': true});
    aplicarPrendasEquipadas(const {});
    Equipamiento.reiniciarParaTest();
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
    catalogo = [
      _producto(1, 'PRENDA_RARA', 'Prenda rara', 'Cabeza'),
      _producto(2, 'FONDO_RARO', 'Fondo raro', 'cortina', precio: 100),
      _producto(3, 'OBJETO_RARO', 'Objeto raro', 'alfombra', precio: 200),
      _producto(4, 'TEMA_RARO', 'Tema raro', 'Tema', precio: 1000),
      _producto(5, 'AVATAR_RARO', 'Avatar raro', 'Avatar', precio: 50),
      _producto(
        6,
        'COMIDA_RARA',
        'Comida rara',
        'Consumible',
        tipo: 'CONSUMIBLE',
        precio: 20,
      ),
      _producto(
        7,
        'PAUSA_RARA',
        'Pausa rara',
        'Protección',
        tipo: 'CONSUMIBLE',
        precio: 40,
      ),
    ];
    inventario = [];
    saldo = 500;
    comprados = [];
    TiendaScreen.ahora = () => DateTime(2026, 12, 10, 23, 30);
    TiendaScreen.obtenerSaldo = (_) async => saldo;
    TiendaScreen.obtenerCatalogo = () async => catalogo;
    TiendaScreen.obtenerInventario = (_) async => inventario;
    TiendaScreen.comprar = (u, p) async {
      comprados.add(p);
      return const [];
    };
    Equipamiento.equiparEnBackend = (u, p) async => const [];
    Equipamiento.desequiparEnBackend = (u, p) async {};
  });

  tearDown(() {
    TiendaScreen.reiniciarParaTest();
    peticionHojaNoriNotifier.value = null;
    Equipamiento.reiniciarParaTest();
    reiniciarManifiestoParaTest();
    aplicarPrendasEquipadas(const {});
    aplicarIdentidadEquipada(identidadInicial.codigo);
  });

  Widget app(Widget home) => MaterialApp(
    locale: const Locale('es'),
    localizationsDelegates: NordayCoreLocalizations.localizationsDelegates,
    supportedLocales: NordayCoreLocalizations.supportedLocales,
    theme: AppTheme.deTema(temaEquipadoNotifier.value),
    home: home,
  );

  Future<void> montar(
    WidgetTester tester, {
    bool escaparate = true,
    VoidCallback? alIrANori,
    PestanaTienda? pestanaInicial,
    Size pantalla = const Size(400, 3000),
  }) async {
    tester.view.physicalSize = pantalla;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    await tester.pumpWidget(
      app(
        TiendaScreen(
          usuarioId: 7,
          escaparate: escaparate,
          alIrANori: alIrANori,
          pestanaInicial: pestanaInicial,
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
  }

  Future<void> irA(WidgetTester tester, String pestana) async {
    // Las pestañas se desplazan en horizontal: la última puede quedar fuera.
    await tester.ensureVisible(find.text(pestana));
    await tester.pump(const Duration(milliseconds: 100));
    await tester.tap(find.text(pestana));
    // La pestaña se desliza (PageView): hay que dejar acabar la animación.
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  group('la tienda de siempre (sin escaparate)', () {
    testWidgets('sale el saldo grande y «Catálogo»; no sale ningún fondo ni '
        'objeto', (tester) async {
      await montar(tester, escaparate: false);

      expect(find.text('Catálogo'), findsOneWidget);
      expect(find.text('Comida rara'), findsOneWidget);
      expect(find.text('Fondo raro'), findsNothing);
      expect(find.text('Objeto raro'), findsNothing);
      expect(find.text('Temporada y novedades'), findsNothing);
      expect(find.byType(TabBar), findsNothing);
    });
  });

  group('la pestaña inicial (T-070a)', () {
    testWidgets('con pestanaInicial identidades, se abre en Identidades', (
      tester,
    ) async {
      await montar(tester, pestanaInicial: PestanaTienda.identidades);

      final barra = tester.widget<TabBar>(find.byType(TabBar));
      expect(barra.controller!.index, 2);
      expect(find.text('Tema raro'), findsOneWidget);
    });

    testWidgets('sin pestanaInicial, se abre en Nori', (tester) async {
      await montar(tester);

      final barra = tester.widget<TabBar>(find.byType(TabBar));
      expect(barra.controller!.index, 0);
    });
  });

  group('«Probar» desde el escaparate (T-069a2)', () {
    testWidgets(
      'una prenda que no es tuya: pone la petición (vestir) y vuelve, '
      'sin comprar',
      (tester) async {
        var vueltas = 0;
        await montar(tester, alIrANori: () => vueltas++);

        await tester.tap(find.text('Probar'));
        await tester.pump(const Duration(milliseconds: 400));

        final p = peticionHojaNoriNotifier.value!;
        expect(p.hoja, HojaPedida.vestir);
        expect(p.sitio, 'Cabeza');
        expect(p.codigo, 'PRENDA_RARA');
        expect(p.productoId, 1);
        expect(p.precio, 300);
        expect(p.nombre, 'Prenda rara');
        expect(vueltas, 1);
        expect(comprados, isEmpty);
      },
    );

    testWidgets(
      'un objeto de cortina que no es tuyo: «Probar» pone la petición (decorar)',
      (tester) async {
        catalogo = [
          _producto(2, 'FONDO_RARO', 'Fondo raro', 'cortina', precio: 100),
        ];
        var vueltas = 0;
        await montar(tester, alIrANori: () => vueltas++);
        await irA(tester, 'Casa');

        await tester.tap(find.text('Probar'));
        await tester.pump(const Duration(milliseconds: 400));

        final p = peticionHojaNoriNotifier.value!;
        expect(p.hoja, HojaPedida.decorar);
        expect(p.sitio, 'cortina');
        expect(p.codigo, 'FONDO_RARO');
        expect(vueltas, 1);
        expect(comprados, isEmpty);
      },
    );

    testWidgets('un objeto que no es tuyo: «Probar» pone la petición (decorar '
        'en su sitio)', (tester) async {
      catalogo = [
        _producto(3, 'OBJETO_RARO', 'Objeto raro', 'alfombra', precio: 200),
      ];
      var vueltas = 0;
      await montar(tester, alIrANori: () => vueltas++);
      await irA(tester, 'Casa');

      await tester.tap(find.text('Probar'));
      await tester.pump(const Duration(milliseconds: 400));

      final p = peticionHojaNoriNotifier.value!;
      expect(p.hoja, HojaPedida.decorar);
      expect(p.sitio, 'alfombra');
      expect(p.codigo, 'OBJETO_RARO');
      expect(vueltas, 1);
    });

    testWidgets(
      'sin alIrANori, la prenda abre la hoja de hoy y no pone petición',
      (tester) async {
        await montar(tester);

        await tester.tap(find.text('Probar'));
        await tester.pump(const Duration(milliseconds: 400));

        expect(peticionHojaNoriNotifier.value, isNull);
        expect(find.text('Prenda rara'), findsWidgets);
      },
    );

    testWidgets('sin alIrANori, lo de casa no tiene «Probar»', (tester) async {
      catalogo = [
        _producto(2, 'FONDO_RARO', 'Fondo raro', 'cortina', precio: 100),
      ];
      await montar(tester);
      await irA(tester, 'Casa');

      expect(find.text('Probar'), findsNothing);
    });

    testWidgets('lo de casa que ya es tuyo no tiene «Probar»', (tester) async {
      catalogo = [
        _producto(2, 'FONDO_RARO', 'Fondo raro', 'cortina', precio: 100),
      ];
      inventario = [_inv(2)];
      await montar(tester, alIrANori: () {});
      await irA(tester, 'Casa');

      expect(find.text('Tuyo'), findsOneWidget);
      expect(find.text('Probar'), findsNothing);
    });
  });

  group('el escaparate', () {
    testWidgets('el saldo pequeño en la cabecera, y las cuatro pestañas', (
      tester,
    ) async {
      await montar(tester);

      expect(find.text('500'), findsOneWidget);
      final pastilla = tester.widget<PastillaSaldo>(find.byType(PastillaSaldo));
      expect(pastilla.saldo, 500);
      expect(pastilla.colores, isNull);
      expect(find.text('Catálogo'), findsNothing);
      expect(find.text('Nori'), findsOneWidget);
      expect(find.text('Casa'), findsOneWidget);
      expect(find.text('Identidades'), findsOneWidget);
      expect(find.text('Comida y pausas'), findsOneWidget);
    });

    testWidgets('cada producto en su pestaña: Nori, Casa, Identidades y '
        'Comida', (tester) async {
      await montar(tester);

      expect(find.text('Prenda rara'), findsOneWidget);

      await irA(tester, 'Casa');
      expect(find.text('Fondo raro'), findsOneWidget);
      expect(find.text('Objeto raro'), findsOneWidget);

      await irA(tester, 'Identidades');
      expect(find.text('Tema raro'), findsOneWidget);
      expect(find.text('Avatar raro'), findsOneWidget);

      await irA(tester, 'Comida y pausas');
      expect(find.text('Comida rara'), findsOneWidget);
      expect(find.text('Pausa rara'), findsOneWidget);
    });

    testWidgets('un objeto tuyo dice «Tuyo» y no tiene «Equipar»', (
      tester,
    ) async {
      inventario = [_inv(2)];
      await montar(tester);
      await irA(tester, 'Casa');

      expect(find.text('Tuyo'), findsOneWidget);
      expect(find.text('Equipar'), findsNothing);
    });

    testWidgets('una pestaña sin nada a la venta enseña su texto', (
      tester,
    ) async {
      catalogo = [];
      await montar(tester);
      await irA(tester, 'Casa');

      expect(
        find.text('Aquí no hay nada a la venta ahora mismo.'),
        findsOneWidget,
      );
    });

    testWidgets('la franja con una temporada: su «Hasta el» y el título', (
      tester,
    ) async {
      catalogo = [
        _producto(
          1,
          'PRENDA_RARA',
          'Prenda rara',
          'Cabeza',
          coleccion: 'COL_RARA',
          ofertas: [
            {'desde': '2026-12-01', 'hasta': '2026-12-20', 'precio': 0},
          ],
        ),
      ];
      await montar(tester);

      expect(find.text('Temporada y novedades'), findsOneWidget);
      expect(find.textContaining('Hasta el'), findsWidgets);
      expect(find.byKey(const ValueKey('franja_1')), findsOneWidget);
    });

    testWidgets('la franja con una novedad: «Nuevo»', (tester) async {
      catalogo = [
        _producto(
          2,
          'FONDO_RARO',
          'Fondo raro',
          'cortina',
          precio: 100,
          fechaAlta: '2026-12-01',
        ),
      ];
      await montar(tester);

      expect(find.text('Temporada y novedades'), findsOneWidget);
      expect(find.text('Nuevo'), findsOneWidget);
    });

    testWidgets('la franja pinta una pieza de la casa con su tarjeta', (
      tester,
    ) async {
      catalogo = [
        _producto(
          2,
          'FONDO_RARO',
          'Fondo raro',
          'cortina',
          precio: 100,
          fechaAlta: '2026-12-01',
        ),
      ];
      await montar(tester);
      final objeto = tester.widget<ObjetoCasa>(
        find.descendant(
          of: find.byKey(const ValueKey('franja_2')),
          matching: find.byType(ObjetoCasa),
        ),
      );
      expect(objeto.tarjeta, isTrue);
      expect(objeto.codigo, 'FONDO_RARO');
      expect(objeto.sitio, 'cortina');
    });

    testWidgets('la pestaña Casa pinta sus piezas con tarjeta; lo demás, no', (
      tester,
    ) async {
      await montar(tester);
      await irA(tester, 'Casa');
      final objetos = tester.widgetList<ObjetoCasa>(find.byType(ObjetoCasa));
      expect(objetos, isNotEmpty);
      expect(objetos.every((o) => o.tarjeta), isTrue);
      expect(objetos.map((o) => o.codigo), contains('OBJETO_RARO'));

      await irA(tester, 'Identidades');
      expect(find.byType(ObjetoCasa), findsNothing);
    });

    testWidgets('sin temporada ni novedades, no sale la franja', (
      tester,
    ) async {
      await montar(tester);

      expect(find.text('Temporada y novedades'), findsNothing);
      expect(find.byKey(const ValueKey('escaparate_franja')), findsNothing);
    });

    testWidgets('tocar una tarjeta de la franja cambia a su pestaña', (
      tester,
    ) async {
      catalogo = [
        _producto(
          2,
          'FONDO_RARO',
          'Fondo raro',
          'cortina',
          precio: 100,
          fechaAlta: '2026-12-01',
        ),
      ];
      await montar(tester);
      await tester.tap(find.byKey(const ValueKey('franja_2')));
      await tester.pump(const Duration(milliseconds: 400));

      final barra = tester.widget<TabBar>(find.byType(TabBar));
      expect(barra.controller!.index, 1);
    });

    testWidgets('en 360 × 640, sin excepciones', (tester) async {
      catalogo = [
        _producto(
          2,
          'FONDO_RARO',
          'Fondo raro',
          'cortina',
          precio: 100,
          fechaAlta: '2026-12-01',
        ),
      ];
      await montar(tester, pantalla: const Size(360, 640));
      await irA(tester, 'Casa');

      expect(tester.takeException(), isNull);
      expect(find.byType(TabBar), findsOneWidget);
    });
  });
}
