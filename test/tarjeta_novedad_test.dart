import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:norday_flutter_core/l10n/norday_core_localizations.dart';
import 'package:norday_flutter_core/theme/app_theme.dart';
import 'package:norday_flutter_core/theme/identidades_paleta.dart';
import 'package:norday_flutter_core/theme/mascota_refresh.dart';
import 'package:norday_flutter_core/theme/paleta_cuarto.dart';
import 'package:norday_flutter_core/widgets/nori_vestida.dart';
import 'package:norday_flutter_core/widgets/superficie_identidad.dart';
import 'package:norday_flutter_core/widgets/tarjeta_novedad.dart';

const _codigos = ['TEMA_PROFUNDIDAD', 'TEMA_NEOTOKYO_PLUS', 'TEMA_DULCE'];

Widget _app(Widget Function(BuildContext) hijo, {bool sinAnimar = true}) =>
    MaterialApp(
      // El tema de la identidad equipada: el botón coge su forma de aquí.
      theme: AppTheme.deTema(temaEquipadoNotifier.value),
      localizationsDelegates: NordayCoreLocalizations.localizationsDelegates,
      supportedLocales: NordayCoreLocalizations.supportedLocales,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(disableAnimations: sinAnimar),
        child: child!,
      ),
      home: Builder(builder: hijo),
    );

TarjetaNovedad _tarjeta({
  bool enCuarto = false,
  bool cargando = false,
  bool conAhoraNo = true,
  bool bloqueante = false,
  VoidCallback? alAhoraNo,
  Widget? dibujo,
  bool dibujoASangre = false,
  Widget? contenido,
}) {
  void alPulsar() {}
  return enCuarto
      ? TarjetaNovedad.enCuarto(
          titulo: 'Titulo',
          texto: 'Texto',
          textoBoton: 'Vale',
          alPulsar: alPulsar,
          cargando: cargando,
          conAhoraNo: conAhoraNo,
          bloqueante: bloqueante,
          alAhoraNo: alAhoraNo,
          dibujo: dibujo,
          dibujoASangre: dibujoASangre,
          contenido: contenido,
          claveSuperficie: const ValueKey('sup'),
        )
      : TarjetaNovedad(
          titulo: 'Titulo',
          texto: 'Texto',
          textoBoton: 'Vale',
          alPulsar: alPulsar,
          cargando: cargando,
          conAhoraNo: conAhoraNo,
          bloqueante: bloqueante,
          alAhoraNo: alAhoraNo,
          dibujo: dibujo,
          dibujoASangre: dibujoASangre,
          contenido: contenido,
          claveSuperficie: const ValueKey('sup'),
        );
}

/// Monta una pantalla con un botón que abre la tarjeta con `mostrar`.
Future<void> _abrir(
  WidgetTester tester,
  TarjetaNovedad tarjeta, {
  bool sinAnimar = true,
}) async {
  await tester.pumpWidget(
    _app(
      (context) => TextButton(
        onPressed: () =>
            TarjetaNovedad.mostrar<void>(context, constructor: (_) => tarjeta),
        child: const Text('abrir'),
      ),
      sinAnimar: sinAnimar,
    ),
  );
  await tester.tap(find.text('abrir'));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 20));
}

void main() {
  final identidadInicial = identidadEquipadaNotifier.value;
  tearDown(() {
    aplicarIdentidadEquipada(identidadInicial.codigo);
    faseMascotaNotifier.value = null;
  });

  for (final codigo in _codigos) {
    group('identidad $codigo', () {
      setUp(() => aplicarIdentidadEquipada(codigo));

      testWidgets('relleno lg, Nori de 120 con la fase y botón de la forma', (
        tester,
      ) async {
        faseMascotaNotifier.value = 'ADULTO';
        await _abrir(tester, _tarjeta());
        final sup = tester.widget<SuperficieIdentidad>(
          find.byType(SuperficieIdentidad),
        );
        expect(sup.relleno, const EdgeInsets.all(AppSpacing.lg));
        expect(sup.protagonista, isTrue);
        final nori = tester.widget<NoriVestida>(find.byType(NoriVestida));
        expect(nori.tamano, 120);
        expect(nori.fase, 'ADULTO');

        final boton = tester.widget<FilledButton>(
          find.byKey(const ValueKey('novedad_boton')),
        );
        expect(boton.style, isNull);
        final contexto = tester.element(find.byType(FilledButton));
        final forma = Theme.of(
          contexto,
        ).filledButtonTheme.style?.shape?.resolve({});
        expect(
          forma.runtimeType,
          formaBotonIdentidad(identidad(contexto)).runtimeType,
        );

        final ctx = tester.element(find.text('Titulo'));
        final tema = Theme.of(ctx).textTheme;
        expect(
          tester.widget<Text>(find.text('Titulo')).style?.fontSize,
          tema.headlineSmall?.fontSize,
        );
        expect(
          tester.widget<Text>(find.text('Texto')).style?.fontSize,
          tema.bodyMedium?.fontSize,
        );
      });

      testWidgets('sin fase, Nori cría', (tester) async {
        faseMascotaNotifier.value = null;
        await _abrir(tester, _tarjeta());
        expect(
          tester.widget<NoriVestida>(find.byType(NoriVestida)).fase,
          'CRIA',
        );
      });

      testWidgets('«Ahora no» sale y cierra; con alAhoraNo lo llama', (
        tester,
      ) async {
        await _abrir(tester, _tarjeta());
        await tester.tap(find.byKey(const ValueKey('novedad_ahora_no')));
        await tester.pump(const Duration(milliseconds: 20));
        expect(find.text('Titulo'), findsNothing);

        var llamado = false;
        await _abrirOtra(tester, _tarjeta(alAhoraNo: () => llamado = true));
        await tester.tap(find.byKey(const ValueKey('novedad_ahora_no')));
        await tester.pump();
        expect(llamado, isTrue);
      });

      testWidgets('sin «Ahora no», no sale y atrás no cierra si bloquea', (
        tester,
      ) async {
        await _abrir(tester, _tarjeta(conAhoraNo: false, bloqueante: true));
        expect(find.byKey(const ValueKey('novedad_ahora_no')), findsNothing);
        await tester.binding.handlePopRoute();
        await tester.pump(const Duration(milliseconds: 20));
        expect(find.text('Titulo'), findsOneWidget);
      });

      testWidgets('sin «Ahora no» y sin bloquear, atrás la cierra', (
        tester,
      ) async {
        await _abrir(tester, _tarjeta(conAhoraNo: false));
        await tester.binding.handlePopRoute();
        await tester.pump(const Duration(milliseconds: 20));
        expect(find.text('Titulo'), findsNothing);
      });

      testWidgets('cargando: botón sin tocar y con indicador', (tester) async {
        await _abrir(tester, _tarjeta(cargando: true));
        final boton = tester.widget<FilledButton>(
          find.byKey(const ValueKey('novedad_boton')),
        );
        expect(boton.onPressed, isNull);
        expect(find.byType(CircularProgressIndicator), findsOneWidget);
        expect(
          tester.getSize(find.byType(CircularProgressIndicator)),
          const Size(20, 20),
        );
      });

      testWidgets('dibujo a sangre: del ancho de la tarjeta', (tester) async {
        await _abrir(
          tester,
          _tarjeta(
            dibujoASangre: true,
            dibujo: const SizedBox(key: ValueKey('dib'), height: 80),
          ),
        );
        // A sangre dentro del filo de la identidad (de 1 a 1,6 dp por lado).
        expect(
          tester.getSize(find.byKey(const ValueKey('dib'))).width,
          closeTo(tester.getSize(find.byKey(const ValueKey('sup'))).width, 4),
        );
      });

      testWidgets('el contenido sale entre el texto y el botón', (
        tester,
      ) async {
        await _abrir(
          tester,
          _tarjeta(contenido: const Text('Cifras', key: ValueKey('cif'))),
        );
        final texto = tester.getBottomLeft(find.text('Texto')).dy;
        final cifras = tester.getTopLeft(find.byKey(const ValueKey('cif'))).dy;
        final boton = tester
            .getTopLeft(find.byKey(const ValueKey('novedad_boton')))
            .dy;
        expect(cifras, greaterThanOrEqualTo(texto));
        expect(boton, greaterThan(cifras));
      });

      testWidgets(
        'enCuarto: crema, borde y radio del cuarto; letra del cuarto',
        (tester) async {
          await _abrir(tester, _tarjeta(enCuarto: true));
          final caja = tester.widget<Container>(
            find.byKey(const ValueKey('sup')),
          );
          final deco = caja.decoration! as BoxDecoration;
          expect(deco.color, PaletaCuarto.crema);
          expect(deco.borderRadius, BorderRadius.circular(PaletaCuarto.radio));
          final borde = caja.foregroundDecoration! as BoxDecoration;
          expect((borde.border! as Border).top.color, PaletaCuarto.borde);
          expect(
            tester.widget<Text>(find.text('Titulo')).style?.fontFamily,
            PaletaCuarto.textoCuarto().headlineSmall?.fontFamily,
          );
          expect(find.byType(SuperficieIdentidad), findsNothing);
        },
      );
    });
  }

  group('mostrar', () {
    testWidgets('el velo tiene el alfa AppOpacidad.velo', (tester) async {
      await _abrir(tester, _tarjeta());
      final barrera = tester.widget<ModalBarrier>(
        find.byType(ModalBarrier).last,
      );
      expect(barrera.color!.a, closeTo(AppOpacidad.velo, 0.01));
    });

    testWidgets('con «reducir movimiento», la tarjeta está a la primera', (
      tester,
    ) async {
      await tester.pumpWidget(
        _app(
          (context) => TextButton(
            onPressed: () => TarjetaNovedad.mostrar<void>(
              context,
              constructor: (_) => _tarjeta(),
            ),
            child: const Text('abrir'),
          ),
        ),
      );
      await tester.tap(find.text('abrir'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 1));
      final fundido = find.ancestor(
        of: find.text('Titulo'),
        matching: find.byType(FadeTransition),
      );
      expect(tester.widget<FadeTransition>(fundido.first).opacity.value, 1.0);
    });

    testWidgets('sin él, entra a mitad y al acabar está', (tester) async {
      await _abrir(tester, _tarjeta(), sinAnimar: false);
      // _abrir ya avanzó 20 ms: a mitad de la transición.
      await tester.pump(AppMovimiento.medio ~/ 2);
      final fundido = find.ancestor(
        of: find.text('Titulo'),
        matching: find.byType(FadeTransition),
      );
      final medio = tester.widget<FadeTransition>(fundido.first).opacity.value;
      expect(medio, greaterThan(0));
      expect(medio, lessThan(1));
      await tester.pump(AppMovimiento.medio);
      expect(tester.widget<FadeTransition>(fundido.first).opacity.value, 1.0);
    });
  });
}

/// Abre otra tarjeta con la pantalla ya montada.
Future<void> _abrirOtra(WidgetTester tester, TarjetaNovedad tarjeta) async {
  await tester.pumpWidget(
    _app(
      (context) => TextButton(
        onPressed: () =>
            TarjetaNovedad.mostrar<void>(context, constructor: (_) => tarjeta),
        child: const Text('abrir'),
      ),
    ),
  );
  await tester.tap(find.text('abrir'));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 20));
}
