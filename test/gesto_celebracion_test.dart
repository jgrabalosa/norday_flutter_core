import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:norday_flutter_core/theme/app_theme.dart';
import 'package:norday_flutter_core/theme/identidades_paleta.dart';
import 'package:norday_flutter_core/widgets/celebracion_nivel.dart';

/// Con «reducir movimiento», el gesto del logro se queda en su forma final
/// (avance 1), no congelado en su pico (A13, T-270).
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  GoogleFonts.config.allowRuntimeFetching = false;

  final inicial = identidadEquipadaNotifier.value;
  tearDown(() => aplicarIdentidadEquipada(inicial.codigo));

  for (final codigo in catalogoIdentidades.keys) {
    testWidgets('$codigo: con reducir movimiento, avance 1', (tester) async {
      aplicarIdentidadEquipada(codigo);
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.deTema(temaEquipadoNotifier.value),
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(disableAnimations: true),
            child: child!,
          ),
          home: const Scaffold(body: GestoCelebracionIdentidad(semilla: 7)),
        ),
      );
      // El diálogo seguiría abierto.
      await tester.pump(const Duration(seconds: 5));

      final fondo = tester.widget<FondoCelebracionIdentidad>(
        find.byType(FondoCelebracionIdentidad),
      );
      expect(fondo.avance, 1.0);
    });
  }
}
