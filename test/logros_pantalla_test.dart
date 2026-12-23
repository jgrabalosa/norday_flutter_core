import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:norday_flutter_core/l10n/norday_core_localizations.dart';
import 'package:norday_flutter_core/l10n/catalogos_core.dart';
import 'package:norday_flutter_core/models/logros_progreso.dart';
import 'package:norday_flutter_core/theme/identidades_paleta.dart';
import 'package:norday_flutter_core/theme/mascota_refresh.dart';
import 'package:norday_flutter_core/widgets/barra_progreso.dart';
import 'package:norday_flutter_core/widgets/nori_vestida.dart';
import 'package:norday_flutter_core/widgets/medalla_logro.dart';
import 'package:norday_flutter_core/screens/logros_screen.dart';
import 'package:norday_flutter_core/services/fuente_logros.dart';
import 'package:norday_flutter_core/widgets/objeto/pastilla_saldo.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// T-123b: la pantalla de Logros con la forma nueva (saldo en la barra, Nori y
/// su frase, «Conseguido» por fechas, «Por conseguir»).
void main() {
  // Jueves 17-dic-2026: el lunes de esa semana es el 14.
  final ahora = DateTime(2026, 12, 17, 12);

  Map<String, dynamic> logro(int id, {String? serie, String? categoria}) => {
    'logroId': id,
    'codigo': 'X_$id',
    'nombre': 'Logro $id',
    'descripcion': 'Descripción $id',
    'categoria': categoria ?? 'Inicio',
    'nivel': 'BRONCE',
    'puntos': 10,
    'serie': ?serie,
  };

  Map<String, dynamic> conseguido(int id, String fecha) => {
    'fechaConseguido': fecha,
    'logro': logro(id),
  };

  ProgresoSerie serie(String nombre, int? faltan) => ProgresoSerie(
    serie: nombre,
    app: 'HABITS',
    valor: 1,
    siguiente: EscalonSiguiente(codigo: 'S', escalon: 2, faltan: faltan),
  );

  Future<void> montar(
    WidgetTester tester, {
    List<dynamic> conseguidos = const [],
    List<dynamic>? catalogo,
    List<ProgresoSerie>? progreso,
    int saldo = 0,
  }) async {
    SharedPreferences.setMockInitialValues({});
    final fuente = FuenteLogros(
      saldo: (_) async => saldo,
      catalogo: (_) async => catalogo ?? [logro(900)],
      conseguidos: (_) async => conseguidos,
      progreso: (_) async => progreso,
    );
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('es'),
        localizationsDelegates: const [
          NordayCoreLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: const [Locale('es'), Locale('en'), Locale('pt')],
        home: LogrosScreen(usuarioId: 1, fuente: fuente, ahora: () => ahora),
      ),
    );
    // Nori anima siempre: sin pumpAndSettle.
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 500));
  }

  testWidgets('origen por app: compartido «Habits» y «Focus», cada una de su '
      'color; ya no sale «Las dos»', (tester) async {
    tester.view.physicalSize = const Size(800, 3000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    tester.platformDispatcher.textScaleFactorTestValue = 2.0;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await montar(
      tester,
      catalogo: [
        {...logro(1), 'origenApp': null},
        {...logro(2), 'origenApp': 'habitos'},
      ],
    );
    expect(find.text('Las dos'), findsNothing);
    expect(find.text('Habits'), findsNWidgets(2));
    expect(find.text('Focus'), findsOneWidget);

    Color? fondo(String app) {
      final c = tester.widget<Container>(
        find.byKey(ValueKey('etiquetaOrigen_$app')).first,
      );
      return ((c.decoration! as ShapeDecoration).color);
    }

    expect(fondo('Habits'), const Color(0xFF5FA84A).withValues(alpha: 0.16));
    expect(fondo('Focus'), const Color(0xFF8C7BD6).withValues(alpha: 0.16));
    expect(tester.takeException(), isNull);
  });

  testWidgets('catálogo: normaliza mayúsculas y tildes, medallas y códigos', (
    tester,
  ) async {
    late BuildContext ctx;
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('es'),
        localizationsDelegates: NordayCoreLocalizations.localizationsDelegates,
        supportedLocales: NordayCoreLocalizations.supportedLocales,
        home: Builder(
          builder: (c) {
            ctx = c;
            return const SizedBox();
          },
        ),
      ),
    );
    for (final v in ['Mascota', 'MASCOTA', 'mascota']) {
      expect(CatalogosCore.logroCategoria(ctx, v), 'Mascota');
    }
    expect(CatalogosCore.logroCategoria(ctx, 'EXPLORACION'), 'Exploración');
    expect(CatalogosCore.logroNivel(ctx, 'FACIL'), 'Fácil');
    expect(CatalogosCore.logroNivel(ctx, 'PLATA'), 'Plata');
    expect(CatalogosCore.logroNivel(ctx, 'BRONCE'), 'Bronce');
    expect(CatalogosCore.logroCategoria(ctx, 'HABITOS'), '');
    expect(CatalogosCore.logroNivel(ctx, 'RARO_X'), '');
    expect(CatalogosCore.logroCategoria(ctx, 'Social'), 'Social');
  });

  testWidgets('sin códigos crudos: «Mascota» y «Bronce», sin huecos', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 3000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await montar(
      tester,
      conseguidos: [
        {
          'fechaConseguido': '2026-12-17T10:00:00',
          'logro': logro(1, categoria: 'MASCOTA'),
        },
      ],
      catalogo: [
        {...logro(2, categoria: 'HABITOS'), 'nivel': 'BRONCE'},
      ],
    );
    expect(find.text('Hoy · Mascota'), findsOneWidget);
    expect(find.textContaining('MASCOTA'), findsNothing);
    expect(find.textContaining('HABITOS'), findsNothing);
    expect(find.textContaining('BRONCE'), findsNothing);
    expect(find.text('Descripción 2\nBronce'), findsOneWidget);
  });

  testWidgets('sin conseguidos: la frase de Nori y no sale «Conseguido»', (
    tester,
  ) async {
    await montar(tester);
    expect(
      find.text('Aquí irán tus logros. ¡El primero llega pronto!'),
      findsOneWidget,
    );
    expect(find.text('Conseguido'), findsNothing);
    expect(find.text('Por conseguir'), findsOneWidget);
  });

  testWidgets('la Nori de la cabecera está contenta, con y sin fase', (
    tester,
  ) async {
    addTearDown(() => faseMascotaNotifier.value = null);
    faseMascotaNotifier.value = null;
    await montar(tester);
    var nori = tester.widget<NoriVestida>(find.byType(NoriVestida).first);
    expect(nori.estado, 'feliz');
    expect(nori.fase, 'CRIA');

    faseMascotaNotifier.value = 'ADULTA';
    await tester.pump();
    nori = tester.widget<NoriVestida>(find.byType(NoriVestida).first);
    expect(nori.estado, 'feliz');
    expect(nori.fase, 'ADULTA');
  });

  testWidgets('«Antes» plegado si hay algo reciente, y se despliega', (
    tester,
  ) async {
    await montar(
      tester,
      conseguidos: [
        conseguido(1, '2026-12-15T10:00:00'),
        conseguido(2, '2026-12-13T10:00:00'),
        conseguido(3, '2026-11-20T10:00:00'),
        conseguido(4, '2026-11-02T10:00:00'),
      ],
    );
    expect(find.text('Conseguido'), findsOneWidget);
    expect(find.text('Esta semana'), findsOneWidget);
    expect(find.text('Este mes'), findsOneWidget);
    expect(find.text('Antes'), findsNothing);
    expect(find.text('Ver 2 logros más antiguos'), findsOneWidget);
    expect(find.text('Logro 3'), findsNothing);

    await tester.tap(find.text('Ver 2 logros más antiguos'));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Antes'), findsOneWidget);
    expect(find.text('Logro 3'), findsOneWidget);
    expect(find.text('Logro 4'), findsOneWidget);
  });

  testWidgets('sin nada reciente, «Antes» va desplegado y sin botón', (
    tester,
  ) async {
    await montar(
      tester,
      conseguidos: [
        conseguido(3, '2026-11-20T10:00:00'),
        conseguido(4, '2026-11-02T10:00:00'),
      ],
    );
    expect(find.text('Antes'), findsOneWidget);
    expect(find.text('Logro 3'), findsOneWidget);
    expect(find.text('Logro 4'), findsOneWidget);
    expect(find.textContaining('más antiguos'), findsNothing);
  });

  testWidgets('la frase usa el «faltan» más pequeño de todas las series', (
    tester,
  ) async {
    await montar(
      tester,
      conseguidos: [conseguido(1, '2026-12-15T10:00:00')],
      progreso: [serie('A', 120), serie('B', 3)],
    );
    expect(
      find.text('Llevas 1 logro. ¡Te faltan 3 para el siguiente!'),
      findsOneWidget,
    );
  });

  testWidgets('con progreso, un no conseguido con serie no sale', (
    tester,
  ) async {
    final catalogo = [logro(10, serie: 'DIAS_HABITO'), logro(11)];
    await montar(
      tester,
      catalogo: catalogo,
      progreso: [serie('DIAS_HABITO', 5)],
    );
    expect(find.text('Logro 10'), findsNothing);
    expect(find.text('Logro 11'), findsOneWidget);
  });

  testWidgets('el de una serie que la app no conoce sigue en «Por conseguir»', (
    tester,
  ) async {
    final catalogo = [logro(10, serie: 'NUEVA_X'), logro(11)];
    await montar(tester, catalogo: catalogo, progreso: [serie('NUEVA_X', 5)]);
    expect(find.text('Tus series'), findsNothing);
    expect(find.text('Logro 10'), findsOneWidget);
    expect(find.text('Logro 11'), findsOneWidget);
  });

  testWidgets('las seis series de Conocimiento salen con su nombre', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 6000);
    addTearDown(tester.view.reset);
    const nombres = {
      'CONO_MEMORIA': 'Retos recordados tras 7 días',
      'CONO_ACIERTOS': 'Retos acertados',
      'CONO_RACHA': 'Racha de curiosidad',
      'CONO_DIAS': 'Días leyendo o repasando',
      'CONO_PILDORAS': 'Píldoras leídas',
      'CONO_RUTAS': 'Colecciones completas',
    };
    await montar(
      tester,
      catalogo: [logro(10, serie: 'CONO_MEMORIA')],
      progreso: [for (final s in nombres.keys) serie(s, 1)],
    );
    for (final nombre in nombres.values) {
      expect(find.text('$nombre · 1'), findsOneWidget, reason: nombre);
    }
    expect(find.text('Logro 10'), findsNothing);
  });

  testWidgets('la categoría «Memoria» se traduce y tiene su icono', (
    tester,
  ) async {
    await montar(tester, catalogo: [logro(10, categoria: 'Memoria')]);
    expect(find.byIcon(LucideIcons.brain), findsOneWidget);
    final contexto = tester.element(find.byType(LogrosScreen));
    expect(CatalogosCore.logroCategoria(contexto, 'MEMORIA'), 'Memoria');
  });

  testWidgets('con progreso null, el no conseguido con serie sí sale', (
    tester,
  ) async {
    final catalogo = [logro(10, serie: 'RACHA'), logro(11)];
    await montar(tester, catalogo: catalogo);
    expect(find.text('Logro 10'), findsOneWidget);
    expect(find.text('Logro 11'), findsOneWidget);
  });

  final progresoEjemplo = [
    ProgresoSerie.fromJson({
      'serie': 'DIAS_HABITO',
      'app': 'habitos',
      'valor': 42,
      'medalla': 'ORO',
      'siguiente': {
        'codigo': 'RACHA_45',
        'escalon': 45,
        'medalla': 'ORO',
        'faltan': 3,
      },
    }),
    ProgresoSerie.fromJson({
      'serie': 'RITMO',
      'app': 'habitos',
      'valor': 2,
      'medalla': 'PLATA',
      'siguiente': {
        'codigo': 'RITMO_IMPARABLE',
        'escalon': 3,
        'medalla': 'ORO',
        'faltan': null,
      },
    }),
    ProgresoSerie.fromJson({
      'serie': 'CATEGORIAS',
      'app': 'habitos',
      'valor': 2,
      'medalla': null,
      'siguiente': {
        'codigo': 'CATEGORIAS_3',
        'escalon': 3,
        'medalla': 'BRONCE',
        'faltan': 1,
      },
    }),
    ProgresoSerie.fromJson({
      'serie': 'HABITOS_ACTIVOS',
      'app': 'habitos',
      'valor': 6,
      'medalla': 'PLATA',
      'siguiente': null,
    }),
    ProgresoSerie.fromJson({
      'serie': 'REGISTROS',
      'app': 'habitos',
      'valor': 380,
      'medalla': 'BRONCE',
      'siguiente': {
        'codigo': 'REGISTROS_500',
        'escalon': 500,
        'medalla': 'PLATA',
        'faltan': 120,
      },
    }),
    ProgresoSerie.fromJson({
      'serie': 'NUEVA_X',
      'app': 'habitos',
      'valor': 7,
      'medalla': null,
      'siguiente': null,
    }),
  ];

  testWidgets('«Tus series»: una fila por serie conocida, con sus textos', (
    tester,
  ) async {
    await montar(tester, progreso: progresoEjemplo);
    final ctx = tester.element(find.byType(LogrosScreen));
    final imparable = CatalogosCore.logro(
      ctx,
      'RITMO_IMPARABLE',
      'RITMO_IMPARABLE',
    );

    expect(find.text('Tus series'), findsOneWidget);
    expect(find.text('Días con un mismo hábito · 42'), findsOneWidget);
    expect(find.text('oro'), findsNothing);
    expect(find.text('Oro · Te faltan 3 para el siguiente'), findsOneWidget);
    expect(find.text('Bronce · Te faltan 120 para la plata'), findsOneWidget);
    expect(find.text('Plata · Siguiente: $imparable, el oro'), findsOneWidget);
    expect(find.textContaining('Siguiente: '), findsOneWidget);
    expect(find.text('Plata · Serie completa'), findsOneWidget);
    expect(find.text('Te falta 1 para el bronce'), findsOneWidget);
    expect(find.text('7'), findsNothing);
  });

  ProgresoSerie hastaPlata() => ProgresoSerie.fromJson({
    'serie': 'HABITOS_ACTIVOS',
    'app': 'habitos',
    'valor': 3,
    'medalla': 'BRONCE',
    'siguiente': {
      'codigo': 'HABITOS_5',
      'escalon': 5,
      'medalla': 'PLATA',
      'faltan': 2,
    },
  });

  testWidgets(
    'la fila de una serie con bronce: medalla, nombre, línea, barra',
    (tester) async {
      await montar(tester, progreso: [hastaPlata()]);

      final medallas = tester
          .widgetList<MedallaLogro>(find.byType(MedallaLogro))
          .toList();
      expect(medallas.length, 2);
      expect(medallas.first.medalla, Medalla.bronce);
      expect(medallas.first.lado, 48);
      expect(medallas.last.medalla, Medalla.plata);
      expect(medallas.last.lado, 16);
      expect(find.text('bronce'), findsNothing);

      final nombre = tester.widget<Text>(find.text('Hábitos activos · 3'));
      expect(nombre.style?.letterSpacing, 0);
      expect(find.text('Bronce · Te faltan 2 para la plata'), findsOneWidget);

      expect(find.byType(BarraProgreso), findsOneWidget);
      expect(find.byType(LinearProgressIndicator), findsNothing);
      // La medalla siguiente va a la derecha de la barra.
      expect(
        tester.getTopLeft(find.byWidget(medallas.last)).dx,
        greaterThan(tester.getTopRight(find.byType(BarraProgreso)).dx),
      );
    },
  );

  testWidgets('una serie sin medalla lleva MedallaLogro(medalla: null)', (
    tester,
  ) async {
    await montar(
      tester,
      progreso: [
        ProgresoSerie.fromJson({
          'serie': 'CATEGORIAS',
          'app': 'habitos',
          'valor': 2,
          'medalla': null,
          'siguiente': {
            'codigo': 'CATEGORIAS_3',
            'escalon': 3,
            'medalla': 'BRONCE',
            'faltan': 1,
          },
        }),
      ],
    );
    final medallas = tester
        .widgetList<MedallaLogro>(find.byType(MedallaLogro))
        .toList();
    expect(medallas.first.medalla, isNull);
    expect(find.text('Te falta 1 para el bronce'), findsOneWidget);
  });

  testWidgets('el botón dice «Ver 5 logros más antiguos»', (tester) async {
    await montar(
      tester,
      conseguidos: [
        conseguido(1, '2026-12-15T10:00:00'),
        for (var i = 0; i < 5; i++) conseguido(10 + i, '2026-10-0${i + 1}'),
      ],
    );
    expect(find.text('Ver 5 logros más antiguos'), findsOneWidget);
  });

  for (final id in ['TEMA_PROFUNDIDAD', 'TEMA_NEOTOKYO_PLUS', 'TEMA_DULCE']) {
    testWidgets('sin desbordes con letra ×2 ($id)', (tester) async {
      tester.view.physicalSize = const Size(400, 800);
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      identidadEquipadaNotifier.value = catalogoIdentidades[id]!;
      addTearDown(() {
        tester.view.reset();
        tester.platformDispatcher.clearAllTestValues();
        identidadEquipadaNotifier.value =
            catalogoIdentidades['TEMA_PROFUNDIDAD']!;
      });
      await montar(tester, progreso: [hastaPlata(), ...progresoEjemplo]);
      expect(tester.takeException(), isNull);
    });
  }

  test('textos nuevos en los tres idiomas', () {
    final es = lookupNordayCoreLocalizations(const Locale('es'));
    final en = lookupNordayCoreLocalizations(const Locale('en'));
    final pt = lookupNordayCoreLocalizations(const Locale('pt'));
    expect(es.logrosVerAnteriores(1), 'Ver 1 logro más antiguo');
    expect(es.logrosVerAnteriores(5), 'Ver 5 logros más antiguos');
    expect(en.logrosVerAnteriores(1), 'Show 1 older achievement');
    expect(en.logrosVerAnteriores(5), 'Show 5 older achievements');
    expect(pt.logrosVerAnteriores(1), 'Ver 1 conquista mais antiga');
    expect(pt.logrosVerAnteriores(5), 'Ver 5 conquistas mais antigas');
    for (final l in [es, en, pt]) {
      expect(l.logrosMetalYResto('A', 'B'), 'A · B');
    }
  });

  testWidgets('con progreso null no sale «Tus series»', (tester) async {
    await montar(tester);
    expect(find.text('Tus series'), findsNothing);
  });

  testWidgets('el saldo sale con PastillaSaldo', (tester) async {
    await montar(tester, saldo: 1240);
    expect(find.byType(PastillaSaldo), findsOneWidget);
    expect(find.text('1.240'), findsOneWidget);
  });
}
