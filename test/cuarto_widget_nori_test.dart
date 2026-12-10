import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:norday_flutter_core/models/manifiesto_arte.dart';
import 'package:norday_flutter_core/services/cuarto_widget_nori.dart';
import 'package:norday_flutter_core/theme/exterior_cuarto.dart';

/// La composición real del cuarto del widget (sin piezas: pared, suelo y
/// exterior de serie): un PNG de 640 × 640 escrito sin dejar `.part`.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('compone cuarto.png de 640 × 640', () async {
    final carpeta = Directory.systemTemp.createTempSync('cuarto_real_');
    addTearDown(() => carpeta.deleteSync(recursive: true));

    final r = await tester(carpeta);

    expect(r.ruta, '${carpeta.path}/cuarto.png');
    final bytes = File(r.ruta).readAsBytesSync();
    final d = ByteData.sublistView(Uint8List.fromList(bytes));
    // Cabecera PNG: ancho y alto en los bytes 16 a 23.
    expect(d.getUint32(16), 640);
    expect(d.getUint32(20), 640);
    expect(File('${r.ruta}.part').existsSync(), isFalse);
  });
}

Future<CuartoComponido> tester(Directory carpeta) async {
  // Los tests de imagen necesitan el motor real, no el reloj falso.
  final r = await TestWidgetsFlutterBinding.instance.runAsync<CuartoComponido>(
    () => CuartoWidgetNori.componer(
      casa: const {},
      manifiesto: ManifiestoArte.vacio,
      exterior: EstadoExterior.tarde,
      carpeta: carpeta,
    ),
  );
  return r!;
}
