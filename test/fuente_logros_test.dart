import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:norday_flutter_core/models/logros_progreso.dart';
import 'package:norday_flutter_core/services/api_error.dart';
import 'package:norday_flutter_core/services/api_service_core.dart';
import 'package:norday_flutter_core/services/fuente_logros.dart';

late Future<http.Response> Function(http.Request) responder;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final falso = MockClient((peticion) => responder(peticion));
  http.runWithClient(() => ApiServiceCore.cliente, () => falso);

  late List<String> pedidas;

  setUp(() {
    pedidas = [];
  });

  Future<http.Response> Function(http.Request) por(
    Map<String, http.Response> rutas,
  ) => (p) async {
    pedidas.add(p.url.path + (p.url.hasQuery ? '?${p.url.query}' : ''));
    for (final e in rutas.entries) {
      if (pedidas.last.endsWith(e.key)) return e.value;
    }
    return http.Response('no', 500);
  };

  group('catálogo', () {
    test('200: el catálogo por usuario', () async {
      responder = por({
        '/catalogo/usuario/7': http.Response(
          '[{"codigo":"A","serie":"S"}]',
          200,
        ),
      });
      final r = await FuenteLogros.api.catalogo(7);
      expect(r.single['serie'], 'S');
      expect(pedidas, ['/api/gamificacion/logros/catalogo/usuario/7']);
    });

    test('404: cae al catálogo de siempre', () async {
      responder = por({
        '/catalogo/usuario/7': http.Response('nada', 404),
        '/catalogo?todos=true': http.Response('[{"codigo":"VIEJO"}]', 200),
      });
      final r = await FuenteLogros.api.catalogo(7);
      expect(r.single['codigo'], 'VIEJO');
      expect(pedidas, hasLength(2));
      expect(pedidas.last, endsWith('/catalogo?todos=true'));
    });

    test('500: lanza', () async {
      responder = por({'/catalogo/usuario/7': http.Response('mal', 500)});
      await expectLater(
        FuenteLogros.api.catalogo(7),
        throwsA(
          isA<ApiException>().having((e) => e.codigoEstado, 'código', 500),
        ),
      );
      expect(pedidas, hasLength(1));
    });
  });

  group('progreso', () {
    test('200: la lista', () async {
      responder = por({
        '/progreso/7': http.Response(
          '[{"serie":"S","app":"habitos","valor":1,"medalla":null,'
          '"siguiente":null}]',
          200,
        ),
      });
      final r = await FuenteLogros.api.progreso(7);
      expect(r, isA<List<ProgresoSerie>>());
      expect(r!.single.serie, 'S');
      expect(r.single.completa, isTrue);
    });

    test('404: null', () async {
      responder = por({'/progreso/7': http.Response('nada', 404)});
      expect(await FuenteLogros.api.progreso(7), isNull);
    });

    test('500: null', () async {
      responder = por({'/progreso/7': http.Response('mal', 500)});
      expect(await FuenteLogros.api.progreso(7), isNull);
    });
  });
}
