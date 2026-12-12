import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:norday_flutter_core/l10n/norday_core_localizations.dart';
import 'package:norday_flutter_core/theme/app_theme.dart';
import 'package:norday_flutter_core/theme/identidades_paleta.dart';
import 'package:norday_flutter_core/widgets/estado_error.dart';
import 'package:norday_flutter_core/widgets/estado_vacio.dart';
import 'package:norday_flutter_core/widgets/nori_vestida.dart';

/// T-180a: las dos vistas comunes, en las tres identidades.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  GoogleFonts.config.allowRuntimeFetching = false;

  Future<void> montar(WidgetTester tester, String codigo, Widget hijo) async {
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('es'),
        localizationsDelegates: NordayCoreLocalizations.localizationsDelegates,
        supportedLocales: NordayCoreLocalizations.supportedLocales,
        theme: AppTheme.deTema(catalogoIdentidades[codigo]!.tokens),
        home: Scaffold(body: hijo),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
  }

  for (final codigo in const [
    'TEMA_PROFUNDIDAD',
    'TEMA_NEOTOKYO_PLUS',
    'TEMA_DULCE',
  ]) {
    group(codigo, () {
      testWidgets('EstadoError: Nori, texto y «Reintentar» que llama', (
        tester,
      ) async {
        var llamadas = 0;
        await montar(
          tester,
          codigo,
          EstadoError(texto: 'Sin red', alReintentar: () => llamadas++),
        );

        expect(find.byType(NoriVestida), findsOneWidget);
        expect(find.text('Sin red'), findsOneWidget);
        expect(find.text('Reintentar'), findsOneWidget);
        await tester.tap(find.byKey(const ValueKey('estado_error_reintentar')));
        expect(llamadas, 1);
      });

      testWidgets('EstadoVacio sin acción no tiene botón; el título va en '
          'titleLarge', (tester) async {
        await montar(
          tester,
          codigo,
          const EstadoVacio(titulo: 'Nada', texto: 'Aún no hay nada.'),
        );

        expect(find.byKey(const ValueKey('estado_vacio')), findsOneWidget);
        expect(find.byKey(const ValueKey('estado_vacio_accion')), findsNothing);
        expect(find.byType(NoriVestida), findsOneWidget);
        final titulo = tester.widget<Text>(find.text('Nada'));
        final contexto = tester.element(find.text('Nada'));
        expect(
          titulo.style?.fontSize,
          Theme.of(contexto).textTheme.titleLarge?.fontSize,
        );
      });

      testWidgets('EstadoVacio con acción la enseña y la llama', (
        tester,
      ) async {
        var llamadas = 0;
        await montar(
          tester,
          codigo,
          EstadoVacio(
            titulo: 'Nada',
            texto: 'Aún no hay nada.',
            textoAccion: 'Ir',
            alAccion: () => llamadas++,
          ),
        );

        await tester.tap(find.byKey(const ValueKey('estado_vacio_accion')));
        expect(llamadas, 1);
      });
    });
  }
}
