import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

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
        expect(c.botonesDesde, 1550);
        expect(c.botonesHasta, 1654);
        final v = c.casillas['ventana']!;
        expect(
          v.cristalFraccion,
          const Rect.fromLTRB(0.199, 0.091, 0.801, 0.883),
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
        expect(c.fondos['suelo']!.px, const Rect.fromLTRB(0, 1052, 1080, 1760));
        expect(c.fondos['exterior']!.px, isNull);
        expect(c.fondos['exterior']!.dentroDe, 'ventana');
        expect(c.ids.length, 16);
      },
    );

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
      expect(g.fondos['techo'], const Rect.fromLTRB(0, 0, 1080, 180));
      expect(g.fondos['pared']!.top, 0);
      expect(g.fondos['suelo']!.bottom, 1760);
      expect(g.botones.top, 1550);
      expect(g.botones.bottom, 1654);
      expect(g.hoja.top, 1700);
      expect(g.hoja.bottom, 2340);
      final v = g.casillas['ventana']!;
      expect(g.exterior!.left, closeTo(v.left + 0.199 * v.width, 1e-6));
      expect(g.exterior!.bottom, closeTo(v.top + 0.883 * v.height, 1e-6));
    });

    test(
      'en 1080 x 1920: k = 1, la hoja asoma lo que queda, no menos que su pestaña',
      () {
        final g = GeometriaCuarto.calcular(c, const Size(1080, 1920));
        expect(g.k, closeTo(1, 1e-9));
        expect(g.hoja.top, 1700);
        expect(g.hoja.height, 220);
        expect(g.hoja.height, greaterThanOrEqualTo(kPestanaMinimaHoja * g.k));
        expect(g.botones.top, 1550);
        expect(g.fondos['suelo']!.bottom, 1760);
      },
    );

    test(
      'con alto de sobra, la hoja asoma siempre lo mismo y todo sube con ella',
      () {
        final g = GeometriaCuarto.calcular(c, const Size(1080, 2600));
        expect(g.hoja.height, closeTo(2340 - 1700, 1e-9));
        expect(g.hoja.top, closeTo(1960, 1e-9));
        expect(g.botones.top, closeTo(1810, 1e-9));
        expect(g.botones.height, closeTo(104, 1e-9));
        expect(g.botones.bottom + 46, closeTo(g.hoja.top, 1e-9));
        expect(g.fondos['suelo']!.bottom, closeTo(g.hoja.top + 60, 1e-9));
        expect(g.fondos['suelo']!.top, closeTo(g.lineaSuelo, 1));
        // El cuarto no se mueve: se ancla arriba.
        expect(g.casillas['cama']!.top, closeTo(342 + 0.5 * 1015, 1));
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
          CuartoNori(casillas: c, piezas: {'pared': pieza('pared')}),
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
      expect(ids, ordenCapasCuarto);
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
        'cama',
        'mesilla',
        'despertador',
        'alfombra',
        'nori',
        'cable',
        'lampara_techo',
        'botones',
        'hoja',
      ]);
    });

    testWidgets(
      'sin pieza, la provisional: tamaño exacto de la casilla y su id',
      (tester) async {
        const p = Size(1080, 2340);
        await montar(tester, p, CuartoNori(casillas: c));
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
      expect(tester.getRect(find.byKey(const Key('b'))).top, 1550);
      expect(tester.getRect(find.byKey(const Key('b'))).bottom, 1654);
      expect(tester.getRect(find.byKey(const Key('h'))).top, 1700);
      expect(tester.getRect(find.byKey(const Key('h'))).bottom, 2340);
    });

    testWidgets(
      'sombra bajo lo que se apoya abajo y bajo Nori; no bajo lo demás',
      (tester) async {
        await montar(
          tester,
          const Size(1080, 2340),
          CuartoNori(casillas: c, nori: const SizedBox()),
        );
        for (final id in [
          'libreria',
          'cama',
          'mesilla',
          'sillon',
          'lampara_leer',
          'planta',
          'despertador',
          'nori',
        ]) {
          expect(
            find.byKey(ValueKey('sombra_$id')),
            findsOneWidget,
            reason: id,
          );
        }
        for (final id in ['ventana', 'cortina', 'alfombra', 'lampara_techo']) {
          expect(find.byKey(ValueKey('sombra_$id')), findsNothing, reason: id);
        }
        final g = GeometriaCuarto.calcular(c, const Size(1080, 2340));
        final s = tester.getRect(find.byKey(const ValueKey('sombra_cama')));
        expect(s.center.dx, closeTo(g.casillas['cama']!.center.dx, 0.01));
        expect(s.center.dy, closeTo(g.casillas['cama']!.bottom, 0.01));
        expect(
          s.width,
          closeTo(g.casillas['cama']!.width * sombraFactorAncho, 0.01),
        );
      },
    );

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
        expect(find.text('cama 1.27 × 1.71 H'), findsOneWidget);
        expect(find.textContaining(' H'), findsNWidgets(12));
      },
    );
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

  final carpeta = Platform.environment['NORDAY_CUARTO_PNG'];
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
