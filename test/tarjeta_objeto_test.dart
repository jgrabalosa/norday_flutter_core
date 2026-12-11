import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:norday_flutter_core/l10n/norday_core_localizations.dart';
import 'package:norday_flutter_core/models/estado_objeto.dart';
import 'package:norday_flutter_core/theme/app_theme.dart';
import 'package:norday_flutter_core/theme/identidades_paleta.dart';
import 'package:norday_flutter_core/widgets/objeto/tarjeta_objeto.dart';
import 'package:norday_flutter_core/widgets/superficie_identidad.dart';

/// T-129: la tarjeta común de un objeto, tamaño compacto.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  GoogleFonts.config.allowRuntimeFetching = false;

  final identidadInicial = identidadEquipadaNotifier.value;
  tearDown(() => aplicarIdentidadEquipada(identidadInicial.codigo));

  const codigos = ['TEMA_PROFUNDIDAD', 'TEMA_NEOTOKYO_PLUS', 'TEMA_DULCE'];

  Future<void> montar(
    WidgetTester tester,
    EstadoObjeto estado, {
    String? detalle,
    bool nueva = false,
    bool ocupada = false,
    VoidCallback? alTocar,
  }) async {
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('es'),
        localizationsDelegates: NordayCoreLocalizations.localizationsDelegates,
        supportedLocales: NordayCoreLocalizations.supportedLocales,
        theme: AppTheme.deTema(temaEquipadoNotifier.value),
        home: MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: Scaffold(
            body: Center(
              child: SizedBox(
                width: 110,
                height: 112,
                child: TarjetaObjeto.compacta(
                  clave: 'X',
                  nombre: 'Gorro',
                  dibujo: const SizedBox(width: 24, height: 24),
                  estado: estado,
                  detalle: detalle,
                  nueva: nueva,
                  ocupada: ocupada,
                  alTocar: alTocar,
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
  }

  final discontinuo = find.byKey(const ValueKey('filo_discontinuo_X'));
  final superficie = find.byKey(const ValueKey('tarjeta_X'));

  SuperficieIdentidad lectura(WidgetTester tester) =>
      tester.widget<SuperficieIdentidad>(superficie);

  testWidgets('el texto y el color del estado salen de EstadoObjeto', (
    tester,
  ) async {
    await montar(
      tester,
      const EstadoObjeto(TipoEstadoObjeto.aLaVenta, precio: 5),
    );
    final contexto = tester.element(superficie);
    final l = NordayCoreLocalizations.of(contexto)!;
    const estado = EstadoObjeto(TipoEstadoObjeto.aLaVenta, precio: 5);
    final texto = estado.texto(l, 'es');
    final widget = tester.widget<Text>(find.text(texto));
    expect(widget.style?.color, estado.color(tokens(contexto)));
  });

  testWidgets('equipado: filo continuo de primaryTrazo y sin discontinuo', (
    tester,
  ) async {
    await montar(tester, const EstadoObjeto(TipoEstadoObjeto.equipado));
    final t = tokens(tester.element(superficie));
    expect(lectura(tester).filo, BorderSide(color: t.primaryTrazo, width: 2));
    expect(discontinuo, findsNothing);
  });

  double contraste(Color a, Color b) {
    final la = a.computeLuminance();
    final lb = b.computeLuminance();
    final claro = la > lb ? la : lb;
    final oscuro = la > lb ? lb : la;
    return (claro + 0.05) / (oscuro + 0.05);
  }

  for (final codigo in codigos) {
    testWidgets('filo, discontinuo y punto en primaryTrazo, 3:1 ($codigo)', (
      tester,
    ) async {
      aplicarIdentidadEquipada(codigo);
      await montar(
        tester,
        const EstadoObjeto(TipoEstadoObjeto.equipado),
        nueva: true,
      );
      final t = tokens(tester.element(superficie));
      final filo = lectura(tester).filo!.color;
      expect(filo, t.primaryTrazo);
      expect(contraste(filo, t.surface), greaterThanOrEqualTo(3));
      final punto = tester.widget<Container>(
        find.byKey(const ValueKey('punto_X')),
      );
      final colorPunto = (punto.decoration! as BoxDecoration).color!;
      expect(colorPunto, t.primaryTrazo);
      expect(contraste(colorPunto, t.surface), greaterThanOrEqualTo(3));

      await montar(tester, const EstadoObjeto(TipoEstadoObjeto.probando));
      final pintor =
          tester.widget<CustomPaint>(discontinuo).painter!
              as PintorFiloDiscontinuo;
      expect(pintor.color, t.primaryTrazo);
    });
  }

  for (final codigo in codigos) {
    testWidgets('probando ($codigo): sin filo continuo y con el discontinuo', (
      tester,
    ) async {
      aplicarIdentidadEquipada(codigo);
      await montar(tester, const EstadoObjeto(TipoEstadoObjeto.probando));
      expect(lectura(tester).filo, isNull);
      expect(discontinuo, findsOneWidget);
      final pintor =
          tester.widget<CustomPaint>(discontinuo).painter!
              as PintorFiloDiscontinuo;
      final t = tokens(tester.element(superficie));
      expect(pintor.color, t.primaryTrazo);
      // Pinta de verdad: el contorno se recorre sin lanzar.
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('tuyo: ni filo ni discontinuo', (tester) async {
    await montar(tester, const EstadoObjeto(TipoEstadoObjeto.tuyo));
    expect(lectura(tester).filo, isNull);
    expect(discontinuo, findsNothing);
  });

  testWidgets('la etiqueta de TalkBack: nombre, estado, detalle, Nuevo', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await montar(
      tester,
      const EstadoObjeto(TipoEstadoObjeto.equipado),
      detalle: 'Hasta el 3 dic',
      nueva: true,
      alTocar: () {},
    );
    final l = NordayCoreLocalizations.of(tester.element(superficie))!;
    expect(
      find.bySemanticsLabel(
        'Gorro, ${l.objetoEquipado}, Hasta el 3 dic, ${l.hojaNuevo}',
      ),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey('punto_X')), findsOneWidget);
    handle.dispose();
  });

  testWidgets('ocupada no deja tocar y muestra el progreso', (tester) async {
    var toques = 0;
    await montar(
      tester,
      const EstadoObjeto(TipoEstadoObjeto.tuyo),
      ocupada: true,
      alTocar: () => toques++,
    );
    await tester.tap(superficie, warnIfMissed: false);
    expect(toques, 0);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });

  testWidgets('sin ocupar, toca', (tester) async {
    var toques = 0;
    await montar(
      tester,
      const EstadoObjeto(TipoEstadoObjeto.tuyo),
      alTocar: () => toques++,
    );
    await tester.tap(superficie);
    expect(toques, 1);
  });
}
