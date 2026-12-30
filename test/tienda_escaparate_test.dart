import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:norday_flutter_core/l10n/norday_core_localizations.dart';
import 'package:norday_flutter_core/models/escaparate_tienda.dart';
import 'package:norday_flutter_core/screens/tienda_screen.dart';
import 'package:norday_flutter_core/services/arte_prendas_service.dart';
import 'package:norday_flutter_core/services/manifiesto_compartido.dart';
import 'package:norday_flutter_core/theme/app_theme.dart';
import 'package:norday_flutter_core/theme/casa_nori.dart';
import 'package:norday_flutter_core/theme/equipamiento.dart';
import 'package:norday_flutter_core/theme/identidades_paleta.dart';
import 'package:norday_flutter_core/theme/prendas.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:norday_flutter_core/widgets/aviso_error.dart';
import 'package:norday_flutter_core/widgets/ayuda_campo.dart';
import 'package:norday_flutter_core/widgets/cuarto_en_pequeno.dart';
import 'package:norday_flutter_core/widgets/dibujo_comida.dart';
import 'package:norday_flutter_core/widgets/objeto/insignia_tienda.dart';
import 'package:norday_flutter_core/widgets/objeto/tarjeta_objeto.dart';
import 'package:norday_flutter_core/widgets/superficie_identidad.dart';
import 'package:norday_flutter_core/widgets/nori_vestida.dart';
import 'package:norday_flutter_core/widgets/skeleton.dart';
import 'package:norday_flutter_core/widgets/objeto/cabecera_coleccion.dart';
import 'package:norday_flutter_core/widgets/objeto/pastilla_saldo.dart';
import 'package:norday_flutter_core/widgets/objeto/pestanas_botones.dart';
import 'package:norday_flutter_core/widgets/objeto/pestanas_objeto.dart';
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

/// Una pieza de la casa de una colección de temporada, con oferta vigente el
/// 10-dic-2026: sale en la franja.
Map<String, dynamic> _piezaTemporada() => _producto(
  2,
  'FONDO_RARO',
  'Fondo raro',
  'cortina',
  precio: 100,
  coleccion: 'COL_RARA',
  ofertas: [
    {'desde': '2026-12-01', 'hasta': '2026-12-20', 'precio': 50},
  ],
);

Map<String, dynamic> _inv(int productoId) => {
  'producto': {'productoId': productoId},
  'cantidad': 1,
  'equipado': false,
};

/// Ver `app`: si el cielo de fondo va quieto (reducir movimiento) en el test.
bool cieloQuieto = true;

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
    cieloQuieto = true;
    TiendaScreen.reiniciarParaTest();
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
    // H38: el cielo de fondo anima en bucle y `pumpAndSettle` no terminaría;
    // con «reducir movimiento» queda quieto. Los tests que miran las
    // animaciones de la propia pantalla lo apagan con `cieloQuieto = false`.
    builder: (context, child) => cieloQuieto
        ? MediaQuery(
            data: MediaQuery.of(context).copyWith(disableAnimations: true),
            child: child!,
          )
        : child!,
    home: home,
  );

  Future<void> montar(
    WidgetTester tester, {
    bool escaparate = true,
    VoidCallback? alIrANori,
    PestanaTienda? pestanaInicial,
    String? casillaInicial,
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
          casillaInicial: casillaInicial,
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
  }

  String elegida(WidgetTester tester) =>
      tester.widget<PestanasBotones>(find.byType(PestanasBotones)).elegida;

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
      expect(find.text('Temporada'), findsNothing);
      expect(find.byType(TabBar), findsNothing);
    });
  });

  group('el esqueleto de la carga inicial (T-180b)', () {
    for (final escaparate in [true, false]) {
      testWidgets(
        'mientras carga (${escaparate ? 'escaparate' : 'tienda de siempre'}): '
        'esqueleto, sin spinner; al llegar, el contenido',
        (tester) async {
          final puerta = Completer<List<dynamic>>();
          TiendaScreen.obtenerCatalogo = () => puerta.future;
          await montar(tester, escaparate: escaparate);

          expect(find.byKey(const Key('esqueleto_tienda')), findsOneWidget);
          expect(find.byType(SkeletonPulso), findsOneWidget);
          expect(find.byType(CircularProgressIndicator), findsNothing);
          expect(find.text('Prenda rara'), findsNothing);

          puerta.complete(catalogo);
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 50));
          expect(find.byKey(const Key('esqueleto_tienda')), findsNothing);
          expect(find.byType(SkeletonPulso), findsNothing);
        },
      );
    }

    testWidgets('una compra, con su recarga en marcha, no enseña el '
        'esqueleto', (tester) async {
      final recarga = Completer<List<dynamic>>();
      TiendaScreen.comprar = (u, p) async {
        comprados.add(p);
        TiendaScreen.obtenerCatalogo = () => recarga.future;
        return const [];
      };
      await montar(tester);
      await tester.tap(find.byKey(const ValueKey('tarjeta_tienda_1')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      await tester.tap(find.byKey(const ValueKey('tienda_ficha_1_comprar')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));

      expect(comprados, [1]);
      expect(find.byKey(const Key('esqueleto_tienda')), findsNothing);
      expect(find.byType(SkeletonPulso), findsNothing);
      expect(find.text('Prenda rara'), findsWidgets);

      recarga.complete(catalogo);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.byKey(const Key('esqueleto_tienda')), findsNothing);
    });
  });

  group('el error de carga (T-180a)', () {
    testWidgets('sin red: estado de error, no «nada a la venta»; «Reintentar» '
        'enseña los productos', (tester) async {
      final bueno = TiendaScreen.obtenerCatalogo;
      TiendaScreen.obtenerCatalogo = () async => throw Exception('sin red');
      await montar(tester);

      expect(find.byKey(const ValueKey('estado_error')), findsOneWidget);
      expect(find.byType(SnackBar), findsNothing);
      expect(
        find.text('Aquí no hay nada a la venta ahora mismo.'),
        findsNothing,
      );
      expect(
        find.byWidgetPredicate(
          (w) =>
              w is Image &&
              w.image is AssetImage &&
              (w.image as AssetImage).assetName ==
                  'assets/tienda/tienda_vacia.png',
        ),
        findsNothing,
      );

      TiendaScreen.obtenerCatalogo = bueno;
      await tester.tap(find.byKey(const ValueKey('estado_error_reintentar')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      expect(find.byKey(const ValueKey('estado_error')), findsNothing);
      expect(find.text('Prenda rara'), findsOneWidget);
    });

    testWidgets('la tienda de siempre también enseña el estado de error', (
      tester,
    ) async {
      TiendaScreen.obtenerCatalogo = () async => throw Exception('sin red');
      await montar(tester, escaparate: false);

      expect(find.byKey(const ValueKey('estado_error')), findsOneWidget);
    });

    testWidgets('cargada bien, una compra cuya recarga falla deja los '
        'productos y avisa en la ficha, que sigue abierta', (tester) async {
      TiendaScreen.comprar = (u, p) async {
        comprados.add(p);
        TiendaScreen.obtenerCatalogo = () async => throw Exception('sin red');
        return const [];
      };
      await montar(tester);
      await tester.tap(find.byKey(const ValueKey('tarjeta_tienda_1')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      await tester.tap(find.byKey(const ValueKey('tienda_ficha_1_comprar')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));

      expect(comprados, [1]);
      expect(find.byKey(const ValueKey('estado_error')), findsNothing);
      expect(find.byType(AvisoError).hitTestable(), findsOneWidget);
      expect(find.byType(SnackBar), findsNothing);
      expect(find.text('Prenda rara'), findsWidgets);
    });

    testWidgets('una compra que falla se dice en la ficha y, al reintentar, se '
        'va (T-396)', (tester) async {
      Future<void> comprar() async {
        await tester.tap(find.byKey(const ValueKey('tienda_ficha_1_comprar')));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 400));
      }

      final bien = TiendaScreen.comprar;
      TiendaScreen.comprar = (u, p) async => throw Exception('sin red');
      await montar(tester);
      await tester.tap(find.byKey(const ValueKey('tarjeta_tienda_1')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      await comprar();
      // A la vista de verdad: no detrás de la ficha.
      expect(find.byType(AvisoError).hitTestable(), findsOneWidget);
      expect(find.byType(SnackBar), findsNothing);

      TiendaScreen.comprar = bien;
      await comprar();
      expect(comprados, [1]);
      expect(find.byType(AvisoError), findsNothing);
    });
  });

  group('la pestaña inicial (T-070a)', () {
    testWidgets('con pestanaInicial identidades, se abre en Identidades', (
      tester,
    ) async {
      await montar(tester, pestanaInicial: PestanaTienda.identidades);

      expect(elegida(tester), 'identidades');
      expect(find.text('Tema raro'), findsOneWidget);
    });

    testWidgets('sin pestanaInicial, se abre en Nori', (tester) async {
      await montar(tester);

      expect(elegida(tester), 'nori');
    });
  });

  group('las pestañas del escaparate (T-146)', () {
    testWidgets('no son un TabBar de Material, son PestanasBotones', (
      tester,
    ) async {
      await montar(tester);
      expect(find.byType(TabBar), findsNothing);
      expect(find.byType(PestanasBotones), findsOneWidget);
      expect(find.byType(PestanasObjeto), findsNothing);
    });

    testWidgets('tocar una pestaña cambia el TabBarView', (tester) async {
      await montar(tester);
      await tester.tap(
        find.byKey(const ValueKey('tienda_pestana_identidades')),
      );
      for (var i = 0; i < 10; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      expect(elegida(tester), 'identidades');
      expect(find.text('Tema raro'), findsOneWidget);
    });

    testWidgets('deslizar el contenido cambia la pestaña elegida', (
      tester,
    ) async {
      await montar(tester);
      await tester.drag(find.byType(TabBarView), const Offset(-380, 0));
      for (var i = 0; i < 10; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      expect(elegida(tester), 'casa');
    });
  });

  group('la ficha (D-98)', () {
    Future<void> abrirFicha(WidgetTester tester, int productoId) async {
      await tester.tap(find.byKey(ValueKey('tarjeta_tienda_$productoId')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
    }

    Finder ficha(int productoId) =>
        find.byKey(ValueKey('tienda_ficha_$productoId'));

    testWidgets('la tarjeta no compra: abre la ficha, con el botón de precio '
        'y sin «Probar»', (tester) async {
      await montar(tester, alIrANori: () {});
      expect(find.text('Probar'), findsNothing);

      await abrirFicha(tester, 1);

      expect(comprados, isEmpty);
      expect(ficha(1), findsOneWidget);
      expect(
        find.byKey(const ValueKey('tienda_ficha_1_comprar')),
        findsOneWidget,
      );
      expect(find.byKey(const ValueKey('tienda_ficha_1_seguir')), findsNothing);
      expect(find.text('Probar'), findsNothing);
    });

    testWidgets('la ficha de una prenda enseña a Nori llevándola', (
      tester,
    ) async {
      await montar(tester);
      await abrirFicha(tester, 1);

      expect(
        find.descendant(of: ficha(1), matching: find.byType(NoriVestida)),
        findsOneWidget,
      );
    });

    testWidgets('comprar desde la ficha: sigue abierta, pasa a «Tuyo» con el '
        'saldo nuevo, y «Seguir mirando» la cierra', (tester) async {
      TiendaScreen.comprar = (u, p) async {
        comprados.add(p);
        saldo -= 300;
        inventario = [_inv(p)];
        return const [];
      };
      await montar(tester);
      await abrirFicha(tester, 1);

      await tester.tap(find.byKey(const ValueKey('tienda_ficha_1_comprar')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));

      expect(comprados, [1]);
      expect(
        find.descendant(of: ficha(1), matching: find.text('Tuyo')),
        findsOneWidget,
      );
      final pastilla = tester.widget<PastillaSaldo>(
        find.descendant(of: ficha(1), matching: find.byType(PastillaSaldo)),
      );
      expect(pastilla.saldo, 200);
      expect(
        find.byKey(const ValueKey('tienda_ficha_1_comprar')),
        findsNothing,
      );

      await tester.tap(find.byKey(const ValueKey('tienda_ficha_1_seguir')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(ficha(1), findsNothing);
    });

    testWidgets('lo consumible se vuelve a comprar: «×N» y el botón de '
        'precio en la ficha', (tester) async {
      inventario = [
        {
          'producto': {'productoId': 6},
          'cantidad': 2,
          'equipado': false,
        },
      ];
      await montar(tester, pestanaInicial: PestanaTienda.comida);
      expect(find.text('×2'), findsOneWidget);
      expect(find.text('Tienes 2'), findsNothing);
      final semantica = tester.ensureSemantics();
      expect(
        tester
            .getSemantics(find.byKey(const ValueKey('tarjeta_tienda_6')))
            .label,
        contains('Tienes 2'),
      );
      semantica.dispose();

      await abrirFicha(tester, 6);

      expect(
        find.byKey(const ValueKey('tienda_ficha_6_comprar')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: ficha(6), matching: find.text('×2')),
        findsOneWidget,
      );
    });

    testWidgets('la ficha de una pieza de la casa enseña tu cuarto con ella a '
        'prueba; puesta, sin el filo de prueba', (tester) async {
      catalogo = [
        _producto(3, 'OBJETO_RARO', 'Objeto raro', 'alfombra', precio: 200),
      ];
      aplicarCasaEquipada(const {'cama': 'OBJETO_CAMA'});
      addTearDown(() => aplicarCasaEquipada(const {}));
      await montar(tester);
      await irA(tester, 'Casa');
      await abrirFicha(tester, 3);

      var cuarto = tester.widget<CuartoEnPequeno>(
        find.descendant(of: ficha(3), matching: find.byType(CuartoEnPequeno)),
      );
      expect(cuarto.casa, {'cama': 'OBJETO_CAMA', 'alfombra': 'OBJETO_RARO'});
      expect(cuarto.casillaProbando, 'alfombra');

      Navigator.of(tester.element(ficha(3))).pop();
      await tester.pump(const Duration(milliseconds: 400));

      aplicarCasaEquipada(const {'alfombra': 'OBJETO_RARO'});
      await abrirFicha(tester, 3);
      cuarto = tester.widget<CuartoEnPequeno>(
        find.descendant(of: ficha(3), matching: find.byType(CuartoEnPequeno)),
      );
      expect(cuarto.casillaProbando, isNull);
    });

    testWidgets('tras comprar una prenda, «Ponérmelo ahora» la pone, cierra '
        'la ficha y vuelve al cuarto', (tester) async {
      final puestos = <int>[];
      TiendaScreen.comprar = (u, p) async {
        comprados.add(p);
        inventario = [_inv(p)];
        return const [];
      };
      Equipamiento.equiparEnBackend = (u, p) async {
        puestos.add(p);
        inventario = [
          {
            'producto': {'productoId': p},
            'cantidad': 1,
            'equipado': true,
          },
        ];
        return const [];
      };
      var vueltas = 0;
      await montar(tester, alIrANori: () => vueltas++);
      await abrirFicha(tester, 1);
      await tester.tap(find.byKey(const ValueKey('tienda_ficha_1_comprar')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));

      expect(
        find.byKey(const ValueKey('tienda_ficha_1_seguir')),
        findsOneWidget,
      );
      await tester.tap(find.byKey(const ValueKey('tienda_ficha_1_ponermelo')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));

      expect(puestos, [1]);
      expect(prendasEquipadasNotifier.value, {'Cabeza': 'PRENDA_RARA'});
      expect(ficha(1), findsNothing);
      expect(vueltas, 1);
    });

    testWidgets('una pieza de la casa tuya sin poner: «Ponérmelo ahora» la '
        'pone en su casilla y vuelve al cuarto', (tester) async {
      catalogo = [
        _producto(3, 'OBJETO_RARO', 'Objeto raro', 'alfombra', precio: 200),
      ];
      inventario = [_inv(3)];
      final puestos = <int>[];
      Equipamiento.equiparEnBackend = (u, p) async {
        puestos.add(p);
        return const [];
      };
      addTearDown(() => aplicarCasaEquipada(const {}));
      var vueltas = 0;
      await montar(tester, alIrANori: () => vueltas++);
      await irA(tester, 'Casa');
      await abrirFicha(tester, 3);

      await tester.tap(find.byKey(const ValueKey('tienda_ficha_3_ponermelo')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));

      expect(puestos, [3]);
      expect(casaEquipadaNotifier.value['alfombra'], 'OBJETO_RARO');
      expect(ficha(3), findsNothing);
      expect(vueltas, 1);
    });

    testWidgets('lo puesto no tiene «Ponérmelo ahora»; si falla al poner, la '
        'ficha sigue y no vuelve al cuarto', (tester) async {
      inventario = [
        {
          'producto': {'productoId': 1},
          'cantidad': 1,
          'equipado': true,
        },
        _inv(4),
      ];
      Equipamiento.equiparEnBackend = (u, p) async =>
          throw Exception('sin red');
      var vueltas = 0;
      await montar(tester, alIrANori: () => vueltas++);
      await abrirFicha(tester, 1);
      expect(
        find.byKey(const ValueKey('tienda_ficha_1_ponermelo')),
        findsNothing,
      );
      Navigator.of(tester.element(ficha(1))).pop();
      await tester.pump(const Duration(milliseconds: 400));

      await irA(tester, 'Identidades');
      await abrirFicha(tester, 4);
      await tester.tap(find.byKey(const ValueKey('tienda_ficha_4_ponermelo')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));

      expect(ficha(4), findsOneWidget);
      expect(vueltas, 0);
    });

    testWidgets('lo de casa que ya es tuyo: «Tuyo», sin botón de compra', (
      tester,
    ) async {
      catalogo = [
        _producto(2, 'FONDO_RARO', 'Fondo raro', 'cortina', precio: 100),
      ];
      inventario = [_inv(2)];
      await montar(tester, alIrANori: () {});
      await irA(tester, 'Casa');
      expect(find.text('Tuyo'), findsOneWidget);

      await abrirFicha(tester, 2);

      expect(
        find.byKey(const ValueKey('tienda_ficha_2_comprar')),
        findsNothing,
      );
      expect(
        find.byKey(const ValueKey('tienda_ficha_2_seguir')),
        findsOneWidget,
      );
    });
  });

  group('la pestaña Casa por colección (D-98)', () {
    setUp(() {
      catalogo = [
        _producto(
          10,
          'CAMA_B',
          'Cama básica',
          'cama',
          precio: 0,
          coleccion: 'CASA',
        ),
        _producto(
          11,
          'ALF_B',
          'Alfombra básica',
          'alfombra',
          precio: 0,
          coleccion: 'CASA',
        ),
        _producto(
          20,
          'CAMA_BR',
          'Cama brote',
          'cama',
          precio: 600,
          coleccion: 'BROTE',
        ),
        _producto(
          21,
          'ALF_BR',
          'Alfombra brote',
          'alfombra',
          precio: 300,
          coleccion: 'BROTE',
        ),
        _producto(
          22,
          'SILLON_BR',
          'Sillón brote',
          'sillon',
          precio: 700,
          coleccion: 'BROTE',
        ),
      ];
      inventario = [_inv(10), _inv(11), _inv(21)];
    });

    testWidgets('Brote con «N de M tuyas» y la Básica con «tuya entera», las '
        'dos plegadas de entrada y al final la Básica', (tester) async {
      await montar(tester);
      await irA(tester, 'Casa');

      expect(find.text('Brote'), findsOneWidget);
      expect(find.text('1 de 3 tuyas'), findsOneWidget);
      expect(find.text('Básica'), findsOneWidget);
      expect(find.text('Tuya entera'), findsOneWidget);
      expect(find.textContaining('Ver las'), findsNothing);
      expect(
        tester.getTopLeft(find.text('Básica')).dy,
        greaterThan(tester.getTopLeft(find.text('Brote')).dy),
      );
      expect(find.text('Cama brote'), findsNothing);
      expect(find.text('Cama básica'), findsNothing);

      await tester.tap(find.byKey(const ValueKey('tienda_coleccion_CASA')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));

      expect(find.text('Cama básica'), findsOneWidget);
      expect(find.text('Alfombra básica'), findsOneWidget);
      expect(find.text('Tuya entera'), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('tienda_coleccion_BROTE')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));

      expect(find.text('Cama brote'), findsOneWidget);
      expect(find.text('1 de 3 tuyas'), findsOneWidget);
    });

    testWidgets('las cabeceras de Brote y Básica: su imagen, sin semántica, '
        'con los colores fijos', (tester) async {
      await montar(tester);
      await irA(tester, 'Casa');

      for (final fichero in ['coleccion_brote.png', 'coleccion_basica.png']) {
        final imagen = tester.widget<Image>(
          find.byWidgetPredicate(
            (w) =>
                w is Image &&
                w.image is AssetImage &&
                (w.image as AssetImage).assetName == 'assets/tienda/$fichero' &&
                (w.image as AssetImage).package == 'norday_flutter_core',
          ),
        );
        expect(imagen.excludeFromSemantics, isTrue);
      }
      expect(
        tester.widget<Text>(find.text('Brote')).style?.color,
        CabeceraColeccion.colorNombre,
      );
      expect(
        tester.widget<Text>(find.text('1 de 3 tuyas')).style?.color,
        CabeceraColeccion.colorLinea,
      );
      expect(
        tester.widget<Text>(find.text('Brote')).style?.fontWeight,
        FontWeight.bold,
      );
    });

    testWidgets('el filtro, solo con las casillas que tienen algo, deja una '
        'casilla y no cambia la cuenta de la colección', (tester) async {
      // Brote, abierta a mano (H42: de entrada todo plegado; el filtro no abre
      // nada).
      await montar(tester);
      await irA(tester, 'Casa');
      await tester.tap(find.byKey(const ValueKey('tienda_coleccion_BROTE')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));

      expect(find.byKey(const ValueKey('tienda_filtro_todas')), findsOneWidget);
      expect(find.byKey(const ValueKey('tienda_filtro_cama')), findsOneWidget);
      expect(
        find.byKey(const ValueKey('tienda_filtro_alfombra')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('tienda_filtro_sillon')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('tienda_filtro_lampara_techo')),
        findsNothing,
      );

      await tester.tap(find.byKey(const ValueKey('tienda_filtro_cama')));
      await tester.pump();

      expect(find.text('Cama brote'), findsOneWidget);
      expect(find.text('Alfombra brote'), findsNothing);
      expect(find.text('Sillón brote'), findsNothing);
      expect(find.text('1 de 3 tuyas'), findsOneWidget);
      // La Básica sigue plegada, con su cuenta de siempre.
      expect(find.text('Tuya entera'), findsOneWidget);
      expect(find.text('Cama básica'), findsNothing);
    });

    testWidgets('con casillaInicial (T-155), se abre filtrada en esa casilla, '
        'con sus colecciones abiertas y sin guardarlo', (tester) async {
      await montar(
        tester,
        pestanaInicial: PestanaTienda.casa,
        casillaInicial: 'cama',
      );

      final ficha = tester.widget<ChoiceChip>(
        find.byKey(const ValueKey('tienda_filtro_cama')),
      );
      expect(ficha.selected, isTrue);
      expect(find.text('Cama brote'), findsOneWidget);
      expect(find.text('Cama básica'), findsOneWidget);
      expect(find.text('Alfombra brote'), findsNothing);
      expect(find.text('Sillón brote'), findsNothing);
      final prefs = await SharedPreferences.getInstance();
      expect(
        prefs.getKeys().where((k) => k.startsWith('tienda_abierta_')),
        isEmpty,
      );
      // La franja, plegada también aquí.
      expect(find.byKey(const ValueKey('escaparate_franja')), findsNothing);

      // Tocar su cabecera la pliega, aunque la casilla siga elegida.
      await tester.tap(find.byKey(const ValueKey('tienda_coleccion_BROTE')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text('Cama brote'), findsNothing);
    });

    testWidgets('con una casillaInicial sin nada, «Todas»', (tester) async {
      await montar(
        tester,
        pestanaInicial: PestanaTienda.casa,
        casillaInicial: 'lampara_techo',
      );

      final todas = tester.widget<ChoiceChip>(
        find.byKey(const ValueKey('tienda_filtro_todas')),
      );
      expect(todas.selected, isTrue);
      // Como siempre: las dos plegadas de entrada.
      expect(find.text('Cama brote'), findsNothing);
      expect(find.text('Alfombra brote'), findsNothing);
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

      await irA(tester, 'Comida y pausas');
      expect(find.text('Comida rara'), findsOneWidget);
      expect(find.text('Pausa rara'), findsOneWidget);
    });

    testWidgets('H-27: sin ninguna pausa en el catálogo, la pestaña se llama '
        '«Comida»', (tester) async {
      catalogo = [
        for (final p in catalogo)
          if (p is Map && p['categoria'] != 'Protección') p,
      ];
      await montar(tester);

      expect(find.text('Comida'), findsOneWidget);
      expect(find.text('Comida y pausas'), findsNothing);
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

    /// H42: la franja sale plegada; se abre tocando su cabecera (la de imagen
    /// hasta el 7-ene, el título de texto después).
    Future<void> abrirFranja(WidgetTester tester) async {
      final cabecera = find.byKey(
        const ValueKey('escaparate_cabecera_temporada'),
      );
      final titulo = find.byKey(const ValueKey('escaparate_titulo_franja'));
      await tester.tap(cabecera.evaluate().isNotEmpty ? cabecera : titulo);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
    }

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
      await abrirFranja(tester);

      // Hasta el 7-ene, la cabecera de imagen lleva el título.
      expect(
        find.descendant(
          of: find.byKey(const ValueKey('escaparate_cabecera_temporada')),
          matching: find.text('Temporada'),
        ),
        findsOneWidget,
      );
      expect(find.text('Temporada y novedades'), findsNothing);
      expect(find.textContaining('Hasta el'), findsWidgets);
      expect(find.byKey(const ValueKey('franja_1')), findsOneWidget);
    });

    Finder cabeceraTemporada() =>
        find.byKey(const ValueKey('escaparate_cabecera_temporada'));

    List<Map<String, dynamic>> catalogoTemporada() => [
      _producto(
        1,
        'PRENDA_RARA',
        'Prenda rara',
        'Cabeza',
        coleccion: 'COL_RARA',
        ofertas: [
          {'desde': '2026-12-01', 'hasta': '2027-01-20', 'precio': 0},
        ],
      ),
    ];

    testWidgets('la cabecera de temporada, encima de la franja, con su imagen '
        'y el texto', (tester) async {
      catalogo = catalogoTemporada();
      await montar(tester);
      await abrirFranja(tester);

      expect(cabeceraTemporada(), findsOneWidget);
      expect(
        find.byWidgetPredicate(
          (w) =>
              w is Image &&
              w.image is AssetImage &&
              (w.image as AssetImage).assetName ==
                  'assets/tienda/coleccion_temporada.png' &&
              (w.image as AssetImage).package == 'norday_flutter_core' &&
              w.excludeFromSemantics,
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: cabeceraTemporada(),
          matching: find.text('Temporada'),
        ),
        findsOneWidget,
      );
      expect(find.textContaining('Hasta el'), findsOneWidget);
      expect(
        tester.getTopLeft(cabeceraTemporada()).dy,
        lessThan(
          tester.getTopLeft(find.byKey(const ValueKey('escaparate_franja'))).dy,
        ),
      );
    });

    testWidgets('la cabecera de temporada sale el 7-ene-2027 y no el 8-ene', (
      tester,
    ) async {
      catalogo = catalogoTemporada();
      TiendaScreen.ahora = () => DateTime(2027, 1, 7, 23, 59);
      await montar(tester);
      expect(cabeceraTemporada(), findsOneWidget);

      TiendaScreen.ahora = () => DateTime(2027, 1, 8, 0, 1);
      await montar(tester);
      await tester.pumpAndSettle();
      expect(cabeceraTemporada(), findsNothing);
      await abrirFranja(tester);
      // La franja sigue como siempre, con su título.
      expect(
        find.descendant(
          of: find.byKey(const ValueKey('escaparate_titulo_franja')),
          matching: find.text('Temporada'),
        ),
        findsOneWidget,
      );
      expect(find.byKey(const ValueKey('escaparate_franja')), findsOneWidget);
    });

    testWidgets('solo con novedades, no sale la franja', (tester) async {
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

      expect(cabeceraTemporada(), findsNothing);
      expect(find.byKey(const ValueKey('escaparate_franja')), findsNothing);
    });

    testWidgets('la pestaña vacía enseña el dibujo y el texto', (tester) async {
      catalogo = [];
      await montar(tester);
      await irA(tester, 'Casa');

      final imagen = tester.widget<Image>(
        find.byWidgetPredicate(
          (w) =>
              w is Image &&
              w.image is AssetImage &&
              (w.image as AssetImage).assetName ==
                  'assets/tienda/tienda_vacia.png',
        ),
      );
      expect(imagen.height, 160);
      expect(imagen.excludeFromSemantics, isTrue);
      expect(
        find.text('Aquí no hay nada a la venta ahora mismo.'),
        findsOneWidget,
      );
    });

    testWidgets('la franja: lo de temporada lleva «Temporada», sin «Nuevo»', (
      tester,
    ) async {
      catalogo = [
        _producto(
          1,
          'PRENDA_RARA',
          'Prenda rara',
          'Cabeza',
          coleccion: 'COL_RARA',
          fechaAlta: '2026-12-05',
          ofertas: [
            {'desde': '2026-12-01', 'hasta': '2026-12-20', 'precio': 0},
          ],
        ),
      ];
      await montar(tester);
      await abrirFranja(tester);

      expect(
        find.descendant(
          of: find.byKey(const ValueKey('franja_1')),
          matching: find.text('Temporada'),
        ),
        findsOneWidget,
      );
      expect(find.text('Nuevo'), findsNothing);
    });

    testWidgets('una novedad no sale en la franja (H5)', (tester) async {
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
      await abrirFranja(tester);

      expect(find.byKey(const ValueKey('franja_1')), findsOneWidget);
      expect(find.byKey(const ValueKey('franja_2')), findsNothing);
      expect(find.text('Nuevo'), findsNothing);
    });

    testWidgets('la franja pinta una pieza de la casa con su tarjeta', (
      tester,
    ) async {
      catalogo = [_piezaTemporada()];
      await montar(tester);
      await abrirFranja(tester);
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

      expect(find.text('Temporada'), findsNothing);
      expect(find.byKey(const ValueKey('escaparate_franja')), findsNothing);
    });

    testWidgets('tocar una tarjeta de la franja cambia a su pestaña', (
      tester,
    ) async {
      catalogo = [_piezaTemporada()];
      await montar(tester);
      await abrirFranja(tester);
      await tester.tap(find.byKey(const ValueKey('franja_2')));
      await tester.pump(const Duration(milliseconds: 400));

      expect(elegida(tester), 'casa');
    });

    testWidgets('en 360 × 640, sin excepciones', (tester) async {
      catalogo = [_piezaTemporada()];
      await montar(tester, pantalla: const Size(360, 640));
      await irA(tester, 'Casa');

      expect(tester.takeException(), isNull);
      expect(find.byType(PestanasBotones), findsOneWidget);
    });

    // T-183a: una sola tarjeta de producto en toda la pantalla.
    List<Map<String, dynamic>> catalogoConTurron() => [
      _piezaTemporada(),
      _producto(
        3,
        'COMIDA_TURRON',
        'Turrón',
        'Consumible',
        tipo: 'CONSUMIBLE',
        precio: 400,
        coleccion: 'COL_RARA',
        ofertas: [
          {'desde': '2026-12-01', 'hasta': '2026-12-30', 'precio': 400},
        ],
      ),
    ];

    testWidgets(
      'la franja usa TarjetaObjeto con insignia, sin caja alrededor',
      (tester) async {
        catalogo = catalogoConTurron();
        await montar(tester);
        await abrirFranja(tester);

        for (final id in [2, 3]) {
          final tarjeta = tester.widget<TarjetaObjeto>(
            find.byKey(ValueKey('franja_$id')),
          );
          expect(tarjeta.insignia, TipoInsigniaTienda.temporada);
          expect(tarjeta.conFondo, isTrue);
        }
        expect(
          find.ancestor(
            of: find.byKey(const ValueKey('escaparate_franja')),
            matching: find.byType(SuperficieIdentidad),
          ),
          findsNothing,
        );
      },
    );

    testWidgets(
      'el turrón de la franja va con DibujoComida, no con la manzana',
      (tester) async {
        catalogo = catalogoConTurron();
        await montar(tester);
        await abrirFranja(tester);

        final franja = find.byKey(const ValueKey('franja_3'));
        expect(
          find.descendant(of: franja, matching: find.byType(DibujoComida)),
          findsOneWidget,
        );
        expect(
          find.descendant(
            of: franja,
            matching: find.byWidgetPredicate(
              (w) => w is Icon && w.icon == LucideIcons.apple,
            ),
          ),
          findsNothing,
        );
      },
    );

    testWidgets('sin hueco muerto entre las tarjetas de la franja y las '
        'pestañas', (tester) async {
      catalogo = catalogoConTurron();
      await montar(tester);
      await abrirFranja(tester);

      final abajo = [2, 3]
          .map(
            (id) => tester.getBottomLeft(find.byKey(ValueKey('franja_$id'))).dy,
          )
          .reduce(max);
      final pestanas = tester.getTopLeft(find.byType(PestanasBotones)).dy;
      expect(pestanas - abajo, lessThanOrEqualTo(AppSpacing.md));
    });

    testWidgets('la celda de la rejilla mide 128 de alto con letra normal', (
      tester,
    ) async {
      catalogo = catalogoConTurron();
      await montar(tester);
      await irA(tester, 'Casa');
      final celda = find.byWidgetPredicate(
        (w) =>
            w is TarjetaObjeto &&
            w.key is ValueKey<String> &&
            (w.key! as ValueKey<String>).value.startsWith('tienda_objeto_'),
      );
      expect(celda, findsWidgets);
      expect(tester.getSize(celda.first).height, 128);
    });

    for (final escala in [1.0, 1.5]) {
      testWidgets('en 360 × 640 con letra ×$escala, sin excepciones', (
        tester,
      ) async {
        tester.platformDispatcher.textScaleFactorTestValue = escala;
        addTearDown(tester.platformDispatcher.clearAllTestValues);
        catalogo = catalogoConTurron();
        await montar(tester, pantalla: const Size(360, 640));
        await tester.pumpAndSettle();
        await irA(tester, 'Casa');
        expect(tester.takeException(), isNull);
      });
    }
  });

  group('plegar (T-156)', () {
    final brote = find.byKey(const ValueKey('tienda_coleccion_BROTE'));
    final basica = find.byKey(const ValueKey('tienda_coleccion_CASA'));
    final navidad = find.byKey(const ValueKey('tienda_coleccion_NAVIDAD_2026'));
    final cabeceraTemporada = find.byKey(
      const ValueKey('escaparate_cabecera_temporada'),
    );
    final tituloFranja = find.byKey(const ValueKey('escaparate_titulo_franja'));
    final tarjetaFranja = find.byKey(const ValueKey('franja_30'));

    setUp(() {
      catalogo = [
        _producto(
          10,
          'CAMA_B',
          'Cama básica',
          'cama',
          precio: 0,
          coleccion: 'CASA',
        ),
        _producto(
          20,
          'CAMA_BR',
          'Cama brote',
          'cama',
          precio: 600,
          coleccion: 'BROTE',
        ),
        _producto(
          21,
          'ALF_BR',
          'Alfombra brote',
          'alfombra',
          precio: 300,
          coleccion: 'BROTE',
        ),
        _producto(
          30,
          'PIEZA_NAV',
          'Pieza navidad',
          'alfombra',
          precio: 100,
          coleccion: 'NAVIDAD_2026',
          ofertas: [
            {'desde': '2026-12-01', 'hasta': '2026-12-20', 'precio': 50},
          ],
        ),
      ];
      inventario = [_inv(10), _inv(21)];
    });

    Future<void> tocar(WidgetTester tester, Finder f) async {
      await tester.tap(f);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
    }

    Future<bool?> guardado(String clave) async =>
        (await SharedPreferences.getInstance()).getBool(clave);

    testWidgets('H42, de entrada todo plegado: la franja, Brote, Básica y la '
        'colección de temporada', (tester) async {
      await montar(tester);
      expect(cabeceraTemporada, findsOneWidget);
      expect(tarjetaFranja, findsNothing);
      expect(find.byKey(const ValueKey('escaparate_franja')), findsNothing);

      await irA(tester, 'Casa');
      expect(brote, findsOneWidget);
      expect(basica, findsOneWidget);
      expect(navidad, findsOneWidget);
      expect(find.text('Cama brote'), findsNothing);
      expect(find.text('Cama básica'), findsNothing);
      // Ni en la franja ni en la rejilla de su colección.
      expect(find.text('Pieza navidad'), findsNothing);
    });

    testWidgets('tocar Brote la abre; otra vez, la pliega; y no escribe nada', (
      tester,
    ) async {
      await montar(tester);
      await irA(tester, 'Casa');

      await tocar(tester, brote);
      expect(find.text('Cama brote'), findsOneWidget);
      expect(await guardado('tienda_abierta_coleccion_BROTE'), isNull);

      await tocar(tester, brote);
      expect(find.text('Cama brote'), findsNothing);
      expect(await guardado('tienda_abierta_coleccion_BROTE'), isNull);
      final prefs = await SharedPreferences.getInstance();
      expect(
        prefs.getKeys().where((k) => k.startsWith('tienda_abierta_')),
        isEmpty,
      );
    });

    testWidgets('dentro de la visita se queda como se puso al cambiar de '
        'pestaña y volver', (tester) async {
      await montar(tester);
      await irA(tester, 'Casa');
      await tocar(tester, brote);
      expect(find.text('Cama brote'), findsOneWidget);

      await irA(tester, 'Identidades');
      await irA(tester, 'Casa');
      expect(find.text('Cama brote'), findsOneWidget);
      expect(find.text('Cama básica'), findsNothing);
    });

    testWidgets('tocar la cabecera de la franja la abre y no escribe nada; '
        'otra vez, la pliega', (tester) async {
      await montar(tester);
      expect(tarjetaFranja, findsNothing);

      await tocar(tester, cabeceraTemporada);
      expect(cabeceraTemporada, findsOneWidget);
      expect(tarjetaFranja, findsOneWidget);
      expect(await guardado('tienda_abierta_franja'), isNull);

      await tocar(tester, cabeceraTemporada);
      expect(tarjetaFranja, findsNothing);
      expect(find.byKey(const ValueKey('escaparate_franja')), findsNothing);
      expect(await guardado('tienda_abierta_franja'), isNull);
    });

    testWidgets('desde el 8-ene la franja se pliega con su título de texto', (
      tester,
    ) async {
      TiendaScreen.ahora = () => DateTime(2027, 1, 8, 12);
      catalogo = [
        _producto(
          30,
          'PIEZA_NAV',
          'Pieza navidad',
          'alfombra',
          precio: 100,
          coleccion: 'NAVIDAD_2026',
          ofertas: [
            {'desde': '2026-12-01', 'hasta': '2027-01-20', 'precio': 50},
          ],
        ),
      ];
      await montar(tester);
      expect(cabeceraTemporada, findsNothing);
      expect(tituloFranja, findsOneWidget);
      expect(tarjetaFranja, findsNothing);

      await tocar(tester, tituloFranja);
      expect(tituloFranja, findsOneWidget);
      expect(tarjetaFranja, findsOneWidget);
      expect(await guardado('tienda_abierta_franja'), isNull);

      await tocar(tester, tituloFranja);
      expect(tarjetaFranja, findsNothing);
    });

    testWidgets('ya no se recuerda: con lo viejo guardado, sale todo plegado', (
      tester,
    ) async {
      SharedPreferences.setMockInitialValues({
        'pista_vista_tienda': true,
        'tienda_abierta_coleccion_BROTE': true,
        'tienda_abierta_coleccion_CASA': true,
        'tienda_abierta_franja': true,
      });
      await montar(tester);
      expect(tarjetaFranja, findsNothing);
      expect(cabeceraTemporada, findsOneWidget);

      await irA(tester, 'Casa');
      expect(find.text('Cama brote'), findsNothing);
      expect(find.text('Cama básica'), findsNothing);
      expect(find.text('Pieza navidad'), findsNothing);
    });

    testWidgets('la cabecera es un botón con estado y su pista, que cambian al '
        'tocar', (tester) async {
      final semantica = tester.ensureSemantics();
      await montar(tester);
      await irA(tester, 'Casa');

      expect(
        tester.getSemantics(brote),
        isSemantics(
          isButton: true,
          hasExpandedState: true,
          isExpanded: false,
          onTapHint: 'desplegar',
        ),
      );
      await tocar(tester, brote);
      expect(
        tester.getSemantics(brote),
        isSemantics(
          isButton: true,
          hasExpandedState: true,
          isExpanded: true,
          onTapHint: 'plegar',
        ),
      );
      semantica.dispose();
    });

    testWidgets('una colección sin imagen se pliega con un título de 48 dp', (
      tester,
    ) async {
      await montar(tester);
      await irA(tester, 'Casa');

      expect(navidad, findsOneWidget);
      expect(tester.getSize(navidad).height, greaterThanOrEqualTo(48));
      expect(find.text('Pieza navidad'), findsNothing);
      await tocar(tester, navidad);
      expect(find.text('Pieza navidad'), findsOneWidget);
      expect(await guardado('tienda_abierta_coleccion_NAVIDAD_2026'), isNull);
    });

    testWidgets('con «reducir movimiento» no se anima; sin él, sí', (
      tester,
    ) async {
      Iterable<AnimatedSize> tamanos() => tester.widgetList<AnimatedSize>(
        find.descendant(
          of: find.byType(TiendaScreen),
          matching: find.byType(AnimatedSize),
        ),
      );

      cieloQuieto = false;
      await montar(tester);
      await tocar(tester, cabeceraTemporada);
      await irA(tester, 'Casa');
      expect(tamanos(), isNotEmpty);
      expect(tamanos().every((a) => a.duration > Duration.zero), isTrue);

      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(tester.platformDispatcher.clearAllTestValues);
      await tester.pump();
      // Sin animar no hay `AnimatedSize` (con duración cero salta una
      // aserción en su layout): se pliega de golpe.
      expect(tamanos(), isEmpty);

      await tester.tap(brote);
      await tester.pump();
      expect(find.text('Cama brote'), findsOneWidget);
      expect(tester.hasRunningAnimations, isFalse);
    });

    for (final codigo in [
      'TEMA_PROFUNDIDAD',
      'TEMA_NEOTOKYO_PLUS',
      'TEMA_DULCE',
    ]) {
      testWidgets('en $codigo, plegar y desplegar sin excepciones', (
        tester,
      ) async {
        aplicarIdentidadEquipada(codigo);
        await montar(tester);
        await tester.pumpAndSettle();
        await irA(tester, 'Casa');

        for (final f in [brote, navidad, brote, navidad, cabeceraTemporada]) {
          await tester.ensureVisible(f);
          await tester.tap(f);
          await tester.pumpAndSettle();
        }
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('la franja abierta con letra grande, en 360 de ancho, sin '
        'excepciones', (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearAllTestValues);
      await montar(tester, pantalla: const Size(360, 1600));
      await tester.pumpAndSettle();
      await tester.tap(cabeceraTemporada);
      await tester.pumpAndSettle();
      expect(tarjetaFranja, findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('en 360 × 640 con letra grande, sin excepciones', (
      tester,
    ) async {
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearAllTestValues);
      SharedPreferences.setMockInitialValues({'pista_vista_tienda': true});
      await montar(tester, pantalla: const Size(360, 640));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      await irA(tester, 'Casa');
      // Con letra grande las cabeceras crecen (T-186a): la lista es perezosa y
      // la colección puede no estar construida hasta desplazar hasta ella.
      final lista = find
          .descendant(
            of: find.byType(RefreshIndicator),
            matching: find.byWidgetPredicate(
              (w) => w is Scrollable && w.axis == Axis.vertical,
            ),
          )
          .hitTestable()
          .first;
      for (final f in [brote, navidad]) {
        await tester.scrollUntilVisible(f, 200, scrollable: lista);
        await tester.ensureVisible(f);
        await tester.pumpAndSettle();
        await tester.tap(f, warnIfMissed: false);
        await tester.pumpAndSettle();
      }
      expect(tester.takeException(), isNull);
    });
  });

  group('la cabecera de la Tienda (T-183b)', () {
    final cabecera = find.byKey(
      const ValueKey('escaparate_cabecera_temporada'),
    );

    setUp(() {
      catalogo = [
        _producto(
          1,
          'PRENDA_RARA',
          'Prenda rara',
          'Cabeza',
          coleccion: 'COL_RARA',
          ofertas: [
            {'desde': '2026-12-01', 'hasta': '2027-01-20', 'precio': 0},
          ],
        ),
      ];
    });

    testWidgets('el «?» es un icono normal a la derecha del título, de 48 × 48 '
        'y centrado con él', (tester) async {
      await montar(tester);
      final ayuda = tester.widget<AyudaCampo>(find.byType(AyudaCampo));
      expect(ayuda.superindice, isFalse);
      final caja = tester.getRect(
        find
            .descendant(
              of: find.byType(AyudaCampo),
              matching: find.byType(SizedBox),
            )
            .first,
      );
      expect(caja.width, 48);
      expect(caja.height, 48);
      final titulo = tester.getRect(
        find.descendant(of: find.byType(AppBar), matching: find.text('Tienda')),
      );
      expect(caja.center.dy, closeTo(titulo.center.dy, 1));
      expect(caja.left, greaterThanOrEqualTo(titulo.right));
    });

    testWidgets('en Profundidad, la cabecera de temporada va integrada: '
        'ShaderMask, sin ClipPath y el nombre en t.text', (tester) async {
      aplicarIdentidadEquipada('TEMA_PROFUNDIDAD');
      await montar(tester);
      await tester.pumpAndSettle();
      expect(
        find.descendant(of: cabecera, matching: find.byType(ShaderMask)),
        findsOneWidget,
      );
      expect(
        find.descendant(of: cabecera, matching: find.byType(ClipPath)),
        findsNothing,
      );
      final t = tokens(tester.element(cabecera));
      final nombre = tester.widget<Text>(
        find.descendant(of: cabecera, matching: find.text('Temporada')),
      );
      expect(nombre.style?.color, t.text);
    });

    testWidgets('en Dulce, como siempre: sin ShaderMask y con colorNombre', (
      tester,
    ) async {
      aplicarIdentidadEquipada('TEMA_DULCE');
      await montar(tester);
      await tester.pumpAndSettle();
      expect(
        find.descendant(of: cabecera, matching: find.byType(ShaderMask)),
        findsNothing,
      );
      expect(
        find.descendant(of: cabecera, matching: find.byType(ClipPath)),
        findsOneWidget,
      );
      final nombre = tester.widget<Text>(
        find.descendant(of: cabecera, matching: find.text('Temporada')),
      );
      expect(nombre.style?.color, CabeceraColeccion.colorNombre);
    });

    for (final codigo in [
      'TEMA_PROFUNDIDAD',
      'TEMA_NEOTOKYO_PLUS',
      'TEMA_DULCE',
    ]) {
      testWidgets('en $codigo, a 360 × 640 las pestañas caben enteras', (
        tester,
      ) async {
        // En test la letra es Ahem (1 em por carácter, el doble de ancha que
        // la real): con 0,5 mide como la real a letra normal.
        tester.platformDispatcher.textScaleFactorTestValue = 0.45;
        addTearDown(tester.platformDispatcher.clearAllTestValues);
        aplicarIdentidadEquipada(codigo);
        // Con una pausa en el catálogo: es el nombre largo de la pestaña.
        catalogo = [
          ...catalogo,
          _producto(
            7,
            'PAUSA_RARA',
            'Pausa rara',
            'Protección',
            tipo: 'CONSUMIBLE',
            precio: 40,
          ),
        ];
        await montar(tester, pantalla: const Size(360, 640));
        await tester.pumpAndSettle();
        // H43: cuatro botones con 12 de margen; el texto cabe dentro del suyo.
        final comida = tester.getRect(find.text('Comida y pausas'));
        final botonComida = tester.getRect(
          find.byKey(const ValueKey('tienda_pestana_comida')),
        );
        expect(botonComida.right, lessThanOrEqualTo(360 - AppSpacing.ms + 1));
        expect(comida.right, lessThanOrEqualTo(botonComida.right));
        expect(comida.left, greaterThanOrEqualTo(botonComida.left));
        final botonNori = tester.getRect(
          find.byKey(const ValueKey('tienda_pestana_nori')),
        );
        expect(botonNori.left, closeTo(AppSpacing.ms, 1.5));
        final nori = tester.getRect(find.text('Nori'));
        expect(nori.left, greaterThanOrEqualTo(botonNori.left));
        expect(nori.right, lessThanOrEqualTo(botonNori.right));
      });
    }
  });
}
