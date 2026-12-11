import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:norday_flutter_core/l10n/norday_core_localizations.dart';
import 'package:norday_flutter_core/theme/identidades_paleta.dart';
import 'package:norday_flutter_core/widgets/objeto/insignia_tienda.dart';
import 'package:norday_flutter_core/widgets/superficie_identidad.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  GoogleFonts.config.allowRuntimeFetching = false;

  final inicial = identidadEquipadaNotifier.value;
  tearDown(() => aplicarIdentidadEquipada(inicial.codigo));

  // codigo: [nuevo fondo, nuevo texto, temporada fondo, temporada texto]
  const tabla = {
    'TEMA_PROFUNDIDAD': [0xFF27C76F, 0xFF04342C, 0xFFFFB020, 0xFF3A2300],
    'TEMA_NEOTOKYO_PLUS': [0xFFFF2E88, 0xFF12000A, 0xFF00E5FF, 0xFF00141A],
    'TEMA_DULCE': [0xFFB01E5A, 0xFFFFFFFF, 0xFFBB2E1A, 0xFFFFFFFF],
  };

  for (final e in tabla.entries) {
    for (final tipo in TipoInsigniaTienda.values) {
      testWidgets('${tipo.name} en ${e.key}', (tester) async {
        aplicarIdentidadEquipada(e.key);
        await tester.pumpWidget(
          MaterialApp(
            locale: const Locale('es'),
            localizationsDelegates:
                NordayCoreLocalizations.localizationsDelegates,
            supportedLocales: NordayCoreLocalizations.supportedLocales,
            home: Scaffold(body: InsigniaTienda(tipo: tipo)),
          ),
        );
        final esNuevo = tipo == TipoInsigniaTienda.nuevo;
        final texto = esNuevo ? 'Nuevo' : 'Temporada';
        final caja = tester.widget<DecoratedBox>(
          find.descendant(
            of: find.byType(InsigniaTienda),
            matching: find.byType(DecoratedBox),
          ),
        );
        final deco = caja.decoration as ShapeDecoration;
        expect(deco.color, Color(e.value[esNuevo ? 0 : 2]));
        final id = identidad(tester.element(find.byType(InsigniaTienda)));
        expect(deco.shape, formaIdentidad(id, radio: id.radioSecundario));
        final t = tester.widget<Text>(find.text(texto));
        expect(t.style?.color, Color(e.value[esNuevo ? 1 : 3]));
        // Pequeña, como las etiquetas de origen de Logros: labelSmall, sin
        // negrita.
        final pequena = Theme.of(
          tester.element(find.byType(InsigniaTienda)),
        ).textTheme.labelSmall!;
        expect(t.style?.fontSize, pequena.fontSize);
        expect(t.style?.fontWeight, pequena.fontWeight);
        expect(t.style?.fontWeight, isNot(FontWeight.bold));
      });
    }
  }
}
