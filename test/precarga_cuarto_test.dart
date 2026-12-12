import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:norday_flutter_core/models/manifiesto_arte.dart';
import 'package:norday_flutter_core/norday_flutter_core.dart';
import 'package:norday_flutter_core/services/arte_prendas_service.dart';
import 'package:norday_flutter_core/services/manifiesto_compartido.dart';

/// T-241: `precargarCuarto` deja en la caché común los ficheros de la casa y
/// de las prendas puestas.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const casa = {'ventana': 'OBJETO_VENTANA_Y'};
  const prendas = {'Cabeza': 'PRENDA_GORRO'};

  setUp(() {
    servicioManifiesto = () => throw StateError('sin servicio');
    manifiestoArteNotifier.value = ManifiestoArte.fromJson({
      'version': 1,
      'objetos': {
        'OBJETO_VENTANA_Y': {
          'sitio': 'ventana',
          'imagen': 'objetos/ventana_y.webp',
        },
      },
      'prendas': {
        'PRENDA_GORRO': {
          'sitio': 'cabeza',
          'fases': ['cria'],
          'imagenes': {'cria': 'prendas/gorro_cria.webp'},
        },
      },
    });
    faseMascotaNotifier.value = 'CRIA';
    aplicarCasaEquipada(casa);
    aplicarPrendasEquipadas(prendas);
  });

  tearDown(() {
    aplicarCasaEquipada(const {});
    aplicarPrendasEquipadas(const {});
    faseMascotaNotifier.value = null;
    ArtePrendasService.vaciarEncontradas();
    reiniciarManifiestoParaTest();
  });

  Future<BuildContext> montar(WidgetTester tester) async {
    late BuildContext contexto;
    await tester.pumpWidget(
      Builder(
        builder: (c) {
          contexto = c;
          return const SizedBox();
        },
      ),
    );
    return contexto;
  }

  testWidgets('deja en la caché común la casa puesta y las prendas', (
    tester,
  ) async {
    final carpeta = Directory.systemTemp.createTempSync('precarga_');
    addTearDown(() => carpeta.deleteSync(recursive: true));
    final pedidas = <String>[];
    final contexto = await montar(tester);

    await tester.runAsync(
      () => precargarCuarto(
        contexto,
        usuarioId: 1,
        imagen: (ruta) async {
          pedidas.add(ruta);
          return File('${carpeta.path}/${ruta.replaceAll('/', '_')}')
            ..writeAsBytesSync(const [0, 1, 2]);
        },
      ),
    );

    final servicio = ArtePrendasService();
    expect(servicio.imagenYaEncontrada('objetos/ventana_y.webp'), isNotNull);
    expect(servicio.imagenYaEncontrada('prendas/gorro_cria.webp'), isNotNull);
    expect(pedidas.toSet(), {
      'objetos/ventana_y.webp',
      'prendas/gorro_cria.webp',
    });
  });

  testWidgets('una segunda llamada en marcha no pide dos veces', (
    tester,
  ) async {
    final carpeta = Directory.systemTemp.createTempSync('precarga_');
    addTearDown(() => carpeta.deleteSync(recursive: true));
    final pedidas = <String>[];
    final contexto = await montar(tester);
    Future<File?> imagen(String ruta) async {
      pedidas.add(ruta);
      await Future<void>.delayed(const Duration(milliseconds: 20));
      return File('${carpeta.path}/${ruta.replaceAll('/', '_')}')
        ..writeAsBytesSync(const [0, 1, 2]);
    }

    await tester.runAsync(() async {
      final a = precargarCuarto(contexto, usuarioId: 1, imagen: imagen);
      final b = precargarCuarto(contexto, usuarioId: 1, imagen: imagen);
      expect(identical(a, b), isTrue);
      await Future.wait([a, b]);
    });

    expect(pedidas.length, 2);
  });

  testWidgets('nunca lanza, aunque la imagen falle', (tester) async {
    final contexto = await montar(tester);
    await tester.runAsync(
      () => precargarCuarto(
        contexto,
        usuarioId: 2,
        imagen: (_) async => throw StateError('sin red'),
      ),
    );
    expect(
      ArtePrendasService().imagenYaEncontrada('objetos/ventana_y.webp'),
      isNull,
    );
  });
}
