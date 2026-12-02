import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:norday_flutter_core/l10n/norday_core_localizations.dart';
import 'package:norday_flutter_core/models/manifiesto_arte.dart';
import 'package:norday_flutter_core/services/manifiesto_compartido.dart';
import 'package:norday_flutter_core/theme/app_theme.dart';
import 'package:norday_flutter_core/theme/casa_nori.dart';
import 'package:norday_flutter_core/theme/identidades_paleta.dart';
import 'package:norday_flutter_core/theme/progreso_dia.dart';
import 'package:norday_flutter_core/widgets/escena_nori.dart';
import 'package:norday_flutter_core/widgets/mundo_casa.dart';
import 'package:norday_flutter_core/widgets/nori_vestida.dart';
import 'package:norday_flutter_core/widgets/terrario_identidad.dart';

/// T-064: la escena de la casa de Nori. Además, un test que sólo corre a
/// petición exporta las tres escenas con los tres fondos:
/// `NORDAY_CASA_PNG=/ruta/carpeta flutter test test/escena_nori_test.dart`.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  GoogleFonts.config.allowRuntimeFetching = false;

  final identidadInicial = identidadEquipadaNotifier.value;
  tearDown(() {
    aplicarIdentidadEquipada(identidadInicial.codigo);
    aplicarCasaEquipada(const {});
    manifiestoArteNotifier.value = ManifiestoArte.vacio;
    limpiarProgresoDia();
  });

  const codigos = ['TEMA_PROFUNDIDAD', 'TEMA_NEOTOKYO_PLUS', 'TEMA_DULCE'];
  const claveMundo = {
    'TEMA_PROFUNDIDAD': 'mundo_profundidad',
    'TEMA_NEOTOKYO_PLUS': 'mundo_neotokyo',
    'TEMA_DULCE': 'mundo_dulce',
  };
  const noriFalso = SizedBox(
    key: ValueKey('nori_falso'),
    width: 80,
    height: 80,
  );

  Future<void> montar(
    WidgetTester tester,
    Widget escena, {
    Size pantalla = const Size(360, 640),
    bool sinMovimiento = false,
    String idioma = 'es',
    GlobalKey? clave,
  }) async {
    tester.view.physicalSize = pantalla;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        locale: Locale(idioma),
        localizationsDelegates: NordayCoreLocalizations.localizationsDelegates,
        supportedLocales: NordayCoreLocalizations.supportedLocales,
        theme: AppTheme.deTema(temaEquipadoNotifier.value),
        home: MediaQuery(
          data: MediaQueryData(
            size: pantalla,
            disableAnimations: sinMovimiento,
          ),
          child: Scaffold(
            body: RepaintBoundary(key: clave, child: escena),
          ),
        ),
      ),
    );
    await tester.pump(const Duration(seconds: 1));
  }

  Rect pantallaRect(Size p) => Offset.zero & p;

  MomentoCielo momentoPuesto(WidgetTester tester) =>
      tester.widget<MundoCasa>(find.byType(MundoCasa)).momento;

  group('el mundo es de la identidad', () {
    for (final codigo in codigos) {
      testWidgets('monta el de $codigo y no el de otra', (tester) async {
        aplicarIdentidadEquipada(codigo);
        await montar(tester, const EscenaNori(nori: noriFalso));
        for (final e in claveMundo.entries) {
          expect(
            find.byKey(ValueKey(e.value)),
            e.key == codigo ? findsOneWidget : findsNothing,
            reason: '${e.value} con $codigo',
          );
        }
        expect(find.byKey(const ValueKey('nori_falso')), findsOneWidget);
      });
    }

    testWidgets('cambia al cambiar identidadEquipadaNotifier', (tester) async {
      aplicarIdentidadEquipada('TEMA_PROFUNDIDAD');
      await montar(tester, const EscenaNori(nori: noriFalso));
      expect(find.byKey(const ValueKey('mundo_profundidad')), findsOneWidget);

      aplicarIdentidadEquipada('TEMA_DULCE');
      await tester.pump(const Duration(seconds: 1));
      expect(find.byKey(const ValueKey('mundo_profundidad')), findsNothing);
      expect(find.byKey(const ValueKey('mundo_dulce')), findsOneWidget);
    });

    testWidgets('Profundidad lleva la constelación dentro, sin capa encima', (
      tester,
    ) async {
      aplicarIdentidadEquipada('TEMA_PROFUNDIDAD');
      await montar(tester, const EscenaNori(nori: noriFalso));
      expect(find.byKey(const ValueKey('mundo_constelacion')), findsOneWidget);
    });
  });

  group('los fondos son momentos del cielo', () {
    test('momentoDeFondo', () {
      expect(momentoDeFondo(null), MomentoCielo.noche);
      expect(momentoDeFondo('FONDO_ATARDECER'), MomentoCielo.atardecer);
      expect(momentoDeFondo('FONDO_LLUVIA'), MomentoCielo.lluvia);
      expect(momentoDeFondo('FONDO_QUE_NO_EXISTE'), MomentoCielo.noche);
    });

    for (final codigo in codigos) {
      testWidgets('en $codigo: serie, atardecer, lluvia y desconocido', (
        tester,
      ) async {
        aplicarIdentidadEquipada(codigo);
        await montar(tester, const EscenaNori(nori: noriFalso));
        expect(momentoPuesto(tester), MomentoCielo.noche);

        _ponerCasaVieja({'Fondo': 'FONDO_ATARDECER'});
        await tester.pump(const Duration(seconds: 1));
        expect(momentoPuesto(tester), MomentoCielo.atardecer);

        _ponerCasaVieja({'Fondo': 'FONDO_LLUVIA'});
        await tester.pump(const Duration(seconds: 1));
        expect(momentoPuesto(tester), MomentoCielo.lluvia);

        _ponerCasaVieja({'Fondo': 'FONDO_RARO'});
        await tester.pump(const Duration(seconds: 1));
        expect(momentoPuesto(tester), MomentoCielo.noche);
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('el fondo que se prueba pinta el cielo en lugar del puesto', (
      tester,
    ) async {
      aplicarIdentidadEquipada('TEMA_DULCE');
      _ponerCasaVieja({'Fondo': 'FONDO_ATARDECER'});
      await montar(
        tester,
        const EscenaNori(nori: noriFalso, fondoProbando: 'FONDO_LLUVIA'),
      );
      expect(momentoPuesto(tester), MomentoCielo.lluvia);
    });

    testWidgets('sin fondoProbando manda el fondo puesto', (tester) async {
      aplicarIdentidadEquipada('TEMA_DULCE');
      _ponerCasaVieja({'Fondo': 'FONDO_ATARDECER'});
      await montar(tester, const EscenaNori(nori: noriFalso));
      expect(momentoPuesto(tester), MomentoCielo.atardecer);
    });
  });

  group('la nieve', () {
    final capaQuieta = find.byKey(const ValueKey('escena_nieve_quieta'));
    final copos = find.byType(CoposCayendo);

    ManifiestoArte conNieve() {
      final hoy = DateTime.now();
      final dia = DateTime(hoy.year, hoy.month, hoy.day);
      return ManifiestoArte(
        version: 1,
        nieveDesde: dia.subtract(const Duration(days: 1)),
        nieveHasta: dia.add(const Duration(days: 1)),
      );
    }

    for (final codigo in codigos) {
      testWidgets('en $codigo: con nieve está la capa y sin ella no', (
        tester,
      ) async {
        aplicarIdentidadEquipada(codigo);
        await montar(tester, const EscenaNori(nori: noriFalso));
        expect(capaQuieta, findsNothing);
        expect(copos, findsNothing);

        manifiestoArteNotifier.value = conNieve();
        await tester.pump();
        expect(capaQuieta, findsOneWidget);
        expect(copos, findsOneWidget);

        manifiestoArteNotifier.value = ManifiestoArte.vacio;
        await tester.pump();
        expect(capaQuieta, findsNothing);
        expect(copos, findsNothing);
      });
    }

    testWidgets('con «reducir movimiento» los copos no se mueven', (
      tester,
    ) async {
      manifiestoArteNotifier.value = conNieve();
      await montar(
        tester,
        const EscenaNori(nori: noriFalso),
        sinMovimiento: true,
      );
      expect(capaQuieta, findsOneWidget);
      expect((tester.state(copos) as dynamic).enMovimiento as bool, isFalse);
    });
  });

  group('los sitios', () {
    test('son cinco y salen de los datos', () {
      expect(_idsSitios, ['Fondo', 'Suelo', 'Izquierda', 'Derecha', 'Arriba']);
      expect(zonaCasa.sitio('Fondo')!.caja, isNull);
      expect(zonaCasa.sitio('Arriba')!.apoyo, ApoyoSitio.arriba);
    });

    for (final pantalla in const [Size(360, 640), Size(430, 932)]) {
      for (final mitad in [false, true]) {
        testWidgets('caen dentro de la pantalla ${pantalla.width.toInt()} × '
            '${pantalla.height.toInt()}, hueco ${mitad ? "la mitad" : "0"}', (
          tester,
        ) async {
          await montar(
            tester,
            EscenaNori(
              nori: noriFalso,
              marcarSitios: true,
              huecoInferior: mitad ? pantalla.height / 2 : 0,
            ),
            pantalla: pantalla,
          );
          for (final id in _idsSitios) {
            final r = tester.getRect(find.byKey(ValueKey('marca_$id')));
            expect(
              r.left >= 0 &&
                  r.top >= 0 &&
                  r.right <= pantalla.width &&
                  r.bottom <= pantalla.height,
              isTrue,
              reason: '$id: $r',
            );
            expect(r.width, greaterThanOrEqualTo(48), reason: id);
            expect(r.height, greaterThanOrEqualTo(48), reason: id);
          }
          // Con la hoja a la mitad, todo, salvo el fondo, sube.
          if (mitad) {
            final suelo = tester.getRect(
              find.byKey(const ValueKey('marca_Suelo')),
            );
            expect(suelo.bottom, lessThanOrEqualTo(pantalla.height / 2 + 1));
          }
          // Y Nori también.
          final nori = tester.getRect(find.byKey(const ValueKey('nori_falso')));
          expect(
            nori.bottom,
            lessThanOrEqualTo(
              (mitad ? pantalla.height / 2 : pantalla.height) + 1,
            ),
          );
        });
      }
    }

    testWidgets('capas se pinta en su sitio', (tester) async {
      const pantalla = Size(360, 640);
      Widget caja(String k) =>
          SizedBox(key: ValueKey(k), width: 20, height: 20);
      await montar(
        tester,
        EscenaNori(
          nori: noriFalso,
          capas: {
            'Izquierda': caja('c_izq'),
            'Arriba': caja('c_arr'),
            'Suelo': caja('c_sue'),
          },
        ),
        pantalla: pantalla,
      );
      final area = pantallaRect(pantalla);
      final izq = EscenaNori.cajaEn(zonaCasa.sitio('Izquierda')!, area)!;
      final arr = EscenaNori.cajaEn(zonaCasa.sitio('Arriba')!, area)!;
      final sue = EscenaNori.cajaEn(zonaCasa.sitio('Suelo')!, area)!;
      final rIzq = tester.getRect(find.byKey(const ValueKey('c_izq')));
      final rArr = tester.getRect(find.byKey(const ValueKey('c_arr')));
      final rSue = tester.getRect(find.byKey(const ValueKey('c_sue')));

      // De pie: pegado al borde de abajo de su caja.
      expect(rIzq.bottom, closeTo(izq.bottom, 0.5));
      expect(izq.contains(rIzq.center), isTrue);
      // Colgado: pegado al borde de arriba.
      expect(rArr.top, closeTo(arr.top, 0.5));
      expect(arr.contains(rArr.center), isTrue);
      expect(sue.contains(rSue.center), isTrue);
      // Lo que no se ha pasado no está.
      expect(find.byKey(const ValueKey('capa_Derecha')), findsNothing);
    });

    testWidgets('las marcas solo salen con marcarSitios', (tester) async {
      await montar(tester, const EscenaNori(nori: noriFalso));
      for (final id in _idsSitios) {
        expect(find.byKey(ValueKey('marca_$id')), findsNothing);
      }
      await montar(
        tester,
        const EscenaNori(nori: noriFalso, marcarSitios: true),
      );
      for (final id in _idsSitios) {
        expect(find.byKey(ValueKey('marca_$id')), findsOneWidget);
      }
    });

    testWidgets('tocar una llama a alTocarSitio con su id', (tester) async {
      final tocados = <String>[];
      await montar(
        tester,
        EscenaNori(
          nori: noriFalso,
          marcarSitios: true,
          alTocarSitio: tocados.add,
        ),
      );
      for (final id in _idsSitios) {
        await tester.tap(find.byKey(ValueKey('marca_$id')));
      }
      expect(tocados, _idsSitios);
    });

    testWidgets('cada marca es un botón con su nombre', (tester) async {
      final semantica = tester.ensureSemantics();
      await montar(
        tester,
        EscenaNori(
          nori: noriFalso,
          marcarSitios: true,
          sitioElegido: 'Suelo',
          alTocarSitio: (_) {},
        ),
      );
      for (final nombre in [
        'Fondo',
        'Suelo',
        'Izquierda',
        'Derecha',
        'Arriba',
      ]) {
        expect(
          tester.getSemantics(find.bySemanticsLabel(nombre)),
          matchesSemantics(
            label: nombre,
            isButton: true,
            hasTapAction: true,
            hasSelectedState: true,
            isSelected: nombre == 'Suelo',
            isEnabled: true,
            hasEnabledState: true,
          ),
        );
      }
      semantica.dispose();
    });

    testWidgets('el sitio elegido va en continuo y los demás de puntos', (
      tester,
    ) async {
      await montar(
        tester,
        const EscenaNori(
          nori: noriFalso,
          marcarSitios: true,
          sitioElegido: 'Derecha',
        ),
      );
      dynamic contorno(String id) => tester
          .widget<CustomPaint>(
            find.descendant(
              of: find.byKey(ValueKey('marca_$id')),
              matching: find.byType(CustomPaint),
            ),
          )
          .painter;
      expect(contorno('Derecha').continuo, isTrue);
      expect(
        contorno('Derecha').color,
        identidadEquipadaNotifier.value.tokens.primary,
      );
      expect(contorno('Izquierda').continuo, isFalse);
    });
  });

  group('probando', () {
    const textos = {
      'es': 'Probando',
      'en': 'Trying on',
      'pt': 'A experimentar',
    };
    for (final e in textos.entries) {
      testWidgets('etiqueta «${e.value}» en ${e.key}', (tester) async {
        await montar(
          tester,
          const EscenaNori(nori: noriFalso, sitioProbando: 'Izquierda'),
          idioma: e.key,
        );
        expect(find.text(e.value), findsOneWidget);
      });
    }

    testWidgets('sin sitioProbando no hay etiqueta', (tester) async {
      await montar(tester, const EscenaNori(nori: noriFalso));
      expect(find.byKey(const ValueKey('escena_probando')), findsNothing);
    });
  });

  group('aplicarCasaEquipada', () {
    test('ignora lo que no es una casilla del cuarto', () {
      aplicarCasaEquipada(const {
        'alfombra': 'OBJETO_ALFOMBRA_REDONDA',
        'Fondo': 'FONDO_LLUVIA',
        'Suelo': 'x',
        'Cabeza': 'PRENDA_GORRO',
        'Nevera': 'X',
      });
      expect(casaEquipadaNotifier.value, {
        'alfombra': 'OBJETO_ALFOMBRA_REDONDA',
      });
      expect(
        () => casaEquipadaNotifier.value['planta'] = 'x',
        throwsUnsupportedError,
      );
    });

    test('no avisa si no cambia', () {
      aplicarCasaEquipada(const {'alfombra': 'OBJETO_ALFOMBRA_REDONDA'});
      var avisos = 0;
      void oyente() => avisos++;
      casaEquipadaNotifier.addListener(oyente);
      aplicarCasaEquipada(const {
        'alfombra': 'OBJETO_ALFOMBRA_REDONDA',
        'Otro': 'x',
      });
      expect(avisos, 0);
      aplicarCasaEquipada(const {});
      expect(avisos, 1);
      casaEquipadaNotifier.removeListener(oyente);
    });
  });

  group('reducir movimiento', () {
    testWidgets('el hueco cambia de golpe, sin animar', (tester) async {
      Widget escena(double hueco) =>
          EscenaNori(nori: noriFalso, huecoInferior: hueco);
      await montar(tester, escena(0), sinMovimiento: true);
      final antes = tester.getRect(find.byKey(const ValueKey('nori_falso')));
      await montar(tester, escena(300), sinMovimiento: true);
      final despues = tester.getRect(find.byKey(const ValueKey('nori_falso')));
      expect(despues.bottom, lessThan(antes.bottom));
      expect(tester.hasRunningAnimations, isFalse);
    });
  });

  final carpeta = Platform.environment['NORDAY_CASA_PNG'];
  testWidgets('exporta las tres escenas con los tres fondos', (tester) async {
    const fondos = {
      'noche': null,
      'atardecer': 'FONDO_ATARDECER',
      'lluvia': 'FONDO_LLUVIA',
    };
    for (final codigo in codigos) {
      for (final f in fondos.entries) {
        aplicarIdentidadEquipada(codigo);
        _ponerCasaVieja({if (f.value != null) 'Fondo': f.value!});
        publicarProgresoDia(hechos: 3, total: 5, fecha: DateTime(2026, 11, 28));
        final clave = GlobalKey();
        await montar(
          tester,
          const EscenaNori(
            nori: NoriVestida(fase: 'ADULTO', estado: 'feliz', tamano: 160),
          ),
          clave: clave,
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
            '$carpeta/casa_${codigo}_${f.key}.png',
          ).writeAsBytesSync(bytes!.buffer.asUint8List());
        });
      }
    }
  }, skip: carpeta == null);
}

/// Los id de los sitios de la zona vieja (antes `sitiosCasa`).
final List<String> _idsSitios = [for (final s in zonaCasa.sitios) s.id];

/// La escena vieja lee los sitios viejos (Fondo, Suelo...) del notifier;
/// `aplicarCasaEquipada` ya solo deja pasar las casillas del cuarto.
void _ponerCasaVieja(Map<String, String> casa) {
  casaEquipadaNotifier.value = Map.unmodifiable(casa);
}
