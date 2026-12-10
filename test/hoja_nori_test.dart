import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:norday_flutter_core/l10n/norday_core_localizations.dart';
import 'package:norday_flutter_core/services/novedades_nori.dart';
import 'package:norday_flutter_core/theme/app_theme.dart';
import 'package:norday_flutter_core/theme/identidades_paleta.dart';
import 'package:norday_flutter_core/theme/paleta_cuarto.dart';
import 'package:norday_flutter_core/widgets/hoja_nori.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// El contraste WCAG entre dos colores.
double _contraste(Color a, Color b) {
  final la = a.computeLuminance(), lb = b.computeLuminance();
  final claro = la > lb ? la : lb, oscuro = la > lb ? lb : la;
  return (claro + 0.05) / (oscuro + 0.05);
}

/// T-066: la hoja común de Nori y «Nuevo». Además, un test que sólo corre a
/// petición exporta la hoja abierta, con la franja de prueba, en las tres
/// identidades:
/// `NORDAY_HOJA_PNG=/ruta/carpeta flutter test test/hoja_nori_test.dart`.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  GoogleFonts.config.allowRuntimeFetching = false;

  final identidadInicial = identidadEquipadaNotifier.value;
  tearDown(() => aplicarIdentidadEquipada(identidadInicial.codigo));

  const codigos = ['TEMA_PROFUNDIDAD', 'TEMA_NEOTOKYO_PLUS', 'TEMA_DULCE'];

  TarjetaHoja tarjeta(
    String codigo, {
    EstadoTarjeta estado = EstadoTarjeta.tuya,
    bool nueva = false,
    bool ocupada = false,
    VoidCallback? alTocar,
  }) => TarjetaHoja(
    codigo: codigo,
    // «Nada» se llama así en la app (T-177: el nombre, una sola vez).
    nombre: estado == EstadoTarjeta.nada ? 'Nada' : 'N $codigo',
    dibujo: const SizedBox(width: 24, height: 24),
    estado: estado,
    nueva: nueva,
    ocupada: ocupada,
    alTocar: alTocar,
  );

  Future<void> montar(
    WidgetTester tester,
    List<Widget> hojas, {
    bool sinMovimiento = true,
    Size pantalla = const Size(360, 640),
    GlobalKey? clave,
    Widget? fondo,
    EdgeInsets margenSistema = EdgeInsets.zero,
  }) async {
    tester.view.physicalSize = pantalla;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('es'),
        localizationsDelegates: NordayCoreLocalizations.localizationsDelegates,
        supportedLocales: NordayCoreLocalizations.supportedLocales,
        theme: AppTheme.deTema(temaEquipadoNotifier.value),
        home: MediaQuery(
          data: MediaQueryData(
            size: pantalla,
            disableAnimations: sinMovimiento,
            padding: margenSistema,
          ),
          child: Scaffold(
            body: RepaintBoundary(
              key: clave,
              child: Stack(
                children: [fondo ?? const SizedBox.expand(), ...hojas],
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 400));
  }

  HojaNori hoja({
    List<PestanaHoja>? pestanas,
    VoidCallback? alCerrar,
    ValueChanged<List<String>>? alVerNuevas,
    Key? key,
    bool enFila = false,
    VoidCallback? alTocarTitulo,
  }) => HojaNori(
    key: key,
    enFila: enFila,
    alTocarTitulo: alTocarTitulo,
    titulo: 'Vestir',
    subtitulo: 'Toca para ponerte algo',
    alCerrar: alCerrar ?? () {},
    pestanas:
        pestanas ??
        [
          PestanaHoja(id: 'a', nombre: 'Cabeza', tarjetas: [tarjeta('x')]),
        ],
    alVerNuevas: alVerNuevas,
  );

  for (final codigo in codigos) {
    group(codigo, () {
      setUp(() => aplicarIdentidadEquipada(codigo));

      testWidgets('las tarjetas salen en su orden: nada y lo tuyo', (
        tester,
      ) async {
        await montar(tester, [
          hoja(
            pestanas: [
              PestanaHoja(
                id: 'a',
                nombre: 'Cabeza',
                tarjetas: [
                  tarjeta('tuya1'),
                  tarjeta('nada', estado: EstadoTarjeta.nada),
                  tarjeta('puesta1', estado: EstadoTarjeta.puesta),
                ],
              ),
            ],
          ),
        ]);
        const orden = ['nada', 'tuya1', 'puesta1'];
        double pos(String c) {
          final p = tester.getTopLeft(find.byKey(ValueKey('tarjeta_$c')));
          return p.dy * 1000 + p.dx;
        }

        final reales = [...orden]..sort((a, b) => pos(a).compareTo(pos(b)));
        expect(reales, orden);
        expect(find.text('Nada'), findsOneWidget);
        expect(find.text('Equipado'), findsOneWidget);
        // T-177: lo tuyo no lleva texto de estado.
        expect(find.text('Tuyo'), findsNothing);
      });

      testWidgets('tocar llama a alTocar una vez; ocupada, no', (tester) async {
        var libres = 0, ocupadas = 0;
        await montar(tester, [
          hoja(
            pestanas: [
              PestanaHoja(
                id: 'a',
                nombre: 'Cabeza',
                tarjetas: [
                  tarjeta('libre', alTocar: () => libres++),
                  tarjeta('ocupada', ocupada: true, alTocar: () => ocupadas++),
                ],
              ),
            ],
          ),
        ]);
        await tester.tap(find.byKey(const ValueKey('tarjeta_libre')));
        await tester.tap(
          find.byKey(const ValueKey('tarjeta_ocupada')),
          warnIfMissed: false,
        );
        expect(libres, 1);
        expect(ocupadas, 0);
      });

      testWidgets('el enlace a la Tienda va en la cabecera, es un botón y se '
          'toca (T-177)', (tester) async {
        final semantica = tester.ensureSemantics();
        var toques = 0;
        await montar(tester, [
          hoja(
            pestanas: [
              PestanaHoja(
                id: 'a',
                nombre: 'Cabeza',
                tarjetas: [
                  tarjeta('nada', estado: EstadoTarjeta.nada),
                  tarjeta('tuya1'),
                  tarjeta('puesta1', estado: EstadoTarjeta.puesta),
                ],
                tienda: TarjetaATienda(
                  texto: 'Más en la tienda',
                  alTocar: () => toques++,
                ),
              ),
            ],
          ),
        ]);
        final ir = find.byKey(const ValueKey('hoja_ir_tienda'));
        expect(ir, findsOneWidget);
        // Ya no hay celda al final: el enlace está por encima de los objetos.
        for (final c in ['nada', 'tuya1', 'puesta1']) {
          expect(
            tester.getRect(ir).bottom,
            lessThanOrEqualTo(
              tester.getRect(find.byKey(ValueKey('tarjeta_$c'))).top,
            ),
            reason: 'el enlace va antes de $c',
          );
        }
        expect(
          find.descendant(
            of: find.byKey(const ValueKey('hoja_rejilla')),
            matching: find.byKey(const ValueKey('hoja_ir_tienda')),
          ),
          findsNothing,
        );
        expect(
          tester.getSemantics(find.bySemanticsLabel('Más en la tienda')),
          matchesSemantics(
            label: 'Más en la tienda',
            isButton: true,
            hasTapAction: true,
          ),
        );
        final r = tester.getRect(ir);
        expect(r.width, greaterThanOrEqualTo(48));
        expect(r.height, greaterThanOrEqualTo(48));
        await tester.tap(ir);
        expect(toques, 1);
        semantica.dispose();
      });

      testWidgets('enFila: una fila que se desliza y el enlace a la Tienda '
          'en la cabecera (T-159, T-177)', (tester) async {
        final semantica = tester.ensureSemantics();
        var toques = 0;
        await montar(tester, [
          hoja(
            enFila: true,
            pestanas: [
              PestanaHoja(
                id: 'a',
                nombre: 'Comida',
                tarjetas: [tarjeta('c1'), tarjeta('c2'), tarjeta('c3')],
                tienda: TarjetaATienda(
                  texto: 'Comprar comida',
                  alTocar: () => toques++,
                ),
              ),
            ],
          ),
        ]);
        final fila = find.byKey(const ValueKey('hoja_fila'));
        expect(fila, findsOneWidget);
        expect(find.byKey(const ValueKey('hoja_rejilla')), findsNothing);
        final r = [
          for (final c in ['c1', 'c2', 'c3'])
            tester.getRect(find.byKey(ValueKey('tarjeta_$c'))),
        ];
        expect(r[1].top, r[0].top);
        expect(r[2].top, r[0].top);
        expect(r[1].left, greaterThan(r[0].left));
        expect(r[2].left, greaterThan(r[1].left));
        expect(r[0].width, HojaNori.anchoCeldaFila);
        final filaRect = tester.getRect(fila);
        for (final x in r) {
          expect(filaRect.contains(x.center), isTrue);
        }

        final ir = find.byKey(const ValueKey('hoja_ir_tienda'));
        final t = tester.getRect(ir);
        expect(t.bottom, lessThanOrEqualTo(filaRect.top));
        expect(t.height, greaterThanOrEqualTo(48));
        expect(
          tester.getSemantics(find.bySemanticsLabel('Comprar comida')),
          matchesSemantics(
            label: 'Comprar comida',
            isButton: true,
            hasTapAction: true,
          ),
        );
        await tester.tap(ir);
        expect(toques, 1);
        semantica.dispose();
      });

      testWidgets('alTocarTitulo: título a la izquierda (T-177), botón y un '
          'toque (T-159)', (tester) async {
        final semantica = tester.ensureSemantics();
        var toques = 0;
        await montar(tester, [hoja(alTocarTitulo: () => toques++)]);
        final titulo = find.byKey(const ValueKey('hoja_titulo'));
        final hojaR = tester.getRect(find.byKey(const ValueKey('hoja_nori')));
        // Pegado al relleno de la izquierda (14 + el borde).
        expect(
          tester.getTopLeft(titulo).dx - hojaR.left,
          lessThanOrEqualTo(16),
        );
        expect(tester.getSize(titulo).height, greaterThanOrEqualTo(48));
        expect(
          tester.getSemantics(titulo),
          matchesSemantics(label: 'Vestir', isButton: true, hasTapAction: true),
        );
        await tester.tap(titulo);
        expect(toques, 1);
        semantica.dispose();
      });
    });
  }

  testWidgets('sin enFila, la rejilla sin celda de Tienda: el enlace va '
      'en la cabecera (T-177)', (tester) async {
    await montar(tester, [
      hoja(
        pestanas: [
          PestanaHoja(
            id: 'a',
            nombre: 'Comida',
            tarjetas: [tarjeta('c1'), tarjeta('c2')],
            tienda: TarjetaATienda(texto: 'Comprar', alTocar: () {}),
          ),
        ],
      ),
    ]);
    expect(find.byKey(const ValueKey('hoja_fila')), findsNothing);
    final rejilla = find.byKey(const ValueKey('hoja_rejilla'));
    expect(rejilla, findsOneWidget);
    expect(
      find.descendant(
        of: rejilla,
        matching: find.byKey(const ValueKey('hoja_ir_tienda')),
      ),
      findsNothing,
    );
    expect(find.byKey(const ValueKey('hoja_ir_tienda')), findsOneWidget);
  });

  testWidgets('sin alTocarTitulo, el título va a la izquierda y no es botón', (
    tester,
  ) async {
    final semantica = tester.ensureSemantics();
    await montar(tester, [hoja()]);
    expect(find.byKey(const ValueKey('hoja_titulo')), findsNothing);
    final hojaR = tester.getRect(find.byKey(const ValueKey('hoja_nori')));
    expect(
      tester.getCenter(find.text('Vestir')).dx,
      lessThan(hojaR.center.dx - 24),
    );
    expect(
      tester
          .getSemantics(find.text('Vestir'))
          .getSemanticsData()
          .hasAction(SemanticsAction.tap),
      isFalse,
    );
    semantica.dispose();
  });

  testWidgets('enFila sin tarjetas no pinta la fila (T-159)', (tester) async {
    await montar(tester, [
      hoja(
        enFila: true,
        pestanas: [
          PestanaHoja(
            id: 'a',
            nombre: 'Comida',
            tarjetas: const [],
            tienda: TarjetaATienda(texto: 'Comprar', alTocar: () {}),
          ),
        ],
      ),
    ]);
    expect(find.byKey(const ValueKey('hoja_fila')), findsNothing);
    expect(find.byKey(const ValueKey('hoja_ir_tienda')), findsOneWidget);
  });

  testWidgets('sin «tienda», no sale la tarjeta de ir a la tienda', (
    tester,
  ) async {
    await montar(tester, [hoja()]);
    expect(find.byKey(const ValueKey('hoja_ir_tienda')), findsNothing);
  });

  testWidgets('«destacada» es la cápsula rellena de verdeTexto con texto '
      'crema; sin destacar, solo texto verdeTexto', (tester) async {
    Future<void> montarEnlace({required bool destacada}) async {
      await montar(tester, [
        hoja(
          pestanas: [
            PestanaHoja(
              id: 'a',
              nombre: 'Comida',
              tarjetas: const [],
              tienda: TarjetaATienda(
                texto: 'Comprar comida',
                alTocar: () {},
                destacada: destacada,
              ),
            ),
          ],
        ),
      ]);
    }

    final ir = find.byKey(const ValueKey('hoja_ir_tienda'));
    Color? colorDelTexto() => tester
        .widget<Text>(
          find.descendant(of: ir, matching: find.text('Comprar comida')),
        )
        .style
        ?.color;

    await montarEnlace(destacada: true);
    expect(
      tester
          .widget<Material>(
            find.ancestor(of: ir, matching: find.byType(Material)).first,
          )
          .color,
      PaletaCuarto.verdeTexto,
    );
    expect(colorDelTexto(), PaletaCuarto.crema);
    expect(
      _contraste(PaletaCuarto.crema, PaletaCuarto.verdeTexto),
      greaterThanOrEqualTo(4.5),
    );

    await montarEnlace(destacada: false);
    expect(
      find.descendant(of: ir, matching: find.byType(Material)),
      findsNothing,
    );
    expect(colorDelTexto(), PaletaCuarto.verdeTexto);
    expect(
      _contraste(PaletaCuarto.verdeTexto, PaletaCuarto.crema),
      greaterThanOrEqualTo(4.5),
    );
  });

  testWidgets('la tarjeta flotante: 12 de los lados, 12 sobre el margen del '
      'sistema, sin asa ni sombra, radio 20 (T-177)', (tester) async {
    for (final sistema in [0.0, 48.0]) {
      // `montar` pone su propio MediaQuery: el margen va por ahí.
      await montar(tester, [
        hoja(),
      ], margenSistema: EdgeInsets.only(bottom: sistema));
      final r = tester.getRect(find.byKey(const ValueKey('hoja_nori')));
      expect(r.left, 12);
      expect(360 - r.right, 12);
      expect(640 - r.bottom, closeTo(12 + sistema, 0.5));
      expect(find.byKey(const ValueKey('hoja_asa')), findsNothing);
      final d =
          tester
                  .widget<Container>(find.byKey(const ValueKey('hoja_nori')))
                  .decoration!
              as BoxDecoration;
      expect(d.color, PaletaCuarto.cremaOpaca);
      expect(d.boxShadow, isNull);
      expect(d.borderRadius, BorderRadius.circular(20));
      expect(d.border, Border.all(color: PaletaCuarto.borde));
    }
  });

  testWidgets('cantidad: pastilla tinta con el número; sin cantidad, ninguna '
      '(T-177)', (tester) async {
    await montar(tester, [
      hoja(
        pestanas: [
          PestanaHoja(
            id: 'a',
            nombre: 'Comida',
            tarjetas: [
              const TarjetaHoja(
                codigo: 'c3',
                nombre: 'Tres',
                dibujo: SizedBox(width: 24, height: 24),
                cantidad: 3,
              ),
              tarjeta('sin'),
            ],
          ),
        ],
      ),
    ]);
    final pastilla = find.byKey(const ValueKey('cantidad_c3'));
    expect(pastilla, findsOneWidget);
    expect(
      (tester.widget<Container>(pastilla).decoration! as BoxDecoration).color,
      PaletaCuarto.tinta,
    );
    expect(
      find.descendant(of: pastilla, matching: find.text('3')),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey('cantidad_sin')), findsNothing);
  });

  testWidgets('puesta: anillo de 2 en verdeTexto y su texto; nada, borde '
      'discontinuo y «Nada» una sola vez (T-177)', (tester) async {
    await montar(tester, [
      hoja(
        pestanas: [
          PestanaHoja(
            id: 'a',
            nombre: 'Cabeza',
            tarjetas: [
              tarjeta('nada', estado: EstadoTarjeta.nada),
              tarjeta('puesta', estado: EstadoTarjeta.puesta),
              tarjeta('tuya'),
            ],
          ),
        ],
      ),
    ]);
    BoxDecoration? anillo(String c) =>
        tester
                .widget<Container>(find.byKey(ValueKey('circulo_$c')))
                .foregroundDecoration
            as BoxDecoration?;
    final borde = anillo('puesta')!.border! as Border;
    expect(borde.top.color, PaletaCuarto.verdeTexto);
    expect(borde.top.width, 2);
    expect(anillo('tuya'), isNull);
    expect(
      tester.getSize(find.byKey(const ValueKey('circulo_puesta'))),
      const Size(64, 64),
    );
    expect(find.text('Equipado'), findsOneWidget);
    expect(
      tester.widget<Text>(find.text('Equipado')).style?.color,
      PaletaCuarto.verdeTexto,
    );
    expect(find.text('Nada'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('circulo_nada')),
        matching: find.byType(CustomPaint),
      ),
      findsWidgets,
    );
  });

  testWidgets('ocupada y no disponible: el círculo, a su opacidad (T-177)', (
    tester,
  ) async {
    await montar(tester, [
      hoja(
        pestanas: [
          PestanaHoja(
            id: 'a',
            nombre: 'Mesilla',
            aviso: AvisoPestana(
              texto: 'Necesita una mesilla',
              enlace: 'Ir a Mesilla',
              alTocarEnlace: () {},
            ),
            tarjetas: [tarjeta('o', ocupada: true), tarjeta('p')],
          ),
        ],
      ),
    ]);
    double opacidad(String c) => tester
        .widget<Opacity>(
          find.ancestor(
            of: find.byKey(ValueKey('circulo_$c')),
            matching: find.byType(Opacity),
          ),
        )
        .opacity;
    expect(opacidad('o'), AppOpacidad.deshabilitado);
    expect(opacidad('p'), AppOpacidad.apagado);
  });

  testWidgets('los colores no dependen de la identidad (T-177)', (
    tester,
  ) async {
    final vistos = <Color?>{};
    for (final codigo in codigos) {
      aplicarIdentidadEquipada(codigo);
      await montar(tester, [hoja()]);
      vistos.add(
        (tester
                    .widget<Container>(find.byKey(const ValueKey('hoja_nori')))
                    .decoration!
                as BoxDecoration)
            .color,
      );
      vistos.add(
        (tester
                    .widget<Container>(find.byKey(const ValueKey('circulo_x')))
                    .decoration!
                as BoxDecoration)
            .color,
      );
    }
    expect(vistos, {PaletaCuarto.cremaOpaca, PaletaCuarto.hueco});
  });

  testWidgets('a escala de texto 2,0 no hay desborde (T-177)', (tester) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    for (final enFila in [true, false]) {
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('es'),
          localizationsDelegates:
              NordayCoreLocalizations.localizationsDelegates,
          supportedLocales: NordayCoreLocalizations.supportedLocales,
          home: MediaQuery(
            data: const MediaQueryData(
              size: Size(360, 640),
              disableAnimations: true,
              textScaler: TextScaler.linear(2),
            ),
            child: Scaffold(
              body: Stack(
                children: [
                  HojaNori(
                    enFila: enFila,
                    titulo: 'Vestir',
                    alCerrar: () {},
                    pestanas: [
                      PestanaHoja(
                        id: 'a',
                        nombre: 'Cabeza',
                        tienda: TarjetaATienda(texto: 'Tienda', alTocar: () {}),
                        tarjetas: [
                          for (var i = 0; i < 6; i++)
                            TarjetaHoja(
                              codigo: 'p$i',
                              nombre: 'Un nombre bastante largo de prenda $i',
                              dibujo: const SizedBox(width: 24, height: 24),
                              estado: i == 0
                                  ? EstadoTarjeta.puesta
                                  : EstadoTarjeta.tuya,
                              cantidad: i,
                            ),
                        ],
                      ),
                      PestanaHoja(
                        id: 'b',
                        nombre: 'Cuerpo',
                        tarjetas: const [],
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 400));
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('Atrás cierra la hoja', (tester) async {
    var cierres = 0;
    await montar(tester, [hoja(alCerrar: () => cierres++)]);
    await tester.binding.handlePopRoute();
    await tester.pump();
    expect(cierres, 1);
  });

  testWidgets('cerrar con el botón cierra la hoja', (tester) async {
    var cierres = 0;
    await montar(tester, [hoja(alCerrar: () => cierres++)]);
    final boton = find.byKey(const ValueKey('hoja_cerrar'));
    final r = tester.getRect(boton);
    expect(r.width, greaterThanOrEqualTo(48));
    expect(r.height, greaterThanOrEqualTo(48));
    expect(find.byTooltip('Cerrar'), findsOneWidget);
    await tester.tap(boton);
    expect(cierres, 1);
  });

  testWidgets('abrir una segunda hoja cierra la primera', (tester) async {
    var primera = 0, segunda = 0;
    await montar(tester, [
      hoja(key: const ValueKey('h1'), alCerrar: () => primera++),
    ]);
    expect(primera, 0);
    await montar(tester, [
      hoja(key: const ValueKey('h1'), alCerrar: () => primera++),
      hoja(key: const ValueKey('h2'), alCerrar: () => segunda++),
    ]);
    await tester.pump();
    expect(primera, 1);
    expect(segunda, 0);
  });

  testWidgets('como mucho media pantalla; con más tarjetas, se desplaza', (
    tester,
  ) async {
    await montar(tester, [
      hoja(
        pestanas: [
          PestanaHoja(
            id: 'a',
            nombre: 'Cabeza',
            tarjetas: [for (var i = 0; i < 30; i++) tarjeta('t$i')],
          ),
        ],
      ),
    ]);
    final r = tester.getRect(find.byKey(const ValueKey('hoja_nori')));
    expect(r.height, lessThanOrEqualTo(320.01));
    expect(r.bottom, closeTo(640 - 12, 0.5));
  });

  testWidgets('con «reducir movimiento» aparece sin animar', (tester) async {
    Future<double> arribaDeHoja({required bool sinMovimiento}) async {
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1;
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('es'),
          localizationsDelegates:
              NordayCoreLocalizations.localizationsDelegates,
          supportedLocales: NordayCoreLocalizations.supportedLocales,
          home: MediaQuery(
            data: MediaQueryData(
              size: const Size(360, 640),
              disableAnimations: sinMovimiento,
            ),
            child: Scaffold(body: Stack(children: [hoja()])),
          ),
        ),
      );
      await tester.pump();
      return tester.getRect(find.byKey(const ValueKey('hoja_nori'))).top;
    }

    addTearDown(tester.view.reset);
    final quieta = await arribaDeHoja(sinMovimiento: true);
    expect(quieta, lessThan(640 - 100));
    await tester.pumpWidget(const SizedBox());
    final animada = await arribaDeHoja(sinMovimiento: false);
    expect(animada, greaterThanOrEqualTo(640 - 1));
    await tester.pump(const Duration(milliseconds: 400));
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('cada tarjeta es un botón con su nombre y su estado', (
    tester,
  ) async {
    final semantica = tester.ensureSemantics();
    await montar(tester, [
      hoja(
        pestanas: [
          PestanaHoja(
            id: 'a',
            nombre: 'Cabeza',
            tarjetas: [
              tarjeta('g', estado: EstadoTarjeta.puesta, alTocar: () {}),
            ],
          ),
        ],
      ),
    ]);
    expect(
      tester.getSemantics(find.bySemanticsLabel('N g, Equipado')),
      matchesSemantics(
        label: 'N g, Equipado',
        isButton: true,
        hasTapAction: true,
        hasSelectedState: true,
        isSelected: true,
        hasEnabledState: true,
        isEnabled: true,
      ),
    );
    final r = tester.getRect(find.byKey(const ValueKey('tarjeta_g')));
    expect(r.width, greaterThanOrEqualTo(48));
    expect(r.height, greaterThanOrEqualTo(48));
    semantica.dispose();
  });

  testWidgets(
    '«nuevo»: punto en la tarjeta y en la pestaña; se avisa al verlas',
    (tester) async {
      final vistas = <List<String>>[];
      await montar(tester, [
        hoja(
          alVerNuevas: vistas.add,
          pestanas: [
            PestanaHoja(
              id: 'a',
              nombre: 'Cabeza',
              tarjetas: [tarjeta('n1', nueva: true)],
            ),
            PestanaHoja(
              id: 'b',
              nombre: 'Cuerpo',
              tarjetas: [tarjeta('n2', nueva: true)],
            ),
          ],
        ),
      ]);
      expect(find.byKey(const ValueKey('punto_n1')), findsOneWidget);
      expect(find.byKey(const ValueKey('hoja_punto_a')), findsOneWidget);
      expect(find.byKey(const ValueKey('hoja_punto_b')), findsOneWidget);
      expect(vistas, [
        ['n1'],
      ]);
      await tester.tap(find.byKey(const ValueKey('hoja_pestana_b')));
      await tester.pump();
      await tester.pump();
      expect(vistas.last, ['n2']);
    },
  );

  group('NovedadesNori', () {
    setUp(() => SharedPreferences.setMockInitialValues({}));

    test('la primera vez no hay nada nuevo; después, lo comprado sí', () async {
      const n = NovedadesNori(1);
      expect(await n.nuevas({'a', 'b'}), isEmpty);
      expect(await n.nuevas({'a', 'b'}), isEmpty);
      expect(await n.nuevas({'a', 'b', 'c'}), {'c'});
    });

    test('deja de ser nuevo al verlo', () async {
      const n = NovedadesNori(1);
      await n.nuevas({'a'});
      expect(await n.nuevas({'a', 'c'}), {'c'});
      await n.marcarVistas(['c']);
      expect(await n.nuevas({'a', 'c'}), isEmpty);
    });

    test('es por usuario', () async {
      await const NovedadesNori(1).nuevas({'a'});
      expect(await const NovedadesNori(1).nuevas({'a', 'b'}), {'b'});
      // El 2 estrena: lo que ya tiene se da por visto.
      expect(await const NovedadesNori(2).nuevas({'a', 'b'}), isEmpty);
    });
  });

  // T-065a2: la hoja se controla desde fuera (pestanaInicial) y avisa de las
  // pestañas que toca el usuario (alCambiarPestana).
  group('pestaña controlada desde fuera', () {
    List<PestanaHoja> dosPestanas() => [
      PestanaHoja(id: 'a', nombre: 'Cabeza', tarjetas: [tarjeta('x')]),
      PestanaHoja(id: 'b', nombre: 'Cuerpo', tarjetas: [tarjeta('y')]),
    ];

    HojaNori conPestana(String? inicial, {ValueChanged<String>? alCambiar}) =>
        HojaNori(
          titulo: 'Decorar',
          alCerrar: () {},
          pestanaInicial: inicial,
          pestanas: dosPestanas(),
          alCambiarPestana: alCambiar,
        );

    testWidgets('alCambiarPestana avisa con el id de la pestaña tocada', (
      tester,
    ) async {
      final tocadas = <String>[];
      await montar(tester, [conPestana('a', alCambiar: tocadas.add)]);
      await tester.tap(find.byKey(const ValueKey('hoja_pestana_b')));
      await tester.pump();
      expect(tocadas, ['b']);
    });

    testWidgets('tocar la pestaña ya elegida no avisa', (tester) async {
      final tocadas = <String>[];
      await montar(tester, [conPestana('a', alCambiar: tocadas.add)]);
      await tester.tap(find.byKey(const ValueKey('hoja_pestana_a')));
      await tester.pump();
      expect(tocadas, isEmpty);
    });

    testWidgets('si pestanaInicial cambia desde fuera, la hoja la sigue', (
      tester,
    ) async {
      await montar(tester, [conPestana('a')]);
      expect(find.text('N x'), findsOneWidget);
      expect(find.text('N y'), findsNothing);

      await montar(tester, [conPestana('b')]);
      expect(find.text('N y'), findsOneWidget);
      expect(find.text('N x'), findsNothing);
    });

    testWidgets('si pestanaInicial no cambia, la pestaña tocada se queda', (
      tester,
    ) async {
      await montar(tester, [conPestana('a')]);
      await tester.tap(find.byKey(const ValueKey('hoja_pestana_b')));
      await tester.pump();
      expect(find.text('N y'), findsOneWidget);

      // El mismo valor de entrada: no vuelve a la pestaña inicial.
      await montar(tester, [conPestana('a')]);
      expect(find.text('N y'), findsOneWidget);
      expect(find.text('N x'), findsNothing);
    });
  });

  final carpeta = Platform.environment['NORDAY_HOJA_PNG'];
  testWidgets('exporta la hoja abierta en las tres identidades', (
    tester,
  ) async {
    const iconos = [Icons.checkroom, Icons.star, Icons.favorite, Icons.cake];
    for (final codigo in codigos) {
      aplicarIdentidadEquipada(codigo);
      final clave = GlobalKey();
      await montar(
        tester,
        [
          hoja(
            pestanas: [
              PestanaHoja(
                id: 'cabeza',
                nombre: 'Cabeza',
                tarjetas: [
                  const TarjetaHoja(
                    codigo: '',
                    nombre: 'Nada',
                    dibujo: Icon(Icons.block),
                    estado: EstadoTarjeta.nada,
                  ),
                  for (var i = 0; i < 6; i++)
                    TarjetaHoja(
                      codigo: 'p$i',
                      nombre: 'Prenda $i',
                      dibujo: Icon(iconos[i % 4], size: 32),
                      estado: i == 0
                          ? EstadoTarjeta.puesta
                          : EstadoTarjeta.tuya,
                      nueva: i == 2,
                    ),
                ],
                tienda: TarjetaATienda(
                  texto: 'Más en la tienda',
                  alTocar: () {},
                ),
              ),
              const PestanaHoja(id: 'cuerpo', nombre: 'Cuerpo', tarjetas: []),
            ],
          ),
        ],
        clave: clave,
        fondo: const ColoredBox(color: Color(0xFF1B1B2F)),
      );
      for (var i = 0; i < 5; i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 200)),
        );
        await tester.pump(const Duration(milliseconds: 200));
      }
      await tester.runAsync(() async {
        final frontera =
            clave.currentContext!.findRenderObject() as RenderRepaintBoundary;
        final imagen = await frontera.toImage(pixelRatio: 2);
        final bytes = await imagen.toByteData(format: ui.ImageByteFormat.png);
        File(
          '$carpeta/hoja_$codigo.png',
        ).writeAsBytesSync(bytes!.buffer.asUint8List());
      });
    }
  }, skip: carpeta == null);
}
