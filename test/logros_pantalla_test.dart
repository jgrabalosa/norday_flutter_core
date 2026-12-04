import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:norday_flutter_core/l10n/norday_core_localizations.dart';
import 'package:norday_flutter_core/models/logros_progreso.dart';
import 'package:norday_flutter_core/screens/logros_screen.dart';
import 'package:norday_flutter_core/services/fuente_logros.dart';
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
    final catalogo = [logro(10, serie: 'RACHA'), logro(11)];
    await montar(tester, catalogo: catalogo, progreso: [serie('RACHA', 5)]);
    expect(find.text('Logro 10'), findsNothing);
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

  testWidgets('el chip del saldo enseña el número', (tester) async {
    await montar(tester, saldo: 245);
    expect(find.text('245 pts'), findsOneWidget);
  });
}
