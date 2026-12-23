import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:norday_flutter_core/l10n/norday_core_localizations.dart';
import 'package:norday_flutter_core/models/logros_progreso.dart';
import 'package:norday_flutter_core/screens/logros_screen.dart';
import 'package:norday_flutter_core/services/fuente_logros.dart';
import 'package:norday_flutter_core/theme/identidades_paleta.dart';
import 'package:norday_flutter_core/widgets/medalla_logro.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Abrir Logros en un logro (`LogrosScreen.irA`) y las series con el nombre que
/// manda el servidor.
void main() {
  // Jueves 17-dic-2026.
  final ahora = DateTime(2026, 12, 17, 12);
  final destino = find.byKey(const ValueKey('logro_destino'));

  Map<String, dynamic> logro(int id, {String? serie}) => {
    'logroId': id,
    'codigo': 'X_$id',
    'nombre': 'Logro $id',
    'descripcion': 'Descripción $id',
    'categoria': 'Inicio',
    'nivel': 'BRONCE',
    'puntos': 10,
    'serie': ?serie,
  };

  Map<String, dynamic> conseguido(int id, String fecha) => {
    'fechaConseguido': fecha,
    'logro': logro(id),
  };

  ProgresoSerie serie(String codigo, {String? nombre}) => ProgresoSerie(
    serie: codigo,
    nombre: nombre,
    app: 'habitos',
    valor: 3,
    medalla: Medalla.bronce,
    siguiente: const EscalonSiguiente(
      codigo: 'X_50',
      escalon: 6,
      medalla: Medalla.plata,
      faltan: 3,
    ),
  );

  Future<void> montar(
    WidgetTester tester, {
    String? irA,
    List<dynamic> conseguidos = const [],
    List<dynamic> catalogo = const [],
    List<ProgresoSerie>? progreso,
    bool quieta = false,
    String identidad = 'TEMA_PROFUNDIDAD',
    double letra = 1,
  }) async {
    SharedPreferences.setMockInitialValues({});
    aplicarIdentidadEquipada(identidad);
    addTearDown(() => aplicarIdentidadEquipada(null));
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = letra;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('es'),
        localizationsDelegates: const [
          NordayCoreLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: NordayCoreLocalizations.supportedLocales,
        builder: (context, hijo) => MediaQuery(
          data: MediaQuery.of(context).copyWith(disableAnimations: quieta),
          child: hijo!,
        ),
        home: LogrosScreen(
          usuarioId: 1,
          ahora: () => ahora,
          irA: irA,
          fuente: FuenteLogros(
            saldo: (_) async => 0,
            catalogo: (_) async => catalogo,
            conseguidos: (_) async => conseguidos,
            progreso: (_) async => progreso,
          ),
        ),
      ),
    );
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  bool seVe(WidgetTester tester, Finder f) {
    final r = tester.getRect(f);
    return r.top >= 0 && r.bottom <= 640;
  }

  Color color(WidgetTester tester) =>
      ((tester.widget<DecoratedBox>(destino).decoration as ShapeDecoration)
                  .shape
              as OutlinedBorder)
          .side
          .color;

  testWidgets('uno conseguido y plegado en «Antes»: se despliega y se baja', (
    tester,
  ) async {
    await montar(
      tester,
      irA: 'X_19',
      conseguidos: [
        conseguido(1, '2026-12-16T10:00:00Z'),
        for (var i = 2; i < 20; i++) conseguido(i, '2026-10-01T10:00:00Z'),
      ],
    );
    expect(find.text('Logro 19'), findsOneWidget);
    expect(seVe(tester, find.text('Logro 19')), isTrue);
    expect(
      find.ancestor(of: destino, matching: find.byType(ListView)),
      findsOneWidget,
    );
  });

  testWidgets('uno sin conseguir va a la fila de su serie', (tester) async {
    await montar(
      tester,
      irA: 'X_50',
      conseguidos: [
        for (var i = 1; i < 12; i++) conseguido(i, '2026-12-16T10:00:00Z'),
      ],
      catalogo: [
        logro(50, serie: 'SERIE_9'),
        logro(60),
      ],
      progreso: [
        serie('REGISTROS'),
        serie('SERIE_9', nombre: 'Farolas'),
      ],
    );
    expect(find.text('Farolas · 3'), findsOneWidget);
    expect(seVe(tester, find.text('Farolas · 3')), isTrue);
    expect(destino, findsOneWidget);
    // La de su serie, y no la otra.
    expect(
      tester
          .getRect(destino)
          .contains(tester.getCenter(find.text('Farolas · 3'))),
      isTrue,
    );
  });

  testWidgets('uno suelto sin conseguir va a «Por conseguir»', (tester) async {
    await montar(
      tester,
      irA: 'X_39',
      catalogo: [for (var i = 20; i < 40; i++) logro(i)],
    );
    expect(seVe(tester, find.text('Logro 39')), isTrue);
    expect(destino, findsOneWidget);
  });

  testWidgets('sin código, o con uno que no está, se abre como siempre', (
    tester,
  ) async {
    for (final irA in [null, 'NO_ESTA']) {
      await montar(tester, irA: irA, catalogo: [logro(1)]);
      expect(destino, findsNothing);
      expect(find.text('Logro 1'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
    }
  });

  testWidgets('el resalte se va solo; con «reducir movimiento», se queda', (
    tester,
  ) async {
    await montar(tester, irA: 'X_1', catalogo: [logro(1)]);
    expect(color(tester).a, greaterThan(0.5));
    await tester.pump(const Duration(seconds: 3));
    expect(color(tester).a, 0);

    await tester.pumpWidget(const SizedBox());
    await montar(tester, irA: 'X_1', catalogo: [logro(1)], quieta: true);
    expect(color(tester).a, 1);
    await tester.pump(const Duration(seconds: 3));
    expect(color(tester).a, 1);
  });

  testWidgets('TalkBack lee la fila al llegar', (tester) async {
    final asa = tester.ensureSemantics();
    await montar(tester, irA: 'X_1', catalogo: [logro(1), logro(2)]);
    expect(
      tester.getSemantics(find.text('Logro 1')).getSemanticsData(),
      isNotNull,
    );
    final viva = find.byWidgetPredicate(
      (w) => w is Semantics && (w.properties.liveRegion ?? false),
    );
    expect(find.descendant(of: viva, matching: destino), findsOneWidget);
    asa.dispose();
  });

  testWidgets('en «Conseguido», el de una serie lleva su medalla y el suelto, '
      'el trofeo', (tester) async {
    final plata = conseguido(1, '2026-12-16T10:00:00');
    (plata['logro'] as Map<String, dynamic>)['medalla'] = 'PLATA';
    await montar(
      tester,
      conseguidos: [plata, conseguido(2, '2026-12-15T10:00:00')],
    );

    expect(
      tester.widget<MedallaLogro>(find.byType(MedallaLogro)).medalla,
      Medalla.plata,
    );
    expect(find.byIcon(LucideIcons.trophy), findsOneWidget);
  });

  test('ProgresoSerie.nombre: el del servidor, o null', () {
    ProgresoSerie de(Object? nombre) => ProgresoSerie.fromJson({
      'serie': 'S',
      'nombre': nombre,
      'app': 'habitos',
      'valor': 1,
    });
    expect(de('Farolas').nombre, 'Farolas');
    expect(de(null).nombre, isNull);
    expect(de('  ').nombre, isNull);
    expect(de(3).nombre, isNull);
  });

  testWidgets('una serie sin nombre que nadie conoce sigue sin salir', (
    tester,
  ) async {
    await montar(
      tester,
      catalogo: [logro(50, serie: 'SERIE_9')],
      progreso: [serie('SERIE_9')],
    );
    expect(find.text('Logro 50'), findsOneWidget);
    expect(find.textContaining('· 3'), findsNothing);
  });

  for (final identidad in [
    'TEMA_PROFUNDIDAD',
    'TEMA_NEOTOKYO_PLUS',
    'TEMA_DULCE',
  ]) {
    for (final letra in [1.0, 2.0]) {
      testWidgets('$identidad, letra ×$letra, a 320, sin desbordes', (
        tester,
      ) async {
        await montar(
          tester,
          irA: 'X_50',
          identidad: identidad,
          letra: letra,
          catalogo: [
            logro(50, serie: 'SERIE_9'),
            logro(60),
          ],
          progreso: [
            serie('SERIE_9', nombre: 'Un nombre bastante largo de serie'),
          ],
        );
        expect(tester.takeException(), isNull);
        expect(destino, findsOneWidget);
      });
    }
  }
}
