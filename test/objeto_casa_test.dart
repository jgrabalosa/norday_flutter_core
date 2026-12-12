import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:norday_flutter_core/l10n/catalogos_core.dart';
import 'package:norday_flutter_core/l10n/norday_core_localizations.dart';
import 'package:norday_flutter_core/models/manifiesto_arte.dart';
import 'package:norday_flutter_core/services/arte_prendas_service.dart';
import 'package:norday_flutter_core/widgets/objeto_casa.dart';

/// T-068b1: un objeto de la casa en su sitio. Con imagen, la del manifiesto;
/// sin ella, el dibujo de reserva. Nunca un hueco ni un error.
Finder get _dibujos => find.descendant(
  of: find.byType(ObjetoCasa),
  matching: find.byType(CustomPaint),
);
Finder get _imagenes =>
    find.descendant(of: find.byType(ObjetoCasa), matching: find.byType(Image));

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  GoogleFonts.config.allowRuntimeFetching = false;

  final conImagen = ManifiestoArte.fromJson({
    'version': 1,
    'objetos': {
      'OBJETO_COJIN_GRANDE': {
        'sitio': 'alfombra',
        'imagen': 'objetos/cojin_grande.webp',
      },
      'OBJETO_BANDERINES': {'sitio': 'cortina', 'imagen': 'objetos/ban.webp'},
      'OBJETO_MALO': {'sitio': 'alfombra', 'imagen': '../x.png'},
      'OBJETO_CON_TARJETA': {
        'sitio': 'alfombra',
        'imagen': 'objetos/ct.webp',
        'tarjeta': 'objetos/ct_tarjeta.webp',
      },
    },
  });

  late Directory carpeta;
  late List<String> pedidas;
  late Set<String> sinFichero;
  late ValueNotifier<ManifiestoArte> manifiesto;

  setUp(() {
    carpeta = Directory.systemTemp.createTempSync('objeto_casa_');
    pedidas = [];
    sinFichero = {};
    manifiesto = ValueNotifier(conImagen);
  });

  tearDown(() {
    if (carpeta.existsSync()) carpeta.deleteSync(recursive: true);
  });

  Future<File?> imagen(String ruta) async {
    pedidas.add(ruta);
    if (sinFichero.contains(ruta)) return null;
    final f = File('${carpeta.path}/${ruta.replaceAll('/', '_')}');
    f.writeAsBytesSync(const [0, 1, 2, 3]);
    return f;
  }

  Future<void> montar(
    WidgetTester tester, {
    required String codigo,
    required String sitio,
    Locale locale = const Locale('es'),
    bool tarjeta = false,
  }) async {
    await tester.pumpWidget(
      MaterialApp(
        locale: locale,
        localizationsDelegates: NordayCoreLocalizations.localizationsDelegates,
        supportedLocales: NordayCoreLocalizations.supportedLocales,
        home: Center(
          child: SizedBox(
            width: 200,
            height: 200,
            child: ObjetoCasa(
              codigo: codigo,
              sitio: sitio,
              manifiesto: manifiesto,
              imagen: imagen,
              tarjeta: tarjeta,
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump();
  }

  group('con imagen', () {
    testWidgets('pinta la imagen del manifiesto', (tester) async {
      await montar(tester, codigo: 'OBJETO_COJIN_GRANDE', sitio: 'alfombra');
      expect(pedidas, ['objetos/cojin_grande.webp']);
      expect(_imagenes, findsOneWidget);
      expect(_dibujos, findsNothing);
    });
  });

  group('tarjeta', () {
    testWidgets('con tarjeta: true y tarjeta en el manifiesto, la tarjeta', (
      tester,
    ) async {
      await montar(
        tester,
        codigo: 'OBJETO_CON_TARJETA',
        sitio: 'alfombra',
        tarjeta: true,
      );
      expect(pedidas, ['objetos/ct_tarjeta.webp']);
      expect(_imagenes, findsOneWidget);
      final imagen = tester.widget<Image>(_imagenes);
      expect(imagen.fit, BoxFit.contain);
    });

    testWidgets('con tarjeta: false, la imagen de siempre', (tester) async {
      await montar(tester, codigo: 'OBJETO_CON_TARJETA', sitio: 'alfombra');
      expect(pedidas, ['objetos/ct.webp']);
    });

    testWidgets('con tarjeta: true y sin tarjeta, la imagen', (tester) async {
      await montar(
        tester,
        codigo: 'OBJETO_COJIN_GRANDE',
        sitio: 'alfombra',
        tarjeta: true,
      );
      expect(pedidas, ['objetos/cojin_grande.webp']);
      expect(_imagenes, findsOneWidget);
    });
  });

  group('sin imagen, cae al dibujo de reserva', () {
    for (final sitio in [
      'alfombra',
      'planta',
      'lampara_leer',
      'cama',
      'cortina',
    ]) {
      testWidgets('sin entrada en el manifiesto, en $sitio', (tester) async {
        await montar(tester, codigo: 'OBJETO_NO_EXISTE', sitio: sitio);
        expect(_imagenes, findsNothing);
        expect(_dibujos, findsWidgets);
        expect(pedidas, isEmpty);
        expect(tester.takeException(), isNull);
      });

      testWidgets('con el fichero que no llega, en $sitio', (tester) async {
        sinFichero.add('objetos/ban.webp');
        await montar(tester, codigo: 'OBJETO_BANDERINES', sitio: sitio);
        expect(_imagenes, findsNothing);
        expect(_dibujos, findsWidgets);
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('con la ruta mala (../x.png), el servicio no da fichero: '
        'dibujo de reserva', (tester) async {
      sinFichero.add('../x.png');
      await montar(tester, codigo: 'OBJETO_MALO', sitio: 'alfombra');
      expect(pedidas, ['../x.png']);
      expect(_imagenes, findsNothing);
      expect(_dibujos, findsWidgets);
      expect(tester.takeException(), isNull);
    });
  });

  group('conReserva: false (T-112d1b)', () {
    Future<void> montarSinReserva(
      WidgetTester tester, {
      required String codigo,
    }) async {
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates:
              NordayCoreLocalizations.localizationsDelegates,
          supportedLocales: NordayCoreLocalizations.supportedLocales,
          home: Center(
            child: SizedBox(
              width: 200,
              height: 200,
              child: ObjetoCasa(
                codigo: codigo,
                sitio: 'cama',
                manifiesto: manifiesto,
                imagen: imagen,
                conReserva: false,
              ),
            ),
          ),
        ),
      );
      await tester.pump();
      await tester.pump();
    }

    testWidgets('sin entrada en el manifiesto no pinta el dibujo de reserva', (
      tester,
    ) async {
      await montarSinReserva(tester, codigo: 'OBJETO_NO_EXISTE');
      expect(_dibujos, findsNothing);
      expect(_imagenes, findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('con el fichero que no llega, tampoco', (tester) async {
      sinFichero.add('objetos/ban.webp');
      await montarSinReserva(tester, codigo: 'OBJETO_BANDERINES');
      expect(_dibujos, findsNothing);
      expect(_imagenes, findsNothing);
    });

    testWidgets('con fichero, pinta la imagen', (tester) async {
      await montarSinReserva(tester, codigo: 'OBJETO_COJIN_GRANDE');
      expect(_imagenes, findsOneWidget);
      expect(_dibujos, findsNothing);
    });
  });

  testWidgets('reconstruir varias veces pide la misma ruta UNA vez', (
    tester,
  ) async {
    sinFichero.add('objetos/ban.webp');
    await montar(tester, codigo: 'OBJETO_BANDERINES', sitio: 'cortina');
    for (var i = 0; i < 3; i++) {
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates:
              NordayCoreLocalizations.localizationsDelegates,
          supportedLocales: NordayCoreLocalizations.supportedLocales,
          home: Center(
            child: SizedBox(
              width: 200,
              height: 200,
              child: ObjetoCasa(
                codigo: 'OBJETO_BANDERINES',
                sitio: 'cortina',
                manifiesto: manifiesto,
                imagen: imagen,
              ),
            ),
          ),
        ),
      );
      await tester.pump();
    }
    expect(pedidas, ['objetos/ban.webp']);
    expect(_dibujos, findsWidgets);
  });

  group('caché común de ficheros (T-240)', () {
    setUp(ArtePrendasService.vaciarEncontradas);
    tearDown(ArtePrendasService.vaciarEncontradas);

    Widget pieza({bool conImagenInyectada = false}) => MaterialApp(
      localizationsDelegates: NordayCoreLocalizations.localizationsDelegates,
      supportedLocales: NordayCoreLocalizations.supportedLocales,
      home: Center(
        child: SizedBox(
          width: 200,
          height: 200,
          child: ObjetoCasa(
            codigo: 'OBJETO_COJIN_GRANDE',
            sitio: 'alfombra',
            manifiesto: manifiesto,
            imagen: conImagenInyectada ? imagen : null,
          ),
        ),
      ),
    );

    /// Hace que el servicio real «encuentre» el fichero, como al abrir el
    /// cuarto la primera vez.
    Future<void> encontrar(WidgetTester tester) async {
      final fichero = File('${carpeta.path}/objetos/cojin_grande.webp')
        ..createSync(recursive: true)
        ..writeAsBytesSync(const [0, 1, 2, 3]);
      final servicio = ArtePrendasService(
        cliente: MockClient((_) async => http.Response('', 404)),
        urlBase: 'https://servidor.test/api',
        carpetaCache: () async => carpeta,
      );
      final encontrado = await tester.runAsync(
        () => servicio.imagen('objetos/cojin_grande.webp'),
      );
      expect(encontrado?.path, fichero.path);
    }

    testWidgets('una pieza ya encontrada se pinta en el primer pump, al '
        'volver a montarla', (tester) async {
      await tester.pumpWidget(pieza());
      expect(_imagenes, findsNothing);

      await encontrar(tester);
      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(pieza());
      expect(_imagenes, findsOneWidget);
      expect(_dibujos, findsNothing);

      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(pieza());
      expect(_imagenes, findsOneWidget);
    });

    testWidgets('con imagen inyectada, la caché común no interviene', (
      tester,
    ) async {
      await encontrar(tester);
      await tester.pumpWidget(pieza(conImagenInyectada: true));
      expect(_imagenes, findsNothing);
      await tester.pump();
      await tester.pump();
      expect(pedidas, ['objetos/cojin_grande.webp']);
      expect(_imagenes, findsOneWidget);
    });

    testWidgets('el Image se descomprime al ancho al que se pinta: 200 × 3', (
      tester,
    ) async {
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.resetDevicePixelRatio);
      await montar(tester, codigo: 'OBJETO_COJIN_GRANDE', sitio: 'alfombra');
      final img = tester.widget<Image>(_imagenes);
      expect(img.image, isA<ResizeImage>());
      expect((img.image as ResizeImage).width, 600);
    });
  });

  group('los nombres de los 11 objetos, en los tres idiomas', () {
    const nombres = {
      'OBJETO_ALFOMBRA_REDONDA': [
        'Alfombra redonda',
        'Round rug',
        'Tapete redondo',
      ],
      'OBJETO_COJIN_GRANDE': ['Cojín grande', 'Big cushion', 'Almofada grande'],
      'OBJETO_ESTERA_HOJAS': [
        'Estera de hojas',
        'Leaf mat',
        'Esteira de folhas',
      ],
      'OBJETO_MONSTERA': [
        'Monstera en maceta',
        'Potted monstera',
        'Monstera em vaso',
      ],
      'OBJETO_BONSAI': ['Bonsái', 'Bonsai', 'Bonsai'],
      'OBJETO_GIRASOL': [
        'Girasol en maceta',
        'Potted sunflower',
        'Girassol em vaso',
      ],
      'OBJETO_LAMPARA_PIE': ['Lámpara de pie', 'Floor lamp', 'Candeeiro de pé'],
      'OBJETO_PILA_LIBROS': [
        'Pila de libros',
        'Stack of books',
        'Pilha de livros',
      ],
      'OBJETO_FAROLILLO': ['Farolillo', 'Paper lantern', 'Lanterna de papel'],
      'OBJETO_BANDERINES': ['Banderines', 'Bunting', 'Bandeirinhas'],
      'OBJETO_LUCES_INVIERNO': [
        'Luces de invierno',
        'Winter lights',
        'Luzes de inverno',
      ],
    };

    for (final idioma in const ['es', 'en', 'pt']) {
      final indice = idioma == 'es' ? 0 : (idioma == 'en' ? 1 : 2);
      testWidgets('en $idioma', (tester) async {
        late BuildContext contexto;
        await tester.pumpWidget(
          MaterialApp(
            locale: Locale(idioma),
            localizationsDelegates:
                NordayCoreLocalizations.localizationsDelegates,
            supportedLocales: NordayCoreLocalizations.supportedLocales,
            home: Builder(
              builder: (context) {
                contexto = context;
                return const SizedBox();
              },
            ),
          ),
        );
        for (final entrada in nombres.entries) {
          expect(
            CatalogosCore.producto(contexto, entrada.key, ''),
            entrada.value[indice],
            reason: entrada.key,
          );
        }
      });
    }
  });
}
