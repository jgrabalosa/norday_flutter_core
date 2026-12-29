import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:norday_flutter_core/l10n/norday_core_localizations.dart';
import 'package:norday_flutter_core/theme/app_theme.dart';
import 'package:norday_flutter_core/theme/identidades_paleta.dart';
import 'package:norday_flutter_core/theme/progreso_dia.dart';
import 'package:norday_flutter_core/widgets/cierre_del_dia.dart';
import 'package:norday_flutter_core/widgets/constelacion_del_dia.dart';
import 'package:norday_flutter_core/widgets/letreros.dart';
import 'package:norday_flutter_core/widgets/ramo_dulce.dart';

/// El cierre del día para quien no lo ve: un lector de pantalla oye los tres
/// textos de una vez y la acción «Cerrar», con el mismo bloqueo que el toque,
/// y la vibración sale una sola vez al aparecer el nombre de la constelación.
/// Nada de esto se ve en el móvil, así que lo comprueban estos tests.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  // Sin esto, construir un tema en un test intenta bajar las fuentes por HTTP.
  GoogleFonts.config.allowRuntimeFetching = false;

  final identidadInicial = identidadEquipadaNotifier.value;
  tearDown(() {
    aplicarIdentidadEquipada(identidadInicial.codigo);
    limpiarProgresoDia();
  });

  /// Quita la capa y deja que el estado global se limpie antes del siguiente.
  Future<void> desmontar(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump();
  }

  /// Aunque el test falle a mitad de la ceremonia, la petición no puede
  /// quedarse puesta para el siguiente.
  void alFinal(WidgetTester tester) => addTearDown(() => desmontar(tester));

  /// Monta la pantalla con el cierre y publica 3 de 3 para que haya figura.
  Future<void> montar(
    WidgetTester tester, {
    bool sinMovimiento = false,
    String codigo = 'TEMA_PROFUNDIDAD',
  }) async {
    alFinal(tester);
    aplicarIdentidadEquipada(codigo);
    publicarProgresoDia(hechos: 3, total: 3, fecha: DateTime(2026, 10, 18));
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: NordayCoreLocalizations.localizationsDelegates,
        supportedLocales: NordayCoreLocalizations.supportedLocales,
        locale: const Locale('es'),
        theme: AppTheme.deTema(temaEquipadoNotifier.value),
        home: MediaQuery(
          data: MediaQueryData(disableAnimations: sinMovimiento),
          child: const Scaffold(
            body: Stack(
              fit: StackFit.expand,
              children: [
                OcultoAlLectorDuranteCierre(child: Text('debajo')),
                CapaCierreDelDia(),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pump();
  }

  /// Las estrellas entran antes que los textos (D-166): deja pasar su tiempo y
  /// un frame más, que es cuando los textos toman su hora. El milisegundo de
  /// más: una animación acaba al pasar su duración, no al llegar.
  Future<void> dejarEntrarEstrellas(WidgetTester tester) async {
    await tester.pump(
      duracionConstelacionCierre(3) + const Duration(milliseconds: 1),
    );
    await tester.pump();
  }

  /// El nodo del contenedor del cierre: el que lleva los tres textos.
  Finder nodoCierre() => find.byWidgetPredicate(
    (w) =>
        w is Semantics &&
        (w.properties.label ?? '').contains('Cinturón de Orión'),
  );

  /// El mismo nodo, para tocarlo por la acción semántica.
  SemanticsFinder nodoCierreSemantico() =>
      find.semantics.byPredicate((n) => n.label.contains('Cinturón de Orión'));

  /// Captura las vibraciones que llegan al canal de la plataforma.
  List<MethodCall> capturarVibraciones(WidgetTester tester) {
    final llamadas = <MethodCall>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'HapticFeedback.vibrate') llamadas.add(call);
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );
    return llamadas;
  }

  testWidgets(
    'durante la ceremonia, el nodo tiene los tres textos, liveRegion y «Cerrar»',
    (tester) async {
      final semantica = tester.ensureSemantics();
      final l = await NordayCoreLocalizations.delegate.load(const Locale('es'));
      await montar(tester);
      unawaited(mostrarCierreDelDia(titulo: 'T', despedida: 'D'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 1000));

      final nodo = tester.getSemantics(nodoCierre());
      final etiqueta = nodo.label;
      final posT = etiqueta.indexOf('T');
      final posOrion = etiqueta.indexOf('Cinturón de Orión');
      final posD = etiqueta.lastIndexOf('D');
      expect(posT, lessThan(posOrion), reason: etiqueta);
      expect(posOrion, lessThan(posD), reason: etiqueta);

      final datos = nodo.getSemanticsData();
      expect(datos.flagsCollection.isLiveRegion, isTrue);
      expect(datos.hasAction(SemanticsAction.tap), isTrue);
      final widget = tester.widget<Semantics>(nodoCierre());
      expect(widget.properties.hintOverrides?.onTapHint, l.comunCerrar);

      await tester.pump(const Duration(milliseconds: 3000));
      await desmontar(tester);
      semantica.dispose();
    },
  );

  testWidgets('durante la ceremonia «debajo» no se oye; al acabar, sí', (
    tester,
  ) async {
    final semantica = tester.ensureSemantics();
    try {
      await montar(tester);
      unawaited(mostrarCierreDelDia(titulo: 'T', despedida: 'D'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 1000));
      expect(find.semantics.byLabel('debajo'), findsNothing);

      await dejarEntrarEstrellas(tester);
      await tester.pump(const Duration(milliseconds: 3000));
      tester.semantics.tap(nodoCierreSemantico());
      // Como en el test 3: el ticker del velo de salida toma su hora en el
      // primer tic, y la petición a null necesita otro frame.
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));
      await tester.pump();
      expect(find.semantics.byLabel('debajo'), findsOneWidget);
    } finally {
      await desmontar(tester);
      semantica.dispose();
    }
  });

  testWidgets('un toque semántico antes de que entren las estrellas y los '
      'textos no cierra; después sí', (tester) async {
    final semantica = tester.ensureSemantics();
    await montar(tester);
    var cerrado = false;
    unawaited(
      mostrarCierreDelDia(
        titulo: 'T',
        despedida: 'D',
      ).then((_) => cerrado = true),
    );
    await tester.pump();
    await dejarEntrarEstrellas(tester);
    await tester.pump(const Duration(milliseconds: 500));

    tester.semantics.tap(nodoCierreSemantico());
    await tester.pump(const Duration(milliseconds: 600));
    expect(cerrado, isFalse);

    await tester.pump(const Duration(milliseconds: 2400));
    tester.semantics.tap(nodoCierreSemantico());
    // El ticker toma su hora de inicio en el primer tic: sin este pump, el
    // velo de salida se mediría desde el final del siguiente.
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pump();
    expect(cerrado, isTrue);

    await desmontar(tester);
    semantica.dispose();
  });

  testWidgets(
    'vibra una vez, al pasar el 48 % de los 2900 ms, y sigue habiendo una al acabar',
    (tester) async {
      final vibraciones = capturarVibraciones(tester);
      await montar(tester);
      unawaited(mostrarCierreDelDia(titulo: 'T', despedida: 'D'));
      await tester.pump();

      await dejarEntrarEstrellas(tester);
      await tester.pump(const Duration(milliseconds: 1300));
      expect(vibraciones, isEmpty);

      await tester.pump(const Duration(milliseconds: 150));
      expect(vibraciones.length, 1);
      expect(vibraciones.single.arguments, 'HapticFeedbackType.heavyImpact');

      await tester.pump(const Duration(milliseconds: 1500));
      tester.semantics.tap(nodoCierreSemantico());
      await tester.pump(const Duration(milliseconds: 600));
      expect(vibraciones.length, 1);

      await desmontar(tester);
    },
  );

  testWidgets('con «Quitar animaciones», vibra una vez nada más empezar', (
    tester,
  ) async {
    final vibraciones = capturarVibraciones(tester);
    await montar(tester, sinMovimiento: true);
    unawaited(mostrarCierreDelDia(titulo: 'T', despedida: 'D'));
    await tester.pump();
    expect(vibraciones.length, 1);

    await tester.pump(const Duration(milliseconds: 3000));
    expect(vibraciones.length, 1);

    await desmontar(tester);
  });

  testWidgets(
    'la barra queda fuera del árbol semántico durante la ceremonia, y no sin ella',
    (tester) async {
      final semantica = tester.ensureSemantics();
      alFinal(tester);
      aplicarIdentidadEquipada('TEMA_PROFUNDIDAD');
      publicarProgresoDia(hechos: 3, total: 3, fecha: DateTime(2026, 10, 18));
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates:
              NordayCoreLocalizations.localizationsDelegates,
          supportedLocales: NordayCoreLocalizations.supportedLocales,
          locale: const Locale('es'),
          theme: AppTheme.deTema(temaEquipadoNotifier.value),
          home: Scaffold(
            body: Stack(
              fit: StackFit.expand,
              children: [
                // La capa es la que pide la ceremonia; el velo de la barra
                // va encima de 'barra', como en la app.
                const CapaCierreDelDia(),
                const OcultoAlLectorDuranteCierre(child: Text('barra')),
                const Positioned.fill(child: VeloBarraCierreDelDia()),
              ],
            ),
          ),
        ),
      );
      await tester.pump();
      expect(find.semantics.byLabel('barra'), findsOneWidget);

      unawaited(mostrarCierreDelDia(titulo: 'T', despedida: 'D'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 1000));
      expect(find.semantics.byLabel('barra'), findsNothing);

      await dejarEntrarEstrellas(tester);
      await tester.pump(const Duration(milliseconds: 3000));
      tester.semantics.tap(nodoCierreSemantico());
      await tester.pump(const Duration(milliseconds: 600));
      await tester.pump();
      semantica.dispose();
    },
  );

  /// El nodo de la ceremonia de Dulce: lleva el nombre del ramo de 3.
  Finder nodoRamo() => find.byWidgetPredicate(
    (w) =>
        w is Semantics && (w.properties.label ?? '').contains('Un ramillete'),
  );

  SemanticsFinder nodoRamoSemantico() =>
      find.semantics.byPredicate((n) => n.label.contains('Un ramillete'));

  testWidgets('en Dulce, la ceremonia pinta el ramo sobre un velo crema', (
    tester,
  ) async {
    await montar(tester, codigo: 'TEMA_DULCE');
    unawaited(mostrarCierreDelDia(titulo: 'T', despedida: 'D'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 1500));

    expect(find.byType(RamoDulce), findsWidgets);
    final crema = temaEquipadoNotifier.value.fondoNota.toARGB32() & 0xFFFFFF;
    final colores = tester
        .widgetList<ColoredBox>(find.byType(ColoredBox))
        .map((c) => c.color.toARGB32())
        .toList();
    expect(
      colores.any((c) => (c & 0xFFFFFF) == crema),
      isTrue,
      reason: '$colores',
    );
    // Un ColoredBox transparente del propio framework no cuenta: lo que no
    // debe haber es un negro opaco.
    expect(
      colores.any((c) => c >>> 24 > 0 && (c & 0xFFFFFF) == 0),
      isFalse,
      reason: '$colores',
    );

    await desmontar(tester);
  });

  testWidgets(
    'en Dulce, el nodo lleva el nombre del ramo y no cierra antes de tiempo',
    (tester) async {
      final semantica = tester.ensureSemantics();
      await montar(tester, codigo: 'TEMA_DULCE');
      var cerrado = false;
      unawaited(
        mostrarCierreDelDia(
          titulo: 'T',
          despedida: 'D',
        ).then((_) => cerrado = true),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 1000));
      expect(
        tester.widget<Semantics>(nodoRamo()).properties.label,
        contains('Un ramillete'),
      );

      // El ramo tarda duracionRamoCierre (1900 ms: velo, coloreado y atado) y los
      // textos (2900 ms) empiezan cuando está hecho: a los 3000 ms aún no se
      // puede cerrar.
      await tester.pump(const Duration(milliseconds: 2000));
      tester.semantics.tap(nodoRamoSemantico());
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));
      expect(cerrado, isFalse, reason: 'a los 3000 ms');

      // Después de los 4800 ms, con el ramo y los textos ya dentro, sí.
      await tester.pump(const Duration(milliseconds: 3000));
      tester.semantics.tap(nodoRamoSemantico());
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));
      await tester.pump();
      expect(cerrado, isTrue, reason: 'a los 6600 ms');

      await desmontar(tester);
      semantica.dispose();
    },
  );

  testWidgets('en Neotokyo+, con «Quitar animaciones», todo de golpe', (
    tester,
  ) async {
    await montar(tester, codigo: 'TEMA_NEOTOKYO_PLUS', sinMovimiento: true);
    var cerrado = false;
    unawaited(
      mostrarCierreDelDia(
        titulo: 'T',
        despedida: 'D',
      ).then((_) => cerrado = true),
    );
    await tester.pump();
    // Sin animaciones los textos ya están: un toque cierra en el acto.
    await tester.tapAt(const Offset(200, 300));
    await tester.pump();
    await tester.pump();
    expect(cerrado, isTrue);

    await desmontar(tester);
  });

  testWidgets(
    'en Neotokyo+ hay ceremonia: el nombre del letrero, y los textos esperan '
    'a que se encienda',
    (tester) async {
      final semantica = tester.ensureSemantics();
      await montar(tester, codigo: 'TEMA_NEOTOKYO_PLUS');
      var cerrado = false;
      unawaited(
        mostrarCierreDelDia(
          titulo: 'T',
          despedida: 'D',
        ).then((_) => cerrado = true),
      );
      await tester.pump();
      expect(cerrado, isFalse, reason: 'ya no termina en el acto');
      expect(diaCerradoNotifier.value, isTrue);

      final nodo = find.byWidgetPredicate(
        (w) => w is Semantics && (w.properties.label ?? '').contains('El gato'),
      );
      expect(nodo, findsOneWidget);

      // El letrero de 3 tarda duracionEncendidoLetrero(3) en encenderse, y
      // los textos (2900 ms) empiezan después: a los 3000 ms no se cierra.
      await tester.pump(const Duration(milliseconds: 3000));
      tester.semantics.tap(
        find.semantics.byPredicate((n) => n.label.contains('El gato')),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));
      expect(cerrado, isFalse, reason: 'a los 3000 ms');

      await tester.pump(
        duracionEncendidoLetrero(3) + const Duration(milliseconds: 3000),
      );
      tester.semantics.tap(
        find.semantics.byPredicate((n) => n.label.contains('El gato')),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));
      await tester.pump();
      expect(cerrado, isTrue);

      await desmontar(tester);
      semantica.dispose();
    },
  );

  group('D-41: la figura en grande', () {
    List<RamoDulce> ramos(WidgetTester tester) =>
        tester.widgetList<RamoDulce>(find.byType(RamoDulce)).toList();

    testWidgets(
      'en Dulce, empieza con todas las flores a grafito, se colorea y acaba '
      'atado',
      (tester) async {
        await montar(tester, codigo: 'TEMA_DULCE');
        unawaited(mostrarCierreDelDia(titulo: 'T', despedida: 'D'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 100));
        var r = ramos(tester);
        expect(r, hasLength(1), reason: 'al empezar, solo el boceto');
        expect(
          (r.single.boceto, r.single.atado, r.single.flores),
          (true, false, null),
          reason: 'todas las flores (null), a grafito y sin atar',
        );

        // A media coloración: el boceto debajo y el de color entrando.
        await tester.pump(const Duration(milliseconds: 850));
        r = ramos(tester);
        expect([for (final x in r) x.boceto], [true, false]);

        await tester.pump(duracionRamoCierre);
        r = ramos(tester);
        expect(r, hasLength(1));
        expect((r.single.boceto, r.single.atado), (false, true));
      },
    );

    testWidgets('en Dulce, la ceremonia ya no depende de cuántos hábitos hay', (
      tester,
    ) async {
      await montar(tester, codigo: 'TEMA_DULCE');
      publicarProgresoDia(hechos: 8, total: 8, fecha: DateTime(2026, 10, 18));
      unawaited(mostrarCierreDelDia(titulo: 'T', despedida: 'D'));
      await tester.pump();
      await tester.pump(duracionRamoCierre);
      final r = ramos(tester);
      expect((r.single.boceto, r.single.atado), (false, true));
    });

    testWidgets(
      'en Neotokyo+, la ceremonia pinta el letrero entero y lo enciende tubo '
      'a tubo',
      (tester) async {
        await montar(tester, codigo: 'TEMA_NEOTOKYO_PLUS');
        unawaited(mostrarCierreDelDia(titulo: 'T', despedida: 'D'));
        await tester.pump();
        PintorLetreroCeremonia pintor() => tester
            .widgetList<CustomPaint>(find.byType(CustomPaint))
            .map((c) => c.painter)
            .whereType<PintorLetreroCeremonia>()
            .single;
        expect(pintor().total, 3);
        expect([for (var i = 0; i < 3; i++) pintor().luz(i)], everyElement(0));

        await tester.pump(duracionEncendidoLetrero(3));
        expect([for (var i = 0; i < 3; i++) pintor().luz(i)], everyElement(1));
      },
    );

    testWidgets(
      'en Neotokyo+, el letrero entra con el velo sumando luz siempre: sin '
      'Opacity encima, que lo pintaría con mezcla normal hasta el final del '
      'velo y daría un salto (revisión del 20-nov)',
      (tester) async {
        await montar(tester, codigo: 'TEMA_NEOTOKYO_PLUS');
        unawaited(mostrarCierreDelDia(titulo: 'T', despedida: 'D'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 200));
        final pintado = find.byWidgetPredicate(
          (w) => w is CustomPaint && w.painter is PintorLetreroCeremonia,
        );
        expect(
          find.ancestor(of: pintado, matching: find.byType(Opacity)),
          findsNothing,
        );
        final p =
            tester.widget<CustomPaint>(pintado).painter!
                as PintorLetreroCeremonia;
        expect(p.alfa, inExclusiveRange(0, 1), reason: 'a media entrada');
      },
    );

    testWidgets('en Profundidad, las estrellas entran una detrás de otra, y '
        'con todas puestas brillan más (D-166)', (tester) async {
      await montar(tester);
      PintorConstelacion figura() => tester
          .widgetList<CustomPaint>(find.byType(CustomPaint))
          .map((c) => c.painter)
          .whereType<PintorConstelacion>()
          .single;

      unawaited(mostrarCierreDelDia(titulo: 'T', despedida: 'D'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 700));
      expect(figura().progreso.completas, 3);
      expect(figura().vuelos[0], inExclusiveRange(0, 1));
      expect(figura().vuelos[1], inExclusiveRange(0, figura().vuelos[0]!));
      expect(figura().vuelos[2], inExclusiveRange(0, figura().vuelos[1]!));
      expect(figura().realce, 0, reason: 'aún no están todas');

      await tester.pump(const Duration(milliseconds: 1100));
      final titulo = find.ancestor(
        of: find.text('T'),
        matching: find.byType(Opacity),
      );
      expect(
        tester.widget<Opacity>(titulo.first).opacity,
        0,
        reason: 'los textos esperan a las estrellas',
      );

      await tester.pump(duracionConstelacionCierre(3));
      expect(figura().vuelos.values, everyElement(1.0));
      expect(figura().realce, 1);
      expect(figura().alfa, 1);
    });

    testWidgets('en Profundidad no pinta ni ramo ni letrero', (tester) async {
      await montar(tester);
      unawaited(mostrarCierreDelDia(titulo: 'T', despedida: 'D'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 1000));
      expect(find.byType(RamoDulce), findsNothing);
      expect(
        tester
            .widgetList<CustomPaint>(find.byType(CustomPaint))
            .map((c) => c.painter)
            .whereType<PintorLetreroCeremonia>(),
        isEmpty,
      );
    });
  });
}
