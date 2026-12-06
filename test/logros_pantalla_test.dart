import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:norday_flutter_core/l10n/norday_core_localizations.dart';
import 'package:norday_flutter_core/l10n/catalogos_core.dart';
import 'package:norday_flutter_core/models/logros_progreso.dart';
import 'package:norday_flutter_core/theme/medallas.dart';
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
    expect(find.text('Ver los 2 anteriores'), findsOneWidget);
    expect(find.text('Logro 3'), findsNothing);

    await tester.tap(find.text('Ver los 2 anteriores'));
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
    expect(find.textContaining('anteriores'), findsNothing);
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
    expect(find.text('42'), findsOneWidget);
    expect(find.text('oro'), findsOneWidget);
    expect(find.text('Te faltan 3 para el siguiente'), findsOneWidget);
    expect(find.text('Te faltan 120 para la plata'), findsOneWidget);
    expect(find.text('Siguiente: $imparable, el oro'), findsOneWidget);
    expect(find.textContaining('Siguiente: '), findsOneWidget);
    expect(find.text('Serie completa'), findsOneWidget);
    expect(find.text('Te falta 1 para el bronce'), findsOneWidget);
    expect(find.text('Días con un mismo hábito'), findsOneWidget);
    expect(find.text('7'), findsNothing);
  });

  testWidgets('el círculo de la medalla de oro lleva su color', (tester) async {
    await montar(tester, progreso: progresoEjemplo);
    final circulos = tester.widgetList<Container>(find.byType(Container)).where(
      (c) {
        final d = c.decoration;
        return d is BoxDecoration &&
            d.shape == BoxShape.circle &&
            d.color == ColoresMedalla.de(Medalla.oro).fondo;
      },
    );
    expect(circulos.length, 1);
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
