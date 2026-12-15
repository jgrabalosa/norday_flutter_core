import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:norday_flutter_core/l10n/norday_core_localizations.dart';
import 'package:norday_flutter_core/theme/app_theme.dart';
import 'package:norday_flutter_core/theme/identidades_paleta.dart';
import 'package:norday_flutter_core/widgets/anillo_identidad.dart';
import 'package:norday_flutter_core/widgets/aro_cuenta_atras.dart';
import 'package:norday_flutter_core/widgets/lapiz.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  GoogleFonts.config.allowRuntimeFetching = false;

  final identidadInicial = identidadEquipadaNotifier.value;
  tearDown(() {
    aplicarIdentidadEquipada(identidadInicial.codigo);
    usarCacheLapiz = true;
  });

  Widget montar(Widget child, {Locale locale = const Locale('es')}) =>
      MaterialApp(
        theme: AppTheme.deTema(temaEquipadoNotifier.value),
        locale: locale,
        localizationsDelegates: NordayCoreLocalizations.localizationsDelegates,
        supportedLocales: NordayCoreLocalizations.supportedLocales,
        home: Scaffold(body: Center(child: child)),
      );

  group('cifra', () {
    test('mm:ss con los segundos hacia arriba', () {
      expect(AroCuentaAtras.cifra(const Duration(minutes: 25)), '25:00');
      expect(
        AroCuentaAtras.cifra(const Duration(minutes: 24, milliseconds: 59001)),
        '25:00',
      );
      expect(
        AroCuentaAtras.cifra(const Duration(minutes: 24, seconds: 59)),
        '24:59',
      );
      expect(AroCuentaAtras.cifra(const Duration(milliseconds: 1)), '00:01');
      expect(AroCuentaAtras.cifra(Duration.zero), '00:00');
      expect(AroCuentaAtras.cifra(const Duration(seconds: -3)), '00:00');
    });

    test('más de una hora sigue en minutos', () {
      expect(AroCuentaAtras.cifra(const Duration(minutes: 120)), '120:00');
    });
  });

  test('los minutos que oye el lector, hacia arriba', () {
    expect(AroCuentaAtras.minutosParaLeer(const Duration(minutes: 25)), 25);
    expect(
      AroCuentaAtras.minutosParaLeer(const Duration(minutes: 24, seconds: 1)),
      25,
    );
    expect(AroCuentaAtras.minutosParaLeer(const Duration(seconds: 1)), 1);
    expect(AroCuentaAtras.minutosParaLeer(Duration.zero), 0);
  });

  test('la fracción se recorta a [0,1] y aguanta un total cero', () {
    const total = Duration(minutes: 20);
    expect(AroCuentaAtras.fraccion(total, total), 1);
    expect(AroCuentaAtras.fraccion(const Duration(minutes: 5), total), 0.25);
    expect(AroCuentaAtras.fraccion(const Duration(minutes: 30), total), 1);
    expect(AroCuentaAtras.fraccion(const Duration(seconds: -1), total), 0);
    expect(AroCuentaAtras.fraccion(total, Duration.zero), 0);
  });

  testWidgets('construye en las tres identidades con el aro de la identidad', (
    tester,
  ) async {
    usarCacheLapiz = false;
    for (final codigo in catalogoIdentidades.keys) {
      aplicarIdentidadEquipada(codigo);
      await tester.pumpWidget(
        montar(
          const AroCuentaAtras(
            restante: Duration(minutes: 10),
            total: Duration(minutes: 40),
            tamano: 200,
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        tester.getSize(find.byType(AroCuentaAtras)),
        const Size(200, 200),
        reason: codigo,
      );
      final aro = tester.widget<AnilloIdentidad>(find.byType(AnilloIdentidad));
      expect(aro.pct, 0.25, reason: codigo);
      expect(aro.tamano, 200, reason: codigo);
      expect(find.text('10:00'), findsOneWidget, reason: codigo);
      expect(tester.takeException(), isNull, reason: codigo);
    }
  });

  testWidgets('si el total cambia (se alarga), el aro se mueve con '
      'AppMovimiento.medio', (tester) async {
    Widget aro(Duration total) => montar(
      AroCuentaAtras(restante: const Duration(minutes: 7), total: total),
    );
    await tester.pumpWidget(aro(const Duration(minutes: 25)));
    await tester.pumpAndSettle();
    AnilloIdentidad anillo() =>
        tester.widget<AnilloIdentidad>(find.byType(AnilloIdentidad));
    expect(anillo().duracion, const Duration(milliseconds: 700));

    await tester.pumpWidget(aro(const Duration(minutes: 30)));
    expect(anillo().duracion, AppMovimiento.medio);
    expect(anillo().pct, closeTo(7 / 30, 1e-9));
    // Está en marcha, y a medio camino no ha llegado.
    await tester.pump(AppMovimiento.corto);
    expect(tester.hasRunningAnimations, isTrue);
    await tester.pumpAndSettle();
  });

  testWidgets('con reducir movimiento, el cambio de total salta sin '
      'animación', (tester) async {
    Widget aro(Duration total) => MediaQuery(
      data: const MediaQueryData(disableAnimations: true),
      child: montar(
        AroCuentaAtras(restante: const Duration(minutes: 7), total: total),
      ),
    );
    await tester.pumpWidget(aro(const Duration(minutes: 25)));
    await tester.pumpAndSettle();
    await tester.pumpWidget(aro(const Duration(minutes: 30)));
    await tester.pump();
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('el lector oye los minutos que faltan, no la cifra', (
    tester,
  ) async {
    final semantica = tester.ensureSemantics();
    await tester.pumpWidget(
      montar(
        const AroCuentaAtras(
          restante: Duration(minutes: 24, seconds: 30),
          total: Duration(minutes: 25),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.semantics.byLabel('Quedan 25 minutos'), findsOne);
    expect(find.semantics.byLabel('24:30'), findsNothing);

    await tester.pumpWidget(
      montar(
        const AroCuentaAtras(
          restante: Duration(seconds: 40),
          total: Duration(minutes: 25),
        ),
        locale: const Locale('en'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.semantics.byLabel('1 minute left'), findsOne);
    semantica.dispose();
  });

  testWidgets('con letra ×2 la cifra cabe dentro del aro (escala tope ×1,3)', (
    tester,
  ) async {
    Widget con(double escala) => MediaQuery(
      data: MediaQueryData(textScaler: TextScaler.linear(escala)),
      child: montar(
        const AroCuentaAtras(
          restante: Duration(minutes: 25),
          total: Duration(minutes: 25),
          tamano: 300,
        ),
      ),
    );
    await tester.pumpWidget(con(2));
    await tester.pumpAndSettle();
    final doble = tester.getSize(find.text('25:00')).width;
    await tester.pumpWidget(con(1.3));
    await tester.pumpAndSettle();
    final tope = tester.getSize(find.text('25:00')).width;
    expect(doble, closeTo(tope, 0.01));
    // Cabe en el diámetro interior (el trazo llega a 13 dp por lado).
    expect(doble, lessThanOrEqualTo(300 - 2 * 13));
  });

  testWidgets('estiloCifra se aplica a la cifra', (tester) async {
    await tester.pumpWidget(
      montar(
        const AroCuentaAtras(
          restante: Duration(minutes: 25),
          total: Duration(minutes: 25),
          estiloCifra: TextStyle(fontSize: 48, color: Color(0xFF123456)),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final texto = tester.widget<Text>(find.text('25:00'));
    expect(texto.style?.fontSize, 48);
    expect(texto.style?.color, const Color(0xFF123456));
  });

  testWidgets('pinta lo que se le ponga en el centro, encima de la cifra', (
    tester,
  ) async {
    await tester.pumpWidget(
      montar(
        const AroCuentaAtras(
          restante: Duration(minutes: 5),
          total: Duration(minutes: 25),
          centro: Icon(Icons.star, key: ValueKey('centro')),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final centro = tester.getCenter(find.byKey(const ValueKey('centro')));
    final cifra = tester.getCenter(find.text('05:00'));
    expect(centro.dy, lessThan(cifra.dy));
  });
}
