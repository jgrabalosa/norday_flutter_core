import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:norday_flutter_core/l10n/norday_core_localizations.dart';
import 'package:norday_flutter_core/models/manifiesto_arte.dart';
import 'package:norday_flutter_core/screens/mascota_screen.dart';
import 'package:norday_flutter_core/screens/tienda_screen.dart';
import 'package:norday_flutter_core/services/api_service_core.dart';
import 'package:norday_flutter_core/services/manifiesto_compartido.dart';
import 'package:norday_flutter_core/theme/app_theme.dart';
import 'package:norday_flutter_core/theme/casa_nori.dart';
import 'package:norday_flutter_core/theme/mascota_refresh.dart';
import 'package:norday_flutter_core/theme/peticion_hoja_nori.dart';
import 'package:norday_flutter_core/theme/prendas.dart';
import 'package:norday_flutter_core/theme/identidades_paleta.dart';
import 'package:norday_flutter_core/theme/progreso_dia.dart';
import 'package:norday_flutter_core/theme/comidas.dart';
import 'package:norday_flutter_core/theme/estado_comida.dart';
import 'package:norday_flutter_core/widgets/burbuja_contexto.dart';
import 'package:norday_flutter_core/widgets/cuarto_en_pequeno.dart';
import 'package:norday_flutter_core/widgets/cuarto_nori.dart';
import 'package:norday_flutter_core/widgets/particulas_comida.dart';
import 'package:norday_flutter_core/widgets/hoja_nori.dart';
import 'package:norday_flutter_core/widgets/mascota_animada_viva.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:norday_flutter_core/widgets/nori_vestida.dart';
import 'package:norday_flutter_core/widgets/objeto/dibujo_objeto.dart';
import 'package:norday_flutter_core/widgets/objeto/pastilla_saldo.dart';
import 'package:norday_flutter_core/widgets/objeto_casa.dart';
import 'package:norday_flutter_core/widgets/lapiz.dart';
import 'package:norday_flutter_core/widgets/superficie_identidad.dart';
import 'package:norday_flutter_core/widgets/tarjeta_nori.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// T-065a1: la pantalla de Nori en modo zona (`disenoZona: true`). Vive en su
/// propio fichero, con su backend falso, para no tocar el de la pantalla de
/// hoy (`mascota_screen_test.dart`).

const _usuarioId = 7;

/// El backend que la pantalla pide: la mascota, el inventario (con comida) y
/// el saldo de puntos (`/gamificacion/saldo/<id>`).
class _Backend {
  int saldo = 42;

  /// El apodo que manda `/mascota` (vacío: sin apodo).
  String nombre = 'Pepa';

  /// Si es true, el saldo responde con un error.
  bool saldoCaido = false;

  /// Si no es null, comprar responde con este código.
  int? estadoAlComprar;

  /// Los objetos de la casa (T-068b2) que se suman al inventario y al
  /// catálogo: lo que cada test necesita.
  final List<Map<String, dynamic>> extraInventario = [];
  final List<Map<String, dynamic>> extraCatalogo = [];

  /// Las comidas de hoy y el tope del día que manda `/mascota` (T-079a).
  int comidasHoy = 0;
  int? comidasMaxDia;

  /// La comida que dice la respuesta de usar (T-079b).
  String codigoConsumido = 'COMIDA_BASICA';

  /// Cada petición como `MÉTODO /ruta`, en orden.
  final List<String> peticiones = [];

  Future<http.Response> responder(http.Request r) async {
    final ruta = r.url.toString().replaceFirst(ApiServiceCore.baseUrl, '');
    peticiones.add('${r.method} $ruta');
    if (ruta == '/gamificacion/saldo/$_usuarioId' && saldoCaido) {
      return http.Response('', 500);
    }
    if (ruta == '/mascota/$_usuarioId') {
      return _json({
        'nombre': nombre,
        'nivel': 2,
        'xpEnNivelActual': 5,
        'xpParaSiguienteNivel': 20,
        'fase': 'CRIA',
        'faseReal': 'CRIA',
        'animo': 'feliz',
        'comidasHoy': comidasHoy,
        'comidasMaxDia': comidasMaxDia,
      });
    }
    if (ruta == '/gamificacion/productos/usuario/$_usuarioId') {
      return _json([
        {
          'cantidad': 3,
          'producto': {
            'productoId': 1,
            'codigo': 'COMIDA_BASICA',
            'nombre': 'Comida',
            'categoria': 'Consumible',
          },
        },
        {
          'cantidad': 1,
          'usuarioProductoId': 200,
          'equipado': false,
          'producto': {
            'productoId': 20,
            'codigo': 'PRENDA_GORRO_NOEL',
            'nombre': 'Gorro de Papá Noel',
            'categoria': 'Cabeza',
          },
        },
        ...extraInventario,
      ]);
    }
    if (ruta == '/gamificacion/saldo/$_usuarioId') {
      return _json({'saldo': saldo});
    }
    if (ruta == '/gamificacion/productos/catalogo') {
      return _json([
        {
          'productoId': 1,
          'codigo': 'COMIDA_BASICA',
          'nombre': 'Comida',
          'descripcion': '',
          'tipo': 'CONSUMIBLE',
          'categoria': 'Consumible',
          'precio': 5,
        },
        {
          'productoId': 10,
          'codigo': 'PRENDA_GORRO_LANA',
          'nombre': 'Gorro de lana',
          'descripcion': '',
          'tipo': 'EQUIPABLE',
          'categoria': 'Cabeza',
          'precio': 40,
        },
        {
          'productoId': 11,
          'codigo': 'PRENDA_BUFANDA',
          'nombre': 'Bufanda de rayas',
          'descripcion': '',
          'tipo': 'EQUIPABLE',
          'categoria': 'Cuerpo',
          'precio': 30,
        },
        ...extraCatalogo,
      ]);
    }
    if (r.method == 'POST') {
      if (ruta.startsWith('/gamificacion/productos/comprar/')) {
        if (estadoAlComprar != null) {
          return http.Response('x', estadoAlComprar!);
        }
        return _json(<String>[]);
      }
      if (ruta.startsWith('/gamificacion/productos/equipar/')) {
        return _json(<String>[]);
      }
      if (ruta.startsWith('/gamificacion/productos/desequipar/')) {
        return http.Response('', 200);
      }
      if (ruta.startsWith('/gamificacion/productos/usar/$_usuarioId/')) {
        return _json({
          'codigoConsumido': codigoConsumido,
          'subioNivel': false,
          'nivelNuevo': 0,
          'xpGanada': 0,
        });
      }
    }
    return http.Response('', 404);
  }

  static http.Response _json(Object cuerpo) => http.Response(
    jsonEncode(cuerpo),
    200,
    headers: {'content-type': 'application/json; charset=utf-8'},
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  GoogleFonts.config.allowRuntimeFetching = false;

  late _Backend backend;
  final falso = MockClient((peticion) => backend.responder(peticion));
  http.runWithClient(() => ApiServiceCore.cliente, () => falso);

  final identidadInicial = identidadEquipadaNotifier.value;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    FlutterSecureStorage.setMockInitialValues({'token': 'tok'});
    aplicarPrendasEquipadas(const {});
    aplicarCasaEquipada(const {});
    aplicarIdentidadEquipada('TEMA_PROFUNDIDAD');
    limpiarProgresoDia();
    backend = _Backend();
  });

  tearDown(() {
    aplicarPrendasEquipadas(const {});
    aplicarCasaEquipada(const {});
    aplicarIdentidadEquipada(identidadInicial.codigo);
    limpiarProgresoDia();
    faseMascotaNotifier.value = null;
    reiniciarManifiestoParaTest();
    peticionHojaNoriNotifier.value = null;
    reiniciarEstadoComidaParaTest();
  });

  /// Deja acabar las cargas y las transiciones. No `pumpAndSettle`: Nori
  /// respira en bucle.
  Future<void> asentar(WidgetTester tester) async {
    for (var i = 0; i < 5; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  /// Monta la pantalla, con las animaciones apagadas y restaurando la vista al
  /// acabar el test. Por defecto, 520 × 900: la fuente de los tests da a cada
  /// letra un ancho de 1 em, y en 360 la tarjeta y el panel no caben (ver el
  /// grupo de 360 × 640, que lo mide aparte).
  Future<void> montar(
    WidgetTester tester, {
    bool disenoZona = true,
    Future<void> Function(DatosNori)? alCompartir,
    String idioma = 'es',
    Size pantalla = const Size(520, 900),
  }) async {
    tester.view.physicalSize = pantalla;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        locale: Locale(idioma),
        localizationsDelegates: NordayCoreLocalizations.localizationsDelegates,
        supportedLocales: NordayCoreLocalizations.supportedLocales,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(disableAnimations: true),
          child: child!,
        ),
        home: Scaffold(
          body: MascotaScreen(
            usuarioId: _usuarioId,
            embebida: true,
            disenoZona: disenoZona,
            alCompartir: alCompartir,
          ),
        ),
      ),
    );
    await asentar(tester);
  }

  group('con disenoZona: false, la pantalla de hoy', () {
    testWidgets('no hay escena y sale el botón de alimentar de siempre', (
      tester,
    ) async {
      await montar(tester, disenoZona: false);
      expect(find.textContaining('Alimentar'), findsOneWidget);
    });
  });

  group('con disenoZona: true', () {
    testWidgets('el cuarto sí, la escena vieja no; barra sin Casa ni Jardín', (
      tester,
    ) async {
      SharedPreferences.setMockInitialValues({
        MascotaScreen.claveBarraDesplegada: true,
      });
      await montar(tester);
      expect(find.byType(CuartoNori), findsOneWidget);
      expect(find.text('Pepa'), findsOneWidget);
      expect(find.text('Nivel 2'), findsOneWidget);
      expect(find.text('42'), findsOneWidget);
      final pastilla = tester.widget<PastillaSaldo>(find.byType(PastillaSaldo));
      expect(pastilla.saldo, 42);
      expect(pastilla.colores, same(PastillaSaldo.barraCuarto));
      expect(find.text('Casa'), findsNothing);
      expect(find.text('Jardín'), findsNothing);
      expect(find.textContaining('sitios'), findsNothing);
    });

    testWidgets('los cinco botones por su texto (cuatro sin alCompartir)', (
      tester,
    ) async {
      await montar(tester);
      for (final texto in ['Comer', 'Vestir', 'Decorar', 'Tienda']) {
        expect(find.text(texto), findsOneWidget, reason: texto);
      }
      expect(find.text('Compartir'), findsNothing);
    });

    testWidgets(
      'los cinco botones llevan su PNG, teñido con el texto (T-139)',
      (tester) async {
        await montar(tester, alCompartir: (d) async {});
        final color = tokens(tester.element(find.byType(MascotaScreen))).text;
        const botones = {
          'Comer': 'boton_comer',
          'Vestir': 'boton_vestir',
          'Decorar': 'boton_decorar',
          'Tienda': 'boton_tienda',
          'Compartir': 'boton_compartir',
        };
        for (final e in botones.entries) {
          final boton = find.ancestor(
            of: find.text(e.key),
            matching: find.byType(Column),
          );
          final imagen = tester.widget<Image>(
            find
                .descendant(of: boton.first, matching: find.byType(Image))
                .first,
          );
          final proveedor = imagen.image as AssetImage;
          expect(
            proveedor.assetName,
            'assets/tienda/${e.value}.png',
            reason: e.key,
          );
          expect(proveedor.package, 'norday_flutter_core', reason: e.key);
          expect(imagen.color, color, reason: e.key);
          expect(imagen.colorBlendMode, BlendMode.srcIn, reason: e.key);
        }
      },
    );

    for (final e in {
      'TEMA_PROFUNDIDAD': 'glass',
      'TEMA_NEOTOKYO_PLUS': 'chamfer',
      'TEMA_DULCE': 'pill',
    }.entries) {
      testWidgets(
        'la hoja plegada y los botones siguen la forma de ${e.key} (T-146)',
        (tester) async {
          aplicarIdentidadEquipada(e.key);
          await montar(tester, alCompartir: (d) async {});
          final contexto = tester.element(find.byType(MascotaScreen));
          final id = identidad(contexto);

          void compruebaForma(ShapeBorder forma, String que) {
            switch (e.value) {
              case 'chamfer':
                expect(forma, isA<BordeChaflan>(), reason: que);
                expect((forma as BordeChaflan).chaflan, id.chaflan);
              case 'pill':
                expect(forma, isA<BordeLapiz>(), reason: que);
              default:
                expect(forma, isA<RoundedRectangleBorder>(), reason: que);
            }
          }

          // La hoja plegada: la superficie de la identidad, como la abierta.
          final plegada = find.byKey(const ValueKey('hoja_plegada'));
          expect(plegada, findsOneWidget);
          expect(tester.widget(plegada), isA<SuperficieIdentidad>());
          final caja = tester.widget<Container>(
            find
                .descendant(of: plegada, matching: find.byType(Container))
                .first,
          );
          final forma = (caja.decoration! as ShapeDecoration).shape;
          compruebaForma(forma, 'hoja plegada');
          if (e.value == 'glass') {
            expect(
              (forma as RoundedRectangleBorder).borderRadius,
              BorderRadius.circular(id.radioHero),
            );
          }

          // Los cinco botones.
          for (final texto in [
            'Comer',
            'Vestir',
            'Decorar',
            'Tienda',
            'Compartir',
          ]) {
            final material = tester.widget<Material>(
              find
                  .descendant(
                    of: find
                        .ancestor(
                          of: find.text(texto),
                          matching: find.byType(Column),
                        )
                        .first,
                    matching: find.byType(Material),
                  )
                  .first,
            );
            compruebaForma(material.shape!, texto);
            expect(material.shape, isNot(isA<CircleBorder>()), reason: texto);
            if (e.value == 'glass') {
              expect(
                (material.shape! as RoundedRectangleBorder).borderRadius,
                BorderRadius.circular(id.radioSecundario),
              );
            }
          }
        },
      );
    }

    testWidgets('con alCompartir sale Compartir y llama a alCompartir', (
      tester,
    ) async {
      DatosNori? datos;
      await montar(tester, alCompartir: (d) async => datos = d);
      expect(find.text('Compartir'), findsOneWidget);
      await tester.tap(find.text('Compartir'));
      await tester.pump();
      expect(datos?.nombre, 'Pepa');
      expect(datos?.nivel, 2);
      expect(
        datos?.exterior,
        tester.widget<CuartoNori>(find.byType(CuartoNori)).exterior,
      );
    });

    testWidgets('el ancla del recorrido va en Comer', (tester) async {
      final ancla = GlobalKey();
      tester.view.physicalSize = const Size(520, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('es'),
          localizationsDelegates:
              NordayCoreLocalizations.localizationsDelegates,
          supportedLocales: NordayCoreLocalizations.supportedLocales,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(disableAnimations: true),
            child: child!,
          ),
          home: Scaffold(
            body: MascotaScreen(
              usuarioId: _usuarioId,
              embebida: true,
              disenoZona: true,
              anclaAlimentar: ancla,
            ),
          ),
        ),
      );
      await asentar(tester);
      expect(find.byKey(ancla), findsOneWidget);
      expect(
        find.descendant(of: find.byKey(ancla), matching: find.text('Comer')),
        findsOneWidget,
      );
    });

    testWidgets('la burbuja de ánimo sale al cargar y se va a los 8 s', (
      tester,
    ) async {
      await montar(tester);
      expect(find.byType(BurbujaContexto), findsOneWidget);
      await tester.pump(const Duration(seconds: 9));
      expect(find.byType(BurbujaContexto), findsNothing);
    });

    testWidgets('los objetos puestos salen en su casilla', (tester) async {
      aplicarCasaEquipada(const {
        'alfombra': 'OBJETO_COJIN_GRANDE',
        'cortina': 'OBJETO_BANDERINES',
      });
      await montar(tester);
      final cuarto = tester.widget<CuartoNori>(find.byType(CuartoNori));
      expect(cuarto.piezas.keys, unorderedEquals(['alfombra', 'cortina']));
      expect(
        (cuarto.piezas['alfombra'] as ObjetoCasa).codigo,
        'OBJETO_COJIN_GRANDE',
      );
      expect((cuarto.piezas['alfombra'] as ObjetoCasa).sitio, 'alfombra');
      expect(
        (cuarto.piezas['cortina'] as ObjetoCasa).codigo,
        'OBJETO_BANDERINES',
      );
      expect(find.byType(ObjetoCasa), findsNWidgets(2));
    });

    testWidgets('al cambiar lo puesto, la escena cambia', (tester) async {
      aplicarCasaEquipada(const {'alfombra': 'OBJETO_COJIN_GRANDE'});
      await montar(tester);
      aplicarCasaEquipada(const {'planta': 'OBJETO_MONSTERA'});
      await asentar(tester);
      final cuarto = tester.widget<CuartoNori>(find.byType(CuartoNori));
      expect(cuarto.piezas.keys, ['planta']);
      expect((cuarto.piezas['planta'] as ObjetoCasa).codigo, 'OBJETO_MONSTERA');
    });

    testWidgets('la barra de arriba lleva el crema fijo al 60 % (T-112d1b)', (
      tester,
    ) async {
      await montar(tester);
      final caja = tester.widget<DecoratedBox>(
        find.ancestor(
          of: find.text('Pepa'),
          matching: find.byWidgetPredicate(
            (w) =>
                w is DecoratedBox &&
                w.decoration is BoxDecoration &&
                (w.decoration as BoxDecoration).color == colorBarraCuarto,
          ),
        ),
      );
      expect(
        (caja.decoration as BoxDecoration).borderRadius,
        BorderRadius.circular(20),
      );
      expect(colorBarraCuarto, const Color(0x99FAF5EE));
    });

    group('la máscara del cristal (T-112d1b)', () {
      final manifiestoConCristal = ManifiestoArte.fromJson({
        'version': 1,
        'objetos': {
          'OBJETO_VENTANA_X': {
            'sitio': 'ventana',
            'imagen': 'objetos/ventana_x.webp',
            'cristal': 'objetos/ventana_x_cristal.webp',
          },
          'OBJETO_VENTANA_Y': {
            'sitio': 'ventana',
            'imagen': 'objetos/ventana_y.webp',
          },
        },
      });

      Future<void> montarConArte(WidgetTester tester) async {
        // Que la recarga de la pantalla no pise el manifiesto de prueba.
        servicioManifiesto = () => throw StateError('sin servicio');
        final carpeta = Directory.systemTemp.createTempSync('cristal_');
        addTearDown(() => carpeta.deleteSync(recursive: true));
        tester.view.physicalSize = const Size(520, 900);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        await tester.pumpWidget(
          MaterialApp(
            locale: const Locale('es'),
            localizationsDelegates:
                NordayCoreLocalizations.localizationsDelegates,
            supportedLocales: NordayCoreLocalizations.supportedLocales,
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(context).copyWith(disableAnimations: true),
              child: child!,
            ),
            home: Scaffold(
              body: MascotaScreen(
                usuarioId: _usuarioId,
                embebida: true,
                disenoZona: true,
                imagenArte: (ruta) async {
                  final f = File(
                    '${carpeta.path}/${ruta.replaceAll('/', '_')}',
                  );
                  f.writeAsBytesSync(const [0, 1, 2, 3]);
                  return f;
                },
              ),
            ),
          ),
        );
        await asentar(tester);
      }

      testWidgets('con «cristal» en la ventana puesta, CuartoNori la recibe', (
        tester,
      ) async {
        aplicarCasaEquipada(const {'ventana': 'OBJETO_VENTANA_X'});
        await montarConArte(tester);
        manifiestoArteNotifier.value = manifiestoConCristal;
        await asentar(tester);
        final cuarto = tester.widget<CuartoNori>(find.byType(CuartoNori));
        expect(cuarto.mascaraCristal, isA<FileImage>());
      });

      testWidgets('sin «cristal» (o sin manifiesto), null', (tester) async {
        aplicarCasaEquipada(const {'ventana': 'OBJETO_VENTANA_Y'});
        await montarConArte(tester);
        expect(
          tester.widget<CuartoNori>(find.byType(CuartoNori)).mascaraCristal,
          isNull,
        );
        manifiestoArteNotifier.value = manifiestoConCristal;
        await asentar(tester);
        expect(
          tester.widget<CuartoNori>(find.byType(CuartoNori)).mascaraCristal,
          isNull,
        );
      });

      testWidgets('al cambiar de ventana, la máscara cambia', (tester) async {
        aplicarCasaEquipada(const {'ventana': 'OBJETO_VENTANA_X'});
        await montarConArte(tester);
        manifiestoArteNotifier.value = manifiestoConCristal;
        await asentar(tester);
        aplicarCasaEquipada(const {'ventana': 'OBJETO_VENTANA_Y'});
        await asentar(tester);
        expect(
          tester.widget<CuartoNori>(find.byType(CuartoNori)).mascaraCristal,
          isNull,
        );
      });
    });

    testWidgets('el saldo de puntos sale de la barra', (tester) async {
      await montar(tester);
      expect(find.text('42'), findsOneWidget);
    });

    testWidgets('si el saldo falla, la pantalla sigue sin el número', (
      tester,
    ) async {
      backend.saldoCaido = true;
      await montar(tester);
      expect(find.text('42'), findsNothing);
      expect(find.text('Comer'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('Nori es la de siempre, con la reacción y el toque', (
      tester,
    ) async {
      await montar(tester);
      final nori = tester.widget<MascotaAnimadaViva>(
        find.byType(MascotaAnimadaViva),
      );
      expect(nori.vestida, isTrue);
      expect(nori.permiteToque, isTrue);
      expect(nori.reaccion, isNotNull);
    });

    testWidgets('en el cuarto solo respira (T-117)', (tester) async {
      await montar(tester);
      final nori = tester.widget<MascotaAnimadaViva>(
        find.byType(MascotaAnimadaViva),
      );
      expect(nori.soloRespira, isTrue);
    });
  });

  group('la hoja plegada fina y el cuarto que se aleja (T-154a)', () {
    Future<void> montarA(
      WidgetTester tester, {
      Size pantalla = const Size(520, 900),
      bool sinAnimar = true,
      double letra = 1,
    }) async {
      tester.view.physicalSize = pantalla;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('es'),
          localizationsDelegates:
              NordayCoreLocalizations.localizationsDelegates,
          supportedLocales: NordayCoreLocalizations.supportedLocales,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(
              disableAnimations: sinAnimar,
              textScaler: TextScaler.linear(letra),
            ),
            child: child!,
          ),
          home: Scaffold(
            body: MascotaScreen(
              usuarioId: _usuarioId,
              embebida: true,
              disenoZona: true,
            ),
          ),
        ),
      );
      await asentar(tester);
    }

    Future<void> abrirA(WidgetTester tester, String boton) async {
      await tester.tap(find.text(boton));
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pump(const Duration(milliseconds: 400));
    }

    /// Los `Transform` por encima del cuarto.
    Iterable<Transform> transformsDelCuarto(WidgetTester tester) =>
        tester.widgetList<Transform>(
          find.ancestor(
            of: find.byType(CuartoNori),
            matching: find.byType(Transform),
          ),
        );

    Transform? escalaDelCuarto(WidgetTester tester) {
      for (final t in transformsDelCuarto(tester)) {
        if (t.alignment == Alignment.topCenter) return t;
      }
      return null;
    }

    double escala(Transform t) => t.transform.storage[0];

    for (final pantalla in const [Size(520, 900), Size(360, 640)]) {
      testWidgets('la hoja plegada mide 40 y los botones quedan justo encima '
          '(${pantalla.width.toInt()} × ${pantalla.height.toInt()})', (
        tester,
      ) async {
        await montarA(tester, pantalla: pantalla);
        final hoja = tester.getRect(find.byKey(const ValueKey('hoja_plegada')));
        expect(hoja.height, closeTo(40, 0.01));
        final comer = tester.getRect(find.text('Comer'));
        expect(comer.bottom, lessThanOrEqualTo(hoja.top));
        expect(hoja.top - comer.bottom, lessThan(40));
      });
    }

    for (final boton in ['Comer', 'Vestir', 'Decorar']) {
      testWidgets('$boton: el cuarto se aleja, sin traslación, y cabe encima '
          'de la hoja', (tester) async {
        // Un alto corto: con 900 el cuarto ya cabe y no hace falta alejarlo.
        await montarA(tester, pantalla: const Size(520, 600));
        await abrirA(tester, boton);
        for (final t in transformsDelCuarto(tester)) {
          final m = t.transform.getTranslation();
          expect(m.x.abs() + m.y.abs(), lessThan(0.001));
        }
        final t = escalaDelCuarto(tester)!;
        expect(escala(t), lessThan(1));
        final cuarto = tester.getRect(find.byType(CuartoNori));
        // Origen arriba al centro: sigue en y = 0 y centrado.
        expect(cuarto.top, closeTo(0, 0.01));
        expect(cuarto.center.dx, closeTo(260, 0.5));
        expect(cuarto.width, lessThan(520));
        final hojaTop = tester.getRect(find.byType(HojaNori)).top;
        final nori = tester.getRect(find.byType(MascotaAnimadaViva));
        expect(nori.bottom, lessThan(hojaTop));
        if (boton == 'Decorar') {
          expect(
            tester
                .getRect(find.byKey(const ValueKey('casilla_alfombra')))
                .bottom,
            lessThan(hojaTop),
          );
        }
        // Al cerrar, vuelve a 1.
        await tester.tap(find.byKey(const ValueKey('hoja_cerrar')));
        await tester.pump(const Duration(milliseconds: 400));
        await tester.pump(const Duration(milliseconds: 400));
        expect(escala(escalaDelCuarto(tester)!), closeTo(1, 1e-9));
        expect(tester.getRect(find.byType(CuartoNori)).width, 520);
      });
    }

    testWidgets('la burbuja no cuelga del Transform del cuarto', (
      tester,
    ) async {
      await montarA(tester);
      final burbuja = find.byType(BurbujaContexto);
      expect(burbuja, findsOneWidget);
      final escalados = tester.widgetList<Transform>(
        find.ancestor(of: burbuja, matching: find.byType(Transform)),
      );
      expect(
        escalados.where((t) => t.alignment == Alignment.topCenter),
        isEmpty,
      );
    });

    testWidgets('con animaciones: a los 100 ms va a medias y a los 300 ms ha '
        'llegado; sin animaciones, en el acto', (tester) async {
      await montarA(tester, pantalla: const Size(520, 600), sinAnimar: false);
      await tester.tap(find.text('Comer'));
      // La hoja entra (280 ms) y se mide en el frame siguiente.
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pump(const Duration(milliseconds: 20));
      await tester.pump(const Duration(milliseconds: 100));
      final medio = escala(escalaDelCuarto(tester)!);
      expect(medio, lessThan(1));
      await tester.pump(const Duration(milliseconds: 300));
      final fin = escala(escalaDelCuarto(tester)!);
      expect(fin, lessThan(medio));
      await tester.pump(const Duration(milliseconds: 300));
      expect(escala(escalaDelCuarto(tester)!), closeTo(fin, 1e-9));
    });

    for (final identidad in [
      'TEMA_PROFUNDIDAD',
      'TEMA_NEOTOKYO',
      'TEMA_DULCE',
    ]) {
      testWidgets('360 × 640 con letra ×2 ($identidad): sin desbordes, plegada '
          'y con cada hoja', (tester) async {
        aplicarIdentidadEquipada(identidad);
        // La barra de arriba (que esta tarjeta no toca) ya desborda con letra
        // ×2 y la fuente de los tests: se recogen los errores y se exige que
        // ninguno sea de los botones ni de la hoja.
        final errores = <String>[];
        final anterior = FlutterError.onError;
        FlutterError.onError = (d) => errores.add(d.toString());
        addTearDown(() => FlutterError.onError = anterior);
        await montarA(tester, pantalla: const Size(360, 640), letra: 2);
        for (final boton in ['Comer', 'Vestir', 'Decorar']) {
          await abrirA(tester, boton);
          await tester.tap(find.byKey(const ValueKey('hoja_cerrar')));
          await tester.pump(const Duration(milliseconds: 400));
          await tester.pump(const Duration(milliseconds: 400));
        }
        final propios = errores.where(
          (e) => e.contains('capa_botones') || e.contains('HojaNori'),
        );
        expect(propios, isEmpty);
        expect(
          errores.where((e) => !e.contains('overflowed')),
          isEmpty,
          reason: 'solo se toleran desbordes de la barra',
        );
      });
    }
  });

  group('las hojas (T-065a2)', () {
    final hojaNori = find.byType(HojaNori);

    /// Lo que está dentro de la hoja abierta.
    Finder enLaHoja(String texto) =>
        find.descendant(of: hojaNori, matching: find.text(texto));

    Future<void> abrir(WidgetTester tester, String boton) async {
      await tester.tap(find.text(boton));
      await tester.pump(const Duration(milliseconds: 400));
      // La medida de la hoja llega en el frame siguiente (T-154a).
      await tester.pump(const Duration(milliseconds: 400));
    }

    Future<void> cerrar(WidgetTester tester) async {
      await tester.tap(find.byKey(const ValueKey('hoja_cerrar')));
      await tester.pump(const Duration(milliseconds: 400));
    }

    /// Lo que la escena pinta del vestido: el mapa de la Nori de la escena.
    Map<String, String> vestidaEnEscena(WidgetTester tester) => tester
        .widget<MascotaAnimadaViva>(find.byType(MascotaAnimadaViva))
        .prendas!
        .value;

    Future<void> entrarEnLaPantalla(WidgetTester tester) async {
      await montar(tester);
      expect(find.text('Pepa'), findsOneWidget);
    }

    for (final boton in ['Comer', 'Vestir', 'Decorar']) {
      testWidgets('$boton abre su hoja, esconde botones y hoja plegada y la X '
          'vuelve', (tester) async {
        final plegada = find.byKey(const ValueKey('hoja_plegada'));
        publicarProgresoDia(hechos: 0, total: 3, fecha: DateTime(2026, 11, 30));
        await entrarEnLaPantalla(tester);
        expect(find.text('Tienda'), findsOneWidget);
        expect(plegada, findsOneWidget);
        await abrir(tester, boton);
        expect(hojaNori, findsOneWidget);
        expect(enLaHoja(boton), findsOneWidget);
        expect(find.text('Tienda'), findsNothing);
        expect(plegada, findsNothing);

        // Nori se ve por encima de la hoja.
        final nori = tester.getRect(find.byType(MascotaAnimadaViva));
        expect(nori.bottom, lessThan(tester.getRect(hojaNori).top));

        await cerrar(tester);
        expect(hojaNori, findsNothing);
        expect(find.text('Tienda'), findsOneWidget);
        expect(plegada, findsOneWidget);
      });
    }

    testWidgets('abrir una hoja deja una sola, la nueva', (tester) async {
      await entrarEnLaPantalla(tester);
      await abrir(tester, 'Comer');
      expect(hojaNori, findsOneWidget);
      await cerrar(tester);
      await abrir(tester, 'Vestir');
      expect(hojaNori, findsOneWidget);
      expect(enLaHoja('Vestir'), findsOneWidget);
    });

    testWidgets('Comer: tocar la comida la da de comer', (tester) async {
      await entrarEnLaPantalla(tester);
      await abrir(tester, 'Comer');
      await tester.tap(find.byKey(const ValueKey('tarjeta_COMIDA_BASICA')));
      await tester.pump(const Duration(seconds: 1));
      expect(
        backend.peticiones,
        contains('POST /gamificacion/productos/usar/7/1'),
      );
    });

    testWidgets('Comer: una comida a la venta se prueba, y «Comprar y poner» '
        'compra sin equipar', (tester) async {
      await entrarEnLaPantalla(tester);
      await abrir(tester, 'Comer');
      await tester.tap(
        find.byKey(const ValueKey('tarjeta_COMIDA_BASICA#comprar')),
      );
      await tester.pump(const Duration(milliseconds: 400));
      expect(enLaHoja('Bayas del bosque · 5 monedas'), findsOneWidget);
      expect(
        backend.peticiones,
        isNot(contains('POST /gamificacion/productos/comprar/7/1')),
      );

      await tester.tap(find.byKey(const ValueKey('hoja_comprar')));
      await tester.pump(const Duration(seconds: 1));
      expect(
        backend.peticiones,
        contains('POST /gamificacion/productos/comprar/7/1'),
      );
      expect(backend.peticiones.where((p) => p.contains('/equipar/')), isEmpty);
    });

    testWidgets('Vestir: tocar una prenda tuya la equipa', (tester) async {
      await entrarEnLaPantalla(tester);
      await abrir(tester, 'Vestir');
      await tester.tap(enLaHoja('Gorro de Papá Noel'));
      await tester.pump(const Duration(seconds: 1));
      expect(
        backend.peticiones,
        contains('POST /gamificacion/productos/equipar/7/20'),
      );
    });

    testWidgets(
      'Vestir: las prendas se dibujan con DibujoObjeto y Nori, no con '
      'el icono de la corona o la camisa (T-130)',
      (tester) async {
        await entrarEnLaPantalla(tester);
        await abrir(tester, 'Vestir');
        Finder enHoja(Finder f) => find.descendant(of: hojaNori, matching: f);
        final dibujos = find.descendant(
          of: hojaNori,
          matching: find.byType(DibujoObjeto),
        );
        expect(dibujos, findsWidgets);
        expect(
          find.descendant(of: dibujos, matching: find.byType(NoriVestida)),
          findsWidgets,
        );
        expect(
          enHoja(
            find.byWidgetPredicate(
              (w) =>
                  w is Icon &&
                  (w.icon == LucideIcons.crown || w.icon == LucideIcons.shirt),
            ),
          ),
          findsNothing,
        );
        // «Nada» conserva su icono.
        expect(
          find.descendant(
            of: dibujos,
            matching: find.byWidgetPredicate(
              (w) =>
                  w is Image &&
                  w.image is AssetImage &&
                  (w.image as AssetImage).assetName == 'assets/tienda/nada.png',
            ),
          ),
          findsOneWidget,
        );
      },
    );

    group('la hoja Comer con las seis comidas (T-079a)', () {
      /// Una comida tuya, en el inventario.
      Map<String, dynamic> comidaTuya(int id, String codigo, int cantidad) => {
        'cantidad': cantidad,
        'usuarioProductoId': id * 10,
        'equipado': false,
        'producto': {
          'productoId': id,
          'codigo': codigo,
          'nombre': codigo,
          'categoria': 'Consumible',
        },
      };

      /// Una comida a la venta, en el catálogo.
      Map<String, dynamic> comidaVenta(
        int id,
        String codigo,
        int precio, {
        List<Map<String, dynamic>>? ofertas,
      }) => {
        'productoId': id,
        'codigo': codigo,
        'nombre': codigo,
        'descripcion': '',
        'tipo': 'CONSUMIBLE',
        'categoria': 'Consumible',
        'precio': precio,
        'ofertas': ?ofertas,
      };

      /// Las claves de las tarjetas de la hoja Comer, en el orden en que salen.
      List<String> tarjetasEnOrden(WidgetTester tester) {
        final hoja = find.byKey(const ValueKey('hoja_zona_comer'));
        return [
          for (final w in tester.widgetList(
            find.descendant(
              of: hoja,
              matching: find.byWidgetPredicate(
                (w) =>
                    w.key is ValueKey<String> &&
                    (w.key as ValueKey<String>).value.startsWith('tarjeta_'),
              ),
            ),
          ))
            (w.key as ValueKey<String>).value,
        ];
      }

      testWidgets('«Hoy: 1 de 3» en la cabecera', (tester) async {
        backend.comidasHoy = 1;
        backend.comidasMaxDia = 3;
        await entrarEnLaPantalla(tester);
        await abrir(tester, 'Comer');

        expect(find.text('Hoy: 1 de 3'), findsOneWidget);
      });

      testWidgets('lo tuyo antes que lo de la venta, y cada grupo en el orden '
          'de la hoja', (tester) async {
        backend.extraInventario.addAll([comidaTuya(41, 'COMIDA_MIEL', 2)]);
        backend.extraCatalogo.addAll([
          comidaVenta(42, 'COMIDA_TURRON', 9),
          comidaVenta(41, 'COMIDA_MIEL', 12),
        ]);
        await entrarEnLaPantalla(tester);
        await abrir(tester, 'Comer');

        expect(tarjetasEnOrden(tester), [
          'tarjeta_COMIDA_BASICA',
          'tarjeta_COMIDA_MIEL',
          'tarjeta_COMIDA_BASICA#comprar',
          'tarjeta_COMIDA_TURRON#comprar',
          'tarjeta_COMIDA_MIEL#comprar',
        ]);
      });

      testWidgets('«Tienes 2» en una comida que tienes dos', (tester) async {
        backend.extraInventario.add(comidaTuya(41, 'COMIDA_MIEL', 2));
        await entrarEnLaPantalla(tester);
        await abrir(tester, 'Comer');

        expect(enLaHoja('Tienes 2'), findsOneWidget);
      });

      testWidgets('«Hasta el…» en una comida a la venta con fecha de fin', (
        tester,
      ) async {
        backend.extraCatalogo.add(
          comidaVenta(
            42,
            'COMIDA_TURRON',
            9,
            ofertas: [
              {'desde': '2020-01-01', 'hasta': '2099-12-31', 'precio': 9},
            ],
          ),
        );
        await entrarEnLaPantalla(tester);
        await abrir(tester, 'Comer');

        expect(find.textContaining('Hasta el'), findsWidgets);
      });

      testWidgets('tocar una tuya la da de comer con SU productoId', (
        tester,
      ) async {
        backend.extraInventario.add(comidaTuya(41, 'COMIDA_MIEL', 2));
        await entrarEnLaPantalla(tester);
        await abrir(tester, 'Comer');
        await tester.tap(find.byKey(const ValueKey('tarjeta_COMIDA_MIEL')));
        await tester.pump(const Duration(seconds: 1));

        expect(
          backend.peticiones,
          contains('POST /gamificacion/productos/usar/7/41'),
        );
      });

      testWidgets('con el tope lleno, no llama al backend y avisa', (
        tester,
      ) async {
        backend.comidasHoy = 3;
        backend.comidasMaxDia = 3;
        backend.extraInventario.add(comidaTuya(41, 'COMIDA_MIEL', 2));
        await entrarEnLaPantalla(tester);
        await abrir(tester, 'Comer');
        await tester.tap(find.byKey(const ValueKey('tarjeta_COMIDA_MIEL')));
        await tester.pump(const Duration(milliseconds: 400));

        expect(backend.peticiones.where((p) => p.contains('/usar/')), isEmpty);
        expect(
          find.text(
            lookupNordayCoreLocalizations(const Locale('es')).mascotaLleno(3),
          ),
          findsOneWidget,
        );
      });

      group('la reacción a la comida (T-079b)', () {
        const fraseMiel = 'Miel de flor… qué dulce eres conmigo.';
        const fraseGas = '¡Burbujas! Creo que… ¡hip!';

        testWidgets('dar miel: sale su frase y el disparo es de corazones', (
          tester,
        ) async {
          backend.codigoConsumido = 'COMIDA_MIEL';
          backend.extraInventario.add(comidaTuya(41, 'COMIDA_MIEL', 2));
          await entrarEnLaPantalla(tester);
          await abrir(tester, 'Comer');
          await tester.tap(find.byKey(const ValueKey('tarjeta_COMIDA_MIEL')));
          await tester.pump(const Duration(milliseconds: 300));

          expect(find.text(fraseMiel), findsOneWidget);
          expect(
            tester
                .widget<ParticulasComida>(find.byType(ParticulasComida))
                .disparo
                .value
                ?.tipo,
            ParticulaComida.corazones,
          );
          reiniciarEstadoComidaParaTest();
        });

        testWidgets('la frase se va a los 4 s', (tester) async {
          backend.codigoConsumido = 'COMIDA_MIEL';
          backend.extraInventario.add(comidaTuya(41, 'COMIDA_MIEL', 2));
          await entrarEnLaPantalla(tester);
          await abrir(tester, 'Comer');
          await tester.tap(find.byKey(const ValueKey('tarjeta_COMIDA_MIEL')));
          await tester.pump(const Duration(milliseconds: 300));
          await tester.pump(const Duration(seconds: 3));
          expect(find.text(fraseMiel), findsOneWidget);
          await tester.pump(const Duration(seconds: 2));
          expect(find.text(fraseMiel), findsNothing);
          reiniciarEstadoComidaParaTest();
        });

        testWidgets('manda la respuesta, no lo que se tocó: bayas, pero la '
            'respuesta dice agua con gas', (tester) async {
          backend.codigoConsumido = 'COMIDA_AGUA_GAS';
          await entrarEnLaPantalla(tester);
          await abrir(tester, 'Comer');
          await tester.tap(find.byKey(const ValueKey('tarjeta_COMIDA_BASICA')));
          await tester.pump(const Duration(milliseconds: 300));

          expect(find.text(fraseGas), findsOneWidget);
          expect(
            tester
                .widget<ParticulasComida>(find.byType(ParticulasComida))
                .disparo
                .value
                ?.tipo,
            ParticulaComida.burbujas,
          );
          reiniciarEstadoComidaParaTest();
        });

        testWidgets('un código desconocido: ni frase ni partículas', (
          tester,
        ) async {
          backend.codigoConsumido = 'COMIDA_NUEVA';
          await entrarEnLaPantalla(tester);
          await abrir(tester, 'Comer');
          await tester.tap(find.byKey(const ValueKey('tarjeta_COMIDA_BASICA')));
          await tester.pump(const Duration(milliseconds: 300));

          expect(find.byType(BurbujaContexto), findsNothing);
          expect(
            tester
                .widget<ParticulasComida>(find.byType(ParticulasComida))
                .disparo
                .value,
            isNull,
          );
          reiniciarEstadoComidaParaTest();
        });

        testWidgets('con «reducir movimiento» la frase sale y las partículas '
            'no pintan', (tester) async {
          backend.codigoConsumido = 'COMIDA_MIEL';
          backend.extraInventario.add(comidaTuya(41, 'COMIDA_MIEL', 2));
          await entrarEnLaPantalla(tester);
          await abrir(tester, 'Comer');
          await tester.tap(find.byKey(const ValueKey('tarjeta_COMIDA_MIEL')));
          await tester.pump(const Duration(milliseconds: 300));

          expect(find.text(fraseMiel), findsOneWidget);
          expect(
            find.descendant(
              of: find.byType(ParticulasComida),
              matching: find.byType(CustomPaint),
            ),
            findsNothing,
          );
          reiniciarEstadoComidaParaTest();
        });

        testWidgets('agua con gas: «Con hipo» bajo el nombre y Nori con hipo', (
          tester,
        ) async {
          SharedPreferences.setMockInitialValues({
            MascotaScreen.claveBarraDesplegada: true,
          });
          backend.codigoConsumido = 'COMIDA_AGUA_GAS';
          await entrarEnLaPantalla(tester);
          await abrir(tester, 'Comer');
          await tester.tap(find.byKey(const ValueKey('tarjeta_COMIDA_BASICA')));
          await tester.pump(const Duration(milliseconds: 300));
          await cerrar(tester);

          expect(find.text('Con hipo'), findsOneWidget);
          expect(
            tester
                .widget<MascotaAnimadaViva>(find.byType(MascotaAnimadaViva))
                .estadoComida,
            EstadoComida.hipo,
          );
          reiniciarEstadoComidaParaTest();
        });

        testWidgets('volver a abrir la pantalla dentro de los 10 min lo '
            'mantiene', (tester) async {
          SharedPreferences.setMockInitialValues({
            MascotaScreen.claveBarraDesplegada: true,
          });
          backend.codigoConsumido = 'COMIDA_AGUA_GAS';
          await entrarEnLaPantalla(tester);
          await abrir(tester, 'Comer');
          await tester.tap(find.byKey(const ValueKey('tarjeta_COMIDA_BASICA')));
          await tester.pump(const Duration(milliseconds: 300));
          await cerrar(tester);

          // El guardado en SharedPreferences va en tiempo real: se deja acabar.
          await tester.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 50)),
          );
          // Como si se cerrara la app y se volviera a abrir.
          reiniciarEstadoComidaParaTest();
          await entrarEnLaPantalla(tester);
          // Lo que hace la pantalla al cargar, con el reloj real (SharedPreferences
          // va en tiempo real, fuera de la zona de prueba).
          await tester.runAsync(() => cargarEstadoComida(7));
          await tester.pump();
          expect(find.text('Con hipo'), findsOneWidget);
          reiniciarEstadoComidaParaTest();
        });

        testWidgets('la pantalla de hoy no enseña frase', (tester) async {
          await montar(tester, disenoZona: false);
          await tester.tap(find.textContaining('Alimentar'));
          await tester.pump(const Duration(seconds: 1));

          expect(find.text('Bayas del bosque… saben a paseo.'), findsNothing);
          expect(find.byType(ParticulasComida), findsNothing);
        });
      });

      testWidgets('la pantalla de hoy sigue dando de comer COMIDA_BASICA', (
        tester,
      ) async {
        await montar(tester, disenoZona: false);
        await tester.tap(find.textContaining('Alimentar'));
        await tester.pump(const Duration(seconds: 1));

        expect(
          backend.peticiones,
          contains('POST /gamificacion/productos/usar/7/1'),
        );
      });
    });

    testWidgets('Vestir: tocar una de la tienda la prueba sin comprarla', (
      tester,
    ) async {
      await entrarEnLaPantalla(tester);
      await abrir(tester, 'Vestir');
      await tester.tap(enLaHoja('Gorro de lana'));
      await tester.pump(const Duration(milliseconds: 400));

      expect(vestidaEnEscena(tester)['Cabeza'], 'PRENDA_GORRO_LANA');
      expect(enLaHoja('Gorro de lana · 40 monedas'), findsOneWidget);
      expect(backend.peticiones.where((p) => p.contains('/comprar/')), isEmpty);
    });

    testWidgets('Vestir: «Dejar» quita la prueba', (tester) async {
      await entrarEnLaPantalla(tester);
      await abrir(tester, 'Vestir');
      await tester.tap(enLaHoja('Gorro de lana'));
      await tester.pump(const Duration(milliseconds: 400));
      await tester.tap(find.text('Dejar'));
      await tester.pump(const Duration(milliseconds: 400));

      expect(vestidaEnEscena(tester).containsKey('Cabeza'), isFalse);
      expect(find.text('Dejar'), findsNothing);
    });

    testWidgets('Vestir: «Comprar y poner» compra y equipa', (tester) async {
      await entrarEnLaPantalla(tester);
      await abrir(tester, 'Vestir');
      await tester.tap(enLaHoja('Gorro de lana'));
      await tester.pump(const Duration(milliseconds: 400));
      await tester.tap(find.byKey(const ValueKey('hoja_comprar')));
      await tester.pump(const Duration(seconds: 1));

      expect(
        backend.peticiones,
        contains('POST /gamificacion/productos/comprar/7/10'),
      );
      expect(
        backend.peticiones,
        contains('POST /gamificacion/productos/equipar/7/10'),
      );
    });

    testWidgets('Vestir: «Nada» desequipa lo puesto en ese sitio', (
      tester,
    ) async {
      aplicarPrendasEquipadas({'Cabeza': 'PRENDA_GORRO_NOEL'});
      await entrarEnLaPantalla(tester);
      await abrir(tester, 'Vestir');
      // La tarjeta de «Nada» dice «Nada» dos veces (nombre y estado): cualquiera
      // de los dos es la tarjeta.
      await tester.tap(enLaHoja('Nada').first);
      await tester.pump(const Duration(seconds: 1));

      expect(
        backend.peticiones,
        contains('POST /gamificacion/productos/desequipar/7/20'),
      );
    });

    testWidgets('Decorar: marca los sitios y tocar alfombra cambia la pestaña, '
        'con su «Nada» (ya sin «Pronto»)', (tester) async {
      await entrarEnLaPantalla(tester);
      await abrir(tester, 'Decorar');
      expect(find.byKey(const ValueKey('marca_alfombra')), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('casilla_alfombra')));
      await tester.pump(const Duration(milliseconds: 400));
      expect(enLaHoja('Pronto'), findsNothing);
      expect(enLaHoja('Nada'), findsWidgets);
    });

    /// Un objeto tuyo, en el inventario (la forma que manda el backend).
    Map<String, dynamic> enInventario(
      int id,
      String codigo,
      String categoria,
    ) => {
      'cantidad': 1,
      'usuarioProductoId': id * 10,
      'equipado': false,
      'producto': {
        'productoId': id,
        'codigo': codigo,
        'nombre': codigo,
        'categoria': categoria,
      },
    };

    /// Un objeto a la venta, en el catálogo.
    Map<String, dynamic> enCatalogo(
      int id,
      String codigo,
      String categoria,
      int precio,
    ) => {
      'productoId': id,
      'codigo': codigo,
      'nombre': codigo,
      'categoria': categoria,
      'precio': precio,
    };

    testWidgets('Decorar solo enseña las pestañas de las casillas con algo, '
        'en el orden de casillasCasa', (tester) async {
      // Puesto (sin estar en el inventario), a la venta y tuyo, en desorden.
      aplicarCasaEquipada(const {'cortina': 'OBJETO_CORTINA'});
      backend.extraCatalogo.add(
        enCatalogo(31, 'OBJETO_LAMPARA', 'lampara_leer', 300),
      );
      backend.extraCatalogo.add(enCatalogo(33, 'OBJETO_CAMA', 'cama', 500));
      backend.extraInventario.add(
        enInventario(34, 'OBJETO_MONSTERA', 'planta'),
      );
      await entrarEnLaPantalla(tester);
      await abrir(tester, 'Decorar');

      final hoja = tester.widget<HojaNori>(hojaNori);
      expect(hoja.pestanas.map((p) => p.id), [
        'planta',
        'lampara_leer',
        'cama',
        'cortina',
      ]);
      expect(hoja.pestanas.map((p) => p.nombre), [
        'Planta',
        'Lámpara de leer',
        'Cama',
        'Cortina',
      ]);
      // Empieza en la primera que sale: Planta, con lo tuyo.
      expect(hoja.pestanaInicial, 'planta');
      expect(find.textContaining('Monstera', findRichText: true), findsWidgets);
    });

    testWidgets('Decorar: el dibujo de cada tarjeta es la tarjeta del objeto, '
        'y el cuarto sigue con su imagen', (tester) async {
      aplicarCasaEquipada(const {'cortina': 'OBJETO_CORTINA'});
      backend.extraInventario.add(
        enInventario(34, 'OBJETO_MONSTERA', 'planta'),
      );
      await entrarEnLaPantalla(tester);
      await abrir(tester, 'Decorar');

      final enHoja = tester.widgetList<ObjetoCasa>(
        find.descendant(of: hojaNori, matching: find.byType(ObjetoCasa)),
      );
      expect(enHoja, isNotEmpty);
      expect(enHoja.every((o) => o.tarjeta), isTrue);
      final cuarto = tester.widget<CuartoNori>(find.byType(CuartoNori));
      expect((cuarto.piezas['cortina'] as ObjetoCasa).tarjeta, isFalse);
    });

    testWidgets('Decorar sin nada: solo sale Alfombra', (tester) async {
      await entrarEnLaPantalla(tester);
      await abrir(tester, 'Decorar');
      final hoja = tester.widget<HojaNori>(hojaNori);
      expect(hoja.pestanas.map((p) => p.id), ['alfombra']);
      expect(hoja.pestanas.single.nombre, 'Alfombra');
      expect(hoja.pestanaInicial, 'alfombra');
    });

    testWidgets('Decorar en alfombra: el borde de abajo de la casilla queda '
        'por encima de la hoja', (tester) async {
      await entrarEnLaPantalla(tester);
      await abrir(tester, 'Decorar');
      final marca = tester.getRect(
        find.byKey(const ValueKey('marca_alfombra')),
      );
      final arribaDeLaHoja = tester.getTopLeft(hojaNori).dy;
      expect(marca.bottom, lessThanOrEqualTo(arribaDeLaHoja));
    });

    testWidgets('tocar la planta en el cuarto cambia la pestaña a Planta', (
      tester,
    ) async {
      backend.extraInventario.add(
        enInventario(30, 'OBJETO_COJIN_GRANDE', 'alfombra'),
      );
      backend.extraCatalogo.add(
        enCatalogo(31, 'OBJETO_MONSTERA', 'planta', 300),
      );
      await entrarEnLaPantalla(tester);
      await abrir(tester, 'Decorar');
      expect(tester.widget<HojaNori>(hojaNori).pestanaInicial, 'alfombra');
      expect(find.byKey(const ValueKey('marca_alfombra')), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('casilla_planta')));
      await tester.pump(const Duration(milliseconds: 400));

      expect(tester.widget<HojaNori>(hojaNori).pestanaInicial, 'planta');
      expect(find.byKey(const ValueKey('marca_planta')), findsOneWidget);
      expect(find.byKey(const ValueKey('marca_alfombra')), findsNothing);
      expect(
        find.descendant(
          of: hojaNori,
          matching: find.textContaining('Monstera', findRichText: true),
        ),
        findsWidgets,
      );
    });

    testWidgets('una casilla sin pestaña (cama, sin productos) no se puede '
        'tocar', (tester) async {
      backend.extraCatalogo.add(
        enCatalogo(31, 'OBJETO_MONSTERA', 'planta', 300),
      );
      await entrarEnLaPantalla(tester);
      await abrir(tester, 'Decorar');
      expect(find.byKey(const ValueKey('casilla_planta')), findsOneWidget);
      expect(find.byKey(const ValueKey('casilla_cama')), findsNothing);
    });

    testWidgets('al cerrar Decorar desaparecen la marca y las áreas', (
      tester,
    ) async {
      await entrarEnLaPantalla(tester);
      await abrir(tester, 'Decorar');
      expect(find.byKey(const ValueKey('marca_alfombra')), findsOneWidget);
      expect(find.byKey(const ValueKey('casilla_alfombra')), findsOneWidget);

      await cerrar(tester);

      expect(find.byKey(const ValueKey('marca_alfombra')), findsNothing);
      expect(find.byKey(const ValueKey('casilla_alfombra')), findsNothing);
      expect(
        find.byKey(const ValueKey('capa_casillas_tocables')),
        findsNothing,
      );
    });

    testWidgets(
      'Decorar → alfombra: tocar un objeto tuyo lo pone en alfombra',
      (tester) async {
        backend.extraInventario.add(
          enInventario(30, 'OBJETO_COJIN_GRANDE', 'alfombra'),
        );
        await entrarEnLaPantalla(tester);
        await abrir(tester, 'Decorar');
        await tester.tap(find.byKey(const ValueKey('casilla_alfombra')));
        await tester.pump(const Duration(milliseconds: 400));
        await tester.tap(enLaHoja('Cojín grande'));
        await tester.pump(const Duration(seconds: 1));

        expect(
          backend.peticiones,
          contains('POST /gamificacion/productos/equipar/7/30'),
        );
      },
    );

    testWidgets(
      'Decorar → lampara_leer: tocar uno de la tienda lo prueba en la '
      'escena sin comprarlo',
      (tester) async {
        backend.extraCatalogo.add(
          enCatalogo(31, 'OBJETO_LAMPARA_PIE', 'lampara_leer', 300),
        );
        await entrarEnLaPantalla(tester);
        await abrir(tester, 'Decorar');
        await tester.tap(find.byKey(const ValueKey('casilla_lampara_leer')));
        await tester.pump(const Duration(milliseconds: 400));
        await tester.tap(enLaHoja('Lámpara de pie'));
        await tester.pump(const Duration(milliseconds: 400));

        final cuarto = tester.widget<CuartoNori>(find.byType(CuartoNori));
        expect(
          (cuarto.piezas['lampara_leer'] as ObjetoCasa).codigo,
          'OBJETO_LAMPARA_PIE',
        );
        expect(
          backend.peticiones.where((p) => p.contains('/comprar/')),
          isEmpty,
        );
      },
    );

    testWidgets('Decorar → lampara_leer: «Comprar y poner» compra y pone el '
        'objeto en lampara_leer', (tester) async {
      backend.saldo = 1000;
      backend.extraCatalogo.add(
        enCatalogo(31, 'OBJETO_LAMPARA_PIE', 'lampara_leer', 300),
      );
      await entrarEnLaPantalla(tester);
      await abrir(tester, 'Decorar');
      await tester.tap(find.byKey(const ValueKey('casilla_lampara_leer')));
      await tester.pump(const Duration(milliseconds: 400));
      await tester.tap(enLaHoja('Lámpara de pie'));
      await tester.pump(const Duration(milliseconds: 400));
      await tester.tap(find.byKey(const ValueKey('hoja_comprar')));
      await tester.pump(const Duration(seconds: 1));

      expect(
        backend.peticiones,
        contains('POST /gamificacion/productos/comprar/7/31'),
      );
      expect(
        backend.peticiones,
        contains('POST /gamificacion/productos/equipar/7/31'),
      );
      expect(casaEquipadaNotifier.value['lampara_leer'], 'OBJETO_LAMPARA_PIE');
    });

    testWidgets('Decorar → alfombra: «Nada» quita lo puesto en alfombra', (
      tester,
    ) async {
      aplicarCasaEquipada(const {'alfombra': 'OBJETO_COJIN_GRANDE'});
      backend.extraInventario.add(
        enInventario(30, 'OBJETO_COJIN_GRANDE', 'alfombra'),
      );
      await entrarEnLaPantalla(tester);
      await abrir(tester, 'Decorar');
      await tester.tap(find.byKey(const ValueKey('casilla_alfombra')));
      await tester.pump(const Duration(milliseconds: 400));
      await tester.tap(enLaHoja('Nada').first);
      await tester.pump(const Duration(seconds: 1));

      expect(
        backend.peticiones,
        contains('POST /gamificacion/productos/desequipar/7/30'),
      );
    });

    group('la habitación básica de serie al abrir el cuarto (T-112e)', () {
      /// Deja que acaben las cargas y las compras (SharedPreferences y la red
      /// falsa van en microtareas).
      Future<void> esperar(WidgetTester tester) async {
        for (var i = 0; i < 30; i++) {
          await tester.pump(const Duration(milliseconds: 100));
        }
      }

      const casillasBasicas = [
        'techo',
        'pared',
        'suelo',
        'ventana',
        'cortina',
        'cama',
        'libreria',
        'lampara_techo',
        'alfombra',
      ];

      /// El id de producto de cada básica: 101 para la primera, 102...
      int idDe(String casilla) => 101 + casillasBasicas.indexOf(casilla);

      /// Las nueve en el catálogo, a [precio], salvo las de [sin].
      void catalogo({int precio = 0, Set<String> sin = const {}}) {
        for (final e in piezasBasicasCuarto.entries) {
          if (sin.contains(e.key)) continue;
          backend.extraCatalogo.add({
            'productoId': idDe(e.key),
            'codigo': e.value,
            'nombre': e.value,
            'categoria': e.key,
            'precio': precio,
          });
        }
      }

      List<String> compras() => [
        for (final p in backend.peticiones)
          if (p.contains('/comprar/')) p,
      ];

      List<String> equipadas() => [
        for (final p in backend.peticiones)
          if (p.contains('/equipar/') && !p.contains('desequipar')) p,
      ];

      test('la constante: las nueve, en orden, con la alfombra de regalo', () {
        expect(piezasBasicasCuarto.keys.toList(), casillasBasicas);
        expect(piezasBasicasCuarto['alfombra'], codigoAlfombraRegalo);
        expect(piezasBasicasCuarto['cama'], 'OBJETO_CAMA_BASICA');
      });

      testWidgets('sin nada, compra las 9 en orden, las pone y deja la marca', (
        tester,
      ) async {
        catalogo();
        await montar(tester);
        await esperar(tester);

        expect(compras(), [
          for (final c in casillasBasicas)
            'POST /gamificacion/productos/comprar/7/${idDe(c)}',
        ]);
        expect(equipadas().length, 9);
        for (final e in piezasBasicasCuarto.entries) {
          expect(casaEquipadaNotifier.value[e.key], e.value, reason: e.key);
        }
        final prefs = await SharedPreferences.getInstance();
        expect(prefs.getBool('cuarto_basicas_7'), isTrue);
      });

      testWidgets('las que ya tiene no se compran (pero se ponen)', (
        tester,
      ) async {
        catalogo();
        backend.extraInventario.add({
          'cantidad': 1,
          'usuarioProductoId': 1500,
          'equipado': false,
          'producto': {
            'productoId': idDe('cama'),
            'codigo': 'OBJETO_CAMA_BASICA',
            'nombre': 'cama',
            'categoria': 'cama',
          },
        });
        await montar(tester);
        await esperar(tester);

        expect(compras().length, 8);
        expect(
          compras(),
          isNot(contains('POST /gamificacion/productos/comprar/7/106')),
        );
        expect(casaEquipadaNotifier.value['cama'], 'OBJETO_CAMA_BASICA');
        final prefs = await SharedPreferences.getInstance();
        expect(prefs.getBool('cuarto_basicas_7'), isTrue);
      });

      testWidgets('una casilla ocupada no se toca', (tester) async {
        catalogo();
        aplicarCasaEquipada(const {'cama': 'OBJETO_CAMA_OTRA'});
        await montar(tester);
        await esperar(tester);

        expect(compras().length, 9);
        expect(
          equipadas(),
          isNot(contains('POST /gamificacion/productos/equipar/7/106')),
        );
        expect(equipadas().length, 8);
        expect(casaEquipadaNotifier.value['cama'], 'OBJETO_CAMA_OTRA');
        final prefs = await SharedPreferences.getInstance();
        expect(prefs.getBool('cuarto_basicas_7'), isTrue);
      });

      testWidgets(
        'con una fuera del catálogo, sigue con las demás y sin marca',
        (tester) async {
          catalogo(sin: {'ventana'});
          await montar(tester);
          await esperar(tester);

          expect(compras().length, 8);
          expect(
            compras(),
            isNot(contains('POST /gamificacion/productos/comprar/7/104')),
          );
          final prefs = await SharedPreferences.getInstance();
          expect(prefs.getBool('cuarto_basicas_7'), isNull);
        },
      );

      testWidgets('con precio distinto de 0, no compra ni pone la marca', (
        tester,
      ) async {
        catalogo(precio: 50);
        await montar(tester);
        await esperar(tester);

        expect(compras(), isEmpty);
        final prefs = await SharedPreferences.getInstance();
        expect(prefs.getBool('cuarto_basicas_7'), isNull);
      });

      testWidgets('con la marca puesta, no hace ninguna llamada', (
        tester,
      ) async {
        SharedPreferences.setMockInitialValues({
          'cuarto_basicas_7': true,
          'cuarto_aviso_7': true,
        });
        catalogo();
        await montar(tester);
        await esperar(tester);

        expect(compras(), isEmpty);
        expect(equipadas(), isEmpty);
      });

      testWidgets('la marca vieja de la alfombra ya no cuenta', (tester) async {
        SharedPreferences.setMockInitialValues({
          'casa_alfombra_regalo_7': true,
        });
        catalogo();
        await montar(tester);
        await esperar(tester);

        expect(compras().length, 9);
        final prefs = await SharedPreferences.getInstance();
        expect(prefs.getBool('casa_alfombra_regalo_7'), isTrue);
      });

      testWidgets('si la compra falla, no hay marca ni aviso', (tester) async {
        backend.estadoAlComprar = 500;
        catalogo();
        await montar(tester);
        await esperar(tester);

        expect(equipadas(), isEmpty);
        final prefs = await SharedPreferences.getInstance();
        expect(prefs.getBool('cuarto_basicas_7'), isNull);
        expect(find.byType(SnackBar), findsNothing);
        expect(find.text('¡Nori estrena cuarto!'), findsNothing);
      });
    });

    group('el aviso «¡Nori estrena cuarto!» (T-112e)', () {
      const pantalla = Size(520, 1200);
      const titulo = '¡Nori estrena cuarto!';
      const boton = '¡A verlo!';

      Future<void> esperar(WidgetTester tester) async {
        for (var i = 0; i < 10; i++) {
          await tester.pump(const Duration(milliseconds: 100));
        }
      }

      Future<void> entrar(WidgetTester tester) async {
        await montar(tester, pantalla: pantalla);
        await esperar(tester);
      }

      /// Monta la pantalla con las animaciones apagadas o no y la letra a
      /// [escala]; sin esperar.
      Future<void> montarAviso(
        WidgetTester tester, {
        bool activa = true,
        bool sinAnimar = true,
        double escala = 1,
        Size tamano = pantalla,
      }) async {
        tester.view.physicalSize = tamano;
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        await tester.pumpWidget(
          MaterialApp(
            locale: const Locale('es'),
            localizationsDelegates:
                NordayCoreLocalizations.localizationsDelegates,
            supportedLocales: NordayCoreLocalizations.supportedLocales,
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(context).copyWith(
                disableAnimations: sinAnimar,
                textScaler: TextScaler.linear(escala),
              ),
              child: child!,
            ),
            home: Scaffold(
              body: MascotaScreen(
                usuarioId: _usuarioId,
                embebida: true,
                disenoZona: true,
                activa: activa,
              ),
            ),
          ),
        );
      }

      final botonesCuarto = ['Comer', 'Vestir', 'Decorar', 'Tienda'];

      testWidgets('con la marca de básicas y sin la del aviso, sale como '
          'tarjeta, con los botones debajo', (tester) async {
        SharedPreferences.setMockInitialValues({'cuarto_basicas_7': true});
        aplicarCasaEquipada(const {'cama': 'OBJETO_CAMA_BASICA'});
        publicarProgresoDia(hechos: 0, total: 3, fecha: DateTime(2026, 11, 30));
        await entrar(tester);

        final tarjeta = find.byKey(const ValueKey('aviso_cuarto'));
        expect(tarjeta, findsOneWidget);
        final superficie = tester.widget<SuperficieIdentidad>(tarjeta);
        expect(superficie.protagonista, isTrue);
        final cuartito = find.descendant(
          of: tarjeta,
          matching: find.byType(CuartoEnPequeno),
        );
        expect(cuartito, findsOneWidget);
        expect(
          tester.widget<CuartoEnPequeno>(cuartito).casa['cama'],
          'OBJETO_CAMA_BASICA',
        );
        for (final t in [titulo, boton]) {
          expect(
            find.descendant(of: tarjeta, matching: find.text(t)),
            findsOneWidget,
          );
        }
        expect(
          find.descendant(
            of: tarjeta,
            matching: find.textContaining('Ya tiene lo básico'),
          ),
          findsOneWidget,
        );
        // El fondo oscurecido.
        expect(
          find.byWidgetPredicate(
            (w) => w is ModalBarrier && w.color == Colors.black54,
          ),
          findsOneWidget,
        );
        // Debajo siguen los botones y la hoja plegada, pero no se tocan.
        // (El cuarto en pequeño de la tarjeta lleva otro CuartoNori dentro.)
        final cuarto = tester.widget<CuartoNori>(find.byType(CuartoNori).first);
        expect(cuarto.botones, isNotNull);
        expect(cuarto.hoja, isNotNull);
        for (final b in botonesCuarto) {
          expect(find.text(b), findsOneWidget, reason: b);
          expect(find.text(b).hitTestable(), findsNothing, reason: b);
        }
        // Sin la franja del día debajo (T-118).
        expect(find.textContaining('a oscuras'), findsNothing);
        // El título es un encabezado para el lector de pantalla.
        final semantica = tester.getSemantics(find.text(titulo));
        expect(semantica.getSemanticsData().flagsCollection.isHeader, isTrue);
      });

      testWidgets(
        '«¡A verlo!» la cierra, deja la marca y los botones se pueden tocar',
        (tester) async {
          SharedPreferences.setMockInitialValues({'cuarto_basicas_7': true});
          await entrar(tester);
          await tester.tap(find.text(boton));
          await esperar(tester);

          expect(find.text(titulo), findsNothing);
          for (final b in botonesCuarto) {
            expect(find.text(b).hitTestable(), findsOneWidget, reason: b);
          }
          final prefs = await SharedPreferences.getInstance();
          expect(prefs.getBool('cuarto_aviso_7'), isTrue);

          // Al volver a activar la pantalla, no vuelve.
          await montarAviso(tester, activa: false);
          await esperar(tester);
          await montarAviso(tester, activa: true);
          await esperar(tester);
          expect(find.text(titulo), findsNothing);
        },
      );

      testWidgets('«atrás» no la cierra y no deja marca', (tester) async {
        SharedPreferences.setMockInitialValues({'cuarto_basicas_7': true});
        await entrar(tester);
        expect(find.text(titulo), findsOneWidget);

        await tester.binding.handlePopRoute();
        await esperar(tester);

        expect(find.text(titulo), findsOneWidget);
        final prefs = await SharedPreferences.getInstance();
        expect(prefs.getBool('cuarto_aviso_7'), isNull);
      });

      testWidgets('con una ruta encima no sale; al quitarla y reactivar, sí', (
        tester,
      ) async {
        SharedPreferences.setMockInitialValues({'cuarto_basicas_7': true});
        await montarAviso(tester, activa: false);
        await esperar(tester);
        final navegador = Navigator.of(
          tester.element(find.byType(MascotaScreen)),
        );
        navegador.push(
          MaterialPageRoute<void>(builder: (_) => const Scaffold()),
        );
        await esperar(tester);

        await montarAviso(tester, activa: true);
        await esperar(tester);
        expect(find.text(titulo), findsNothing);
        expect(find.byKey(const ValueKey('aviso_cuarto')), findsNothing);

        navegador.pop();
        await esperar(tester);
        await montarAviso(tester, activa: false);
        await esperar(tester);
        await montarAviso(tester, activa: true);
        await esperar(tester);
        expect(find.text(titulo), findsOneWidget);
      });

      testWidgets('con «reducir movimiento» sale sin transición', (
        tester,
      ) async {
        SharedPreferences.setMockInitialValues({'cuarto_basicas_7': true});
        await montarAviso(tester);
        for (var i = 0; i < 40; i++) {
          await tester.pump(const Duration(milliseconds: 10));
          if (find
              .byKey(const ValueKey('aviso_cuarto'))
              .evaluate()
              .isNotEmpty) {
            break;
          }
        }
        final fundido = find.ancestor(
          of: find.byKey(const ValueKey('aviso_cuarto')),
          matching: find.byType(FadeTransition),
        );
        expect(tester.widget<FadeTransition>(fundido.first).opacity.value, 1.0);
      });

      testWidgets('con las animaciones, a los 150 ms la opacidad va por la '
          'mitad', (tester) async {
        SharedPreferences.setMockInitialValues({'cuarto_basicas_7': true});
        await montarAviso(tester, sinAnimar: false);
        for (var i = 0; i < 100; i++) {
          await tester.pump(const Duration(milliseconds: 10));
          if (find
              .byKey(const ValueKey('aviso_cuarto'))
              .evaluate()
              .isNotEmpty) {
            break;
          }
        }
        await tester.pump(const Duration(milliseconds: 150));
        final fundido = find.ancestor(
          of: find.byKey(const ValueKey('aviso_cuarto')),
          matching: find.byType(FadeTransition),
        );
        final opacidad = tester
            .widget<FadeTransition>(fundido.first)
            .opacity
            .value;
        expect(opacidad, greaterThan(0));
        expect(opacidad, lessThan(1));
      });

      for (final codigo in [
        'TEMA_PROFUNDIDAD',
        'TEMA_NEOTOKYO_PLUS',
        'TEMA_DULCE',
      ]) {
        testWidgets('letra grande en 360 × 640 con $codigo: sin excepciones', (
          tester,
        ) async {
          SharedPreferences.setMockInitialValues({'cuarto_basicas_7': true});
          aplicarIdentidadEquipada(codigo);
          await montarAviso(tester, escala: 2, tamano: const Size(360, 640));
          await esperar(tester);

          expect(find.byKey(const ValueKey('aviso_cuarto')), findsOneWidget);
          expect(tester.takeException(), isNull);
        });
      }

      testWidgets('con la marca del aviso, no sale', (tester) async {
        SharedPreferences.setMockInitialValues({
          'cuarto_basicas_7': true,
          'cuarto_aviso_7': true,
        });
        await entrar(tester);

        expect(find.text(titulo), findsNothing);
        expect(find.text('Comer'), findsOneWidget);
      });

      testWidgets('sin la marca de básicas, no sale', (tester) async {
        await entrar(tester);

        expect(find.text(titulo), findsNothing);
        expect(find.text('Comer'), findsOneWidget);
      });

      testWidgets('con una hoja abierta no se ve, y abrirla no lo marca', (
        tester,
      ) async {
        SharedPreferences.setMockInitialValues({'cuarto_basicas_7': true});
        peticionHojaNoriNotifier.value = const PeticionHojaNori(
          hoja: HojaPedida.vestir,
          sitio: 'Cabeza',
          codigo: 'PRENDA_GORRO_LANA',
          productoId: 10,
          precio: 40,
          nombre: 'Gorro de lana',
        );
        await entrar(tester);

        expect(find.byKey(const ValueKey('hoja_zona_vestir')), findsOneWidget);
        expect(find.text(titulo), findsNothing);
        expect(find.byKey(const ValueKey('aviso_cuarto')), findsNothing);
        final prefs = await SharedPreferences.getInstance();
        expect(prefs.getBool('cuarto_aviso_7'), isNull);

        // Al cerrar la hoja, el aviso sigue pendiente.
        await tester.tap(find.byKey(const ValueKey('hoja_cerrar')));
        await tester.pump(const Duration(milliseconds: 400));
        await tester.pump(const Duration(milliseconds: 400));
        expect(find.text(titulo), findsOneWidget);
      });
    });

    group('la petición de la tienda (T-069a2)', () {
      /// La pantalla de Nori sin dejar de ser la pestaña activa o no.
      Future<void> montarCon(
        WidgetTester tester, {
        required bool activa,
      }) async {
        tester.view.physicalSize = const Size(520, 900);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        await tester.pumpWidget(
          MaterialApp(
            locale: const Locale('es'),
            localizationsDelegates:
                NordayCoreLocalizations.localizationsDelegates,
            supportedLocales: NordayCoreLocalizations.supportedLocales,
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(context).copyWith(disableAnimations: true),
              child: child!,
            ),
            home: Scaffold(
              body: MascotaScreen(
                usuarioId: _usuarioId,
                embebida: true,
                disenoZona: true,
                activa: activa,
              ),
            ),
          ),
        );
        await asentar(tester);
      }

      testWidgets('una prenda: abre Vestir en su sitio con la prueba puesta, '
          'sin comprar', (tester) async {
        peticionHojaNoriNotifier.value = const PeticionHojaNori(
          hoja: HojaPedida.vestir,
          sitio: 'Cabeza',
          codigo: 'PRENDA_GORRO_LANA',
          productoId: 10,
          precio: 40,
          nombre: 'Gorro de lana',
        );
        await montar(tester);

        expect(find.byKey(const ValueKey('hoja_zona_vestir')), findsOneWidget);
        expect(vestidaEnEscena(tester)['Cabeza'], 'PRENDA_GORRO_LANA');
        expect(find.byKey(const ValueKey('hoja_comprar')), findsOneWidget);
        expect(peticionHojaNoriNotifier.value, isNull);
        expect(
          backend.peticiones.where((p) => p.contains('/comprar/')),
          isEmpty,
        );
      });

      testWidgets(
        'un objeto de alfombra: abre Decorar en alfombra con el objeto en '
        'la escena',
        (tester) async {
          peticionHojaNoriNotifier.value = const PeticionHojaNori(
            hoja: HojaPedida.decorar,
            sitio: 'alfombra',
            codigo: 'OBJETO_COJIN_GRANDE',
            productoId: 30,
            precio: 300,
            nombre: 'Cojín grande',
          );
          await montar(tester);

          expect(
            find.byKey(const ValueKey('hoja_zona_decorar')),
            findsOneWidget,
          );
          final cuarto = tester.widget<CuartoNori>(find.byType(CuartoNori));
          expect(
            (cuarto.piezas['alfombra'] as ObjetoCasa).codigo,
            'OBJETO_COJIN_GRANDE',
          );
          expect(
            backend.peticiones.where((p) => p.contains('/comprar/')),
            isEmpty,
          );
        },
      );

      testWidgets('un objeto de planta: abre Decorar en Planta con la prueba '
          'puesta', (tester) async {
        backend.extraCatalogo.add(
          enCatalogo(31, 'OBJETO_MONSTERA', 'planta', 300),
        );
        backend.extraCatalogo.add(enCatalogo(33, 'OBJETO_CAMA', 'cama', 500));
        peticionHojaNoriNotifier.value = const PeticionHojaNori(
          hoja: HojaPedida.decorar,
          sitio: 'planta',
          codigo: 'OBJETO_MONSTERA',
          productoId: 31,
          precio: 300,
          nombre: 'Monstera',
        );
        await montar(tester);

        expect(find.byKey(const ValueKey('hoja_zona_decorar')), findsOneWidget);
        expect(find.byKey(const ValueKey('hoja_comprar')), findsOneWidget);
        expect(peticionHojaNoriNotifier.value, isNull);
        expect(
          backend.peticiones.where((p) => p.contains('/comprar/')),
          isEmpty,
        );
      });

      testWidgets('con la pantalla inactiva no la atiende; al activarse, sí', (
        tester,
      ) async {
        peticionHojaNoriNotifier.value = const PeticionHojaNori(
          hoja: HojaPedida.vestir,
          sitio: 'Cabeza',
          codigo: 'PRENDA_GORRO_LANA',
          productoId: 10,
          precio: 40,
          nombre: 'Gorro de lana',
        );
        await montarCon(tester, activa: false);
        expect(find.byKey(const ValueKey('hoja_zona_vestir')), findsNothing);
        expect(peticionHojaNoriNotifier.value, isNotNull);

        await montarCon(tester, activa: true);
        expect(find.byKey(const ValueKey('hoja_zona_vestir')), findsOneWidget);
        expect(peticionHojaNoriNotifier.value, isNull);
      });

      testWidgets('con la pantalla ya abierta, una petición nueva la atiende', (
        tester,
      ) async {
        await montar(tester);
        expect(find.byKey(const ValueKey('hoja_zona_vestir')), findsNothing);

        peticionHojaNoriNotifier.value = const PeticionHojaNori(
          hoja: HojaPedida.vestir,
          sitio: 'Cabeza',
          codigo: 'PRENDA_GORRO_LANA',
          productoId: 10,
          precio: 40,
          nombre: 'Gorro de lana',
        );
        await asentar(tester);

        expect(find.byKey(const ValueKey('hoja_zona_vestir')), findsOneWidget);
        expect(vestidaEnEscena(tester)['Cabeza'], 'PRENDA_GORRO_LANA');
      });

      testWidgets('el botón Tienda abre el escaparate, con la vuelta a Nori', (
        tester,
      ) async {
        await entrarEnLaPantalla(tester);
        await tester.tap(find.text('Tienda'));
        await asentar(tester);

        final tienda = tester.widget<TiendaScreen>(find.byType(TiendaScreen));
        expect(tienda.escaparate, isTrue);
        expect(tienda.alIrANori, isNotNull);
      });
    });

    for (final boton in ['Comer', 'Vestir', 'Decorar']) {
      testWidgets('en 360 × 640, con $boton abierta, sin excepciones', (
        tester,
      ) async {
        await montar(tester, pantalla: const Size(360, 640));
        await abrir(tester, boton);
        expect(tester.takeException(), isNull);
        expect(hojaNori, findsOneWidget);
      });
    }
  });

  group('la hoja plegada, sin la franja del día (T-118)', () {
    /// Las frases del momento que la franja pintaba, en cada identidad.
    const frases = {
      'TEMA_PROFUNDIDAD': [
        'Nori mira el cielo: tu constelación de hoy aún está a oscuras.',
        '¡Constelación completa! Nori no para de mirarla.',
        'Nori ha contado las estrellas de tu constelación: ¡falta una!',
        'Nori ha contado las estrellas de tu constelación: ¡faltan 2!',
      ],
      'TEMA_NEOTOKYO_PLUS': [
        'Nori espera en la ventana: la ciudad aún está apagada.',
        '¡Toda la ciudad encendida! Nori está que no cabe en sí.',
        'Nori ha visto encenderse otra ventana. ¡Falta una!',
        'Nori ha visto encenderse otra ventana. ¡Faltan 2!',
      ],
      'TEMA_DULCE': [
        'Nori ha dejado el jarrón listo para el ramo de hoy.',
        '¡Ramo completo! Nori lo ha puesto en la ventana.',
        'Nori ha puesto otra flor en el ramo. ¡Falta una!',
        'Nori ha puesto otra flor en el ramo. ¡Faltan 2!',
      ],
    };

    for (final e in frases.entries) {
      for (final caso in const [(hechos: 0, total: 3), (hechos: 1, total: 3)]) {
        testWidgets('${e.key} con ${caso.hechos} de ${caso.total}: ni '
            '«Ver mis hábitos» ni frase, y la hoja sigue', (tester) async {
          aplicarIdentidadEquipada(e.key);
          publicarProgresoDia(
            hechos: caso.hechos,
            total: caso.total,
            fecha: DateTime(2026, 11, 30),
          );
          await montar(tester);
          expect(find.text('Ver mis hábitos'), findsNothing);
          for (final frase in e.value) {
            expect(find.text(frase), findsNothing);
          }
          expect(
            find.text('Hoy no tienes hábitos. Nori descansa contigo.'),
            findsNothing,
          );
          final hoja = find.byKey(const ValueKey('hoja_plegada'));
          expect(hoja, findsOneWidget);
          expect(tester.getSize(hoja).height, greaterThan(0));
        });
      }
    }
  });

  group('la barra de arriba, plegable (T-154b)', () {
    final pastilla = find.ancestor(
      of: find.text('Pepa'),
      matching: find.byType(GestureDetector),
    );
    final recoger = find.ancestor(
      of: find.byIcon(LucideIcons.chevronUp),
      matching: find.byType(GestureDetector),
    );

    Future<void> tocar(WidgetTester tester, Finder f) async {
      await tester.tap(f.first);
      await asentar(tester);
    }

    Future<bool?> guardado() async {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getBool(MascotaScreen.claveBarraDesplegada);
    }

    testWidgets('sin la clave sale plegada: el nombre y las monedas', (
      tester,
    ) async {
      await montar(tester);
      expect(find.text('Pepa'), findsOneWidget);
      expect(find.text('42'), findsOneWidget);
      expect(find.byIcon(LucideIcons.chevronDown), findsOneWidget);
      expect(find.text('Nivel 2'), findsNothing);
      expect(find.byIcon(LucideIcons.pencil), findsNothing);
    });

    testWidgets('tocar la pastilla despliega y «▴» recoge, y lo guarda', (
      tester,
    ) async {
      await montar(tester);
      await tocar(tester, pastilla);
      expect(find.text('Nivel 2'), findsOneWidget);
      expect(find.text('5/20 XP'), findsOneWidget);
      expect(find.byIcon(LucideIcons.pencil), findsOneWidget);
      expect(await tester.runAsync(guardado), isTrue);

      await tocar(tester, recoger);
      expect(find.text('Nivel 2'), findsNothing);
      expect(find.byIcon(LucideIcons.pencil), findsNothing);
      expect(await tester.runAsync(guardado), isFalse);
    });

    testWidgets('con la clave a true al entrar, sale desplegada', (
      tester,
    ) async {
      SharedPreferences.setMockInitialValues({
        MascotaScreen.claveBarraDesplegada: true,
      });
      await montar(tester);
      expect(find.text('Nivel 2'), findsOneWidget);
      expect(find.byIcon(LucideIcons.chevronUp), findsOneWidget);
    });

    testWidgets('sin apodo, la pastilla dice Nori', (tester) async {
      backend.nombre = '';
      await montar(tester);
      expect(find.text('Nori'), findsOneWidget);
    });

    testWidgets('plegada, la pastilla no abre el renombrado', (tester) async {
      await montar(tester);
      await tocar(tester, pastilla);
      expect(find.text('Ponle nombre'), findsNothing);
      expect(find.text('Nivel 2'), findsOneWidget);
    });

    for (final (nombre, toque) in [
      ('el nombre', find.text('Pepa')),
      ('el lápiz', find.byIcon(LucideIcons.pencil)),
    ]) {
      testWidgets('desplegada, tocar $nombre abre el renombrado', (
        tester,
      ) async {
        SharedPreferences.setMockInitialValues({
          MascotaScreen.claveBarraDesplegada: true,
        });
        await montar(tester);
        expect(find.text('Ponle nombre'), findsNothing);
        await tester.tap(toque);
        await asentar(tester);
        expect(find.text('Ponle nombre'), findsWidgets);
      });
    }

    testWidgets('el lector de pantalla: Mostrar/Ocultar nivel y expanded', (
      tester,
    ) async {
      final semantica = tester.ensureSemantics();
      await montar(tester);
      expect(
        tester.getSemantics(find.bySemanticsLabel('Mostrar nivel')),
        isSemantics(isButton: true, hasExpandedState: true, isExpanded: false),
      );
      expect(tester.getSize(pastilla.first).height, greaterThanOrEqualTo(48));
      expect(tester.getSize(pastilla.first).width, greaterThanOrEqualTo(48));
      await tocar(tester, pastilla);
      expect(
        tester.getSemantics(find.bySemanticsLabel('Ocultar nivel')),
        isSemantics(isButton: true, hasExpandedState: true, isExpanded: true),
      );
      expect(tester.getSize(recoger.first).height, greaterThanOrEqualTo(48));
      expect(tester.getSize(recoger.first).width, greaterThanOrEqualTo(48));
      semantica.dispose();
    });

    testWidgets('en inglés: Show level', (tester) async {
      final semantica = tester.ensureSemantics();
      await montar(tester, idioma: 'en');
      expect(find.bySemanticsLabel('Show level'), findsOneWidget);
      semantica.dispose();
    });

    for (final codigo in [
      'TEMA_PROFUNDIDAD',
      'TEMA_NEOTOKYO_PLUS',
      'TEMA_DULCE',
    ]) {
      for (final desplegada in [false, true]) {
        testWidgets('letra a 2× en 360 × 640, $codigo, '
            '${desplegada ? 'desplegada' : 'plegada'}: sin desbordes', (
          tester,
        ) async {
          aplicarIdentidadEquipada(codigo);
          SharedPreferences.setMockInitialValues({
            MascotaScreen.claveBarraDesplegada: desplegada,
          });
          tester.view.physicalSize = const Size(360, 640);
          tester.view.devicePixelRatio = 1;
          addTearDown(tester.view.reset);
          await tester.pumpWidget(
            MaterialApp(
              locale: const Locale('es'),
              localizationsDelegates:
                  NordayCoreLocalizations.localizationsDelegates,
              supportedLocales: NordayCoreLocalizations.supportedLocales,
              builder: (context, child) => MediaQuery(
                data: MediaQuery.of(context).copyWith(
                  disableAnimations: true,
                  textScaler: const TextScaler.linear(2),
                ),
                child: child!,
              ),
              home: Scaffold(
                body: MascotaScreen(
                  usuarioId: _usuarioId,
                  embebida: true,
                  disenoZona: true,
                ),
              ),
            ),
          );
          await asentar(tester);
          expect(tester.takeException(), isNull);
          expect(find.byType(CuartoNori), findsOneWidget);
        });
      }
    }
  });

  group('en 360 × 640, en las tres identidades', () {
    for (final codigo in [
      'TEMA_PROFUNDIDAD',
      'TEMA_NEOTOKYO_PLUS',
      'TEMA_DULCE',
    ]) {
      for (final caso in const [
        (hechos: 0, total: 3),
        (hechos: 1, total: 3),
        (hechos: 3, total: 3),
        (hechos: 0, total: 0),
      ]) {
        testWidgets('$codigo con ${caso.hechos} de ${caso.total}, sin '
            'excepciones ni desbordes', (tester) async {
          aplicarIdentidadEquipada(codigo);
          publicarProgresoDia(
            hechos: caso.hechos,
            total: caso.total,
            fecha: DateTime(2026, 11, 30),
          );
          aplicarCasaEquipada(const {'alfombra': 'OBJETO_ALFOMBRA_REDONDA'});
          await montar(
            tester,
            alCompartir: (_) async {},
            pantalla: const Size(360, 640),
          );
          expect(tester.takeException(), isNull);
          expect(find.byType(CuartoNori), findsOneWidget);
        });
      }
    }
  });
}
