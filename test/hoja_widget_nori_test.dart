import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:norday_flutter_core/norday_flutter_core.dart';

/// La hoja que ofrece el widget de Nori y las tres funciones de `WidgetNori`
/// que la sostienen. Los seams sustituyen a `home_widget`.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late List<String> eventos;
  late List<String> ancladas;
  late bool sistemaPermite;
  late bool anclarOk;
  late List<String> clases;
  late List<Map<String, Object?>> parametros;
  final identidadInicial = identidadEquipadaNotifier.value;
  const mapa = {
    TamanoWidgetNori.pequeno: 'com.x.Pequeno',
    TamanoWidgetNori.mediano: 'com.x.Mediano',
    TamanoWidgetNori.grande: 'com.x.Grande',
  };

  setUp(() {
    WidgetNori.reiniciarParaTest();
    eventos = [];
    parametros = [];
    ancladas = [];
    sistemaPermite = true;
    anclarOk = true;
    clases = [];
    WidgetNori.guardarClave = (_, _) async {};
    WidgetNori.repintar = (_) async {};
    WidgetNori.esAndroid = () => true;
    WidgetNori.sistemaPermiteAnclar = () async => sistemaPermite;
    WidgetNori.pedirAnclar = (n) async {
      ancladas.add(n);
      if (!anclarOk) throw StateError('no');
    };
    WidgetNori.clasesInstaladas = () async => clases;
    AnalyticsCore.enviarEvento = (nombre, params) async {
      eventos.add('$nombre ${params['origen']}');
      parametros.add({'evento': nombre, ...params});
    };
    progresoDiaNotifier.value = ProgresoDia.vacio;
    TextosApp.reiniciar();
  });

  tearDown(() {
    WidgetNori.reiniciarParaTest();
    progresoDiaNotifier.value = ProgresoDia.vacio;
    TextosApp.reiniciar();
    aplicarIdentidadEquipada(identidadInicial.codigo);
  });

  group('WidgetNori: anclar', () {
    test('sin iniciar: puedeAnclar, anclar y tieneWidget son false', () async {
      expect(await WidgetNori.puedeAnclar(), isFalse);
      expect(await WidgetNori.anclar(), isFalse);
      expect(await WidgetNori.tieneWidget(), isFalse);
      expect(ancladas, isEmpty);
    });

    test('fuera de Android no se puede anclar', () async {
      WidgetNori.iniciar(nombreAndroid: 'NoriWidgetProvider');
      WidgetNori.esAndroid = () => false;
      expect(await WidgetNori.puedeAnclar(), isFalse);
      expect(await WidgetNori.tieneWidget(), isFalse);
    });

    test('puedeAnclar sigue a lo que diga el sistema, sin lanzar', () async {
      WidgetNori.iniciar(nombreAndroid: 'NoriWidgetProvider');
      expect(await WidgetNori.puedeAnclar(), isTrue);
      sistemaPermite = false;
      expect(await WidgetNori.puedeAnclar(), isFalse);
      WidgetNori.sistemaPermiteAnclar = () async => throw StateError('x');
      expect(await WidgetNori.puedeAnclar(), isFalse);
    });

    test('anclar pide el nombre iniciado y no lanza si falla', () async {
      WidgetNori.iniciar(nombreAndroid: 'NoriWidgetProvider');
      expect(await WidgetNori.anclar(), isTrue);
      expect(ancladas, ['NoriWidgetProvider']);
      anclarOk = false;
      expect(await WidgetNori.anclar(), isFalse);
    });

    test('tieneWidget compara con el nombre corto o el completo', () async {
      clases = ['com.norday.habits.NoriWidgetProvider'];
      WidgetNori.iniciar(nombreAndroid: 'NoriWidgetProvider');
      expect(await WidgetNori.tieneWidget(), isTrue);
      WidgetNori.iniciar(nombreAndroid: 'com.norday.habits.NoriWidgetProvider');
      expect(await WidgetNori.tieneWidget(), isTrue);
      WidgetNori.iniciar(nombreAndroid: 'com.otra.NoriWidgetProvider');
      expect(await WidgetNori.tieneWidget(), isFalse);
      clases = [];
      WidgetNori.iniciar(nombreAndroid: 'NoriWidgetProvider');
      expect(await WidgetNori.tieneWidget(), isFalse);
    });

    test('tieneWidget es true con solo el 4×2 puesto', () async {
      clases = ['com.x.Grande'];
      WidgetNori.iniciar(receptoresPorTamano: mapa);
      expect(await WidgetNori.tieneWidget(), isTrue);
      clases = ['com.x.Otro'];
      expect(await WidgetNori.tieneWidget(), isFalse);
    });

    test('tamanosPuestos da los tamaños puestos; vacío sin mapa', () async {
      clases = ['com.x.Grande', 'com.x.Pequeno'];
      WidgetNori.iniciar(receptoresPorTamano: mapa);
      expect(await WidgetNori.tamanosPuestos(), {
        TamanoWidgetNori.pequeno,
        TamanoWidgetNori.grande,
      });
      WidgetNori.iniciar(nombreAndroid: 'com.x.Grande');
      expect(await WidgetNori.tamanosPuestos(), isEmpty);
      expect(WidgetNori.tamanosDisponibles, isEmpty);
    });

    test('con mapa: tamanosDisponibles y anclar por tamaño', () async {
      WidgetNori.iniciar(receptoresPorTamano: mapa);
      expect(WidgetNori.tamanosDisponibles, TamanoWidgetNori.values);
      expect(await WidgetNori.anclar(tamano: TamanoWidgetNori.pequeno), isTrue);
      expect(await WidgetNori.anclar(), isTrue);
      // Sin tamaño, el primero: mediano, pequeño, grande.
      expect(ancladas, ['com.x.Pequeno', 'com.x.Mediano']);
    });

    test(
      'con mapa y nombresAndroid, el orden es el de nombresAndroid',
      () async {
        WidgetNori.iniciar(
          nombresAndroid: ['com.x.Grande', 'com.x.Mediano', 'com.x.Pequeno'],
          receptoresPorTamano: mapa,
        );
        expect(await WidgetNori.anclar(), isTrue);
        expect(ancladas, ['com.x.Grande']);
      },
    );
  });

  group('HojaWidgetNori', () {
    ResultadoHojaWidget? resultado;

    Future<void> abrir(
      WidgetTester tester, {
      bool conAhoraNo = false,
      double ancho = 390,
      double letra = 1.0,
    }) async {
      resultado = null;
      tester.view.physicalSize = Size(ancho, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(
              disableAnimations: true,
              textScaler: TextScaler.linear(letra),
            ),
            child: child!,
          ),
          localizationsDelegates: const [
            NordayCoreLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: const [Locale('es')],
          locale: const Locale('es'),
          home: Builder(
            builder: (context) => TextButton(
              onPressed: () async {
                resultado = await HojaWidgetNori.mostrar(
                  context,
                  origen: 'menu',
                  conAhoraNo: conAhoraNo,
                );
              },
              child: const Text('abrir'),
            ),
          ),
        ),
      );
      await tester.tap(find.text('abrir'));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
    }

    testWidgets('al abrirse manda widget_ofrecido con su origen', (t) async {
      WidgetNori.iniciar(nombreAndroid: 'NoriWidgetProvider');
      await abrir(t);
      expect(eventos, ['widget_ofrecido menu']);
      expect(find.text('Nori en tu pantalla de inicio'), findsOneWidget);
    });

    testWidgets('con anclar posible: Añadir a Nori llama a anclar', (t) async {
      WidgetNori.iniciar(nombreAndroid: 'NoriWidgetProvider');
      publicarProgresoDia(hechos: 3, total: 5, fecha: DateTime(2026, 11, 21));
      await abrir(t);
      expect(find.text('3 de 5'), findsOneWidget);
      expect(
        find.text('Mantén pulsado un hueco de tu pantalla de inicio'),
        findsNothing,
      );
      await t.tap(find.text('Añadir a la pantalla de inicio'));
      await t.pump();
      await t.pump(const Duration(seconds: 1));
      expect(ancladas, ['NoriWidgetProvider']);
      expect(resultado, ResultadoHojaWidget.anadir);
      expect(eventos, contains('widget_anadir_pulsado menu'));
      expect(find.text('Añadir a la pantalla de inicio'), findsNothing);
    });

    testWidgets('con anclar imposible: tres pasos y sin Añadir', (t) async {
      sistemaPermite = false;
      WidgetNori.iniciar(nombreAndroid: 'NoriWidgetProvider');
      await abrir(t);
      expect(find.text('Añadir a la pantalla de inicio'), findsNothing);
      expect(
        find.text('Mantén pulsado un hueco de tu pantalla de inicio'),
        findsOneWidget,
      );
      expect(find.text('Toca «Widgets» y busca Norday'), findsOneWidget);
      expect(find.text('Arrastra a Nori donde quieras'), findsOneWidget);
      await t.tap(find.text('Entendido'));
      await t.pump();
      await t.pump(const Duration(seconds: 1));
      expect(resultado, ResultadoHojaWidget.cerrada);
    });

    testWidgets('si anclar devuelve false, sigue abierta con los pasos', (
      t,
    ) async {
      anclarOk = false;
      WidgetNori.iniciar(nombreAndroid: 'NoriWidgetProvider');
      await abrir(t);
      await t.tap(find.text('Añadir a la pantalla de inicio'));
      await t.pump();
      await t.pump(const Duration(seconds: 1));
      expect(resultado, isNull);
      expect(find.text('Arrastra a Nori donde quieras'), findsOneWidget);
      expect(find.text('Añadir a la pantalla de inicio'), findsNothing);
    });

    group('con los tres tamaños', () {
      Finder opcion(TamanoWidgetNori t) =>
          find.byKey(ValueKey('opcion_widget_${t.name}'));

      testWidgets('salen las tres opciones y el Grande va elegido', (t) async {
        WidgetNori.iniciar(receptoresPorTamano: mapa);
        await abrir(t);
        expect(
          find.text('Elige el tamaño. Puedes poner más de uno.'),
          findsOneWidget,
        );
        expect(find.text('Pequeño · 2×1'), findsOneWidget);
        expect(find.text('Mediano · 2×2'), findsOneWidget);
        expect(find.text('Grande · 4×2'), findsOneWidget);
        expect(find.text('Nori y cuántos llevas hoy.'), findsOneWidget);
        expect(find.text('Nori grande y el anillo del día.'), findsOneWidget);
        expect(
          find.text('Tu lista de hoy. Márcala sin abrir la app.'),
          findsOneWidget,
        );
        expect(find.text('Marca desde aquí'), findsOneWidget);
        expect(find.text('Añadir a la pantalla de inicio'), findsOneWidget);
      });

      testWidgets('la línea del Grande la puede poner la app', (t) async {
        TextosApp.registrar(widgetGrande: (_) => 'Tus hábitos de hoy.');
        WidgetNori.iniciar(receptoresPorTamano: mapa);
        await abrir(t);
        expect(find.text('Tus hábitos de hoy.'), findsOneWidget);
        expect(
          find.text('Tu lista de hoy. Márcala sin abrir la app.'),
          findsNothing,
        );
      });

      testWidgets('tocar el Pequeño lo elige y solo hay uno elegido', (
        t,
      ) async {
        final semantica = t.ensureSemantics();
        WidgetNori.iniciar(receptoresPorTamano: mapa);
        await abrir(t);
        Matcher esta(bool elegida, String label) => isSemantics(
          label: label,
          isButton: true,
          isInMutuallyExclusiveGroup: true,
          hasCheckedState: true,
          isChecked: elegida,
        );
        const lp = 'Pequeño · 2×1. Nori y cuántos llevas hoy.';
        const lm = 'Mediano · 2×2. Nori grande y el anillo del día.';
        const lg =
            'Grande · 4×2. Marca desde aquí. Tu lista de hoy. Márcala sin abrir la app.';
        expect(t.getSemantics(opcion(TamanoWidgetNori.grande)), esta(true, lg));
        expect(
          t.getSemantics(opcion(TamanoWidgetNori.pequeno)),
          esta(false, lp),
        );
        expect(
          t.getSemantics(opcion(TamanoWidgetNori.mediano)),
          esta(false, lm),
        );
        await t.tap(find.text('Pequeño · 2×1'));
        await t.pump();
        expect(
          t.getSemantics(opcion(TamanoWidgetNori.grande)),
          esta(false, lg),
        );
        expect(
          t.getSemantics(opcion(TamanoWidgetNori.pequeno)),
          esta(true, lp),
        );
        expect(
          t.getSemantics(opcion(TamanoWidgetNori.mediano)),
          esta(false, lm),
        );
        semantica.dispose();
      });

      testWidgets('el botón ancla el tamaño elegido y manda tamano', (t) async {
        WidgetNori.iniciar(receptoresPorTamano: mapa);
        await abrir(t);
        await t.tap(find.text('Pequeño · 2×1'));
        await t.pump();
        await t.tap(find.text('Añadir a la pantalla de inicio'));
        await t.pump();
        await t.pump(const Duration(seconds: 1));
        expect(ancladas, ['com.x.Pequeno']);
        expect(resultado, ResultadoHojaWidget.anadir);
        final e = parametros.firstWhere(
          (p) => p['evento'] == 'widget_anadir_pulsado',
        );
        expect(e['tamano'], 'pequeno');
        expect(e['origen'], 'menu');
      });

      testWidgets('sin tocar nada ancla el Grande', (t) async {
        WidgetNori.iniciar(receptoresPorTamano: mapa);
        await abrir(t);
        await t.tap(find.text('Añadir a la pantalla de inicio'));
        await t.pump();
        await t.pump(const Duration(seconds: 1));
        expect(ancladas, ['com.x.Grande']);
      });

      testWidgets(
        'sin el Grande: dos opciones y sin tocar nada ancla el Mediano',
        (t) async {
          WidgetNori.iniciar(
            receptoresPorTamano: {
              TamanoWidgetNori.pequeno: 'com.x.Pequeno',
              TamanoWidgetNori.mediano: 'com.x.Mediano',
            },
          );
          await abrir(t);
          expect(find.text('Pequeño · 2×1'), findsOneWidget);
          expect(find.text('Mediano · 2×2'), findsOneWidget);
          expect(find.text('Grande · 4×2'), findsNothing);
          expect(find.text('Marca desde aquí'), findsNothing);
          await t.tap(find.text('Añadir a la pantalla de inicio'));
          await t.pump();
          await t.pump(const Duration(seconds: 1));
          expect(ancladas, ['com.x.Mediano']);
        },
      );

      testWidgets('no se puede anclar: pasos, lista y el 3 nombra el tamaño', (
        t,
      ) async {
        sistemaPermite = false;
        WidgetNori.iniciar(receptoresPorTamano: mapa);
        await abrir(t);
        expect(find.text('Añadir a la pantalla de inicio'), findsNothing);
        expect(find.text('Grande · 4×2'), findsOneWidget);
        expect(find.text('Arrastra el de 4×2 donde quieras'), findsOneWidget);
        await t.tap(find.text('Pequeño · 2×1'));
        await t.pump();
        expect(find.text('Arrastra el de 2×1 donde quieras'), findsOneWidget);
      });

      testWidgets('el Grande enseña los tres primeros de la lista de hoy', (
        t,
      ) async {
        WidgetNori.iniciar(receptoresPorTamano: mapa);
        publicarProgresoDia(
          hechos: 1,
          total: 4,
          fecha: DateTime(2026, 12, 12),
          habitos: const [
            HabitoDelDia(nombre: 'Leer', hecho: false),
            HabitoDelDia(nombre: 'Correr', hecho: true),
            HabitoDelDia(nombre: 'Agua', hecho: false),
            HabitoDelDia(nombre: 'Cuarto', hecho: false),
          ],
        );
        await abrir(t);
        expect(find.text('Leer'), findsOneWidget);
        expect(find.text('Correr'), findsOneWidget);
        expect(find.text('Agua'), findsOneWidget);
        expect(find.text('Cuarto'), findsNothing);
        expect(find.text('1 de 4'), findsOneWidget);
      });

      for (final codigo in [
        'TEMA_PROFUNDIDAD',
        'TEMA_NEOTOKYO_PLUS',
        'TEMA_DULCE',
      ]) {
        for (final ancho in [320.0, 390.0]) {
          for (final letra in [1.0, 2.0]) {
            testWidgets('$codigo, $ancho dp, letra $letra: sin desbordes', (
              t,
            ) async {
              aplicarIdentidadEquipada(codigo);
              WidgetNori.iniciar(receptoresPorTamano: mapa);
              publicarProgresoDia(
                hechos: 1,
                total: 3,
                fecha: DateTime(2026, 12, 12),
                habitos: const [
                  HabitoDelDia(
                    nombre: 'Un hábito con nombre largo',
                    hecho: false,
                  ),
                  HabitoDelDia(nombre: 'Otro', hecho: true),
                ],
              );
              await abrir(t, ancho: ancho, letra: letra, conAhoraNo: true);
              await t.pumpAndSettle();
              expect(t.takeException(), isNull);
              expect(find.text('Grande · 4×2'), findsOneWidget);
            });
          }
        }
      }
    });

    testWidgets('sin el mapa: un solo dibujo y el botón ancla el primero', (
      t,
    ) async {
      WidgetNori.iniciar(nombreAndroid: 'NoriWidgetProvider');
      await abrir(t);
      expect(find.byKey(const ValueKey('opcion_widget_grande')), findsNothing);
      expect(find.text('Pequeño · 2×1'), findsNothing);
      expect(
        find.text(
          'Lleva a Nori a tu pantalla de inicio. Verás cómo está y cómo va tu día sin abrir la app.',
        ),
        findsOneWidget,
      );
      await t.tap(find.text('Añadir a la pantalla de inicio'));
      await t.pump();
      await t.pump(const Duration(seconds: 1));
      expect(ancladas, ['NoriWidgetProvider']);
      final e = parametros.firstWhere(
        (p) => p['evento'] == 'widget_anadir_pulsado',
      );
      expect(e.containsKey('tamano'), isFalse);
    });

    testWidgets('con conAhoraNo sale Ahora no y devuelve ahoraNo', (t) async {
      WidgetNori.iniciar(nombreAndroid: 'NoriWidgetProvider');
      await abrir(t, conAhoraNo: true);
      await t.tap(find.text('Ahora no'));
      await t.pump();
      await t.pump(const Duration(seconds: 1));
      expect(resultado, ResultadoHojaWidget.ahoraNo);
      expect(eventos, contains('widget_ahora_no menu'));
    });

    testWidgets('sin conAhoraNo no sale Ahora no', (t) async {
      WidgetNori.iniciar(nombreAndroid: 'NoriWidgetProvider');
      await abrir(t);
      expect(find.text('Ahora no'), findsNothing);
    });

    testWidgets('tocar fuera devuelve cerrada', (t) async {
      WidgetNori.iniciar(nombreAndroid: 'NoriWidgetProvider');
      await abrir(t);
      await t.tapAt(const Offset(10, 10));
      await t.pump();
      await t.pump(const Duration(seconds: 1));
      expect(resultado, ResultadoHojaWidget.cerrada);
    });
  });
}
