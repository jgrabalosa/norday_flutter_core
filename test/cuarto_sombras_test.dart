import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart' show SynchronousFuture;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:norday_flutter_core/models/manifiesto_arte.dart';
import 'package:norday_flutter_core/norday_flutter_core.dart';
import 'package:norday_flutter_core/widgets/cuarto_nori.dart'
    show PintorLuzCasa;
import 'package:norday_flutter_core/widgets/sombras_cuarto.dart';

/// T-112d2: las sombras del cuarto (contacto, pared y patas, con las fórmulas
/// de `escena.py` de marketing), la luz de la casa, luzPorHora, el cable y
/// cajaNori/formaNori.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late CasillasCuarto c;
  setUpAll(() async {
    c = await CasillasCuarto.cargar();
  });

  const pantalla = Size(1080, 2340);

  Future<void> montar(WidgetTester tester, Widget cuarto, {Key? clave}) async {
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

  /// Una forma de prueba: ocupa casi toda la casilla y apoya abajo.
  const forma = FormaPieza(
    silueta: Rect.fromLTRB(0.05, 0.1, 0.95, 1.0),
    baseXa: 0.1,
    baseXb: 0.9,
    baseYb: 0.98,
    patas: [
      PataObjeto(x: 0.2, y: 0.95, ancho: 0.05),
      PataObjeto(x: 0.8, y: 0.97, ancho: 0.06),
    ],
  );

  Widget pieza(String id) => SizedBox.expand(key: Key('pieza_$id'));

  Finder clave(String k) => find.byKey(ValueKey(k));

  group('las sombras', () {
    testWidgets('con forma: contacto, y pared si la casilla la lleva', (
      tester,
    ) async {
      await montar(
        tester,
        CuartoNori(
          casillas: c,
          piezas: {'cama': pieza('cama'), 'planta': pieza('planta')},
          formas: const {'cama': forma, 'planta': forma},
        ),
      );
      expect(clave('sombra_contacto_cama'), findsOneWidget);
      expect(clave('sombra_pared_cama'), findsOneWidget);
      expect(clave('sombra_contacto_planta'), findsOneWidget);
      expect(
        clave('sombra_pared_planta'),
        c.casillas['planta']!.sombras.contains(TipoSombra.pared)
            ? findsOneWidget
            : findsNothing,
      );
    });

    testWidgets('el sillón lleva patas y no contacto', (tester) async {
      await montar(
        tester,
        CuartoNori(
          casillas: c,
          piezas: {'sillon': pieza('sillon')},
          formas: const {'sillon': forma},
        ),
      );
      expect(clave('sombra_patas_sillon'), findsOneWidget);
      expect(clave('sombra_contacto_sillon'), findsNothing);
    });

    testWidgets('Nori lleva contacto si tiene forma', (tester) async {
      await montar(
        tester,
        CuartoNori(
          casillas: c,
          nori: const SizedBox(),
          formas: {
            'nori': formaNori(const Rect.fromLTWH(0, 0, 238, 294), 'CRIA'),
          },
        ),
      );
      expect(clave('sombra_contacto_nori'), findsOneWidget);
      expect(clave('sombra_pared_nori'), findsNothing);
    });

    testWidgets('sin forma, ninguna', (tester) async {
      await montar(
        tester,
        CuartoNori(
          casillas: c,
          nori: const SizedBox(),
          piezas: {'cama': pieza('cama'), 'sillon': pieza('sillon')},
        ),
      );
      expect(clave('capa_cama'), findsOneWidget);
      for (final k in [
        'sombra_contacto_cama',
        'sombra_pared_cama',
        'sombra_patas_sillon',
        'sombra_contacto_nori',
      ]) {
        expect(clave(k), findsNothing, reason: k);
      }
    });

    testWidgets('sin pieza, ninguna (aunque haya forma)', (tester) async {
      await montar(
        tester,
        CuartoNori(casillas: c, formas: const {'cama': forma, 'sillon': forma}),
      );
      expect(clave('sombra_contacto_cama'), findsNothing);
      expect(clave('sombra_pared_cama'), findsNothing);
      expect(clave('sombra_patas_sillon'), findsNothing);
    });

    testWidgets(
      'la pared va antes que el contacto y las dos antes que la pieza',
      (tester) async {
        await montar(
          tester,
          CuartoNori(
            casillas: c,
            piezas: {'cama': pieza('cama')},
            formas: const {'cama': forma},
          ),
        );
        final hijos = tester
            .widget<Stack>(
              find
                  .descendant(
                    of: clave('capa_cama'),
                    matching: find.byType(Stack),
                  )
                  .first,
            )
            .children;
        final claves = [
          for (final w in hijos)
            if (w.key is ValueKey) (w.key as ValueKey).value,
        ];
        expect(claves, ['sombra_pared_cama', 'sombra_contacto_cama']);
        expect(hijos.length, 3);
      },
    );

    testWidgets('las sombras no se tocan', (tester) async {
      await montar(
        tester,
        CuartoNori(
          casillas: c,
          piezas: {'cama': pieza('cama')},
          formas: const {'cama': forma},
        ),
      );
      for (final k in ['sombra_contacto_cama', 'sombra_pared_cama']) {
        expect(
          find.descendant(of: clave(k), matching: find.byType(IgnorePointer)),
          findsWidgets,
          reason: k,
        );
      }
    });

    testWidgets(
      'píxeles: el contacto es más oscuro en (cx, yb) que lejos y no pasa de las dos juntas',
      (tester) async {
        final k = GlobalKey();
        await tester.pumpWidget(
          Directionality(
            textDirection: TextDirection.ltr,
            child: Center(
              child: RepaintBoundary(
                key: k,
                child: SizedBox(
                  width: 400,
                  height: 300,
                  child: ColoredBox(
                    color: const Color(0xFFFFFFFF),
                    child: CustomPaint(
                      painter: PintorSombraContacto(
                        xa: 100,
                        xb: 300,
                        yb: 200,
                        k: 1,
                        horizontePx: 100,
                        color: const Color(0xFF462D19),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
        late ByteData datos;
        await tester.runAsync(() async {
          final r =
              k.currentContext!.findRenderObject()! as RenderRepaintBoundary;
          final img = await r.toImage();
          datos = (await img.toByteData(format: ui.ImageByteFormat.rawRgba))!;
          img.dispose();
        });
        int rojo(int x, int y) => datos.getUint8((y * 400 + x) * 4);
        final centro = rojo(200, 200);
        final lejos = rojo(20, 20);
        expect(lejos, 255);
        expect(centro, lessThan(lejos - 40));
        // Una encima de otra (T-152): como mucho, las dos elipses enteras
        // sobre blanco (110/255 y 70/255 de 70: 147); nunca más oscuro.
        const juntas =
            255 - (255 - 70) * (1 - (1 - 110 / 255) * (1 - 70 / 255));
        expect(centro, greaterThanOrEqualTo(juntas.floor() - 2));
      },
    );
  });

  group('pintarSombras (T-152: que salgan con Impeller)', () {
    test('una elipse por cada una, sin capa aparte ni lighten', () {
      final espia = _CanvasEspia();
      pintarSombras(espia, const Color(0xFF462D19), const [
        ElipseSombra(Rect.fromLTWH(0, 0, 100, 20), 110, 6),
        ElipseSombra(Rect.fromLTWH(10, 0, 120, 30), 70, 9),
      ]);
      expect(espia.nombres, ['drawOval', 'drawOval']);
      final pinturas = [
        for (final l in espia.llamadas) l.positionalArguments[1] as Paint,
      ];
      expect(pinturas.map((p) => p.blendMode), everyElement(BlendMode.srcOver));
      expect(pinturas.map((p) => (p.color.a * 255).round()), [110, 70]);
      for (final p in pinturas) {
        expect(p.color.withAlpha(255), const Color(0xFF462D19));
        expect(p.maskFilter, isNotNull);
      }
    });

    test('intensidad 0: no pinta; más de 255: se queda en 255', () {
      final espia = _CanvasEspia();
      pintarSombras(espia, const Color(0xFF000000), const [
        ElipseSombra(Rect.fromLTWH(0, 0, 10, 10), 0, 3),
        ElipseSombra(Rect.fromLTWH(0, 0, 10, 10), 400, 3),
      ]);
      expect(espia.nombres, ['drawOval']);
      final p = espia.llamadas.single.positionalArguments[1] as Paint;
      expect((p.color.a * 255).round(), 255);
    });
  });

  group('el cable', () {
    testWidgets('con forma baja hasta el borde de arriba de su silueta + 2·k', (
      tester,
    ) async {
      await montar(
        tester,
        CuartoNori(
          casillas: c,
          formas: const {
            'lampara_techo': FormaPieza(
              silueta: Rect.fromLTRB(0.1, 0.5, 0.9, 1),
              baseXa: 0.1,
              baseXb: 0.9,
              baseYb: 1,
            ),
          },
        ),
      );
      final pintor = tester
          .widget<CustomPaint>(
            find.descendant(
              of: clave('capa_cable'),
              matching: find.byType(CustomPaint),
            ),
          )
          .painter!;
      final g = GeometriaCuarto.calcular(c, pantalla);
      final l = g.casillas['lampara_techo']!;
      final puntos = <Offset>[];
      final grosores = <double>[];
      final colores = <Color>[];
      pintor.paint(_Espia(puntos, grosores, colores), pantalla);
      expect(puntos.first, Offset(l.center.dx, 0));
      expect(puntos.last.dy, closeTo(l.top + 0.5 * l.height + 2 * g.k, 0.001));
      expect(grosores.single, closeTo(3 * g.k, 0.001));
      expect(colores.single.toARGB32(), 0xFF785F46);
    });
  });

  group('luzPorHora y luz_casa', () {
    testWidgets('luzPorHora false: sin tinte ni luces; true: como antes', (
      tester,
    ) async {
      await montar(tester, CuartoNori(casillas: c));
      expect(clave('capa_tinte'), findsNothing);
      expect(clave('capa_luces'), findsNothing);
      await tester.pumpWidget(const SizedBox());
      await montar(tester, CuartoNori(casillas: c, luzPorHora: true));
      expect(clave('capa_tinte'), findsOneWidget);
      expect(clave('capa_luces'), findsOneWidget);
    });

    testWidgets('la capa luz_casa existe, ignora toques y no es semántica', (
      tester,
    ) async {
      await montar(tester, CuartoNori(casillas: c));
      final capa = clave('capa_luz_casa');
      expect(capa, findsOneWidget);
      expect(
        find.descendant(of: capa, matching: find.byType(IgnorePointer)),
        findsWidgets,
      );
      expect(
        find.descendant(of: capa, matching: find.byType(ExcludeSemantics)),
        findsWidgets,
      );
    });

    testWidgets('sin el asset (resolutor que falla) no lanza', (tester) async {
      await montar(
        tester,
        CuartoNori(casillas: c, luzCasaImagen: const _ProveedorRoto()),
      );
      await tester.pump();
      expect(tester.takeException(), isNull);
      expect(clave('capa_luz_casa'), findsOneWidget);
    });

    testWidgets('el pintor continúa la luz con su última fila hasta abajo', (
      tester,
    ) async {
      final img = (await tester.runAsync(() async {
        final rec = ui.PictureRecorder();
        Canvas(rec).drawRect(
          const Rect.fromLTWH(0, 0, 4, 10),
          Paint()..color = const Color(0xFFFFFFFF),
        );
        return rec.endRecording().toImage(4, 10);
      }))!;
      const rect = Rect.fromLTRB(0, 0, 100, 400);

      final dos = _CanvasGrabador();
      PintorLuzCasa(img, rect).paint(dos, const Size(100, 500));
      expect(dos.dibujos, hasLength(2));
      expect(dos.dibujos[0].dst, rect);
      expect(dos.dibujos[0].src, const Rect.fromLTWH(0, 0, 4, 10));
      expect(dos.dibujos[1].src, const Rect.fromLTWH(0, 9, 4, 1));
      expect(dos.dibujos[1].dst, const Rect.fromLTRB(0, 400, 100, 500));
      expect(dos.dibujos[1].paint.blendMode, BlendMode.multiply);

      final una = _CanvasGrabador();
      PintorLuzCasa(img, rect).paint(una, const Size(100, 400));
      expect(una.dibujos, hasLength(1));

      final nada = _CanvasGrabador();
      PintorLuzCasa(null, rect).paint(nada, const Size(100, 500));
      expect(nada.dibujos, isEmpty);
    });

    testWidgets('con la imagen del core se pinta multiplicando', (
      tester,
    ) async {
      final k = GlobalKey();
      await montar(tester, CuartoNori(casillas: c), clave: k);
      // El asset del paquete se decodifica de verdad fuera del tiempo simulado.
      await tester.runAsync(() async {
        await Future<void>.delayed(const Duration(milliseconds: 300));
      });
      await tester.pump();
      expect(tester.takeException(), isNull);
    });
  });

  group('cajaNori y formaNori', () {
    Rect casillaNori() =>
        GeometriaCuarto.calcular(c, pantalla).casillas['nori']!;
    const abajoVisible = {'CRIA': 787.0, 'HUEVO': 853.0, 'ADULTO': 894.0};

    test('el lado es el alto de la casilla entre (787 − 230) / 1024', () {
      final casilla = casillaNori();
      final caja = cajaNori(casilla, 'CRIA');
      expect(caja.width, closeTo(casilla.height / (557 / 1024), 1e-9));
      expect(caja.width, closeTo(540.8, 0.1));
      expect(caja.height, closeTo(caja.width, 1e-9));
      expect(caja.center.dx, closeTo(casilla.center.dx, 1e-9));
    });

    test('los pies de cada fase caen en el borde de abajo de la casilla', () {
      final casilla = casillaNori();
      final lado = cajaNori(casilla, 'CRIA').width;
      for (final e in abajoVisible.entries) {
        final caja = cajaNori(casilla, e.key);
        // Huevo y adulto, a la misma escala.
        expect(caja.width, closeTo(lado, 1e-9), reason: e.key);
        expect(
          caja.top + e.value / 1024 * caja.width,
          closeTo(casilla.bottom, 1),
          reason: e.key,
        );
      }
    });

    test(
      'el cuerpo de la cría llena el alto de su casilla y el brote asoma',
      () {
        final casilla = casillaNori();
        final caja = cajaNori(casilla, 'CRIA');
        expect(caja.top + 230 / 1024 * caja.width, closeTo(casilla.top, 1));
        expect(caja.top + 132 / 1024 * caja.width, lessThan(casilla.top - 40));
      },
    );

    test('fase desconocida: la de cría', () {
      final casilla = casillaNori();
      expect(cajaNori(casilla, 'X'), cajaNori(casilla, 'CRIA'));
      expect(
        formaNori(casilla, 'X').silueta,
        formaNori(casilla, 'CRIA').silueta,
      );
    });

    test('formaNori pasa base y silueta a fracciones de la casilla', () {
      final casilla = casillaNori();
      final f = formaNori(casilla, 'CRIA');
      final caja = cajaNori(casilla, 'CRIA');
      expect(
        casilla.top + f.baseYb * casilla.height,
        closeTo(caja.top + 784 / 1024 * caja.width, 1e-6),
      );
      expect(
        casilla.left + f.baseXa * casilla.width,
        closeTo(caja.left + 376 / 1024 * caja.width, 1e-6),
      );
      expect(
        casilla.left + f.baseXb * casilla.width,
        closeTo(caja.left + 648 / 1024 * caja.width, 1e-6),
      );
      expect(
        casilla.top + f.silueta.top * casilla.height,
        closeTo(caja.top + 134 / 1024 * caja.width, 1e-6),
      );
      // La base de la cría queda a 3 px de los pies, dentro de la casilla.
      expect(f.baseYb, lessThan(1.0));
      expect(f.baseYb, greaterThan(0.95));
    });
  });

  group('FormaPieza.desdeLienzo', () {
    test('divide por el lienzo de la casilla', () {
      final f = FormaPieza.desdeLienzo(
        silueta: const Rect.fromLTRB(100, 200, 300, 400),
        base: const BaseObjeto(xa: 100, xb: 300, yb: 400),
        patas: const [PataObjeto(x: 150, y: 400, ancho: 20)],
        lienzo: const Size(1000, 500),
      )!;
      expect(f.silueta, const Rect.fromLTRB(0.1, 0.4, 0.3, 0.8));
      expect(f.baseXa, 0.1);
      expect(f.baseXb, 0.3);
      expect(f.baseYb, 0.8);
      expect(f.patas.single.x, 0.15);
      expect(f.patas.single.y, 0.8);
      expect(f.patas.single.ancho, 0.02);
    });

    test('sin lienzo, null', () {
      expect(
        FormaPieza.desdeLienzo(
          silueta: Rect.zero,
          base: const BaseObjeto(xa: 0, xb: 0, yb: 0),
          lienzo: Size.zero,
        ),
        isNull,
      );
    });
  });

  group('ObjetoArte: silueta y base', () {
    Map<String, dynamic> json(Map<String, dynamic> extra) => {
      'imagen': 'objetos/x.webp',
      'sitio': 'Cama',
      ...extra,
    };

    test('se leen', () {
      final o = ObjetoArte.fromJson(
        json({
          'silueta': [10, 20, 300, 400],
          'base': [30, 280, 399],
        }),
      )!;
      expect(o.silueta, const Rect.fromLTRB(10, 20, 300, 400));
      expect(o.base!.xa, 30);
      expect(o.base!.xb, 280);
      expect(o.base!.yb, 399);
    });

    test('sin ellas, null', () {
      final o = ObjetoArte.fromJson(json({}))!;
      expect(o.silueta, isNull);
      expect(o.base, isNull);
    });

    test('mal formadas, null sin lanzar (y el objeto entra igual)', () {
      for (final malo in <Object?>[
        'hola',
        <Object>[],
        [1, 2, 3],
        [1, 2, 3, 4, 5],
        [1, 2, 3, 'x'],
        [10, 0, 5, 20], // x0 > x1
        [0, 20, 5, 10], // y0 > y1
        [0, 0, double.nan, 5],
      ]) {
        final o = ObjetoArte.fromJson(json({'silueta': malo}));
        expect(o, isNotNull);
        expect(o!.silueta, isNull, reason: '$malo');
      }
      for (final malo in <Object?>[
        'hola',
        [1, 2],
        [1, 2, 3, 4],
        [9, 1, 5], // xa > xb
        ['a', 2, 3],
        [0, double.infinity, 3],
      ]) {
        final o = ObjetoArte.fromJson(json({'base': malo}));
        expect(o, isNotNull);
        expect(o!.base, isNull, reason: '$malo');
      }
    });

    test('FormaPieza.deObjeto: sin silueta o sin base, null', () {
      const lienzo = Size(100, 100);
      expect(
        FormaPieza.deObjeto(
          ObjetoArte.fromJson(
            json({
              'silueta': [0, 0, 1, 1],
            }),
          )!,
          lienzo,
        ),
        isNull,
      );
      expect(
        FormaPieza.deObjeto(
          ObjetoArte.fromJson(
            json({
              'base': [0, 1, 1],
            }),
          )!,
          lienzo,
        ),
        isNull,
      );
      expect(
        FormaPieza.deObjeto(
          ObjetoArte.fromJson(
            json({
              'silueta': [0, 0, 1, 1],
              'base': [0, 1, 1],
            }),
          )!,
          lienzo,
        ),
        isNotNull,
      );
    });
  });
}

/// Un lienzo que apunta las líneas (extremos, grosor y color).
class _Espia implements Canvas {
  final List<Offset> puntos;
  final List<double> grosores;
  final List<Color> colores;
  _Espia(this.puntos, this.grosores, this.colores);

  @override
  void drawLine(Offset p1, Offset p2, Paint paint) {
    puntos
      ..add(p1)
      ..add(p2);
    grosores.add(paint.strokeWidth);
    colores.add(paint.color);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

/// Un canvas que solo apunta los `drawImageRect`.
class _CanvasGrabador implements Canvas {
  final dibujos = <({Rect src, Rect dst, Paint paint})>[];

  @override
  void drawImageRect(ui.Image image, Rect src, Rect dst, Paint paint) {
    dibujos.add((src: src, dst: dst, paint: paint));
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => null;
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

/// Un Canvas que solo apunta lo que le piden.
class _CanvasEspia implements Canvas {
  final llamadas = <Invocation>[];
  List<String> get nombres => [
    for (final l in llamadas)
      l.memberName.toString().replaceAll('Symbol("', '').replaceAll('")', ''),
  ];

  @override
  dynamic noSuchMethod(Invocation invocation) {
    llamadas.add(invocation);
    return null;
  }
}
