import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:norday_flutter_core/mundo/galaxia_arte.dart';
import 'package:norday_flutter_core/mundo/galaxia_cuentas.dart';
import 'package:norday_flutter_core/mundo/galaxia_escena.dart';
import 'package:norday_flutter_core/mundo/galaxia_pintor.dart';
import 'package:norday_flutter_core/mundo/vista_galaxia.dart';

import 'arte_de_mentira.dart';

const Size _pantalla = Size(390, 844);

/// Pinta una escena y devuelve cómo leer sus píxeles.
Future<Color Function(double x, double y)> _pinta(
  ArteGalaxia arte,
  EscenaGalaxia escena,
) async {
  await arte.pide(escena.fondos);
  final g = ui.PictureRecorder();
  PintorGalaxia(arte: arte, escena: escena).paint(Canvas(g), _pantalla);
  final dibujo = g.endRecording();
  final imagen = await dibujo.toImage(390, 844);
  final ByteData b = (await imagen.toByteData())!;
  imagen.dispose();
  dibujo.dispose();
  return (x, y) {
    final i = (y.round() * 390 + x.round()) * 4;
    return Color.fromARGB(
      b.getUint8(i + 3),
      b.getUint8(i),
      b.getUint8(i + 1),
      b.getUint8(i + 2),
    );
  };
}

void main() {
  group('ArteGalaxia', () {
    testWidgets('si falta un fichero, falla entero', (tester) async {
      await tester.runAsync(() async {
        final lee = await lectorDeMentira(faltan: {'g400.webp'});
        await expectLater(
          ArteGalaxia.carga(lee, shaders: 'shaders'),
          throwsStateError,
        );
      });
    });

    testWidgets('los fondos se abren al pedirlos y nunca quedan más de los '
        'que caben', (tester) async {
      await tester.runAsync(() async {
        final arte = await arteDeMentira();
        expect(arte.memoria, 0);
        await arte.pide({'n1'});
        expect(arte.fondo('n1'), isNotNull);
        expect(arte.fondo('n10'), isNull);
        for (final n in ArteGalaxia.nombresFondos) {
          await arte.pide({n});
        }
        final abiertos = [
          for (final n in ArteGalaxia.nombresFondos)
            if (arte.fondo(n) != null) n,
        ];
        expect(abiertos, hasLength(ArteGalaxia.maximoAbiertos));
        expect(arte.fondo('x1000'), isNotNull);
        arte.dispose();
      });
    });
  });

  group('AtlasGalaxia', () {
    testWidgets('las motas son redondas y no tocan a sus vecinas', (
      tester,
    ) async {
      await tester.runAsync(() async {
        final arte = await arteDeMentira();
        final imagen = arte.atlas.imagen;
        final b = (await imagen.toByteData())!;
        int alfa(double x, double y) =>
            b.getUint8((y.floor() * imagen.width + x.floor()) * 4 + 3);
        const t = AtlasGalaxia.mota;
        final fin = t.izquierda + t.lado;
        final medio = t.izquierda + t.lado / 2;
        expect(alfa(medio, t.arriba + t.lado / 2), 255);
        for (final (x, y) in [
          (t.izquierda, t.arriba),
          (fin - 1, t.arriba),
          (t.izquierda, t.arriba + t.lado - 1),
          (fin - 1, t.arriba + t.lado - 1),
        ]) {
          expect(alfa(x, y), 0, reason: 'esquina ($x, $y)');
        }
        for (var y = 0.0; y < t.lado; y++) {
          expect(alfa(fin + 1, t.arriba + y), 0, reason: 'al lado, $y');
          expect(alfa(t.izquierda + y, t.arriba + t.lado + 1), 0);
        }
        arte.dispose();
      });
    });
  });

  group('PintorGalaxia', () {
    testWidgets('tapa toda la pantalla, de cerca y de lejos', (tester) async {
      await tester.runAsync(() async {
        final arte = await arteDeMentira();
        for (final n in const [1, 10, 15, 30, 60, 100, 250, 1000]) {
          final e = EscenaGalaxia(arte.datos, piezas: n)..mide(_pantalla);
          final color = await _pinta(arte, e);
          for (final x in const [1.0, 195.0, 388.0]) {
            for (final y in const [1.0, 842.0]) {
              expect(color(x, y).a, 1, reason: '$n en ($x, $y)');
              expect(color(x, y).b, greaterThan(.1), reason: '$n ($x, $y)');
            }
          }
        }
        arte.dispose();
      });
    });

    testWidgets('el disco gira con las constelaciones, no por su cuenta', (
      tester,
    ) async {
      await tester.runAsync(() async {
        final arte = await arteDeMentira();
        final e = EscenaGalaxia(arte.datos, piezas: 400)
          ..mide(_pantalla)
          ..quieta = true;
        // Un punto del plano de la galaxia que, sin girar, cae a la izquierda
        // (lo verde), y el de enfrente. Se giran como las constelaciones.
        const r = .32;
        final d = CamaraGalaxia.derecha;
        final largo = math.sqrt(d[0] * d[0] + d[1] * d[1]);
        final izquierda = (-d[0] / largo * r, -d[1] / largo * r);
        Offset donde((double, double) p, double giro) {
          final c = math.cos(giro);
          final s = math.sin(giro);
          final q = CamaraGalaxia.proyecta(
            p.$1 * c - p.$2 * s,
            p.$1 * s + p.$2 * c,
            0,
          );
          return e.centro + Offset(q.x, q.y) * e.escala;
        }

        for (final giro in const [0.0, .8, 1.57, 3.14, 4.5]) {
          e.giro = giro;
          final color = await _pinta(arte, e);
          final verde = donde(izquierda, giro);
          final negro = donde((-izquierda.$1, -izquierda.$2), giro);
          expect(color(verde.dx, verde.dy).g, greaterThan(.7), reason: '$giro');
          expect(color(negro.dx, negro.dy).g, lessThan(.6), reason: '$giro');
        }
        arte.dispose();
      });
    });
  });

  group('VistaGalaxia', () {
    late ArteGalaxia arte;

    Future<void> monta(WidgetTester tester, Widget vista) =>
        tester.pumpWidget(MaterialApp(home: vista));

    Future<void> conArte(WidgetTester tester) async {
      arte = (await tester.runAsync(arteDeMentira))!;
      addTearDown(arte.dispose);
    }

    testWidgets('se mueve sola y, al quitarla, no deja nada pendiente', (
      tester,
    ) async {
      await conArte(tester);
      await monta(tester, VistaGalaxia(arte: arte, piezas: 100));
      await tester.pump(const Duration(milliseconds: 100));
      expect(tester.binding.hasScheduledFrame, isTrue);
      await tester.pumpWidget(const SizedBox());
      await tester.pump();
      expect(tester.binding.hasScheduledFrame, isFalse);
    });

    testWidgets('quieta, con «reducir movimiento» o sin verse, no gasta', (
      tester,
    ) async {
      await conArte(tester);
      final vista = VistaGalaxia(arte: arte, piezas: 100);
      for (final w in [
        VistaGalaxia(arte: arte, piezas: 100, quieta: true),
        MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: vista,
        ),
        TickerMode(enabled: false, child: vista),
      ]) {
        await monta(tester, w);
        await tester.pumpAndSettle();
        expect(tester.binding.hasScheduledFrame, isFalse);
        await tester.pumpWidget(const SizedBox());
      }
    });

    testWidgets('al tocar una constelación avisa de cuál; al volver a tocar, '
        'de ninguna', (tester) async {
      await conArte(tester);
      final toques = <int?>[];
      int? grupo;
      late StateSetter refresca;
      await monta(
        tester,
        StatefulBuilder(
          builder: (context, set) {
            refresca = set;
            return VistaGalaxia(
              arte: arte,
              piezas: 30,
              grupo: grupo,
              quieta: true,
              alTocar: (g) => refresca(() {
                toques.add(g);
                grupo = g;
              }),
            );
          },
        ),
      );
      final e = EscenaGalaxia(arte.datos, piezas: 30)
        ..mide(tester.getSize(find.byType(VistaGalaxia)));
      final s = e.sitios[1]!;
      final p = e.centro + Offset(s.x, s.y) * e.escala;
      await tester.tapAt(p);
      await tester.pump();
      await tester.tapAt(p);
      await tester.pump();
      expect(toques, [1, null]);
    });

    testWidgets('se lee lo que dice la app', (tester) async {
      await conArte(tester);
      await monta(
        tester,
        VistaGalaxia(
          arte: arte,
          piezas: 3,
          quieta: true,
          descripcion: 'Tu galaxia',
        ),
      );
      expect(find.semantics.byLabel('Tu galaxia'), findsOne);
    });
  });
}
