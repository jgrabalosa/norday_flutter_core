import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart' show SynchronousFuture;
import 'package:flutter/services.dart' show ByteData, CachingAssetBundle;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:norday_flutter_core/norday_flutter_core.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// T-111a: el esqueleto del cuarto de Nori. Además, un test que sólo corre a
/// petición exporta tres pantallas:
/// `NORDAY_CUARTO_PNG=/ruta/carpeta flutter test test/cuarto_nori_test.dart`.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late CasillasCuarto c;
  late Map<String, dynamic> jsonReal;

  setUpAll(() async {
    c = await CasillasCuarto.cargar();
    final texto = await File(
      'assets/cuarto/casillas_nori_v1.json',
    ).readAsString();
    jsonReal = jsonDecode(texto) as Map<String, dynamic>;
  });

  tearDown(() {
    cuartoEquipadoNotifier.value = const {};
  });

  Map<String, dynamic> copiaJson() =>
      jsonDecode(jsonEncode(jsonReal)) as Map<String, dynamic>;

  Future<void> montar(
    WidgetTester tester,
    Size pantalla,
    Widget cuarto, {
    Key? clave,
  }) async {
    tester.view.physicalSize = pantalla;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        home: Scaffold(
          body: RepaintBoundary(key: clave, child: cuarto),
        ),
      ),
    );
  }

  group('el modelo', () {
    test(
      'lee el JSON real del asset: 12 casillas, el cristal y los fondos',
      () {
        expect(c.casillas.length, 12);
        expect(
          c.casillas.keys.toSet(),
          containsAll([
            'ventana',
            'libreria',
            'cama',
            'mesilla',
            'sillon',
            'lampara_leer',
            'alfombra',
            'nori',
            'planta',
            'despertador',
            'lampara_techo',
            'cortina',
          ]),
        );
        expect(c.pantallaRef, const Size(1080, 2340));
        expect(c.cuartoPx, const Size(1080, 1015));
        expect(c.cuartoArribaPx, 342);
        expect(c.hojaDesdePx, 1700);
        expect(c.botonesDesde, 1520);
        expect(c.botonesHasta, 1696);
        final v = c.casillas['ventana']!;
        expect(
          v.cristalFraccion,
          const Rect.fromLTRB(0.193, 0.073, 0.807, 0.906),
        );
        expect(v.lienzo, const Size(1294, 1434));
        expect(v.apoyo, ApoyoCasilla.centro);
        expect(c.casillas['lampara_techo']!.apoyo, ApoyoCasilla.arribaCentro);
        expect(c.casillas['lampara_techo']!.y0, lessThan(0));
        expect(c.casillas['cama']!.apoyo, ApoyoCasilla.abajoCentro);
        expect(c.casillas['sillon']!.angulo, 'girado_al_centro');
        expect(c.casillas['nori']!.angulo, isNull);
        expect(
          c.fondos.keys,
          containsAll(['techo', 'pared', 'suelo', 'exterior']),
        );
        expect(c.fondos.length, 4);
        expect(c.fondos['pared']!.px, const Rect.fromLTRB(0, 0, 1080, 1052));
        expect(c.fondos['techo']!.px, const Rect.fromLTRB(0, 0, 1080, 205));
        expect(c.fondos['suelo']!.px, const Rect.fromLTRB(0, 1052, 1080, 2340));
        expect(c.fondos['exterior']!.px, isNull);
        expect(c.fondos['exterior']!.dentroDe, 'ventana');
        expect(c.ids.length, 16);
      },
    );

    test('sombras por casilla, opcional, horizonte y color de la sombra', () {
      expect(c.casillas['cama']!.sombras, [
        TipoSombra.pared,
        TipoSombra.contacto,
      ]);
      expect(c.casillas['sillon']!.sombras, [TipoSombra.patas]);
      expect(c.casillas['ventana']!.sombras, isEmpty);
      expect(c.casillas['cortina']!.opcional, isTrue);
      expect(c.casillas['cama']!.opcional, isFalse);
      expect(c.horizontePx, 690);
      expect(c.colorSombra, const Color.fromARGB(255, 70, 45, 25));
      expect(
        () => c.casillas['cama']!.sombras.add(TipoSombra.patas),
        throwsUnsupportedError,
      );
    });

    test('sin «sombras» en la casilla: lista vacía inmodificable', () {
      final j = copiaJson();
      (j['casillas']['cama'] as Map).remove('sombras');
      final cama = CasillasCuarto.desdeJson(j).casillas['cama']!;
      expect(cama.sombras, isEmpty);
      expect(() => cama.sombras.add(TipoSombra.pared), throwsUnsupportedError);
    });

    test('una sombra desconocida lanza con su nombre', () {
      final j = copiaJson();
      j['casillas']['cama']['sombras'] = ['pared', 'brillo'];
      expect(
        () => CasillasCuarto.desdeJson(j),
        throwsA(
          isA<FormatException>().having(
            (e) => e.message,
            'mensaje',
            'casillas.cama.sombras: valor desconocido «brillo»',
          ),
        ),
      );
    });

    test('sin horizonte_px o sin sombras.color lanza con su nombre', () {
      void sin(String nombre, void Function(Map<String, dynamic>) quitar) {
        final j = copiaJson();
        quitar(j);
        expect(
          () => CasillasCuarto.desdeJson(j),
          throwsA(
            isA<FormatException>().having(
              (e) => e.message,
              'mensaje',
              contains(nombre),
            ),
          ),
          reason: nombre,
        );
      }

      sin('horizonte_px', (j) => j.remove('horizonte_px'));
      sin('sombras.color', (j) => j['sombras'].remove('color'));
      sin('sombras.color', (j) => j.remove('sombras'));
      sin('sombras.color', (j) => j['sombras']['color'] = [70, 45]);
      sin('sombras.color', (j) => j['sombras']['color'] = [70, 45, 300]);
    });

    test('cargar lee una vez y guarda', () async {
      expect(CasillasCuarto.cargadas, same(c));
      expect(await CasillasCuarto.cargar(), same(c));
    });

    test('los campos desconocidos se ignoran', () {
      final j = copiaJson()
        ..['campo_nuevo'] = 1
        ..['casillas']['cama']['otro'] = 'x';
      expect(CasillasCuarto.desdeJson(j).casillas.length, 12);
    });

    test('sin un campo necesario: FormatException con su nombre', () {
      void sin(String nombre, void Function(Map<String, dynamic>) quitar) {
        final j = copiaJson();
        quitar(j);
        expect(
          () => CasillasCuarto.desdeJson(j),
          throwsA(
            isA<FormatException>().having(
              (e) => e.message,
              'mensaje',
              contains(nombre),
            ),
          ),
          reason: nombre,
        );
      }

      sin('hoja_desde_px', (j) => j.remove('hoja_desde_px'));
      sin('cuarto_arriba_px', (j) => j.remove('cuarto_arriba_px'));
      sin('pantalla_ref', (j) => j.remove('pantalla_ref'));
      sin(
        'casillas.cama.lienzo_px',
        (j) => j['casillas']['cama'].remove('lienzo_px'),
      );
      sin('casillas.cama.x', (j) => j['casillas']['cama'].remove('x'));
      sin('casillas.cama.apoyo', (j) => j['casillas']['cama'].remove('apoyo'));
      sin(
        'casillas.ventana.cristal_fraccion',
        (j) => j['casillas']['ventana']['cristal_fraccion'] = [1, 2],
      );
      sin('fondos.pared.px', (j) => j['fondos']['pared'].remove('px'));
      sin('casillas', (j) => j.remove('casillas'));
    });
  });

  group('la geometría', () {
    test('en 1080 x 2340 cada casilla cae en su fracción del cuarto', () {
      final g = GeometriaCuarto.calcular(c, const Size(1080, 2340));
      expect(g.k, closeTo(1, 1e-9));
      expect(g.desplazamientoX, 0);
      for (final casilla in c.casillas.values) {
        final r = g.casillas[casilla.id]!;
        expect(r.left, closeTo(casilla.x0 * 1080, 1), reason: casilla.id);
        expect(r.top, closeTo(342 + casilla.y0 * 1015, 1), reason: casilla.id);
        expect(r.right, closeTo(casilla.x1 * 1080, 1), reason: casilla.id);
        expect(
          r.bottom,
          closeTo(342 + casilla.y1 * 1015, 1),
          reason: casilla.id,
        );
      }
      expect(g.lineaSuelo, closeTo(342 + 0.7 * 1015, 1));
      expect(g.fondos['pared']!.bottom, closeTo(g.lineaSuelo, 1));
      expect(g.fondos['suelo']!.top, closeTo(g.lineaSuelo, 1));
      expect(g.fondos['techo'], const Rect.fromLTRB(0, 0, 1080, 205));
      expect(g.fondos['pared']!.top, 0);
      expect(g.fondos['suelo']!.bottom, 2340);
      expect(g.botones.top, 1520);
      expect(g.botones.bottom, 1696);
      expect(g.hoja.top, 1700);
      expect(g.hoja.bottom, 2340);
      final v = g.casillas['ventana']!;
      expect(g.exterior!.left, closeTo(v.left + 0.193 * v.width, 1e-6));
      expect(g.exterior!.bottom, closeTo(v.top + 0.906 * v.height, 1e-6));
    });

    test(
      'en 1080 x 1920: k = 1, la hoja asoma lo que queda, no menos que su pestaña',
      () {
        final g = GeometriaCuarto.calcular(c, const Size(1080, 1920));
        expect(g.k, closeTo(1, 1e-9));
        expect(g.hoja.top, 1700);
        expect(g.hoja.height, 220);
        expect(g.hoja.height, greaterThanOrEqualTo(kPestanaMinimaHoja * g.k));
        expect(g.botones.top, 1520);
        expect(g.fondos['suelo']!.bottom, 2340);
      },
    );

    test(
      'con alto de sobra, la hoja asoma siempre lo mismo y todo sube con ella',
      () {
        final g = GeometriaCuarto.calcular(c, const Size(1080, 2600));
        expect(g.hoja.height, closeTo(2340 - 1700, 1e-9));
        expect(g.hoja.top, closeTo(1960, 1e-9));
        expect(g.botones.top, closeTo(1780, 1e-9));
        expect(g.botones.height, closeTo(176, 1e-9));
        expect(g.botones.bottom + 4, closeTo(g.hoja.top, 1e-9));
        expect(g.fondos['suelo']!.bottom, closeTo(g.hoja.top + 640, 1e-9));
        expect(g.fondos['suelo']!.top, closeTo(g.lineaSuelo, 1));
        // El cuarto no se mueve: se ancla arriba.
        expect(g.casillas['cama']!.top, closeTo(342 + 0.392 * 1015, 1));
      },
    );

    test(
      'con altoMinimoHoja la hoja asoma al menos eso; sin él, como antes',
      () {
        const p = Size(360, 640);
        final con = GeometriaCuarto.calcular(c, p, altoMinimoHoja: 96);
        final sin = GeometriaCuarto.calcular(c, p);
        expect(con.hoja.height, greaterThanOrEqualTo(96 - 1e-9));
        expect(con.k, lessThan(sin.k));
        expect(sin.k, closeTo(360 / 1080, 1e-9));
        expect(
          GeometriaCuarto.calcular(c, p, altoMinimoHoja: 0).hoja,
          sin.hoja,
        );
      },
    );

    test('el alto mínimo: justo la pestaña, y por debajo manda el alto', () {
      final g = GeometriaCuarto.calcular(c, const Size(1080, 1796));
      expect(g.k, closeTo(1, 1e-9));
      expect(g.hoja.height, closeTo(kPestanaMinimaHoja, 1e-9));
      final corta = GeometriaCuarto.calcular(c, const Size(1080, 1000));
      expect(corta.k, lessThan(1));
      expect(corta.hoja.height, closeTo(kPestanaMinimaHoja * corta.k, 1e-6));
    });

    test('con altoHojaFijo la hoja mide exacto y botones y suelo bajan', () {
      const p = Size(411, 770);
      final g = GeometriaCuarto.calcular(c, p, altoHojaFijo: 40);
      final antes = GeometriaCuarto.calcular(c, p);
      expect(g.k, closeTo(411 / 1080, 1e-9));
      expect(g.hoja.height, closeTo(40, 1e-9));
      expect(g.hoja.top, closeTo(730, 1e-9));
      expect(g.botones.bottom + 4 * g.k, closeTo(g.hoja.top, 1e-9));
      expect(g.botones.height, closeTo(176 * g.k, 1e-9));
      expect(g.botones.top, greaterThan(antes.botones.top));
      expect(g.fondos['suelo']!.bottom, closeTo(g.hoja.top + 640 * g.k, 1e-9));
      // El cuarto se ancla arriba: la cama no se mueve.
      expect(
        g.casillas['cama']!.top,
        closeTo(antes.casillas['cama']!.top, 1e-9),
      );
    });

    test('con altoHojaFijo en 360 x 640, k = 360/1080 y la hoja asoma 40', () {
      final g = GeometriaCuarto.calcular(
        c,
        const Size(360, 640),
        altoHojaFijo: 40,
      );
      expect(g.k, closeTo(360 / 1080, 1e-9));
      expect(g.hoja.height, closeTo(40, 1e-9));
    });

    test('con altoHojaFijo en un alto muy corto, k se limita', () {
      final g = GeometriaCuarto.calcular(
        c,
        const Size(1080, 900),
        altoHojaFijo: 40,
      );
      expect(g.hoja.top, greaterThanOrEqualTo(1700 * g.k - 1e-9));
      expect(g.hoja.height, closeTo(40, 1e-9));
    });

    test('altoHojaFijo: 0 da lo mismo que sin el parámetro', () {
      for (final p in const [
        Size(411, 770),
        Size(1080, 2340),
        Size(1080, 900),
      ]) {
        final a = GeometriaCuarto.calcular(c, p);
        final b = GeometriaCuarto.calcular(c, p, altoHojaFijo: 0);
        expect(b.k, a.k);
        expect(b.casillas, a.casillas);
        expect(b.fondos, a.fondos);
        expect(b.botones, a.botones);
        expect(b.hoja, a.hoja);
      }
    });

    test('un área absurda con altoHojaFijo tampoco da tamaños negativos', () {
      for (final p in const [
        Size.zero,
        Size(10, 10),
        Size(1080, 50),
        Size(0, 2340),
        Size(-5, -5),
      ]) {
        final g = GeometriaCuarto.calcular(c, p, altoHojaFijo: 40);
        expect(g.k, greaterThanOrEqualTo(0), reason: '$p');
        for (final r in [
          ...g.casillas.values,
          ...g.fondos.values,
          g.botones,
          g.hoja,
        ]) {
          expect(r.width, greaterThanOrEqualTo(0), reason: '$p');
          expect(r.height, greaterThanOrEqualTo(0), reason: '$p');
        }
      }
    });

    test(
      'en una tablet 1600 x 2560 manda el alto, centrado, y los fondos llegan a los bordes',
      () {
        const p = Size(1600, 2560);
        final g = GeometriaCuarto.calcular(c, p);
        expect(g.k, closeTo(2560 / (1700 + kPestanaMinimaHoja), 1e-9));
        expect(g.k, lessThan(1600 / 1080));
        expect(g.desplazamientoX, greaterThan(0));
        expect(g.cuarto.center.dx, closeTo(800, 1e-6));
        expect(g.cuarto.top, closeTo(342 * g.k, 1e-6));
        for (final id in ['techo', 'pared', 'suelo']) {
          expect(g.fondos[id]!.left, 0, reason: id);
          expect(g.fondos[id]!.right, 1600, reason: id);
        }
        expect(g.hoja.height, closeTo(kPestanaMinimaHoja * g.k, 1e-6));
        expect(g.hoja.bottom, 2560);
        final cama = c.casillas['cama']!;
        expect(
          g.casillas['cama']!.left,
          closeTo(g.desplazamientoX + cama.x0 * 1080 * g.k, 1e-6),
        );
      },
    );

    test('un área absurda no lanza ni da tamaños negativos', () {
      for (final p in const [
        Size.zero,
        Size(10, 10),
        Size(1080, 50),
        Size(0, 2340),
        Size(-5, -5),
      ]) {
        final g = GeometriaCuarto.calcular(c, p);
        expect(g.k, greaterThanOrEqualTo(0), reason: '$p');
        for (final r in [
          ...g.casillas.values,
          ...g.fondos.values,
          g.botones,
          g.hoja,
          g.exterior!,
        ]) {
          expect(r.width, greaterThanOrEqualTo(0), reason: '$p');
          expect(r.height, greaterThanOrEqualTo(0), reason: '$p');
        }
      }
    });
  });

  group('el widget', () {
    Widget pieza(String id, {bool alterna = false}) => alterna
        ? DecoratedBox(
            key: Key('pieza_$id'),
            decoration: const BoxDecoration(color: Colors.red),
          )
        : ColoredBox(key: Key('pieza_$id'), color: Colors.blue);

    Map<String, Widget> todas({bool alterna = false}) => {
      for (final id in c.ids) id: pieza(id, alterna: alterna),
    };

    testWidgets('cambiar la pieza de una casilla por otra no mueve nada', (
      tester,
    ) async {
      const p = Size(1080, 2340);
      Future<Map<String, Rect>> rects(bool alterna) async {
        await montar(
          tester,
          p,
          CuartoNori(
            casillas: c,
            piezas: todas(alterna: alterna),
          ),
        );
        return {
          for (final id in c.casillas.keys)
            id: tester.getRect(find.byKey(Key('pieza_$id'))),
        };
      }

      final a = await rects(false);
      final b = await rects(true);
      final g = GeometriaCuarto.calcular(c, p);
      for (final id in c.casillas.keys) {
        expect(a[id], b[id], reason: id);
        expect(a[id]!.left, closeTo(g.casillas[id]!.left, 0.01), reason: id);
        expect(a[id]!.size.width, closeTo(g.casillas[id]!.width, 0.01));
      }
    });

    testWidgets(
      'cualquier pared (también una de verdad) deja ver el exterior por el cristal',
      (tester) async {
        const p = Size(1080, 2340);
        // Una pared «de verdad»: una imagen opaca que no trae ningún agujero.
        await montar(
          tester,
          p,
          CuartoNori(
            casillas: c,
            provisionales: true,
            piezas: {'pared': pieza('pared')},
          ),
        );
        final g = GeometriaCuarto.calcular(c, p);
        final pared = g.fondos['pared']!;
        final cristal = g.exterior!;
        final recorte = tester.widget<ClipPath>(
          find.descendant(
            of: find.byKey(const ValueKey('capa_pared')),
            matching: find.byType(ClipPath),
          ),
        );
        final camino = recorte.clipper!.getClip(pared.size);
        // En coordenadas de la pared: el centro del cristal queda fuera (se ve
        // el exterior); un punto de pared lejos de la ventana, dentro.
        expect(camino.contains(cristal.center - pared.topLeft), isFalse);
        expect(
          camino.contains(Offset(pared.width * 0.9, pared.height * 0.5)),
          isTrue,
        );
      },
    );

    testWidgets('las capas van en el orden de la lista', (tester) async {
      await montar(
        tester,
        const Size(1080, 2340),
        CuartoNori(
          casillas: c,
          provisionales: true,
          nori: const SizedBox(),
          botones: const SizedBox(),
          hoja: const SizedBox(),
        ),
      );
      final ids = [
        for (final w in tester.widgetList<Positioned>(find.byType(Positioned)))
          if (w.key is ValueKey && (w.key as ValueKey).value is String)
            ((w.key as ValueKey).value as String),
      ].where((k) => k.startsWith('capa_')).map((k) => k.substring(5)).toList();
      // Sin casilla elegida ni tocables no entra casillas_tocables, y sin
      // luzPorHora no entran tinte ni luces.
      expect(
        ids,
        ordenCapasCuarto
            .where(
              (id) =>
                  !const {'casillas_tocables', 'tinte', 'luces'}.contains(id),
            )
            .toList(),
      );
      expect(ordenCapasCuarto, [
        'exterior',
        'pared',
        'suelo',
        'techo',
        'ventana',
        'cortina',
        'libreria',
        'planta',
        'lampara_leer',
        'sillon',
        'mesilla',
        'despertador',
        'cama',
        'alfombra',
        'nori',
        'cable',
        'lampara_techo',
        'luz_casa',
        'tinte',
        'luces',
        'casillas_tocables',
        'botones',
        'hoja',
      ]);
    });

    testWidgets(
      'sin pieza, la provisional: tamaño exacto de la casilla y su id',
      (tester) async {
        const p = Size(1080, 2340);
        await montar(tester, p, CuartoNori(casillas: c, provisionales: true));
        final g = GeometriaCuarto.calcular(c, p);
        for (final id in c.casillas.keys) {
          expect(find.text(id), findsOneWidget, reason: id);
        }
        final caja = tester.getRect(
          find.descendant(
            of: find.byKey(const ValueKey('capa_cama')),
            matching: find.byType(DecoratedBox),
          ),
        );
        expect(caja.size.width, closeTo(g.casillas['cama']!.width, 0.01));
        expect(caja.size.height, closeTo(g.casillas['cama']!.height, 0.01));
      },
    );

    testWidgets('sin botones ni hoja, esas capas no existen', (tester) async {
      await montar(tester, const Size(1080, 2340), CuartoNori(casillas: c));
      expect(find.byKey(const ValueKey('capa_botones')), findsNothing);
      expect(find.byKey(const ValueKey('capa_hoja')), findsNothing);
    });

    testWidgets('botones y hoja caen en su zona', (tester) async {
      await montar(
        tester,
        const Size(1080, 2340),
        CuartoNori(
          casillas: c,
          botones: const SizedBox(key: Key('b')),
          hoja: const SizedBox(key: Key('h')),
        ),
      );
      expect(tester.getRect(find.byKey(const Key('b'))).top, 1520);
      expect(tester.getRect(find.byKey(const Key('b'))).bottom, 1696);
      expect(tester.getRect(find.byKey(const Key('h'))).top, 1700);
      expect(tester.getRect(find.byKey(const Key('h'))).bottom, 2340);
    });

    testWidgets('accesibilidad: decorativo salvo nori, botones y hoja', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await montar(
        tester,
        const Size(1080, 2340),
        CuartoNori(
          casillas: c,
          nori: Semantics(label: 'Soy Nori', child: const SizedBox.expand()),
          botones: Semantics(label: 'Mis botones', child: const SizedBox()),
          hoja: Semantics(label: 'Mi hoja', child: const SizedBox()),
        ),
      );
      expect(find.semantics.byLabel('Soy Nori'), findsOneWidget);
      expect(find.semantics.byLabel('Mis botones'), findsOneWidget);
      expect(find.semantics.byLabel('Mi hoja'), findsOneWidget);
      expect(find.semantics.byLabel('cama'), findsNothing);
      expect(find.semantics.byLabel('ventana'), findsNothing);
      handle.dispose();
    });

    testWidgets(
      'el cable va del borde de arriba al centro de arriba de la lámpara',
      (tester) async {
        await montar(tester, const Size(1080, 2340), CuartoNori(casillas: c));
        final pintor = tester
            .widget<CustomPaint>(
              find.descendant(
                of: find.byKey(const ValueKey('capa_cable')),
                matching: find.byType(CustomPaint),
              ),
            )
            .painter!;
        final g = GeometriaCuarto.calcular(c, const Size(1080, 2340));
        final l = g.casillas['lampara_techo']!;
        final dibujado = <Offset>[];
        final lienzo = _LienzoEspia(dibujado);
        pintor.paint(lienzo, const Size(1080, 2340));
        expect(dibujado, [Offset(l.center.dx, 0), Offset(l.center.dx, l.top)]);
      },
    );

    testWidgets(
      'los bordes de depuración enseñan id y tamaño en H; sin ellos, nada',
      (tester) async {
        await montar(tester, const Size(1080, 2340), CuartoNori(casillas: c));
        expect(find.textContaining(' H'), findsNothing);
        await montar(
          tester,
          const Size(1080, 2340),
          CuartoNori(
            casillas: c,
            depuracion: const DepuracionCuarto(bordes: true),
          ),
        );
        expect(find.text('cama 1.65 × 2.23 H'), findsOneWidget);
        expect(find.textContaining(' H'), findsNWidgets(12));
      },
    );

    testWidgets('mesilla y despertador van antes que la cama', (tester) async {
      await montar(
        tester,
        const Size(1080, 2340),
        CuartoNori(casillas: c, provisionales: true),
      );
      final claves = [
        for (final w in tester.widgetList<Positioned>(find.byType(Positioned)))
          if (w.key is ValueKey && (w.key as ValueKey).value is String)
            (w.key as ValueKey).value as String,
      ];
      final cama = claves.indexOf('capa_cama');
      expect(cama, isNonNegative);
      expect(claves.indexOf('capa_mesilla'), lessThan(cama));
      expect(claves.indexOf('capa_despertador'), lessThan(cama));
      expect(claves.indexOf('capa_mesilla'), isNonNegative);
      expect(claves.indexOf('capa_despertador'), isNonNegative);
    });

    testWidgets('sin provisionales y sin piezas, una casilla vacía no pinta', (
      tester,
    ) async {
      await montar(tester, const Size(1080, 2340), CuartoNori(casillas: c));
      expect(find.byKey(const ValueKey('capa_cama')), findsNothing);
      expect(find.byKey(const ValueKey('sombra_contacto_cama')), findsNothing);
      expect(find.text('cama'), findsNothing);
      expect(find.byKey(const ValueKey('capa_ventana')), findsNothing);
      expect(find.byKey(const ValueKey('capa_pared')), findsOneWidget);
      expect(find.byKey(const ValueKey('capa_suelo')), findsOneWidget);
      expect(find.byKey(const ValueKey('capa_techo')), findsOneWidget);
      expect(find.byKey(const ValueKey('capa_exterior')), findsNothing);
      // Sin ventana, tampoco hueco en la pared.
      expect(
        find.descendant(
          of: find.byKey(const ValueKey('capa_pared')),
          matching: find.byType(ClipPath),
        ),
        findsNothing,
      );
    });

    testWidgets('con una pieza en cama y sin provisionales: capa y sombra', (
      tester,
    ) async {
      await montar(
        tester,
        const Size(1080, 2340),
        CuartoNori(casillas: c, piezas: {'cama': pieza('cama')}),
      );
      expect(find.byKey(const ValueKey('capa_cama')), findsOneWidget);
      // Sin forma, no hay sombra (nunca se inventa).
      expect(find.byKey(const ValueKey('sombra_contacto_cama')), findsNothing);
      expect(find.byKey(const ValueKey('sombra_pared_cama')), findsNothing);
      expect(find.byKey(const ValueKey('capa_mesilla')), findsNothing);
    });

    testWidgets('el fondo va al ancho del rectángulo y alineado arriba', (
      tester,
    ) async {
      for (final p in const [Size(1080, 2340), Size(1080, 2600)]) {
        await montar(
          tester,
          p,
          CuartoNori(
            casillas: c,
            piezas: {
              'suelo': const SizedBox(
                key: Key('mi_suelo'),
                width: 1080,
                height: 1288,
              ),
            },
          ),
        );
        final r = tester.getRect(find.byKey(const Key('mi_suelo')));
        expect(r.left, closeTo(0, 0.01), reason: '$p');
        expect(r.right, closeTo(1080, 0.01), reason: '$p');
        expect(r.top, closeTo(1052, 1), reason: '$p');
        expect(r.height, closeTo(1288, 0.01), reason: '$p');
      }
    });

    group('la máscara del cristal', () {
      const p = Size(1080, 2340);

      Future<ui.Image> imagenMascara() async {
        final rec = ui.PictureRecorder();
        final lienzo = Canvas(rec);
        lienzo.drawRect(
          const Rect.fromLTWH(3, 3, 4, 4),
          Paint()..color = const Color(0xFF000000),
        );
        return rec.endRecording().toImage(10, 10);
      }

      CuartoNori cuarto(ImageProvider? m) =>
          CuartoNori(casillas: c, provisionales: true, mascaraCristal: m);

      testWidgets('con máscara el exterior llena la casilla ventana; sin ella, '
          'g.exterior', (tester) async {
        final img = (await tester.runAsync(imagenMascara))!;
        addTearDown(img.dispose);
        final g = GeometriaCuarto.calcular(c, p);
        final ext = find.byKey(const ValueKey('exterior_tarde'));

        await montar(tester, p, cuarto(null));
        expect(tester.getRect(ext), g.exterior);

        await montar(tester, p, cuarto(_ProveedorImagen(img)));
        await tester.pump();
        await tester.pump();
        expect(tester.getRect(ext), g.casillas['ventana']);
        expect(find.byType(ShaderMask), findsOneWidget);

        // Quitar la máscara vuelve al rectángulo.
        await montar(tester, p, cuarto(null));
        await tester.pump();
        expect(tester.getRect(ext), g.exterior);
        expect(find.byType(ShaderMask), findsNothing);
      });

      testWidgets('con máscara y cajaCristal, el exterior ocupa esa caja de la '
          'casilla ventana; sin caja, la casilla entera', (tester) async {
        final img = (await tester.runAsync(imagenMascara))!;
        addTearDown(img.dispose);
        final v = GeometriaCuarto.calcular(c, p).casillas['ventana']!;
        final ext = find.byKey(const ValueKey('exterior_tarde'));
        const caja = Rect.fromLTRB(0.1, 0.2, 0.9, 0.7);

        await montar(
          tester,
          p,
          CuartoNori(
            casillas: c,
            provisionales: true,
            mascaraCristal: _ProveedorImagen(img),
            cajaCristal: caja,
          ),
        );
        await tester.pump();
        await tester.pump();
        final r = tester.getRect(ext);
        expect(r.left, closeTo(v.left + 0.1 * v.width, 0.01));
        expect(r.top, closeTo(v.top + 0.2 * v.height, 0.01));
        expect(r.right, closeTo(v.left + 0.9 * v.width, 0.01));
        expect(r.bottom, closeTo(v.top + 0.7 * v.height, 0.01));

        await montar(
          tester,
          p,
          CuartoNori(
            casillas: c,
            provisionales: true,
            mascaraCristal: _ProveedorImagen(img),
          ),
        );
        await tester.pump();
        await tester.pump();
        expect(tester.getRect(ext), v);
      });

      testWidgets('sin máscara, cajaCristal no cuenta: g.exterior', (
        tester,
      ) async {
        final g = GeometriaCuarto.calcular(c, p);
        await montar(
          tester,
          p,
          CuartoNori(
            casillas: c,
            provisionales: true,
            cajaCristal: const Rect.fromLTRB(0.1, 0.2, 0.9, 0.7),
          ),
        );
        expect(
          tester.getRect(find.byKey(const ValueKey('exterior_tarde'))),
          g.exterior,
        );
      });

      testWidgets('un proveedor que falla no lanza y se queda sin máscara', (
        tester,
      ) async {
        final g = GeometriaCuarto.calcular(c, p);
        await montar(tester, p, cuarto(const _ProveedorRoto()));
        await tester.pump();
        await tester.pump();
        expect(tester.takeException(), isNull);
        expect(
          tester.getRect(find.byKey(const ValueKey('exterior_tarde'))),
          g.exterior,
        );
      });
    });
  });

  group('el estado del cuarto', () {
    test(
      'tiene todas las casillas y fondos, «provisional», e inmodificable',
      () {
        aplicarCuartoEquipado(c, const {});
        final m = cuartoEquipadoNotifier.value;
        expect(m.keys.toSet(), c.ids.toSet());
        expect(m.values.toSet(), {codigoPiezaProvisional});
        expect(() => m['cama'] = 'x', throwsUnsupportedError);
      },
    );

    test('solo entran casillas que existen y no avisa si no cambia', () {
      aplicarCuartoEquipado(c, {'cama': 'CAMA_1', 'fantasma': 'X'});
      expect(cuartoEquipadoNotifier.value['cama'], 'CAMA_1');
      expect(cuartoEquipadoNotifier.value.containsKey('fantasma'), isFalse);
      expect(cuartoEquipadoNotifier.value['pared'], codigoPiezaProvisional);
      var avisos = 0;
      void oyente() => avisos++;
      cuartoEquipadoNotifier.addListener(oyente);
      aplicarCuartoEquipado(c, {'cama': 'CAMA_1', 'fantasma': 'Y'});
      expect(avisos, 0);
      aplicarCuartoEquipado(c, {'cama': 'CAMA_2'});
      expect(avisos, 1);
      cuartoEquipadoNotifier.removeListener(oyente);
    });

    test('la copia local se guarda sin lo provisional y se aplica', () async {
      SharedPreferences.setMockInitialValues({});
      aplicarCuartoEquipado(c, {'cama': 'CAMA_1', 'pared': 'PARED_2'});
      await guardarCopiaCuarto(7, cuartoEquipadoNotifier.value);
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString('cuarto_nori_7'), isNotNull);
      expect(jsonDecode(prefs.getString('cuarto_nori_7')!), {
        'cama': 'CAMA_1',
        'pared': 'PARED_2',
      });
      cuartoEquipadoNotifier.value = const {};
      await aplicarCopiaCuarto(c, 7);
      expect(cuartoEquipadoNotifier.value['cama'], 'CAMA_1');
      expect(cuartoEquipadoNotifier.value['pared'], 'PARED_2');
      expect(cuartoEquipadoNotifier.value['sillon'], codigoPiezaProvisional);
      // Otro usuario no ve la copia.
      await aplicarCopiaCuarto(c, 8);
      expect(cuartoEquipadoNotifier.value['cama'], codigoPiezaProvisional);
      // Todo provisional quita la clave.
      await guardarCopiaCuarto(7, cuartoEquipadoNotifier.value);
      await guardarCopiaCuarto(7, {'cama': codigoPiezaProvisional});
      expect(prefs.getString('cuarto_nori_7'), isNull);
    });

    test(
      'lo corrupto se ignora y una casilla que no existe no entra',
      () async {
        for (final corrupto in ['{no es json', '[1,2]', '"hola"', '12']) {
          SharedPreferences.setMockInitialValues({'cuarto_nori_7': corrupto});
          aplicarCuartoEquipado(c, {'cama': 'ANTES'});
          await aplicarCopiaCuarto(c, 7);
          expect(cuartoEquipadoNotifier.value.values.toSet(), {
            codigoPiezaProvisional,
          }, reason: corrupto);
        }
        SharedPreferences.setMockInitialValues({
          'cuarto_nori_7': jsonEncode({
            'cama': 'CAMA_1',
            'fantasma': 'X',
            'sillon': 3,
          }),
        });
        await aplicarCopiaCuarto(c, 7);
        final m = cuartoEquipadoNotifier.value;
        expect(m['cama'], 'CAMA_1');
        expect(m['sillon'], codigoPiezaProvisional);
        expect(m.containsKey('fantasma'), isFalse);
      },
    );
  });

  group('el exterior y la luz (T-111b)', () {
    Widget cuarto(EstadoExterior e, {Map<String, Widget> piezas = const {}}) =>
        CuartoNori(
          casillas: c,
          provisionales: true,
          nori: const SizedBox(),
          botones: const SizedBox(key: Key('mis_botones')),
          hoja: const SizedBox(key: Key('mi_hoja')),
          exterior: e,
          piezas: piezas,
          luzPorHora: true,
        );

    const pantalla = Size(1080, 2340);
    Finder exteriorDe(EstadoExterior e) =>
        find.byKey(ValueKey('exterior_${e.name}'));
    final luzTecho = find.byKey(const ValueKey('luz_lampara_techo'));
    final luzLeer = find.byKey(const ValueKey('luz_lampara_leer'));

    /// El primer color del degradado radial de la luz provisional.
    double alfaLuz(WidgetTester tester, Finder f) {
      final caja = tester.widget<DecoratedBox>(
        find.descendant(of: f, matching: find.byType(DecoratedBox)),
      );
      final g = (caja.decoration as BoxDecoration).gradient! as RadialGradient;
      return g.colors.first.a;
    }

    Finder tintes() => find.byWidgetPredicate(
      (w) =>
          w.key is ValueKey &&
          '${(w.key as ValueKey).value}'.startsWith('tinte_'),
    );

    testWidgets('por defecto es tarde', (tester) async {
      await montar(
        tester,
        pantalla,
        CuartoNori(casillas: c, provisionales: true, nori: const SizedBox()),
      );
      expect(exteriorDe(EstadoExterior.tarde), findsOneWidget);
    });

    for (final e in EstadoExterior.values) {
      testWidgets('con ${e.name} sale su exterior, y solo ese', (tester) async {
        await montar(tester, pantalla, cuarto(e));
        for (final otro in EstadoExterior.values) {
          expect(exteriorDe(otro), otro == e ? findsOneWidget : findsNothing);
        }
        // El exterior sigue llenando el hueco del cristal.
        final g = GeometriaCuarto.calcular(c, pantalla);
        expect(tester.getRect(exteriorDe(e)), g.exterior);
      });
    }

    testWidgets('el exterior por defecto es el asset del core de su estado, '
        'cubriendo y centrado', (tester) async {
      for (final e in EstadoExterior.values) {
        await montar(tester, pantalla, cuarto(e));
        final imagen = tester.widget<Image>(
          find.descendant(of: exteriorDe(e), matching: find.byType(Image)),
        );
        expect(
          imagen.image,
          AssetImage(
            'assets/cuarto/exterior_${e.name}.webp',
            package: 'norday_flutter_core',
          ),
        );
        expect(imagen.fit, BoxFit.cover);
        expect(imagen.alignment, Alignment.center);
        expect(imagen.gaplessPlayback, isTrue);
      }
    });

    testWidgets('si el asset falla, el degradado de cada estado (distintos)', (
      tester,
    ) async {
      final colores = <Color>{};
      for (final e in EstadoExterior.values) {
        await montar(
          tester,
          pantalla,
          DefaultAssetBundle(bundle: _BundleRoto(), child: cuarto(e)),
        );
        await tester.pump();
        await tester.pump();
        final caja = tester.widget<DecoratedBox>(
          find.descendant(
            of: exteriorDe(e),
            matching: find.byType(DecoratedBox),
          ),
        );
        final g =
            (caja.decoration as BoxDecoration).gradient! as LinearGradient;
        expect(g.colors.length, 2);
        colores.add(g.colors.first);
      }
      expect(colores.length, 5);
    });

    testWidgets('piezas[exterior_tarde] manda sobre el asset', (tester) async {
      await montar(
        tester,
        pantalla,
        cuarto(
          EstadoExterior.tarde,
          piezas: {'exterior_tarde': const SizedBox(key: Key('mi_tarde'))},
        ),
      );
      expect(
        find.descendant(
          of: exteriorDe(EstadoExterior.tarde),
          matching: find.byKey(const Key('mi_tarde')),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: exteriorDe(EstadoExterior.tarde),
          matching: find.byType(Image),
        ),
        findsNothing,
      );
    });

    testWidgets(
      'exterior_<estado> en piezas se pinta en lugar del provisional',
      (tester) async {
        await montar(
          tester,
          pantalla,
          cuarto(
            EstadoExterior.noche,
            piezas: {
              'exterior_noche': const ColoredBox(
                key: Key('mi_noche'),
                color: Colors.purple,
              ),
            },
          ),
        );
        expect(
          find.descendant(
            of: exteriorDe(EstadoExterior.noche),
            matching: find.byKey(const Key('mi_noche')),
          ),
          findsOneWidget,
        );
        expect(
          find.descendant(
            of: exteriorDe(EstadoExterior.noche),
            matching: find.byType(DecoratedBox),
          ),
          findsNothing,
        );
      },
    );

    testWidgets('el tinte: ninguno de tarde, uno translúcido en el resto', (
      tester,
    ) async {
      for (final e in EstadoExterior.values) {
        await tester.pumpWidget(const SizedBox());
        await montar(tester, pantalla, cuarto(e));
        if (e == EstadoExterior.tarde) {
          // De tarde, la capa existe pero está vacía: nada que pinte.
          expect(
            find.byType(ColoredBox).evaluate().where((el) {
              final k = el.widget.key;
              return k is ValueKey && '${k.value}'.startsWith('tinte_');
            }),
            isEmpty,
          );
          continue;
        }
        final tinte = find.byKey(ValueKey('tinte_${e.name}'));
        expect(tinte, findsOneWidget);
        final color = tester.widget<ColoredBox>(tinte).color;
        expect(color.a, greaterThan(0));
        expect(color.a, lessThan(1));
      }
    });

    testWidgets(
      'el tinte de noche es más oscuro y azulado que el de amanecer',
      (tester) async {
        Color tinte(EstadoExterior e) => tester
            .widget<ColoredBox>(find.byKey(ValueKey('tinte_${e.name}')))
            .color;
        await montar(tester, pantalla, cuarto(EstadoExterior.noche));
        final noche = tinte(EstadoExterior.noche);
        await montar(tester, pantalla, cuarto(EstadoExterior.amanecer));
        final alba = tinte(EstadoExterior.amanecer);
        expect(noche.b, greaterThan(noche.r));
        expect(noche.a, greaterThan(alba.a));
        expect(alba.r, greaterThan(alba.b));
      },
    );

    testWidgets('tinte y luces van entre la lámpara de techo y los botones', (
      tester,
    ) async {
      final i = ordenCapasCuarto.indexOf;
      expect(i('luz_casa'), i('lampara_techo') + 1);
      expect(i('tinte'), i('luz_casa') + 1);
      expect(i('luces'), i('tinte') + 1);
      expect(i('casillas_tocables'), i('luces') + 1);
      expect(i('botones'), i('casillas_tocables') + 1);
      expect(i('hoja'), greaterThan(i('botones')));

      await montar(tester, pantalla, cuarto(EstadoExterior.noche));
      // En el árbol: el tinte se pinta antes que los botones y la hoja.
      final claves = [
        for (final w in tester.widgetList<Positioned>(find.byType(Positioned)))
          if (w.key is ValueKey && (w.key as ValueKey).value is String)
            (w.key as ValueKey).value as String,
      ];
      expect(
        claves.indexOf('capa_tinte'),
        lessThan(claves.indexOf('capa_botones')),
      );
      expect(
        claves.indexOf('capa_luces'),
        lessThan(claves.indexOf('capa_botones')),
      );
      expect(
        claves.indexOf('capa_botones'),
        lessThan(claves.indexOf('capa_hoja')),
      );
      // Los botones y la hoja no llevan tinte dentro: no se tiñen.
      for (final capa in ['capa_botones', 'capa_hoja']) {
        expect(
          find.descendant(of: find.byKey(ValueKey(capa)), matching: tintes()),
          findsNothing,
        );
      }
    });

    testWidgets('de tarde no hay luces; de noche y con lluvia, enteras', (
      tester,
    ) async {
      await montar(tester, pantalla, cuarto(EstadoExterior.tarde));
      expect(luzTecho, findsNothing);
      expect(luzLeer, findsNothing);

      for (final e in [EstadoExterior.noche, EstadoExterior.lluvia]) {
        await tester.pumpWidget(const SizedBox());
        await montar(tester, pantalla, cuarto(e));
        expect(luzTecho, findsOneWidget);
        expect(luzLeer, findsOneWidget);
        expect(alfaLuz(tester, luzTecho), greaterThan(0.5));
      }
      final entera = alfaLuz(tester, luzTecho);

      await tester.pumpWidget(const SizedBox());
      await montar(tester, pantalla, cuarto(EstadoExterior.amanecer));
      expect(luzTecho, findsOneWidget);
      expect(alfaLuz(tester, luzTecho), closeTo(entera / 2, 0.01));
    });

    testWidgets(
      'la luz provisional va centrada en la casilla y es más grande',
      (tester) async {
        await montar(tester, pantalla, cuarto(EstadoExterior.noche));
        final g = GeometriaCuarto.calcular(c, pantalla);
        for (final par in {
          'lampara_techo': luzTecho,
          'lampara_leer': luzLeer,
        }.entries) {
          final casilla = g.casillas[par.key]!;
          final luz = tester.getRect(par.value);
          expect(luz.center.dx, closeTo(casilla.center.dx, 0.5));
          expect(luz.center.dy, closeTo(casilla.center.dy, 0.5));
          expect(luz.width, greaterThan(casilla.width));
          expect(luz.height, greaterThan(casilla.height));
        }
      },
    );

    testWidgets('<casilla>_luz en piezas se pinta en su casilla', (
      tester,
    ) async {
      await montar(
        tester,
        pantalla,
        cuarto(
          EstadoExterior.noche,
          piezas: {
            'lampara_techo_luz': const ColoredBox(
              key: Key('mi_luz'),
              color: Colors.yellow,
            ),
          },
        ),
      );
      final g = GeometriaCuarto.calcular(c, pantalla);
      expect(
        tester.getRect(find.byKey(const Key('mi_luz'))),
        g.casillas['lampara_techo'],
      );
      // La otra lámpara sigue con su brillo provisional.
      expect(alfaLuz(tester, luzLeer), greaterThan(0));
    });

    testWidgets('al cambiar de estado hay fundido de 2 s', (tester) async {
      await montar(tester, pantalla, cuarto(EstadoExterior.tarde));
      expect(luzTecho, findsNothing);

      await montar(tester, pantalla, cuarto(EstadoExterior.noche));
      await tester.pump();
      // Mitad del fundido: el cielo viejo sigue debajo del nuevo.
      await tester.pump(const Duration(seconds: 1));
      expect(exteriorDe(EstadoExterior.tarde), findsOneWidget);
      expect(exteriorDe(EstadoExterior.noche), findsOneWidget);
      expect(luzTecho, findsOneWidget);

      await tester.pump(const Duration(seconds: 1, milliseconds: 100));
      await tester.pump();
      expect(exteriorDe(EstadoExterior.tarde), findsNothing);
      expect(exteriorDe(EstadoExterior.noche), findsOneWidget);
    });

    testWidgets('con «reducir movimiento» el cambio es de golpe', (
      tester,
    ) async {
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );

      await montar(tester, pantalla, cuarto(EstadoExterior.tarde));
      await montar(tester, pantalla, cuarto(EstadoExterior.noche));
      await tester.pump(); // el primer frame
      expect(exteriorDe(EstadoExterior.noche), findsOneWidget);
      expect(exteriorDe(EstadoExterior.tarde), findsNothing);
      expect(luzTecho, findsOneWidget);
      expect(tester.hasRunningAnimations, isFalse);
    });

    testWidgets('cambiar de estado no mueve ninguna casilla', (tester) async {
      await montar(tester, pantalla, cuarto(EstadoExterior.tarde));
      final claves = [
        for (final id in c.ids) ValueKey('capa_$id'),
      ].where((k) => find.byKey(k).evaluate().isNotEmpty);
      final antes = {for (final k in claves) k: tester.getRect(find.byKey(k))};
      await montar(tester, pantalla, cuarto(EstadoExterior.lluvia));
      await tester.pumpAndSettle();
      for (final e in antes.entries) {
        expect(tester.getRect(find.byKey(e.key)), e.value);
      }
    });
  });

  final carpeta = Platform.environment['NORDAY_CUARTO_PNG'];
  testWidgets('exporta el cuarto en cuatro estados', (tester) async {
    for (final e in EstadoExterior.values) {
      final clave = GlobalKey();
      await montar(
        tester,
        const Size(1080, 2340),
        CuartoNori(
          casillas: c,
          nori: const SizedBox.expand(),
          exterior: e,
          botones: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              for (var i = 0; i < 5; i++)
                Container(
                  width: 104,
                  height: 104,
                  decoration: const BoxDecoration(
                    color: Color(0xFFFFF3DC),
                    shape: BoxShape.circle,
                  ),
                ),
            ],
          ),
          hoja: const DecoratedBox(
            decoration: BoxDecoration(
              color: Color(0xFFFFFFFF),
              borderRadius: BorderRadius.vertical(top: Radius.circular(48)),
            ),
          ),
        ),
        clave: clave,
      );
      await tester.pump();
      await tester.runAsync(() async {
        final frontera =
            clave.currentContext!.findRenderObject() as RenderRepaintBoundary;
        final imagen = await frontera.toImage();
        final bytes = await imagen.toByteData(format: ui.ImageByteFormat.png);
        File(
          '$carpeta/cuarto_1080x2340_${e.name}.png',
        ).writeAsBytesSync(bytes!.buffer.asUint8List());
      });
    }
  }, skip: carpeta == null);

  testWidgets('exporta el cuarto en tres pantallas', (tester) async {
    const pantallas = {
      'cuarto_1080x2340': Size(1080, 2340),
      'cuarto_1080x1920': Size(1080, 1920),
      'cuarto_1600x2560': Size(1600, 2560),
    };
    for (final e in pantallas.entries) {
      final clave = GlobalKey();
      await montar(
        tester,
        e.value,
        CuartoNori(
          casillas: c,
          nori: const SizedBox.expand(),
          botones: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              for (var i = 0; i < 5; i++)
                Container(
                  width: 104,
                  height: 104,
                  decoration: const BoxDecoration(
                    color: Color(0xFFFFF3DC),
                    shape: BoxShape.circle,
                  ),
                ),
            ],
          ),
          hoja: const DecoratedBox(
            decoration: BoxDecoration(
              color: Color(0xFFFFFFFF),
              borderRadius: BorderRadius.vertical(top: Radius.circular(48)),
            ),
          ),
        ),
        clave: clave,
      );
      await tester.pump();
      await tester.runAsync(() async {
        final frontera =
            clave.currentContext!.findRenderObject() as RenderRepaintBoundary;
        final imagen = await frontera.toImage();
        final bytes = await imagen.toByteData(format: ui.ImageByteFormat.png);
        File(
          '$carpeta/${e.key}.png',
        ).writeAsBytesSync(bytes!.buffer.asUint8List());
      });
    }
  }, skip: carpeta == null);

  group('Decorar en el cuarto: casilla elegida y casillas tocables', () {
    const p = Size(1080, 2340);

    testWidgets('sin los parámetros nuevos, nada nuevo en el árbol', (
      tester,
    ) async {
      await montar(tester, p, CuartoNori(casillas: c));
      expect(
        find.byKey(const ValueKey('capa_casillas_tocables')),
        findsNothing,
      );
      expect(
        find.byWidgetPredicate(
          (w) =>
              w.key is ValueKey &&
              ((w.key as ValueKey).value.toString().startsWith('marca_') ||
                  (w.key as ValueKey).value.toString().startsWith('casilla_')),
        ),
        findsNothing,
      );
    });

    double opacidadMarca(WidgetTester tester, String id) {
      final marca = find.byKey(ValueKey('marca_$id'));
      final fade = find.descendant(
        of: marca,
        matching: find.byType(FadeTransition),
      );
      if (fade.evaluate().isNotEmpty) {
        return tester.widget<FadeTransition>(fade).opacity.value;
      }
      return tester
          .widget<Opacity>(
            find.descendant(of: marca, matching: find.byType(Opacity)),
          )
          .opacity;
    }

    testWidgets('la marca sale en la casilla elegida: borde verde de 2, sin '
        'texto, y se desvanece', (tester) async {
      await montar(
        tester,
        p,
        CuartoNori(
          casillas: c,
          casillaElegida: 'alfombra',
          nombreCasilla: (id) => 'Nombre $id',
        ),
      );
      final g = GeometriaCuarto.calcular(c, p);
      final marca = find.byKey(const ValueKey('marca_alfombra'));
      expect(marca, findsOneWidget);
      expect(tester.getRect(marca), g.casillas['alfombra']);
      expect(
        find.descendant(of: marca, matching: find.byType(Text)),
        findsNothing,
      );
      // Solo esa: ninguna otra marca.
      expect(find.byKey(const ValueKey('marca_planta')), findsNothing);
      final borde = tester.widget<DecoratedBox>(
        find.descendant(of: marca, matching: find.byType(DecoratedBox)).first,
      );
      final deco = borde.decoration as BoxDecoration;
      final lado = (deco.border as Border).top;
      expect(lado.width, 2);
      expect(lado.color, PaletaCuarto.verdeTexto);
      expect(deco.borderRadius, BorderRadius.circular(12));
      expect(opacidadMarca(tester, 'alfombra'), 0);
      await tester.pump(const Duration(milliseconds: 150));
      expect(opacidadMarca(tester, 'alfombra'), 1);
      await tester.pump(const Duration(milliseconds: 1350));
      expect(opacidadMarca(tester, 'alfombra'), 0);
    });

    for (final codigo in [
      'TEMA_PROFUNDIDAD',
      'TEMA_NEOTOKYO_PLUS',
      'TEMA_DULCE',
    ]) {
      testWidgets('la marca es de la paleta del cuarto en $codigo (D-107)', (
        tester,
      ) async {
        final inicial = identidadEquipadaNotifier.value.codigo;
        addTearDown(() => aplicarIdentidadEquipada(inicial));
        aplicarIdentidadEquipada(codigo);
        await montar(
          tester,
          p,
          CuartoNori(casillas: c, casillaElegida: 'alfombra'),
        );
        final marca = find.byKey(const ValueKey('marca_alfombra'));
        final cajas = tester
            .widgetList<DecoratedBox>(
              find.descendant(of: marca, matching: find.byType(DecoratedBox)),
            )
            .toList();
        expect(cajas.length, 1);
        final deco = cajas.single.decoration as BoxDecoration;
        expect((deco.border as Border).top.color, PaletaCuarto.verdeTexto);
      });
    }

    testWidgets('la casilla a prueba lleva el filo discontinuo, sin etiqueta '
        'ni marca (D-98)', (tester) async {
      await montar(tester, p, CuartoNori(casillas: c, casillaProbando: 'cama'));
      final g = GeometriaCuarto.calcular(c, p);
      final filo = find.byKey(const ValueKey('probando_cama'));
      expect(filo, findsOneWidget);
      expect(tester.getRect(filo), g.casillas['cama']);
      expect(
        tester.widget<CustomPaint>(filo).painter,
        isA<PintorFiloDiscontinuo>(),
      );
      expect(find.byKey(const ValueKey('marca_cama')), findsNothing);
      expect(find.text('cama'), findsNothing);
    });

    testWidgets('con «reducir movimiento», la marca queda fija con '
        'opacidad 0,6', (tester) async {
      await montar(
        tester,
        p,
        Builder(
          builder: (context) => MediaQuery(
            data: MediaQuery.of(context).copyWith(disableAnimations: true),
            child: CuartoNori(casillas: c, casillaElegida: 'alfombra'),
          ),
        ),
      );
      expect(opacidadMarca(tester, 'alfombra'), 0.6);
      await tester.pump(const Duration(milliseconds: 1500));
      expect(opacidadMarca(tester, 'alfombra'), 0.6);
    });

    testWidgets('cambiar de casilla crea la marca de la nueva y vuelve a '
        'subir', (tester) async {
      await montar(
        tester,
        p,
        CuartoNori(casillas: c, casillaElegida: 'alfombra'),
      );
      await tester.pump(const Duration(milliseconds: 1500));
      expect(opacidadMarca(tester, 'alfombra'), 0);
      await montar(
        tester,
        p,
        CuartoNori(casillas: c, casillaElegida: 'planta'),
      );
      expect(find.byKey(const ValueKey('marca_alfombra')), findsNothing);
      expect(opacidadMarca(tester, 'planta'), 0);
      await tester.pump(const Duration(milliseconds: 150));
      expect(opacidadMarca(tester, 'planta'), 1);
    });

    testWidgets('tocar una casilla tocable llama con su id; una que no, no '
        'tiene área', (tester) async {
      final tocadas = <String>[];
      await montar(
        tester,
        p,
        CuartoNori(
          casillas: c,
          casillasTocables: const {'planta', 'alfombra'},
          alTocarCasilla: tocadas.add,
        ),
      );
      final g = GeometriaCuarto.calcular(c, p);
      expect(find.byKey(const ValueKey('casilla_cama')), findsNothing);
      expect(find.byKey(const ValueKey('casilla_planta')), findsOneWidget);
      expect(
        tester.getRect(find.byKey(const ValueKey('casilla_planta'))),
        g.casillas['planta'],
      );
      await tester.tap(find.byKey(const ValueKey('casilla_planta')));
      expect(tocadas, ['planta']);
    });

    testWidgets('la capa va por encima de las piezas y debajo de los botones', (
      tester,
    ) async {
      await montar(
        tester,
        p,
        CuartoNori(
          casillas: c,
          casillaElegida: 'planta',
          casillasTocables: const {'planta'},
          luzPorHora: true,
          botones: const SizedBox(),
          hoja: const SizedBox(),
        ),
      );
      final claves = [
        for (final w in tester.widgetList<Positioned>(find.byType(Positioned)))
          if (w.key is ValueKey && (w.key as ValueKey).value is String)
            (w.key as ValueKey).value as String,
      ];
      expect(
        claves.indexOf('capa_luces'),
        lessThan(claves.indexOf('capa_casillas_tocables')),
      );
      expect(
        claves.indexOf('capa_casillas_tocables'),
        lessThan(claves.indexOf('capa_botones')),
      );
    });

    testWidgets('mesilla y despertador pisados: tocar el despertador da '
        '«despertador»', (tester) async {
      // Un JSON donde el despertador cae justo encima de la mesilla.
      final j = copiaJson();
      final mapa = j['casillas'] as Map<String, dynamic>;
      final mesilla = mapa['mesilla'] as Map<String, dynamic>;
      mapa['despertador'] = {...mesilla};
      final casillasPisadas = CasillasCuarto.desdeJson(j);
      final tocadas = <String>[];
      await montar(
        tester,
        p,
        CuartoNori(
          casillas: casillasPisadas,
          casillasTocables: const {'mesilla', 'despertador'},
          alTocarCasilla: tocadas.add,
        ),
      );
      final g = GeometriaCuarto.calcular(casillasPisadas, p);
      expect(g.casillas['mesilla'], g.casillas['despertador']);
      await tester.tapAt(g.casillas['despertador']!.center);
      expect(tocadas, ['despertador']);
    });
  });
}

/// Un lienzo que solo apunta los extremos de las líneas que se le piden.
class _LienzoEspia implements Canvas {
  final List<Offset> puntos;
  _LienzoEspia(this.puntos);

  @override
  void drawLine(Offset p1, Offset p2, Paint paint) {
    puntos
      ..add(p1)
      ..add(p2);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

/// Un proveedor de test que entrega una imagen ya decodificada.
class _ProveedorImagen extends ImageProvider<_ProveedorImagen> {
  final ui.Image imagen;
  const _ProveedorImagen(this.imagen);

  @override
  Future<_ProveedorImagen> obtainKey(ImageConfiguration configuration) =>
      SynchronousFuture<_ProveedorImagen>(this);

  @override
  ImageStreamCompleter loadImage(
    _ProveedorImagen key,
    ImageDecoderCallback decode,
  ) => OneFrameImageStreamCompleter(
    Future.value(ImageInfo(image: imagen.clone())),
  );
}

/// Un bundle de test que no tiene nada: todo asset falla.
class _BundleRoto extends CachingAssetBundle {
  @override
  Future<ByteData> load(String key) => Future.error('sin asset: $key');
}

/// Un proveedor de test que siempre falla al decodificar.
class _ProveedorRoto extends ImageProvider<_ProveedorRoto> {
  const _ProveedorRoto();

  @override
  Future<_ProveedorRoto> obtainKey(ImageConfiguration configuration) =>
      SynchronousFuture<_ProveedorRoto>(this);

  @override
  ImageStreamCompleter loadImage(
    _ProveedorRoto key,
    ImageDecoderCallback decode,
  ) => OneFrameImageStreamCompleter(Future<ImageInfo>.error('no decodifica'));
}
