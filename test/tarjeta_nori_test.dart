import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:norday_flutter_core/l10n/norday_core_localizations.dart';
import 'package:norday_flutter_core/l10n/textos_app.dart';
import 'package:norday_flutter_core/theme/app_theme.dart';
import 'package:norday_flutter_core/theme/identidades_paleta.dart';
import 'package:norday_flutter_core/models/cuarto_nori.dart';
import 'package:norday_flutter_core/models/geometria_cuarto.dart';
import 'package:norday_flutter_core/theme/exterior_cuarto.dart';
import 'package:norday_flutter_core/theme/mascota_refresh.dart';
import 'package:norday_flutter_core/theme/prendas.dart';
import 'package:norday_flutter_core/widgets/cuarto_nori.dart';
import 'package:norday_flutter_core/widgets/nori_vestida.dart';
import 'package:norday_flutter_core/widgets/objeto_casa.dart';
import 'package:norday_flutter_core/widgets/preparacion_tarjeta_nori.dart';
import 'package:norday_flutter_core/widgets/tarjeta_nori.dart';
import 'package:norday_flutter_core/widgets/terrario_identidad.dart';

/// T-063a: la postal de Nori. Además, un test que sólo corre a petición
/// exporta la postal en las tres identidades:
/// `NORDAY_NORI_PNG=/ruta/carpeta flutter test test/tarjeta_nori_test.dart`.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  GoogleFonts.config.allowRuntimeFetching = false;

  late CasillasCuarto casillas;
  late Directory temporal;
  setUpAll(() async {
    casillas = await CasillasCuarto.cargar();
    temporal = Directory.systemTemp.createTempSync('tarjeta_nori');
  });
  tearDownAll(() => temporal.deleteSync(recursive: true));

  final identidadInicial = identidadEquipadaNotifier.value;
  tearDown(() {
    aplicarIdentidadEquipada(identidadInicial.codigo);
    aplicarPrendasEquipadas(const {});
  });

  Future<void> montar(
    WidgetTester tester,
    Widget tarjeta, {
    GlobalKey? clave,
  }) async {
    await tester.binding.setSurfaceSize(const Size(400, 500));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('es'),
        localizationsDelegates: NordayCoreLocalizations.localizationsDelegates,
        supportedLocales: NordayCoreLocalizations.supportedLocales,
        theme: AppTheme.deTema(temaEquipadoNotifier.value),
        home: Center(
          child: RepaintBoundary(key: clave, child: tarjeta),
        ),
      ),
    );
    await tester.pump();
  }

  testWidgets('pinta el nombre, el nivel y la marca, a 360 × 450', (
    tester,
  ) async {
    await montar(
      tester,
      const TarjetaNori(fase: 'CRIA', nombre: 'Pepa', nivel: 4),
    );
    expect(find.text('Pepa'), findsOneWidget);
    expect(find.text('Nivel 4'), findsOneWidget);
    expect(find.text('Norday'), findsOneWidget);
    expect(tester.getSize(find.byType(TarjetaNori)), const Size(360, 450));
  });

  testWidgets('sin nombre pinta el de la fase', (tester) async {
    await montar(
      tester,
      const TarjetaNori(fase: 'CRIA', nombre: '  ', nivel: 4),
    );
    expect(find.text('Cría'), findsOneWidget);
  });

  testWidgets('la marca es la de TextosApp, o la que se pase', (tester) async {
    TextosApp.registrar(nombre: (_) => 'Norday Habits');
    addTearDown(() => TextosApp.nombre = null);
    await montar(
      tester,
      const TarjetaNori(fase: 'CRIA', nombre: 'Pepa', nivel: 4),
    );
    expect(find.text('Norday Habits'), findsOneWidget);

    await montar(
      tester,
      const TarjetaNori(
        fase: 'CRIA',
        nombre: 'Pepa',
        nivel: 4,
        marca: 'Norday Focus',
      ),
    );
    expect(find.text('Norday Focus'), findsOneWidget);
  });

  // Una imagen para compartir no puede tener agujeros: `FondoIdentidad` no
  // pinta una base (en la app la pone el Scaffold), y una postal transparente
  // sale negra en WhatsApp o deja ilegibles las letras claras.
  for (final codigo in [
    'TEMA_PROFUNDIDAD',
    'TEMA_NEOTOKYO_PLUS',
    'TEMA_DULCE',
  ]) {
    testWidgets('la postal es opaca en $codigo', (tester) async {
      aplicarIdentidadEquipada(codigo);
      final clave = GlobalKey();
      await montar(
        tester,
        const TarjetaNori(fase: 'CRIA', nombre: 'Pepa', nivel: 4),
        clave: clave,
      );
      final pixeles = await tester.runAsync(() async {
        final frontera =
            clave.currentContext!.findRenderObject() as RenderRepaintBoundary;
        final imagen = await frontera.toImage();
        final datos = await imagen.toByteData();
        return (datos!, imagen.width, imagen.height);
      });
      final (datos, ancho, alto) = pixeles!;
      int alfa(int x, int y) => datos.getUint8((y * ancho + x) * 4 + 3);
      for (final (x, y) in [
        (0, 0),
        (ancho - 1, 0),
        (0, alto - 1),
        (ancho - 1, alto - 1),
        (ancho ~/ 2, alto - 1),
      ]) {
        expect(alfa(x, y), 255, reason: 'píxel ($x, $y) transparente');
      }
    });
  }

  // T-153a: la postal pinta el cuarto.
  PreparacionTarjetaNori prep({
    Map<String, String> casa = const {'cama': 'OBJETO_CAMA_X'},
    Map<String, File>? ficheros,
  }) => PreparacionTarjetaNori(
    casa: casa,
    casillas: casillas,
    ficheros:
        ficheros ??
        {for (final c in casa.keys) c: File('${temporal.path}/$c.png')},
    mascaraCristal: null,
  );

  testWidgets('la postal pinta el cuarto, no la escena vieja (T-153a)', (
    tester,
  ) async {
    await montar(
      tester,
      TarjetaNori(fase: 'CRIA', nombre: 'Pepa', nivel: 4, preparacion: prep()),
    );
    expect(find.byType(CuartoNori), findsOneWidget);
    expect(find.byType(TerrarioIdentidad), findsNothing);
    final cuarto = tester.widget<CuartoNori>(find.byType(CuartoNori));
    expect(cuarto.piezas.keys, contains('cama'));
    expect(cuarto.piezas['cama'], isA<SizedBox>());
    expect(find.byType(ObjetoCasa), findsNothing);
    expect(
      find.descendant(
        of: find.byType(CuartoNori),
        matching: find.byType(NoriVestida),
      ),
      findsOneWidget,
    );
    expect(find.byType(NoriVestida), findsOneWidget);
  });

  testWidgets(
    'el cuarto va a sangre: 360 de ancho, sin techo, con la ventana y Nori '
    'enteras',
    (tester) async {
      await montar(
        tester,
        TarjetaNori(
          fase: 'CRIA',
          nombre: 'Pepa',
          nivel: 4,
          preparacion: prep(
            casa: const {'ventana': 'OBJ_V', 'techo': 'OBJ_T', 'cama': 'OBJ_C'},
          ),
        ),
      );
      final caja = tester.getRect(
        find.byKey(const ValueKey('cuarto_en_pequeno')),
      );
      final tarjeta = tester.getRect(find.byType(TarjetaNori));
      expect(caja.size, const Size(360, 360));
      expect(caja.topLeft, tarjeta.topLeft);

      Rect rectDe(String capa) => tester.getRect(
        find
            .descendant(
              of: find.byKey(ValueKey('capa_$capa')),
              matching: find.byType(Image),
            )
            .first,
      );
      expect(rectDe('techo').bottom, lessThanOrEqualTo(caja.top + 1));

      final dentro = caja.inflate(1);
      final ventana = rectDe('ventana');
      expect(dentro.contains(ventana.topLeft), isTrue, reason: '$ventana');
      expect(dentro.contains(ventana.bottomRight), isTrue, reason: '$ventana');

      // La caja cuadrada de `NoriVestida` lleva margen transparente por
      // debajo de los pies: por eso se mira su arriba y sus lados, y la casilla
      // `nori` (donde pisa) por geometría, desplazada lo que sube el cuarto.
      final nori = tester.getRect(find.byType(NoriVestida));
      expect(dentro.contains(nori.topLeft), isTrue, reason: '$nori');
      expect(nori.right, lessThanOrEqualTo(caja.right + 1));
      final g = GeometriaCuarto.calcular(casillas, const Size(360, 780));
      final subida = g.casillas['ventana']!.top - 8 * g.k;
      final casillaNori = g.casillas['nori']!.shift(Offset(0, -subida));
      expect(casillaNori.top, greaterThanOrEqualTo(0));
      expect(casillaNori.bottom, lessThanOrEqualTo(360));
    },
  );

  testWidgets('el exterior y la fase son los de DatosNori', (tester) async {
    faseMascotaNotifier.value = 'CRIA';
    addTearDown(() => faseMascotaNotifier.value = null);
    await montar(
      tester,
      TarjetaNori.de(
        const DatosNori(
          fase: 'ADULTO',
          nombre: 'Pepa',
          nivel: 7,
          exterior: EstadoExterior.noche,
        ),
        preparacion: prep(),
      ),
    );
    expect(
      tester.widget<CuartoNori>(find.byType(CuartoNori)).exterior,
      EstadoExterior.noche,
    );
    expect(
      tester
          .widget<NoriVestida>(
            find.descendant(
              of: find.byType(CuartoNori),
              matching: find.byType(NoriVestida),
            ),
          )
          .fase,
      'ADULTO',
    );
  });

  for (final codigo in [
    'TEMA_PROFUNDIDAD',
    'TEMA_NEOTOKYO_PLUS',
    'TEMA_DULCE',
  ]) {
    testWidgets('sin desbordes en $codigo con un nombre largo', (tester) async {
      aplicarIdentidadEquipada(codigo);
      await montar(
        tester,
        TarjetaNori(
          fase: 'ADULTO',
          nombre:
              'Un nombre larguísimo que no cabe en una sola línea de la '
              'postal de Nori',
          nivel: 12,
          marca: 'Norday Habits',
          preparacion: prep(),
        ),
      );
      expect(tester.takeException(), isNull);
      expect(find.byType(CuartoNori), findsOneWidget);
    });
  }

  final carpeta = Platform.environment['NORDAY_NORI_PNG'];
  testWidgets('exporta la postal en las tres identidades', (tester) async {
    for (final codigo in [
      'TEMA_PROFUNDIDAD',
      'TEMA_NEOTOKYO_PLUS',
      'TEMA_DULCE',
    ]) {
      aplicarIdentidadEquipada(codigo);
      final clave = GlobalKey();
      // Primero se prepara (como hace Habits) y luego se monta con ello.
      await montar(tester, const SizedBox());
      final preparacion = await tester.runAsync(
        () => prepararTarjetaNori(tester.element(find.byType(Center).first)),
      );
      await montar(
        tester,
        TarjetaNori(
          fase: 'ADULTO',
          nombre: 'Pepa',
          nivel: 7,
          marca: 'Norday Habits',
          preparacion: preparacion,
        ),
        clave: clave,
      );
      // Las imágenes de Nori se decodifican fuera del reloj falso: un pump
      // no basta (sin esto, la primera identidad salía sin Nori).
      for (var i = 0; i < 5; i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 200)),
        );
        await tester.pump(const Duration(milliseconds: 200));
      }
      await tester.runAsync(() async {
        final frontera =
            clave.currentContext!.findRenderObject() as RenderRepaintBoundary;
        final imagen = await frontera.toImage(pixelRatio: 3);
        final bytes = await imagen.toByteData(format: ui.ImageByteFormat.png);
        File(
          '$carpeta/nori_$codigo.png',
        ).writeAsBytesSync(bytes!.buffer.asUint8List());
      });
    }
  }, skip: carpeta == null);
}
