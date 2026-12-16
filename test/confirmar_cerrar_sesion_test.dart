import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:norday_flutter_core/l10n/norday_core_localizations.dart';
import 'package:norday_flutter_core/widgets/confirmar_cerrar_sesion.dart';

/// T-264: la confirmación de «Cerrar sesión», ya fuera del Menú.

void main() {
  bool? resultado;

  Future<void> abrir(WidgetTester tester) async {
    resultado = null;
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: NordayCoreLocalizations.localizationsDelegates,
        supportedLocales: NordayCoreLocalizations.supportedLocales,
        locale: const Locale('es'),
        home: Scaffold(
          body: Builder(
            builder: (ctx) => TextButton(
              onPressed: () async =>
                  resultado = await confirmarCerrarSesion(ctx),
              child: const Text('abrir'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('abrir'));
    await tester.pumpAndSettle();
  }

  testWidgets('el título es menuCerrarSesionTitulo', (tester) async {
    await abrir(tester);
    final l = lookupNordayCoreLocalizations(const Locale('es'));
    expect(find.text(l.menuCerrarSesionTitulo), findsOneWidget);
  });

  testWidgets('cancelar devuelve false', (tester) async {
    await abrir(tester);
    await tester.tap(find.byKey(const Key('cerrar_sesion_cancelar')));
    await tester.pumpAndSettle();
    expect(resultado, false);
  });

  testWidgets('confirmar devuelve true', (tester) async {
    await abrir(tester);
    await tester.tap(find.byKey(const Key('cerrar_sesion_confirmar')));
    await tester.pumpAndSettle();
    expect(resultado, true);
  });

  testWidgets('tocar fuera devuelve false', (tester) async {
    await abrir(tester);
    await tester.tapAt(const Offset(2, 2));
    await tester.pumpAndSettle();
    expect(resultado, false);
  });
}
