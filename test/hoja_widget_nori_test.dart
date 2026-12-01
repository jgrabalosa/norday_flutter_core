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

  setUp(() {
    WidgetNori.reiniciarParaTest();
    eventos = [];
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
    AnalyticsCore.enviarEvento = (nombre, params) async =>
        eventos.add('$nombre ${params['origen']}');
    progresoDiaNotifier.value = ProgresoDia.vacio;
  });

  tearDown(() {
    WidgetNori.reiniciarParaTest();
    progresoDiaNotifier.value = ProgresoDia.vacio;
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
  });

  group('HojaWidgetNori', () {
    ResultadoHojaWidget? resultado;

    Future<void> abrir(WidgetTester tester, {bool conAhoraNo = false}) async {
      resultado = null;
      await tester.pumpWidget(
        MaterialApp(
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
      await t.tap(find.text('Añadir a Nori'));
      await t.pump();
      await t.pump(const Duration(seconds: 1));
      expect(ancladas, ['NoriWidgetProvider']);
      expect(resultado, ResultadoHojaWidget.anadir);
      expect(eventos, contains('widget_anadir_pulsado menu'));
      expect(find.text('Añadir a Nori'), findsNothing);
    });

    testWidgets('con anclar imposible: tres pasos y sin Añadir', (t) async {
      sistemaPermite = false;
      WidgetNori.iniciar(nombreAndroid: 'NoriWidgetProvider');
      await abrir(t);
      expect(find.text('Añadir a Nori'), findsNothing);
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
      await t.tap(find.text('Añadir a Nori'));
      await t.pump();
      await t.pump(const Duration(seconds: 1));
      expect(resultado, isNull);
      expect(find.text('Arrastra a Nori donde quieras'), findsOneWidget);
      expect(find.text('Añadir a Nori'), findsNothing);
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
