import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:norday_flutter_core/l10n/norday_core_localizations.dart';
import 'package:norday_flutter_core/l10n/mensajes_error.dart';
import 'package:norday_flutter_core/models/cuarto_nori.dart';
import 'package:norday_flutter_core/widgets/esqueleto_cuarto.dart';
import 'package:norday_flutter_core/services/api_error.dart';
import 'package:norday_flutter_core/widgets/skeleton.dart';
import 'package:norday_flutter_core/models/manifiesto_arte.dart';
import 'package:norday_flutter_core/screens/mascota_screen.dart';
import 'package:norday_flutter_core/models/escaparate_tienda.dart';
import 'package:norday_flutter_core/screens/recetario_screen.dart';
import 'package:norday_flutter_core/screens/tienda_screen.dart';
import 'package:norday_flutter_core/services/api_service_core.dart';
import 'package:norday_flutter_core/services/arte_prendas_service.dart';
import 'package:norday_flutter_core/services/manifiesto_compartido.dart';
import 'package:norday_flutter_core/theme/app_theme.dart';
import 'package:norday_flutter_core/theme/casa_nori.dart';
import 'package:norday_flutter_core/theme/mascota_assets.dart';
import 'package:norday_flutter_core/theme/mascota_refresh.dart';
import 'package:norday_flutter_core/theme/paleta_cuarto.dart';
import 'package:norday_flutter_core/theme/prendas.dart';
import 'package:norday_flutter_core/theme/identidades_paleta.dart';
import 'package:norday_flutter_core/theme/progreso_dia.dart';
import 'package:norday_flutter_core/theme/comidas.dart';
import 'package:norday_flutter_core/theme/estado_comida.dart';
import 'package:norday_flutter_core/widgets/ayuda_campo.dart';
import 'package:norday_flutter_core/widgets/barra_progreso.dart';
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
import 'package:norday_flutter_core/widgets/tarjeta_nori.dart';
import 'package:norday_flutter_core/widgets/tarjeta_novedad.dart';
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

  /// Si es true, `/mascota/...` responde 500 (T-179).
  bool mascotaCaida = false;

  /// Si no es null, comprar responde con este código.
  int? estadoAlComprar;

  /// Los objetos de la casa (T-068b2) que se suman al inventario y al
  /// catálogo: lo que cada test necesita.
  final List<Map<String, dynamic>> extraInventario = [];
  final List<Map<String, dynamic>> extraCatalogo = [];

  /// Las comidas de hoy y el tope del día que manda `/mascota` (T-079a).
  int comidasHoy = 0;
  int? comidasMaxDia;

  /// Si responde el recetario: 2 probadas de 6 (T-159).
  bool conRecetario = false;

  /// Cuántas comidas probadas dice el recetario (T-207).
  int probadasRecetario = 2;

  /// Cuánta `COMIDA_BASICA` tienes (T-155: con 0, la hoja Comer va vacía).
  int cantidadComida = 3;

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
    if (ruta.startsWith('/mascota/') && mascotaCaida) {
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
          'cantidad': cantidadComida,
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
    if (conRecetario && ruta == '/gamificacion/recetario/$_usuarioId') {
      return _json([
        for (var i = 0; i < 6; i++)
          {
            'codigo': 'COMIDA_$i',
            'nombre': 'Comida $i',
            'probada': i < probadasRecetario,
            'primeraVez': i < probadasRecetario ? '2026-12-03T12:00:00Z' : null,
            'veces': i < probadasRecetario ? 3 : 0,
            'aLaVenta': true,
          },
      ]);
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
  final descomprimirDeFabrica = MascotaScreen.descomprimirImagen;

  setUp(() {
    // Leer un fichero de verdad no acaba dentro de un testWidgets: por defecto
    // descomprimir es inmediato (los tests de la entrada lo controlan).
    MascotaScreen.descomprimirImagen = (_, _) async {};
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
    MascotaScreen.cargarCasillas = CasillasCuarto.cargar;
    MascotaScreen.descomprimirImagen = descomprimirDeFabrica;
    reiniciarManifiestoParaTest();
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
    ValueChanged<bool>? alCambiarHojaAbierta,
    bool activa = true,
    bool sinAnimar = true,
    Widget? ayudaAnimo,
    Future<bool> Function(String id)? intentarPista,
    void Function(String id)? cerrarPista,
    Future<File?> Function(String ruta)? imagenArte,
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
          data: MediaQuery.of(context).copyWith(disableAnimations: sinAnimar),
          child: child!,
        ),
        home: Scaffold(
          body: MascotaScreen(
            usuarioId: _usuarioId,
            embebida: true,
            disenoZona: disenoZona,
            alCompartir: alCompartir,
            activa: activa,
            alCambiarHojaAbierta: alCambiarHojaAbierta,
            ayudaAnimo: ayudaAnimo,
            intentarPista: intentarPista,
            cerrarPista: cerrarPista,
            imagenArte: imagenArte,
          ),
        ),
      ),
    );
    await asentar(tester);
  }

  group('el cuarto se abre entero (T-241)', () {
    const rutaVentana = 'objetos/ventana_y.webp';
    final escena = find.byKey(const ValueKey('escena_cuarto'));

    double opacidad(WidgetTester tester) => tester
        .widget<Opacity>(
          find.descendant(of: escena, matching: find.byType(Opacity)).first,
        )
        .opacity;

    void prepararArte() {
      // Que la recarga de la pantalla no pise el manifiesto de prueba.
      servicioManifiesto = () => throw StateError('sin servicio');
      manifiestoArteNotifier.value = ManifiestoArte.fromJson({
        'version': 1,
        'objetos': {
          'OBJETO_VENTANA_Y': {'sitio': 'ventana', 'imagen': rutaVentana},
        },
      });
      aplicarCasaEquipada(const {'ventana': 'OBJETO_VENTANA_Y'});
    }

    File fichero() {
      final carpeta = Directory.systemTemp.createTempSync('entrada_');
      addTearDown(() => carpeta.deleteSync(recursive: true));
      return File('${carpeta.path}/v.webp')..writeAsBytesSync(const [0, 1]);
    }

    tearDown(ArtePrendasService.vaciarEncontradas);

    testWidgets('con todo ya en la caché común, se ve en el primer pump', (
      tester,
    ) async {
      prepararArte();
      ArtePrendasService.registrarEncontrada(rutaVentana, fichero());
      final pedidas = <String>[];
      tester.view.physicalSize = const Size(520, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('es'),
          localizationsDelegates:
              NordayCoreLocalizations.localizationsDelegates,
          supportedLocales: NordayCoreLocalizations.supportedLocales,
          home: Scaffold(
            body: MascotaScreen(
              usuarioId: _usuarioId,
              embebida: true,
              disenoZona: true,
              imagenArte: (r) {
                pedidas.add(r);
                return Completer<File?>().future;
              },
            ),
          ),
        ),
      );
      // Ya cargada la pantalla: la primera vez que se pinta el cuarto.
      await asentar(tester);
      expect(escena, findsOneWidget);
      expect(opacidad(tester), 1.0);
    });

    testWidgets('con una pieza que tarda: velado y, al llegar, fundido', (
      tester,
    ) async {
      prepararArte();
      final llega = Completer<File?>();
      await montar(tester, sinAnimar: false, imagenArte: (_) => llega.future);
      expect(opacidad(tester), 0.0);
      // Los botones no se velan.
      expect(find.byType(CuartoNori), findsOneWidget);
      llega.complete(fichero());
      await tester.pump();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 125));
      final medias = opacidad(tester);
      expect(medias, greaterThan(0.0));
      expect(medias, lessThan(1.0));
      await tester.pump(const Duration(milliseconds: 200));
      expect(opacidad(tester), 1.0);
    });

    testWidgets('con una pieza que no llega nunca, a los 1,5 s se enseña', (
      tester,
    ) async {
      prepararArte();
      await montar(tester, imagenArte: (_) => Completer<File?>().future);
      // `montar` ya ha dejado pasar 0,5 s.
      expect(opacidad(tester), 0.0);
      await tester.pump(const Duration(milliseconds: 900));
      expect(opacidad(tester), 0.0);
      await tester.pump(const Duration(milliseconds: 200));
      await tester.pump(const Duration(milliseconds: 50));
      expect(opacidad(tester), 1.0);
    });

    testWidgets('con reducir movimiento, aparece de golpe', (tester) async {
      prepararArte();
      final llega = Completer<File?>();
      await montar(tester, imagenArte: (_) => llega.future);
      expect(opacidad(tester), 0.0);
      llega.complete(fichero());
      await tester.pump();
      await tester.pump();
      expect(opacidad(tester), 1.0);
    });

    testWidgets(
      'con el fichero ya encontrado, velado hasta que se descomprime',
      (tester) async {
        prepararArte();
        ArtePrendasService.registrarEncontrada(rutaVentana, fichero());
        final descomprimida = Completer<void>();
        MascotaScreen.descomprimirImagen = (_, _) => descomprimida.future;
        await montar(tester, imagenArte: (_) => Completer<File?>().future);
        // El fichero está, pero aún no se puede pintar entero.
        expect(opacidad(tester), 0.0);
        descomprimida.complete();
        await tester.pump();
        await tester.pump();
        expect(opacidad(tester), 1.0);
      },
    );

    testWidgets(
      'descomprime con la misma clave con la que la pinta ObjetoCasa',
      (tester) async {
        prepararArte();
        final f = fichero();
        final pedidas = <ImageProvider>[];
        MascotaScreen.descomprimirImagen = (imagen, _) async =>
            pedidas.add(imagen);
        // El mismo fichero para la entrada y para ObjetoCasa, que así se pinta.
        await montar(tester, imagenArte: (_) async => f);
        expect(opacidad(tester), 1.0);
        final pintadas = [
          for (final i in tester.widgetList<Image>(
            find.descendant(
              of: find.byType(ObjetoCasa),
              matching: find.byType(Image),
            ),
          ))
            i.image,
        ];
        expect(pintadas, isNotEmpty);
        expect(pedidas, isNotEmpty);
        // Si no coincidiera (otro ancho), la caché no la reconocería y se
        // volvería a descomprimir al pintar: la pieza saldría tarde.
        for (final p in pintadas) {
          expect(pedidas, contains(p));
        }
      },
    );

    testWidgets(
      'una imagen que no se puede descomprimir no deja el cuarto velado',
      (tester) async {
        prepararArte();
        ArtePrendasService.registrarEncontrada(rutaVentana, fichero());
        MascotaScreen.descomprimirImagen = (_, _) async =>
            throw StateError('imagen rota');
        await montar(tester, imagenArte: (_) => Completer<File?>().future);
        expect(opacidad(tester), 1.0);
      },
    );

    testWidgets(
      'las prendas, con la misma clave con la que las pinta NoriVestida',
      (tester) async {
        servicioManifiesto = () => throw StateError('sin servicio');
        manifiestoArteNotifier.value = ManifiestoArte.fromJson({
          'version': 1,
          'prendas': {
            'PRENDA_GORRO': {
              'sitio': 'cabeza',
              'fases': ['cria'],
              'imagenes': {'cria': 'prendas/gorro_cria.webp'},
            },
          },
        });
        aplicarPrendasEquipadas(const {'Cabeza': 'PRENDA_GORRO'});
        final f = fichero();
        ArtePrendasService.registrarEncontrada('prendas/gorro_cria.webp', f);
        final pedidas = <ImageProvider>[];
        final descomprimida = Completer<void>();
        MascotaScreen.descomprimirImagen = (imagen, _) {
          pedidas.add(imagen);
          return descomprimida.future;
        };
        await montar(tester, imagenArte: (_) async => f);
        // El fichero de la prenda está, pero aún no se puede pintar entero.
        expect(opacidad(tester), 0.0);
        descomprimida.complete();
        await tester.pump();
        await tester.pump();
        expect(opacidad(tester), 1.0);
        final pintadas = [
          for (final i in tester.widgetList<Image>(
            find.descendant(
              of: find.byType(NoriVestida),
              matching: find.byKey(const ValueKey('prenda_Cabeza')),
            ),
          ))
            i.image,
        ];
        expect(pintadas, hasLength(1));
        expect(pedidas, contains(pintadas.single));
      },
    );

    testWidgets('después de la primera vez no se vuelve a esperar', (
      tester,
    ) async {
      prepararArte();
      final llega = Completer<File?>();
      await montar(tester, imagenArte: (_) => llega.future);
      llega.complete(fichero());
      await tester.pump();
      await tester.pump();
      expect(opacidad(tester), 1.0);
      aplicarCasaEquipada(const {'ventana': 'OTRO_NO_CONOCIDO'});
      await asentar(tester);
      expect(opacidad(tester), 1.0);
    });
  });

  group('pistas de la primera vez (T-207)', () {
    final pista = find.byKey(const ValueKey('pista_cuarto'));
    final pistaComida = find.byKey(const ValueKey('pista_primera_comida'));
    late List<String> pedidas;
    late List<String> cerradas;

    Future<bool> si(String id) async {
      pedidas.add(id);
      return true;
    }

    Future<bool> no(String id) async {
      pedidas.add(id);
      return false;
    }

    setUp(() {
      pedidas = [];
      cerradas = [];
    });

    testWidgets('al entrar sale la del cuarto; tocarla la quita y avisa', (
      tester,
    ) async {
      await montar(tester, intentarPista: si, cerrarPista: cerradas.add);
      expect(pedidas, ['cuarto']);
      expect(pista, findsOneWidget);
      expect(find.byType(BurbujaContexto), findsWidgets);
      await tester.tap(pista);
      await tester.pump();
      expect(pista, findsNothing);
      expect(cerradas, ['cuarto']);
    });

    testWidgets('abrir una hoja la quita', (tester) async {
      await montar(tester, intentarPista: si, cerrarPista: cerradas.add);
      expect(pista, findsOneWidget);
      await tester.tap(find.text('Vestir'));
      await tester.pump(const Duration(milliseconds: 400));
      expect(pista, findsNothing);
      expect(cerradas, ['cuarto']);
    });

    testWidgets('si la app dice que no, no sale', (tester) async {
      await montar(tester, intentarPista: no, cerrarPista: cerradas.add);
      expect(pedidas, ['cuarto']);
      expect(pista, findsNothing);
      expect(cerradas, isEmpty);
    });

    testWidgets('sin intentarPista no sale nada y nada falla', (tester) async {
      await montar(tester);
      expect(pista, findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('primera comida con el libro a 0: se pide y sale', (
      tester,
    ) async {
      backend.conRecetario = true;
      backend.probadasRecetario = 0;
      await montar(
        tester,
        intentarPista: (id) async {
          pedidas.add(id);
          return id == PistasCuarto.primeraComida;
        },
        cerrarPista: cerradas.add,
      );
      await tester.tap(find.text('Comer'));
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pump(const Duration(milliseconds: 400));
      await tester.tap(find.byKey(const ValueKey('tarjeta_COMIDA_BASICA')));
      await masticar(tester);
      expect(pedidas, contains('primera_comida'));
      expect(pistaComida, findsOneWidget);
      expect(
        tester.getBottomLeft(pistaComida).dy,
        lessThanOrEqualTo(
          tester
              .getTopLeft(find.byKey(const ValueKey('hoja_libro_comidas')))
              .dy,
        ),
      );
      await tester.ensureVisible(pistaComida);
      await tester.pump();
      await tester.tap(pistaComida);
      await tester.pump();
      expect(pistaComida, findsNothing);
      expect(cerradas, ['primera_comida']);
    });

    testWidgets('con el libro a 1, la de la comida ni se pide', (tester) async {
      backend.conRecetario = true;
      backend.probadasRecetario = 1;
      await montar(tester, intentarPista: no, cerrarPista: cerradas.add);
      await tester.tap(find.text('Comer'));
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pump(const Duration(milliseconds: 400));
      await tester.tap(find.byKey(const ValueKey('tarjeta_COMIDA_BASICA')));
      await masticar(tester);
      expect(pedidas, isNot(contains('primera_comida')));
      expect(pistaComida, findsNothing);
    });
  });

  group('con disenoZona: false, la pantalla de hoy', () {
    testWidgets('no hay escena y sale el botón de alimentar de siempre', (
      tester,
    ) async {
      await montar(tester, disenoZona: false);
      expect(find.textContaining('Alimentar'), findsOneWidget);
    });
  });

  group('con disenoZona: true', () {
    testWidgets('la barra de XP es la BarraProgreso del cuarto (T-182b)', (
      tester,
    ) async {
      SharedPreferences.setMockInitialValues({
        MascotaScreen.claveBarraDesplegada: true,
      });
      await montar(tester);
      final barras = find.byType(BarraProgreso);
      expect(barras, findsOneWidget);
      final cajas = find.descendant(
        of: barras,
        matching: find.byType(DecoratedBox),
      );
      expect(
        (tester.widget<DecoratedBox>(cajas.first).decoration as BoxDecoration)
            .color,
        PaletaCuarto.pista,
      );
      expect(
        (tester.widget<DecoratedBox>(cajas.last).decoration as BoxDecoration)
            .color,
        PaletaCuarto.verde,
      );
      expect(find.byType(LinearProgressIndicator), findsNothing);
    });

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
      expect(pastilla.enCuarto, isTrue);
      expect(find.text('Casa'), findsNothing);
      expect(find.text('Jardín'), findsNothing);
      expect(find.textContaining('sitios'), findsNothing);
    });

    testWidgets('barra plegada: las monedas pegadas a 12 dp del borde (H24)', (
      tester,
    ) async {
      backend.nombre = 'Nori';
      await montar(tester);
      final monedas = tester.getRect(find.byType(PastillaSaldo));
      final pastilla = tester.getRect(
        find
            .ancestor(
              of: find.byType(PastillaSaldo),
              matching: find.byType(DecoratedBox),
            )
            .first,
      );
      expect(find.text('Nori'), findsOneWidget);
      expect(520 - pastilla.right, closeTo(12, 1));
      expect(monedas.right, lessThanOrEqualTo(pastilla.right));
    });

    testWidgets('barra plegada en Neotokyo+: las monedas, una cápsula de 48 '
        'como la del nombre y una sola forma dentro (T-178b)', (tester) async {
      aplicarIdentidadEquipada('TEMA_NEOTOKYO_PLUS');
      backend.nombre = 'Nori';
      await montar(tester);
      final capsulaMonedas = find
          .ancestor(
            of: find.byType(PastillaSaldo),
            matching: find.byType(DecoratedBox),
          )
          .first;
      final capsulaNombre = find
          .ancestor(of: find.text('Nori'), matching: find.byType(DecoratedBox))
          .first;
      expect(tester.getSize(capsulaMonedas).height, 48);
      expect(tester.getSize(capsulaNombre).height, 48);
      expect(
        find.descendant(
          of: find.byType(PastillaSaldo),
          matching: find.byType(DecoratedBox),
        ),
        findsNothing,
      );
      expect(
        tester.widget<PastillaSaldo>(find.byType(PastillaSaldo)).enCuarto,
        isTrue,
      );
    });

    testWidgets('barra plegada con nombre larguísimo: sin pisar ni desbordar', (
      tester,
    ) async {
      backend.nombre = 'N' * 80;
      await montar(tester);
      expect(tester.takeException(), isNull);
      final pastilla = tester.getRect(
        find
            .ancestor(
              of: find.byType(PastillaSaldo),
              matching: find.byType(DecoratedBox),
            )
            .first,
      );
      final nombre = tester.getRect(find.textContaining('NNN'));
      expect(520 - pastilla.right, closeTo(12, 1));
      expect(nombre.right, lessThanOrEqualTo(pastilla.left));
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
        const color = PaletaCuarto.tinta;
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

    testWidgets('los botones miden 60 y su icono 32 (T-158)', (tester) async {
      await montar(
        tester,
        alCompartir: (d) async {},
        pantalla: const Size(411, 914),
      );
      for (final texto in [
        'Comer',
        'Vestir',
        'Decorar',
        'Tienda',
        'Compartir',
      ]) {
        final boton = find.ancestor(
          of: find.text(texto),
          matching: find.byType(Column),
        );
        final caja = find.descendant(
          of: find.descendant(of: boton.first, matching: find.byType(Material)),
          matching: find.byType(SizedBox),
        );
        final lado = tester.getSize(
          find
              .ancestor(
                of: find.descendant(
                  of: boton.first,
                  matching: find.byType(Image),
                ),
                matching: find.byType(SizedBox),
              )
              .first,
        );
        expect(caja, findsWidgets, reason: texto);
        expect(lado, const Size(60, 60), reason: texto);
        final imagen = tester.getSize(
          find.descendant(of: boton.first, matching: find.byType(Image)).first,
        );
        expect(imagen, const Size(32, 32), reason: texto);
      }
    });

    testWidgets('en 320 × 568 y letra a 1,3 los cinco caben (T-158)', (
      tester,
    ) async {
      tester.platformDispatcher.textScaleFactorTestValue = 1.3;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await montar(
        tester,
        alCompartir: (d) async {},
        pantalla: const Size(320, 568),
      );
      for (final texto in [
        'Comer',
        'Vestir',
        'Decorar',
        'Tienda',
        'Compartir',
      ]) {
        expect(find.text(texto), findsOneWidget, reason: texto);
      }
      expect(tester.takeException(), isNull);
    });

    for (final e in {
      'TEMA_PROFUNDIDAD': 'glass',
      'TEMA_NEOTOKYO_PLUS': 'chamfer',
      'TEMA_DULCE': 'pill',
    }.entries) {
      testWidgets(
        'los botones van con la paleta del cuarto en ${e.key} (T-175)',
        (tester) async {
          aplicarIdentidadEquipada(e.key);
          await montar(tester, alCompartir: (d) async {});

          // Sin hoja plegada (T-173).
          expect(find.byKey(const ValueKey('hoja_plegada')), findsNothing);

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
            expect(material.color, PaletaCuarto.cremaOpaca, reason: texto);
            expect(
              material.shape,
              isA<RoundedRectangleBorder>(),
              reason: texto,
            );
            final forma = material.shape! as RoundedRectangleBorder;
            expect(
              forma.borderRadius,
              BorderRadius.circular(PaletaCuarto.radio),
              reason: texto,
            );
            expect(forma.side.color, PaletaCuarto.borde, reason: texto);
            expect(forma.side.width, 1, reason: texto);
            final columna = find
                .ancestor(of: find.text(texto), matching: find.byType(Column))
                .first;
            final imagen = tester.widget<Image>(
              find.descendant(of: columna, matching: find.byType(Image)).first,
            );
            expect(imagen.color, PaletaCuarto.tinta, reason: texto);
            final letra = tester.widget<Text>(find.text(texto));
            expect(letra.style?.color, PaletaCuarto.tinta, reason: texto);
            final capsula = tester.widget<DecoratedBox>(
              find
                  .ancestor(
                    of: find.text(texto),
                    matching: find.byType(DecoratedBox),
                  )
                  .first,
            );
            final deco = capsula.decoration as BoxDecoration;
            expect(deco.color, PaletaCuarto.cremaOpaca, reason: texto);
            expect(
              deco.borderRadius,
              BorderRadius.circular(AppRadius.capsula),
              reason: texto,
            );
          }
        },
      );
    }

    for (final escala in [1.0, 2.0]) {
      testWidgets('a letra $escala, el botón entero se puede tocar, también '
          'arriba (revisión de T-175)', (tester) async {
        tester.platformDispatcher.textScaleFactorTestValue = escala;
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        await montar(
          tester,
          alCompartir: (d) async {},
          pantalla: const Size(360, 640),
        );
        for (final texto in [
          'Comer',
          'Vestir',
          'Decorar',
          'Tienda',
          'Compartir',
        ]) {
          final columna = find
              .ancestor(of: find.text(texto), matching: find.byType(Column))
              .first;
          final boton = find
              .descendant(of: columna, matching: find.byType(Material))
              .first;
          final r = tester.getRect(boton);
          for (final punto in [
            Offset(r.center.dx, r.top + 4),
            r.center,
            Offset(r.center.dx, r.bottom - 4),
          ]) {
            final golpe = tester.hitTestOnBinding(punto);
            expect(
              golpe.path.any((e) => e.target == tester.renderObject(boton)),
              isTrue,
              reason: '$texto en $punto',
            );
          }
        }
      });
    }

    for (final escala in [1.0, 2.0]) {
      for (final pantalla in [const Size(360, 640), const Size(411, 891)]) {
        testWidgets('a letra $escala en $pantalla los cinco botones van a la '
            'misma altura y Compartir no se parte (T-200)', (tester) async {
          tester.platformDispatcher.textScaleFactorTestValue = escala;
          addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
          await montar(tester, alCompartir: (d) async {}, pantalla: pantalla);
          final tops = <double>[];
          for (final texto in [
            'Comer',
            'Vestir',
            'Decorar',
            'Tienda',
            'Compartir',
          ]) {
            final columna = find
                .ancestor(of: find.text(texto), matching: find.byType(Column))
                .first;
            tops.add(
              tester
                  .getRect(
                    find
                        .descendant(
                          of: columna,
                          matching: find.byType(Material),
                        )
                        .first,
                  )
                  .top,
            );
          }
          for (final t in tops) {
            expect(t, closeTo(tops.first, 0.5), reason: '$tops');
          }
          if (escala == 1.0) {
            expect(
              tester.getSize(find.text('Compartir')).height,
              closeTo(tester.getSize(find.text('Comer')).height, 0.5),
            );
          }
        });
      }
    }

    testWidgets('a letra 2,0 no desborda y el nombre no se encoge (T-175)', (
      tester,
    ) async {
      tester.platformDispatcher.textScaleFactorTestValue = 2.0;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await montar(
        tester,
        alCompartir: (d) async {},
        pantalla: const Size(360, 640),
      );
      expect(tester.takeException(), isNull);
      for (final texto in [
        'Comer',
        'Vestir',
        'Decorar',
        'Tienda',
        'Compartir',
      ]) {
        final contexto = tester.element(find.text(texto));
        expect(MediaQuery.textScalerOf(contexto).scale(10), 20, reason: texto);
        expect(
          find.ancestor(of: find.text(texto), matching: find.byType(FittedBox)),
          findsNothing,
          reason: texto,
        );
      }
    });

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

    // T-157: antes salía sola al cargar; ahora, al tocar a Nori.
    testWidgets('al cargar el cuarto no sale la burbuja de ánimo', (
      tester,
    ) async {
      await montar(tester);
      expect(find.byType(BurbujaContexto), findsNothing);
    });

    testWidgets('tocar a Nori enseña la burbuja y a los 8 s se va', (
      tester,
    ) async {
      await montar(tester);
      await tester.tap(find.byKey(const ValueKey('casilla_nori')));
      await tester.pump();
      expect(find.byType(BurbujaContexto), findsOneWidget);
      await tester.pump(const Duration(seconds: 9));
      expect(find.byType(BurbujaContexto), findsNothing);
    });

    testWidgets('un segundo toque a Nori esconde la burbuja', (tester) async {
      await montar(tester);
      await tester.tap(find.byKey(const ValueKey('casilla_nori')));
      await tester.pump();
      expect(find.byType(BurbujaContexto), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('casilla_nori')));
      await tester.pump();
      expect(find.byType(BurbujaContexto), findsNothing);
    });

    testWidgets('TalkBack: el área de Nori es un botón «Nori: cómo está»', (
      tester,
    ) async {
      final semantica = tester.ensureSemantics();
      await montar(tester);
      expect(
        tester.getSemantics(find.byKey(const ValueKey('casilla_nori'))),
        matchesSemantics(
          isButton: true,
          hasTapAction: true,
          label: 'Nori: cómo está',
        ),
      );
      semantica.dispose();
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
                (w.decoration as BoxDecoration).color == PaletaCuarto.barra,
          ),
        ),
      );
      expect(
        (caja.decoration as BoxDecoration).borderRadius,
        BorderRadius.circular(20),
      );
      expect(PaletaCuarto.barra, const Color(0x99FAF5EE));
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

    testWidgets('en el cuarto Nori está quieta (H22, D-105)', (tester) async {
      await montar(tester);
      final nori = tester.widget<MascotaAnimadaViva>(
        find.byType(MascotaAnimadaViva),
      );
      expect(nori.quieta, isTrue);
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

    for (final pantalla in const [Size(520, 900), Size(360, 640)]) {
      testWidgets('sin hoja plegada: los botones quedan a 12 dp del borde de '
          'abajo (${pantalla.width.toInt()} × ${pantalla.height.toInt()})', (
        tester,
      ) async {
        await montarA(tester, pantalla: pantalla);
        expect(find.byKey(const ValueKey('hoja_plegada')), findsNothing);
        final boton = tester.getRect(
          find
              .ancestor(of: find.text('Comer'), matching: find.byType(Column))
              .first,
        );
        expect(pantalla.height - boton.bottom, closeTo(12, 0.01));
      });
    }

    testWidgets('con margen del sistema de 48, los botones quedan a 12 dp por '
        'encima', (tester) async {
      tester.view.padding = const FakeViewPadding(bottom: 48);
      addTearDown(tester.view.resetPadding);
      await montarA(tester, pantalla: const Size(520, 900));
      final boton = tester.getRect(
        find
            .ancestor(of: find.text('Comer'), matching: find.byType(Column))
            .first,
      );
      expect(900 - 48 - boton.bottom, closeTo(12, 0.01));
    });

    for (final boton in ['Comer', 'Vestir', 'Decorar']) {
      testWidgets('$boton: el cuarto no se mueve ni se encoge con la hoja '
          'abierta (H34)', (tester) async {
        await montarA(tester, pantalla: const Size(520, 600));
        final noriDentro = find.descendant(
          of: find.byType(CuartoNori),
          matching: find.byType(NoriVestida),
        );
        final antes = tester.getRect(noriDentro);
        await abrirA(tester, boton);
        expect(find.byType(HojaNori), findsOneWidget);
        expect(tester.getRect(noriDentro), antes);
        expect(find.byKey(const ValueKey('fondo_cuarto')), findsNothing);
        for (final t in transformsDelCuarto(tester)) {
          expect(t.transform.storage[0], closeTo(1, 1e-9));
          expect(t.transform.storage[5], closeTo(1, 1e-9));
        }
        expect(
          tester.getRect(find.byType(CuartoNori)),
          const Rect.fromLTWH(0, 0, 520, 600),
        );
      });
    }

    testWidgets('sin hoja, el cuarto ocupa la pantalla y no hay fondo aparte', (
      tester,
    ) async {
      await montarA(tester, pantalla: const Size(520, 600));
      expect(find.byKey(const ValueKey('fondo_cuarto')), findsNothing);
      expect(tester.getSize(find.byType(CuartoNori)), const Size(520, 600));
    });

    testWidgets('la barra se mueve con el tiempo y la curva del movimiento', (
      tester,
    ) async {
      await montarA(tester, sinAnimar: false);
      final barra = tester.widget<AnimatedSize>(
        find.byType(AnimatedSize).first,
      );
      expect(barra.duration, AppMovimiento.medio);
      expect(barra.curve, AppMovimiento.curva);
    });

    testWidgets('la burbuja no cuelga del Transform del cuarto', (
      tester,
    ) async {
      await montarA(tester);
      // Desde T-157 la burbuja de ánimo sale al tocar a Nori.
      await tester.tap(find.byKey(const ValueKey('casilla_nori')));
      await tester.pump();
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

    for (final identidad in [
      'TEMA_PROFUNDIDAD',
      'TEMA_NEOTOKYO_PLUS',
      'TEMA_DULCE',
    ]) {
      testWidgets('la burbuja de ánimo lleva la forma de la identidad '
          '($identidad, H41)', (tester) async {
        aplicarIdentidadEquipada(identidad);
        await montarA(tester);
        await tester.tap(find.byKey(const ValueKey('casilla_nori')));
        await tester.pump();
        final burbuja = find.byType(BurbujaContexto);
        expect(burbuja, findsOneWidget);
        final w = tester.widget<BurbujaContexto>(burbuja);
        expect(w.enCuarto, isFalse);
        expect(find.byKey(const ValueKey('burbuja_pico')), findsNothing);
        if (identidad == 'TEMA_NEOTOKYO_PLUS') {
          expect(
            find.descendant(
              of: burbuja,
              matching: find.text(w.texto.toUpperCase()),
            ),
            findsOneWidget,
          );
        }
      });

      testWidgets('360 × 640 con letra ×2 ($identidad): sin desbordes, plegada '
          'y con cada hoja', (tester) async {
        aplicarIdentidadEquipada(identidad);
        // Se recogen los errores de pintado y se exige que no haya ninguno.
        final errores = <String>[];
        final anterior = FlutterError.onError;
        FlutterError.onError = (d) => errores.add(d.toString());
        addTearDown(() => FlutterError.onError = anterior);
        await montarA(tester, pantalla: const Size(360, 640), letra: 2);
        final cerrarFuera = <String>[];
        for (final boton in ['Comer', 'Vestir', 'Decorar']) {
          await abrirA(tester, boton);
          // La ✕ dentro de la hoja y de la pantalla (antes, con letra ×2, el
          // título se partía letra a letra y la echaba fuera).
          final hoja = tester.getRect(find.byKey(const ValueKey('hoja_nori')));
          final cerrar = tester.getRect(
            find.byKey(const ValueKey('hoja_cerrar')),
          );
          if (!hoja.contains(cerrar.center) || cerrar.bottom > 640) {
            cerrarFuera.add('$boton: hoja $hoja, ✕ $cerrar');
          }
          await tester.tap(find.byKey(const ValueKey('hoja_cerrar')));
          await tester.pump(const Duration(milliseconds: 400));
          await tester.pump(const Duration(milliseconds: 400));
        }
        // Se devuelve el manejador antes de los `expect`, para que un fallo
        // se cuente como fallo y no como error del propio test.
        FlutterError.onError = anterior;
        expect(cerrarFuera, isEmpty);
        // Ni la hoja (Comer, con su fila, ya se desplaza) ni nada desborda.
        expect(errores, isEmpty);
      });
    }

    group('las tres hojas a la misma altura (T-253)', () {
      Future<double> altoDe(WidgetTester tester, String boton) async {
        await abrirA(tester, boton);
        final alto = tester
            .getSize(find.byKey(const ValueKey('hoja_nori')))
            .height;
        await tester.tap(find.byKey(const ValueKey('hoja_cerrar')));
        await tester.pump(const Duration(milliseconds: 400));
        await tester.pump(const Duration(milliseconds: 400));
        return alto;
      }

      for (final letra in const [1.0, 1.5]) {
        testWidgets('Comer, Decorar y Vestir miden lo mismo (letra ×$letra)', (
          tester,
        ) async {
          await montarA(tester, pantalla: const Size(390, 844), letra: letra);
          final comer = await altoDe(tester, 'Comer');
          final decorar = await altoDe(tester, 'Decorar');
          final vestir = await altoDe(tester, 'Vestir');
          expect(decorar, closeTo(comer, 0.5));
          expect(vestir, closeTo(comer, 0.5));
          if (letra == 1.0) {
            // La de Decorar de hoy: 12+12 de relleno, 1+1 de borde, título 48,
            // pestañas 48, 8 de aire y una fila de celdas de 124.
            expect(decorar, closeTo(254, 1));
          } else {
            expect(decorar, greaterThan(254));
          }
        });
      }

      testWidgets('letra ×2: sin desbordes y Comer llega hasta el libro', (
        tester,
      ) async {
        final errores = <String>[];
        final anterior = FlutterError.onError;
        FlutterError.onError = (d) => errores.add(d.toString());
        addTearDown(() => FlutterError.onError = anterior);
        await montarA(tester, pantalla: const Size(390, 844), letra: 2);
        for (final boton in ['Vestir', 'Decorar']) {
          await abrirA(tester, boton);
          await tester.tap(find.byKey(const ValueKey('hoja_cerrar')));
          await tester.pump(const Duration(milliseconds: 400));
          await tester.pump(const Duration(milliseconds: 400));
        }
        await abrirA(tester, 'Comer');
        final libro = find.byKey(const ValueKey('hoja_libro_comidas'));
        await tester.dragUntilVisible(
          libro,
          find.byKey(const ValueKey('hoja_cuerpo')),
          const Offset(0, -80),
        );
        await tester.pump();
        final hoja = tester.getRect(find.byKey(const ValueKey('hoja_nori')));
        expect(hoja.contains(tester.getRect(libro).center), isTrue);
        FlutterError.onError = anterior;
        expect(errores, isEmpty);
      });

      testWidgets('Comer: con sitio de sobra el libro va pegado abajo', (
        tester,
      ) async {
        await montarA(tester, pantalla: const Size(390, 844));
        await abrirA(tester, 'Comer');
        final hoja = tester.getRect(find.byKey(const ValueKey('hoja_nori')));
        final libro = tester.getRect(
          find.byKey(const ValueKey('hoja_libro_comidas')),
        );
        // Pegado al fondo: relleno 12 + borde 1.
        expect(hoja.bottom - libro.bottom, lessThanOrEqualTo(14));
      });
    });

    group('Vestir: las fases en su pestaña (T-253)', () {
      testWidgets('sin fila de fases encima; pestañas Cabeza, Cuerpo, Fase', (
        tester,
      ) async {
        await montarA(tester);
        await abrirA(tester, 'Vestir');
        expect(
          find.byKey(const ValueKey('hoja_pestana_Cabeza')),
          findsOneWidget,
        );
        expect(
          find.byKey(const ValueKey('hoja_pestana_Cuerpo')),
          findsOneWidget,
        );
        expect(find.byKey(const ValueKey('hoja_pestana_fase')), findsOneWidget);
        expect(find.text('Fase'), findsOneWidget);
        // En Cabeza no hay Nori de fases (solo las celdas de prendas).
        expect(find.byKey(const ValueKey('hoja_contenido')), findsNothing);
        expect(find.byIcon(LucideIcons.lock), findsNothing);
      });

      testWidgets('en Fase salen las tres Nori, ADULTO con candado, y tocar '
          'una desbloqueada elige la fase', (tester) async {
        await montarA(tester);
        await abrirA(tester, 'Vestir');
        await tester.tap(find.byKey(const ValueKey('hoja_pestana_fase')));
        await tester.pump(const Duration(milliseconds: 400));
        final nori = find.descendant(
          of: find.byKey(const ValueKey('hoja_contenido')),
          matching: find.byType(NoriVestida),
        );
        expect(nori, findsNWidgets(3));
        final candados = find.byWidgetPredicate(
          (w) =>
              w is Icon && w.size == 18 && w.color == PaletaCuarto.tintaSuave,
        );
        expect(candados, findsOneWidget);
        await tester.tap(nori.first);
        await tester.pump(const Duration(seconds: 1));
        expect(backend.peticiones, contains('PUT /mascota/$_usuarioId/fase'));
      });
    });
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

    final irATienda = find.descendant(
      of: hojaNori,
      matching: find.byKey(const ValueKey('hoja_ir_tienda')),
    );

    /// Toca el enlace de la cabecera de la hoja («Tienda ›» o «Comprar ›»,
    /// T-177) y devuelve la Tienda que se abre.
    Future<TiendaScreen> tocarIrATienda(WidgetTester tester) async {
      await tester.ensureVisible(irATienda);
      await tester.pump();
      await tester.tap(irATienda);
      await asentar(tester);
      return tester.widget<TiendaScreen>(find.byType(TiendaScreen));
    }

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
        expect(plegada, findsNothing);
        await abrir(tester, boton);
        expect(hojaNori, findsOneWidget);
        expect(enLaHoja(boton), findsOneWidget);
        // El botón del cuarto se esconde; el enlace «Tienda ›» de la
        // cabecera (T-177, T-205) es otro.
        expect(find.text('Tienda'), findsOneWidget);
        expect(
          find.descendant(of: hojaNori, matching: find.text('Tienda')),
          findsOneWidget,
        );
        expect(plegada, findsNothing);

        await cerrar(tester);
        expect(hojaNori, findsNothing);
        expect(find.text('Tienda'), findsOneWidget);
        expect(plegada, findsNothing);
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

    testWidgets('el selector de fases de Vestir va con la paleta del cuarto '
        '(T-178b)', (tester) async {
      aplicarIdentidadEquipada('TEMA_NEOTOKYO_PLUS');
      await entrarEnLaPantalla(tester);
      await abrir(tester, 'Vestir');
      // Las fases viven en la pestaña «Fase» (T-253).
      await tester.tap(find.byKey(const ValueKey('hoja_pestana_fase')));
      await tester.pump(const Duration(milliseconds: 400));
      final aros = tester
          .widgetList<Container>(find.byType(Container))
          .map((c) => c.decoration)
          .whereType<BoxDecoration>()
          .where((d) => d.shape == BoxShape.circle && d.border != null)
          .map((d) => (d.border as Border).top.color)
          .toList();
      expect(aros, contains(PaletaCuarto.verdeTexto));
      // El backend manda CRIA: «ADULTO» sale con candado.
      final candados = find.byWidgetPredicate(
        (w) => w is Icon && w.size == 18 && w.color == PaletaCuarto.tintaSuave,
      );
      expect(candados, findsOneWidget);
    });

    group('el aviso alCambiarHojaAbierta (T-160)', () {
      testWidgets('abrir, pasar de una a otra y cerrar con la X', (
        tester,
      ) async {
        final avisos = <bool>[];
        await montar(tester, alCambiarHojaAbierta: avisos.add);
        await abrir(tester, 'Comer');
        expect(avisos, [true]);
        await cerrar(tester);
        expect(avisos, [true, false]);
        await abrir(tester, 'Vestir');
        expect(avisos, [true, false, true]);
        await cerrar(tester);
        expect(avisos, [true, false, true, false]);
      });

      testWidgets('con Atrás cierra y avisa false', (tester) async {
        final avisos = <bool>[];
        await montar(tester, alCambiarHojaAbierta: avisos.add);
        await abrir(tester, 'Comer');
        await tester.binding.handlePopRoute();
        await tester.pump(const Duration(milliseconds: 400));
        expect(hojaNori, findsNothing);
        expect(avisos, [true, false]);
      });

      testWidgets('al dejar de estar activa con una hoja, la cierra y avisa', (
        tester,
      ) async {
        final avisos = <bool>[];
        await montar(tester, alCambiarHojaAbierta: avisos.add);
        await abrir(tester, 'Decorar');
        expect(avisos, [true]);
        await montar(tester, alCambiarHojaAbierta: avisos.add, activa: false);
        await tester.pump(const Duration(milliseconds: 400));
        expect(hojaNori, findsNothing);
        expect(avisos, [true, false]);
      });

      testWidgets('con disenoZona: false nunca avisa', (tester) async {
        final avisos = <bool>[];
        await montar(
          tester,
          disenoZona: false,
          alCambiarHojaAbierta: avisos.add,
        );
        expect(avisos, isEmpty);
      });
    });

    testWidgets('con Comer abierta no hay área de Nori ni burbuja (T-157)', (
      tester,
    ) async {
      await entrarEnLaPantalla(tester);
      await abrir(tester, 'Comer');
      expect(find.byKey(const ValueKey('casilla_nori')), findsNothing);
      expect(find.byType(BurbujaContexto), findsNothing);
    });

    testWidgets('Comer: tocar la comida la da de comer', (tester) async {
      await entrarEnLaPantalla(tester);
      await abrir(tester, 'Comer');
      await tester.tap(find.byKey(const ValueKey('tarjeta_COMIDA_BASICA')));
      await masticar(tester);
      expect(
        backend.peticiones,
        contains('POST /gamificacion/productos/usar/7/1'),
      );
    });

    testWidgets('Comer (T-205): título «Comer», comida en rejilla, sin barra, '
        'y el libro se abre desde su fila', (tester) async {
      backend.conRecetario = true;
      backend.comidasHoy = 1;
      backend.comidasMaxDia = 3;
      await entrarEnLaPantalla(tester);
      await abrir(tester, 'Comer');
      expect(enLaHoja('Comer'), findsOneWidget);
      expect(find.text('El libro de comidas de Nori'), findsNothing);
      expect(find.byKey(const ValueKey('hoja_fila')), findsNothing);
      expect(
        find.descendant(
          of: find.byKey(const ValueKey('hoja_rejilla')),
          matching: find.byKey(const ValueKey('tarjeta_COMIDA_BASICA')),
        ),
        findsOneWidget,
      );
      expect(find.byKey(const ValueKey('boton_recetario')), findsNothing);
      expect(
        find.descendant(of: hojaNori, matching: find.byType(BarraProgreso)),
        findsNothing,
      );

      // El título ya no es tocable: el libro se abre desde su fila.
      expect(find.byKey(const ValueKey('hoja_titulo')), findsNothing);
      expect(find.byType(RecetarioScreen), findsNothing);

      final fila = find.byKey(const ValueKey('hoja_libro_comidas'));
      expect(fila, findsOneWidget);
      expect(tester.getSize(fila).height, greaterThanOrEqualTo(48));
      expect(find.text('El libro de comidas'), findsOneWidget);
      expect(find.text('2 de 6'), findsOneWidget);
      // La hoja mide siempre lo mismo (T-253): el libro puede pedir desplazar.
      await tester.ensureVisible(fila);
      await tester.pump();
      await tester.tap(fila);
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.byType(RecetarioScreen), findsOneWidget);
    });

    testWidgets('Comer (T-205): un punto por comida del día, los dados '
        'llenos, y «2 más»', (tester) async {
      backend.comidasHoy = 1;
      backend.comidasMaxDia = 3;
      await entrarEnLaPantalla(tester);
      await abrir(tester, 'Comer');
      final hoy = find.byKey(const ValueKey('hoja_comidas_hoy'));
      expect(hoy, findsOneWidget);
      expect(
        find.descendant(
          of: hoy,
          matching: find.byKey(const ValueKey('punto_comida_lleno')),
        ),
        findsNWidgets(1),
      );
      expect(
        find.descendant(
          of: hoy,
          matching: find.byKey(const ValueKey('punto_comida_vacio')),
        ),
        findsNWidgets(2),
      );
      expect(find.text('Hoy puede comer'), findsOneWidget);
      expect(find.text('2 más'), findsOneWidget);
      expect(find.text('Por hoy ya ha comido'), findsNothing);
    });

    testWidgets('Comer (T-205): con todo comido, «Por hoy ya ha comido»', (
      tester,
    ) async {
      backend.comidasHoy = 3;
      backend.comidasMaxDia = 3;
      await entrarEnLaPantalla(tester);
      await abrir(tester, 'Comer');
      expect(find.text('Por hoy ya ha comido'), findsOneWidget);
      expect(find.text('Hoy puede comer'), findsNothing);
      expect(
        find.byKey(const ValueKey('punto_comida_lleno')),
        findsNWidgets(3),
      );
    });

    testWidgets('Comer: «Tienda ›» abre la Tienda en «Comida y pausas», '
        'sin comprar nada y sin celda de Tienda en la fila', (tester) async {
      await entrarEnLaPantalla(tester);
      await abrir(tester, 'Comer');
      expect(enLaHoja('Tienda'), findsOneWidget);
      expect(enLaHoja('Comprar'), findsNothing);
      // El enlace está en la cabecera, por encima de la rejilla.
      expect(
        tester.getRect(irATienda).bottom,
        lessThanOrEqualTo(
          tester.getRect(find.byKey(const ValueKey('hoja_rejilla'))).top,
        ),
      );

      final tienda = await tocarIrATienda(tester);
      expect(tienda.escaparate, isTrue);
      expect(tienda.pestanaInicial, PestanaTienda.comida);
      expect(tienda.casillaInicial, isNull);
      expect(tienda.alIrANori, isNotNull);
      expect(backend.peticiones.where((p) => p.contains('/comprar/')), isEmpty);
    });

    testWidgets('Comer sin comida: la frase sale y «Tienda ›» no es pastilla '
        'rellena (T-205)', (tester) async {
      backend.cantidadComida = 0;
      await entrarEnLaPantalla(tester);
      await abrir(tester, 'Comer');
      expect(
        enLaHoja('No te queda comida. Hay más en la tienda.'),
        findsOneWidget,
      );
      final relleno = tester
          .widget<Material>(
            find.ancestor(of: irATienda, matching: find.byType(Material)).first,
          )
          .color;
      expect(relleno, isNot(PaletaCuarto.verdeTexto));
    });

    testWidgets('Comer con comida: ni la frase ni «Tienda ›» en pastilla', (
      tester,
    ) async {
      await entrarEnLaPantalla(tester);
      await abrir(tester, 'Comer');
      expect(find.byKey(const ValueKey('hoja_sin_comida')), findsNothing);
      expect(
        find.descendant(of: irATienda, matching: find.byType(Material)),
        findsNothing,
      );
    });

    testWidgets('Comer: los puntos miden 18, llenos en verde y vacíos con '
        'borde discontinuo de 2 (T-205)', (tester) async {
      backend.comidasHoy = 2;
      backend.comidasMaxDia = 3;
      await entrarEnLaPantalla(tester);
      await abrir(tester, 'Comer');
      final lleno = find.byKey(const ValueKey('punto_comida_lleno')).first;
      final vacio = find.byKey(const ValueKey('punto_comida_vacio'));
      expect(tester.getSize(lleno), const Size(18, 18));
      expect(
        (tester.widget<Container>(lleno).decoration as BoxDecoration).color,
        PaletaCuarto.verde,
      );
      expect(vacio, findsOneWidget);
      final borde =
          (tester.widget<Container>(vacio).decoration as BoxDecoration).border
              as Border;
      expect(borde.top.color, PaletaCuarto.discontinuo);
      expect(borde.top.width, 2);
    });

    testWidgets('la tarjeta flotante: 12 dp de los lados y 12 dp por encima '
        'del margen del sistema, y sin asa (T-177)', (tester) async {
      Future<void> comprobar({required double sistema}) async {
        tester.view.padding = FakeViewPadding(bottom: sistema);
        addTearDown(tester.view.resetPadding);
        await entrarEnLaPantalla(tester);
        await abrir(tester, 'Vestir');
        final r = tester.getRect(find.byKey(const ValueKey('hoja_nori')));
        final pantalla =
            tester.view.physicalSize / tester.view.devicePixelRatio;
        expect(r.left, 12);
        expect(pantalla.width - r.right, 12);
        expect(pantalla.height - r.bottom, closeTo(12 + sistema, 0.5));
        expect(find.byKey(const ValueKey('hoja_asa')), findsNothing);
      }

      await comprobar(sistema: 0);
    });

    testWidgets('la tarjeta flotante con margen de sistema de 48 (T-177)', (
      tester,
    ) async {
      tester.view.padding = const FakeViewPadding(bottom: 48);
      addTearDown(tester.view.resetPadding);
      await entrarEnLaPantalla(tester);
      await abrir(tester, 'Vestir');
      final r = tester.getRect(find.byKey(const ValueKey('hoja_nori')));
      final pantalla = tester.view.physicalSize / tester.view.devicePixelRatio;
      expect(pantalla.height - r.bottom, closeTo(12 + 48, 0.5));
    });

    testWidgets('al volver de la Tienda se recarga el inventario y la hoja '
        'sigue abierta', (tester) async {
      // Sin la pista de la primera vez, que sería otra ruta encima.
      SharedPreferences.setMockInitialValues({
        TiendaScreen.clavePistaVista: true,
      });
      await entrarEnLaPantalla(tester);
      await abrir(tester, 'Comer');
      int inventarios() => backend.peticiones
          .where((p) => p == 'GET /gamificacion/productos/usuario/7')
          .length;
      final antes = inventarios();

      final tienda = await tocarIrATienda(tester);
      // Como «Ponérmelo ahora»: la Tienda se cierra con su alIrANori.
      tienda.alIrANori!();
      // La transición de vuelta de la ruta no se apaga con «reducir
      // movimiento»: se espera algo más que `asentar`.
      await asentar(tester);
      await tester.pump(const Duration(seconds: 1));

      expect(find.byType(TiendaScreen), findsNothing);
      expect(inventarios(), greaterThan(antes));
      expect(find.byKey(const ValueKey('hoja_zona_comer')), findsOneWidget);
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

      testWidgets('«Hoy: 1 de 3» queda como etiqueta de los puntos', (
        tester,
      ) async {
        final semantica = tester.ensureSemantics();
        backend.comidasHoy = 1;
        backend.comidasMaxDia = 3;
        await entrarEnLaPantalla(tester);
        await abrir(tester, 'Comer');

        expect(find.bySemanticsLabel('Hoy: 1 de 3'), findsOneWidget);
        expect(find.text('Hoy: 1 de 3'), findsNothing);
        semantica.dispose();
      });

      testWidgets('solo lo tuyo, en el orden de la hoja', (tester) async {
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
        ]);
      });

      Finder pastilla(String codigo, String n) => find.descendant(
        of: find.byKey(ValueKey('cantidad_$codigo')),
        matching: find.text(n),
      );

      testWidgets('pastilla «2» en una comida que tienes dos', (tester) async {
        backend.extraInventario.add(comidaTuya(41, 'COMIDA_MIEL', 2));
        await entrarEnLaPantalla(tester);
        await abrir(tester, 'Comer');

        expect(pastilla('COMIDA_MIEL', '2'), findsOneWidget);
        expect(enLaHoja('Tienes 2'), findsNothing);
      });

      testWidgets('con 3 de COMIDA_BASICA: pastilla «3» y TalkBack lee '
          '«Tienes 3»', (tester) async {
        final semantica = tester.ensureSemantics();
        await entrarEnLaPantalla(tester);
        await abrir(tester, 'Comer');

        expect(pastilla('COMIDA_BASICA', '3'), findsOneWidget);
        expect(
          tester
              .getSemantics(find.byKey(const ValueKey('tarjeta_COMIDA_BASICA')))
              .label,
          contains('Tienes 3'),
        );
        semantica.dispose();
      });

      testWidgets('con 1: pastilla «1»', (tester) async {
        backend.cantidadComida = 1;
        await entrarEnLaPantalla(tester);
        await abrir(tester, 'Comer');

        expect(pastilla('COMIDA_BASICA', '1'), findsOneWidget);
      });

      testWidgets('tocar una tuya la da de comer con SU productoId', (
        tester,
      ) async {
        backend.extraInventario.add(comidaTuya(41, 'COMIDA_MIEL', 2));
        await entrarEnLaPantalla(tester);
        await abrir(tester, 'Comer');
        await tester.tap(find.byKey(const ValueKey('tarjeta_COMIDA_MIEL')));
        await masticar(tester);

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
        await masticar(tester);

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
          await masticar(tester);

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

        testWidgets('la burbuja del cuarto: enCuarto, tinta y 16 (T-178a)', (
          tester,
        ) async {
          backend.codigoConsumido = 'COMIDA_MIEL';
          backend.extraInventario.add(comidaTuya(41, 'COMIDA_MIEL', 2));
          await entrarEnLaPantalla(tester);
          await abrir(tester, 'Comer');
          await tester.tap(find.byKey(const ValueKey('tarjeta_COMIDA_MIEL')));
          await masticar(tester);

          final burbuja = find.byType(BurbujaContexto);
          expect(tester.widget<BurbujaContexto>(burbuja).enCuarto, isTrue);
          final texto = tester.widget<Text>(
            find.descendant(of: burbuja, matching: find.text(fraseMiel)),
          );
          expect(texto.style?.fontSize, 16);
          expect(texto.style?.color, PaletaCuarto.tinta);
          reiniciarEstadoComidaParaTest();
        });

        testWidgets('con Dulce, la barra y los botones llevan la letra del '
            'cuarto (T-178a)', (tester) async {
          aplicarIdentidadEquipada('TEMA_DULCE');
          await entrarEnLaPantalla(tester);
          final letra = PaletaCuarto.textoCuarto();
          final nombre = tester.widget<Text>(find.text('Pepa'));
          expect(
            nombre.style?.fontFamily ??
                DefaultTextStyle.of(
                  tester.element(find.text('Pepa')),
                ).style.fontFamily,
            letra.titleMedium!.fontFamily,
          );
          final comer = tester.element(find.text('Comer'));
          expect(
            Theme.of(comer).textTheme.labelMedium!.fontFamily,
            letra.labelMedium!.fontFamily,
          );
          expect(
            Theme.of(comer).textTheme.titleMedium!.fontFamily,
            letra.titleMedium!.fontFamily,
          );
        });

        testWidgets('la ayuda junto a la burbuja mide 48 × 48 (T-178a)', (
          tester,
        ) async {
          await montar(
            tester,
            ayudaAnimo: const AyudaCampo(
              texto: 'Explicación',
              etiquetaSemantica: 'Ayuda',
              superindice: true,
            ),
          );
          await tester.tap(find.byKey(const ValueKey('casilla_nori')));
          await tester.pump();
          final caja = find.descendant(
            of: find.byType(AyudaCampo),
            matching: find.byType(SizedBox),
          );
          expect(tester.getSize(caja.first), const Size(48, 48));
        });

        testWidgets('la frase se va a los 4 s', (tester) async {
          backend.codigoConsumido = 'COMIDA_MIEL';
          backend.extraInventario.add(comidaTuya(41, 'COMIDA_MIEL', 2));
          await entrarEnLaPantalla(tester);
          await abrir(tester, 'Comer');
          await tester.tap(find.byKey(const ValueKey('tarjeta_COMIDA_MIEL')));
          await masticar(tester);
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
          await masticar(tester);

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
          await masticar(tester);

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

        /// La cara que pinta Nori en el cuarto (la de comer, o null).
        String? caraDeNori(WidgetTester tester) => tester
            .widget<MascotaAnimadaViva>(find.byType(MascotaAnimadaViva))
            .estadoCara;

        testWidgets('Nori come: alterna bocado y masticando unos 2 s, luego '
            'feliz con la frase y a los 4 s su ánimo', (tester) async {
          backend.codigoConsumido = 'COMIDA_MIEL';
          backend.extraInventario.add(comidaTuya(41, 'COMIDA_MIEL', 2));
          await montar(tester, sinAnimar: false);
          await abrir(tester, 'Comer');
          await tester.tap(find.byKey(const ValueKey('tarjeta_COMIDA_MIEL')));
          await tester.pump();
          await tester.pump();
          expect(caraDeNori(tester), estadoComiendoBocado);
          expect(find.text(fraseMiel), findsNothing);
          await tester.pump(const Duration(milliseconds: 300));
          expect(caraDeNori(tester), estadoComiendoMastica);
          await tester.pump(const Duration(milliseconds: 300));
          expect(caraDeNori(tester), estadoComiendoBocado);
          await tester.pump(const Duration(milliseconds: 1500));
          expect(caraDeNori(tester), 'feliz');
          expect(find.text(fraseMiel), findsOneWidget);
          await tester.pump(const Duration(seconds: 4));
          expect(caraDeNori(tester), isNull);
          await tester.pumpWidget(const SizedBox());
          reiniciarEstadoComidaParaTest();
        });

        testWidgets('con «reducir movimiento», Nori come con la cara de '
            'masticar fija', (tester) async {
          backend.codigoConsumido = 'COMIDA_MIEL';
          backend.extraInventario.add(comidaTuya(41, 'COMIDA_MIEL', 2));
          await entrarEnLaPantalla(tester);
          await abrir(tester, 'Comer');
          await tester.tap(find.byKey(const ValueKey('tarjeta_COMIDA_MIEL')));
          await tester.pump();
          await tester.pump();
          for (var i = 0; i < 6; i++) {
            expect(caraDeNori(tester), estadoComiendoMastica);
            await tester.pump(const Duration(milliseconds: 300));
          }
          await tester.pump(const Duration(milliseconds: 300));
          expect(caraDeNori(tester), 'feliz');
          reiniciarEstadoComidaParaTest();
        });

        testWidgets('con «reducir movimiento» la frase sale y las partículas '
            'no pintan', (tester) async {
          backend.codigoConsumido = 'COMIDA_MIEL';
          backend.extraInventario.add(comidaTuya(41, 'COMIDA_MIEL', 2));
          await entrarEnLaPantalla(tester);
          await abrir(tester, 'Comer');
          await tester.tap(find.byKey(const ValueKey('tarjeta_COMIDA_MIEL')));
          await masticar(tester);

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
          await masticar(tester);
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
          await masticar(tester);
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

    testWidgets('Vestir: lo que no tienes no sale; «Tienda ›» abre la '
        'Tienda en Nori', (tester) async {
      await entrarEnLaPantalla(tester);
      await abrir(tester, 'Vestir');
      expect(enLaHoja('Gorro de lana'), findsNothing);
      expect(enLaHoja('Tienda'), findsOneWidget);

      final tienda = await tocarIrATienda(tester);
      expect(tienda.escaparate, isTrue);
      expect(tienda.pestanaInicial, PestanaTienda.nori);
      expect(tienda.casillaInicial, isNull);
      expect(backend.peticiones.where((p) => p.contains('/comprar/')), isEmpty);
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
      // La Monstera está a la venta, no es tuya: en la hoja no sale.
      expect(
        find.descendant(
          of: hojaNori,
          matching: find.textContaining('Monstera', findRichText: true),
        ),
        findsNothing,
      );
      expect(enLaHoja('Tienda'), findsOneWidget);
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
      // Sin Decorar solo queda tocable Nori (T-157).
      final capa = find.byKey(const ValueKey('capa_casillas_tocables'));
      expect(
        find.descendant(
          of: capa,
          matching: find.byWidgetPredicate(
            (w) =>
                w.key is ValueKey<String> &&
                (w.key as ValueKey<String>).value.startsWith('casilla_') &&
                (w.key as ValueKey<String>).value != 'casilla_nori',
          ),
        ),
        findsNothing,
      );
      expect(find.byKey(const ValueKey('casilla_nori')), findsOneWidget);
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

    testWidgets('Decorar → lampara_leer: «Tienda ›» abre la Tienda en '
        'Casa filtrada en lampara_leer', (tester) async {
      backend.extraCatalogo.add(
        enCatalogo(31, 'OBJETO_LAMPARA_PIE', 'lampara_leer', 300),
      );
      await entrarEnLaPantalla(tester);
      await abrir(tester, 'Decorar');
      await tester.tap(find.byKey(const ValueKey('casilla_lampara_leer')));
      await tester.pump(const Duration(milliseconds: 400));
      expect(enLaHoja('Lámpara de pie'), findsNothing);

      final tienda = await tocarIrATienda(tester);
      expect(tienda.escaparate, isTrue);
      expect(tienda.pestanaInicial, PestanaTienda.casa);
      expect(tienda.casillaInicial, 'lampara_leer');
      expect(backend.peticiones.where((p) => p.contains('/comprar/')), isEmpty);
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

    testWidgets(
      'Decorar: la pestaña Suelo no tiene «Nada» (H30) y Alfombra sí',
      (tester) async {
        aplicarCasaEquipada(const {
          'suelo': 'OBJETO_SUELO_BASICO',
          'alfombra': 'OBJETO_COJIN_GRANDE',
        });
        backend.extraInventario.add(
          enInventario(30, 'OBJETO_COJIN_GRANDE', 'alfombra'),
        );
        await entrarEnLaPantalla(tester);
        await abrir(tester, 'Decorar');

        await tester.tap(enLaHoja('Suelo'));
        await tester.pump(const Duration(milliseconds: 400));
        expect(enLaHoja('Nada'), findsNothing);

        await tester.tap(enLaHoja('Alfombra'));
        await tester.pump(const Duration(milliseconds: 400));
        expect(enLaHoja('Nada'), findsWidgets);
      },
    );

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
            (w) =>
                w is ModalBarrier &&
                w.color == Colors.black.withValues(alpha: AppOpacidad.velo),
          ),
          findsOneWidget,
        );
        // Es la tarjeta de novedad en su variante del cuarto, sin «Ahora no».
        expect(
          find.ancestor(of: tarjeta, matching: find.byType(TarjetaNovedad)),
          findsOneWidget,
        );
        expect(find.byKey(const ValueKey('novedad_ahora_no')), findsNothing);
        // Debajo siguen los botones, pero no se tocan; ya no hay hoja plegada.
        // (El cuarto en pequeño de la tarjeta lleva otro CuartoNori dentro.)
        final cuarto = tester.widget<CuartoNori>(find.byType(CuartoNori).first);
        expect(cuarto.botones, isNotNull);
        expect(cuarto.hoja, isNull);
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
        'el cuarto va a sangre: ancho de la tarjeta, cuadrado y con Nori dentro',
        (tester) async {
          SharedPreferences.setMockInitialValues({'cuarto_basicas_7': true});
          await entrar(tester);
          final tarjeta = find.byKey(const ValueKey('aviso_cuarto'));
          final cuartito = find.descendant(
            of: tarjeta,
            matching: find.byType(CuartoEnPequeno),
          );
          expect(tester.widget<CuartoEnPequeno>(cuartito).aSangre, isTrue);
          final ancho = tester.getSize(tarjeta).width;
          final caja = tester.getSize(cuartito);
          expect(caja.width, ancho);
          expect(caja.height, closeTo(ancho, 0.01));
          expect(tester.getTopLeft(cuartito), tester.getTopLeft(tarjeta));
          // Nori se ve: el centro de su dibujo cae dentro del recorte (en 4:3
          // quedaba por debajo y solo asomaba la cabeza). El cuadrado de
          // NoriVestida pasa de los pies, así que se mira el centro.
          final nori = find.descendant(
            of: cuartito,
            matching: find.byType(NoriVestida),
          );
          expect(nori, findsOneWidget);
          final rectCaja = tester.getRect(cuartito);
          final rectNori = tester.getRect(nori);
          expect(rectNori.top, greaterThan(rectCaja.top));
          expect(rectNori.center.dy, lessThan(rectCaja.bottom));
        },
      );

      testWidgets(
        'sin casillas, Nori sola en una caja cuadrada del color de la '
        'pared',
        (tester) async {
          // La tarjeta sola, como la saca la pantalla cuando las casillas no
          // han llegado.
          await tester.pumpWidget(
            MaterialApp(
              localizationsDelegates:
                  NordayCoreLocalizations.localizationsDelegates,
              supportedLocales: NordayCoreLocalizations.supportedLocales,
              home: TarjetaNovedad.enCuarto(
                claveSuperficie: const ValueKey('aviso_cuarto'),
                titulo: 't',
                texto: 'x',
                textoBoton: 'b',
                alPulsar: () {},
                conAhoraNo: false,
                dibujoASangre: true,
                dibujo: const DibujoCuartoNuevo(
                  casa: {},
                  casillas: null,
                  fase: 'CRIA',
                  imagen: null,
                ),
              ),
            ),
          );
          await tester.pump();
          final tarjeta = find.byKey(const ValueKey('aviso_cuarto'));
          expect(tarjeta, findsOneWidget);
          expect(
            find.descendant(
              of: tarjeta,
              matching: find.byType(CuartoEnPequeno),
            ),
            findsNothing,
          );
          final pared = find.byKey(const ValueKey('aviso_cuarto_pared'));
          expect(tester.widget<ColoredBox>(pared).color, PaletaCuarto.pared);
          final ancho = tester.getSize(tarjeta).width;
          expect(tester.getSize(pared).width, ancho);
          expect(tester.getSize(pared).height, closeTo(ancho, 0.01));
        },
      );

      for (final codigo in [
        'TEMA_PROFUNDIDAD',
        'TEMA_NEOTOKYO_PLUS',
        'TEMA_DULCE',
      ]) {
        testWidgets('la tarjeta y el botón llevan la paleta del cuarto con '
            '$codigo', (tester) async {
          SharedPreferences.setMockInitialValues({'cuarto_basicas_7': true});
          aplicarIdentidadEquipada(codigo);
          await entrar(tester);
          final tarjeta = find.byKey(const ValueKey('aviso_cuarto'));
          final deco =
              tester.widget<Container>(tarjeta).decoration! as BoxDecoration;
          expect(deco.color, PaletaCuarto.crema);
          expect(deco.borderRadius, BorderRadius.circular(PaletaCuarto.radio));
          final borde =
              tester.widget<Container>(tarjeta).foregroundDecoration!
                  as BoxDecoration;
          expect((borde.border! as Border).top.color, PaletaCuarto.borde);
          final boton = tester.widget<FilledButton>(
            find.descendant(of: tarjeta, matching: find.byType(FilledButton)),
          );
          final estilo = PaletaCuarto.estiloBoton();
          expect(
            boton.style!.backgroundColor!.resolve({}),
            estilo.backgroundColor!.resolve({}),
          );
          expect(
            boton.style!.backgroundColor!.resolve({}),
            PaletaCuarto.verdeTexto,
          );
          expect(boton.style!.foregroundColor!.resolve({}), PaletaCuarto.crema);
        });
      }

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
        // Fuera de la pestaña no sale; se abre Vestir y luego se vuelve.
        await montarAviso(tester, activa: false);
        await esperar(tester);
        expect(find.text(titulo), findsNothing);
        await tester.tap(find.text('Vestir'));
        await esperar(tester);
        await montarAviso(tester);
        await esperar(tester);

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

    group('la Tienda desde el cuarto', () {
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
          expect(find.byKey(const ValueKey('hoja_plegada')), findsNothing);
          expect(find.text('Comer'), findsOneWidget);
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

  group('cargando y error del cuarto (T-179)', () {
    Future<void> montarActiva(WidgetTester tester, bool activa) async {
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

    Color? colorDe(WidgetTester tester, Color color) {
      final cajas = tester.widgetList<Container>(
        find.descendant(
          of: find.byType(EsqueletoCuarto),
          matching: find.byType(Container),
        ),
      );
      for (final c in cajas) {
        if (c.color == color) return c.color;
      }
      return null;
    }

    testWidgets('cargando: sale el esqueleto del cuarto y no el antiguo', (
      tester,
    ) async {
      final espera = Completer<CasillasCuarto>();
      MascotaScreen.cargarCasillas = () => espera.future;
      await montar(tester);
      expect(find.byKey(const ValueKey('esqueleto_cuarto')), findsOneWidget);
      expect(find.byType(ListView), findsNothing);
      expect(colorDe(tester, PaletaCuarto.pared), PaletaCuarto.pared);
      expect(colorDe(tester, PaletaCuarto.suelo), PaletaCuarto.suelo);
      expect(find.byType(SkeletonPulso), findsOneWidget);
      espera.complete(await CasillasCuarto.cargar());
      await asentar(tester);
      expect(find.byKey(const ValueKey('esqueleto_cuarto')), findsNothing);
      expect(find.byType(CuartoNori), findsOneWidget);
    });

    testWidgets('getMascota falla: error del cuarto, sin datos falsos', (
      tester,
    ) async {
      backend.mascotaCaida = true;
      await montar(tester);
      final l = await NordayCoreLocalizations.delegate.load(const Locale('es'));
      expect(find.byKey(const ValueKey('error_cuarto')), findsOneWidget);
      final texto = MensajesError.de(
        tester.element(find.byKey(const ValueKey('error_cuarto'))),
        const ApiException(TipoErrorApi.servidor, codigoEstado: 500),
        generico: l.cuartoError,
      );
      expect(find.text(texto), findsOneWidget);
      expect(find.text('Reintentar'), findsOneWidget);
      expect(find.byType(MascotaAnimadaViva), findsNothing);
      expect(find.byType(CuartoNori), findsNothing);
      expect(find.text('Nivel 1'), findsNothing);
      expect(find.byType(SnackBar), findsNothing);

      backend.mascotaCaida = false;
      await tester.tap(find.byKey(const ValueKey('error_cuarto_reintentar')));
      await asentar(tester);
      expect(find.byKey(const ValueKey('error_cuarto')), findsNothing);
      expect(find.byType(CuartoNori), findsOneWidget);
      expect(find.text('Pepa'), findsOneWidget);
    });

    testWidgets('las casillas fallan: error del cuarto y se puede reintentar', (
      tester,
    ) async {
      MascotaScreen.cargarCasillas = () async =>
          throw Exception('sin casillas');
      await montar(tester);
      expect(find.byKey(const ValueKey('error_cuarto')), findsOneWidget);
      expect(find.byKey(const ValueKey('esqueleto_cuarto')), findsNothing);

      MascotaScreen.cargarCasillas = CasillasCuarto.cargar;
      await tester.tap(find.byKey(const ValueKey('error_cuarto_reintentar')));
      await asentar(tester);
      expect(find.byType(CuartoNori), findsOneWidget);
    });

    testWidgets(
      'ya cargado y luego falla: se queda el cuarto y sale el aviso',
      (tester) async {
        await montarActiva(tester, true);
        expect(find.text('Pepa'), findsOneWidget);
        backend.mascotaCaida = true;
        await montarActiva(tester, false);
        await montarActiva(tester, true);
        expect(find.byKey(const ValueKey('error_cuarto')), findsNothing);
        expect(find.byType(CuartoNori), findsOneWidget);
        expect(find.text('Pepa'), findsOneWidget);
        expect(find.byType(SnackBar), findsOneWidget);
      },
    );

    for (final codigo in ['TEMA_PROFUNDIDAD', 'TEMA_NEOTOKYO', 'TEMA_DULCE']) {
      testWidgets('esqueleto y error iguales con $codigo', (tester) async {
        aplicarIdentidadEquipada(codigo);
        final espera = Completer<CasillasCuarto>();
        MascotaScreen.cargarCasillas = () => espera.future;
        await montar(tester);
        expect(colorDe(tester, PaletaCuarto.pared), PaletaCuarto.pared);
        expect(colorDe(tester, PaletaCuarto.suelo), PaletaCuarto.suelo);
        espera.completeError(Exception('x'));
        await asentar(tester);
        final tarjeta = tester.widget<Container>(
          find.byKey(const ValueKey('error_cuarto')),
        );
        final deco = tarjeta.decoration! as BoxDecoration;
        expect(deco.color, PaletaCuarto.cremaOpaca);
        expect(deco.borderRadius, BorderRadius.circular(PaletaCuarto.radio));
      });
    }
  });
}

/// Da tiempo a que Nori coma (las caras de comer, unos 2 s) y reaccione: la
/// frase y las partículas salen después de masticar (marketing, 10-dic).
Future<void> masticar(WidgetTester tester) async {
  await tester.pump(const Duration(milliseconds: 300));
  await tester.pump(const Duration(milliseconds: 2100));
}
