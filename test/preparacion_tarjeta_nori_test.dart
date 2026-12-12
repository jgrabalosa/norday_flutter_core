import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:norday_flutter_core/models/cuarto_nori.dart';
import 'package:norday_flutter_core/services/arte_prendas_service.dart';
import 'package:norday_flutter_core/services/manifiesto_compartido.dart';
import 'package:norday_flutter_core/widgets/preparacion_tarjeta_nori.dart';

/// T-153a: lo que el cuarto de la postal carga antes de capturarla.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late CasillasCuarto casillas;
  late Directory carpeta;

  setUpAll(() async {
    casillas = await CasillasCuarto.cargar();
    carpeta = Directory.systemTemp.createTempSync('prep_tarjeta_nori');
  });
  tearDownAll(() => carpeta.deleteSync(recursive: true));

  setUp(reiniciarManifiestoParaTest);
  tearDown(reiniciarManifiestoParaTest);

  void manifiestoCon(Set<String> codigos) {
    final cuerpo = jsonEncode({
      'version': 1,
      'prendas': <String, dynamic>{},
      'objetos': {
        for (final c in codigos)
          c: {'imagen': 'objetos/$c.png', 'sitio': 'cama'},
      },
    });
    servicioManifiesto = () => ArtePrendasService(
      cliente: MockClient((_) async => http.Response(cuerpo, 200)),
      urlBase: 'https://servidor.test/api',
    );
  }

  Future<BuildContext> contexto(WidgetTester tester) async {
    late BuildContext ctx;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (c) {
            ctx = c;
            return const SizedBox();
          },
        ),
      ),
    );
    return ctx;
  }

  testWidgets('con la casa vacía no pide ficheros y llegan las casillas', (
    tester,
  ) async {
    final ctx = await contexto(tester);
    var llamadas = 0;
    final prep = await tester.runAsync(
      () => prepararTarjetaNori(
        ctx,
        casa: const {},
        cargarCasillas: () async => casillas,
        imagen: (_) async {
          llamadas++;
          return null;
        },
      ),
    );
    expect(llamadas, 0);
    expect(prep!.casillas, same(casillas));
    expect(prep.ficheros, isEmpty);
    expect(prep.mascaraCristal, isNull);
  });

  testWidgets('con dos piezas, solo entra la que llega', (tester) async {
    final ctx = await contexto(tester);
    manifiestoCon({'OBJ_A', 'OBJ_B'});
    final fichero = File('${carpeta.path}/a.png')..writeAsBytesSync([0]);
    final prep = await tester.runAsync(
      () => prepararTarjetaNori(
        ctx,
        casa: const {'cama': 'OBJ_A', 'alfombra': 'OBJ_B'},
        cargarCasillas: () async => casillas,
        imagen: (ruta) async => ruta.contains('OBJ_A') ? fichero : null,
      ),
    );
    expect(prep!.ficheros.keys, ['cama']);
    expect(prep.ficheros['cama'], fichero);
  });

  testWidgets('una pieza que tarda más que el plazo no entra y acaba', (
    tester,
  ) async {
    final ctx = await contexto(tester);
    manifiestoCon({'OBJ_A'});
    final fichero = File('${carpeta.path}/b.png')..writeAsBytesSync([0]);
    final prep = await tester.runAsync(
      () => prepararTarjetaNori(
        ctx,
        casa: const {'cama': 'OBJ_A'},
        cargarCasillas: () async => casillas,
        imagen: (_) async {
          await Future<void>.delayed(const Duration(milliseconds: 300));
          return fichero;
        },
        plazoPieza: const Duration(milliseconds: 20),
      ),
    );
    expect(prep!.ficheros, isEmpty);
    // Deja pasar la pieza lenta para no acabar con nada pendiente.
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 350)),
    );
  });

  testWidgets('un cargarCasillas que lanza da casillas null sin lanzar', (
    tester,
  ) async {
    final ctx = await contexto(tester);
    final prep = await tester.runAsync(
      () => prepararTarjetaNori(
        ctx,
        casa: const {},
        cargarCasillas: () async => throw StateError('roto'),
      ),
    );
    expect(prep!.casillas, isNull);
  });
}
