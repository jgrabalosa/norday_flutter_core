import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:norday_flutter_core/theme/identidades_paleta.dart';
import 'package:norday_flutter_core/widgets/fondo_identidad.dart';

/// T-219 (H-01): `FondoIdentidad` pinta siempre el color base debajo de sus
/// adornos; ningún píxel queda transparente, en los dos niveles.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  GoogleFonts.config.allowRuntimeFetching = false;

  final identidadInicial = identidadEquipadaNotifier.value;
  tearDown(() => aplicarIdentidadEquipada(identidadInicial.codigo));

  for (final habitacion in [false, true]) {
    testWidgets(
      'FondoIdentidad${habitacion ? '.habitacion' : ''} no deja transparencia',
      (tester) async {
        for (final codigo in catalogoIdentidades.keys) {
          aplicarIdentidadEquipada(codigo);
          final clave = GlobalKey();
          await tester.pumpWidget(
            Directionality(
              key: ValueKey('$codigo$habitacion'),
              textDirection: TextDirection.ltr,
              child: RepaintBoundary(
                key: clave,
                child: SizedBox(
                  width: 200,
                  height: 200,
                  child: habitacion
                      ? const FondoIdentidad.habitacion()
                      : const FondoIdentidad(),
                ),
              ),
            ),
          );
          await tester.pump();

          await tester.runAsync(() async {
            final frontera =
                clave.currentContext!.findRenderObject()!
                    as RenderRepaintBoundary;
            final imagen = await frontera.toImage();
            final bytes = (await imagen.toByteData())!;
            var transparentes = 0;
            for (var i = 3; i < bytes.lengthInBytes; i += 4) {
              if (bytes.getUint8(i) < 255) transparentes++;
            }
            expect(transparentes, 0, reason: '$codigo habitacion=$habitacion');
          });
        }
      },
    );
  }
}
