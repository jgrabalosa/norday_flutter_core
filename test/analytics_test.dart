import 'package:flutter_test/flutter_test.dart';
import 'package:norday_flutter_core/services/analytics_service.dart';

/// En los tests Firebase no está inicializado, así que cualquier llamada real
/// a Analytics falla. Es justo el caso que estos métodos no pueden dejar
/// escapar: quien los llama lo hace dentro de su propio try.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('login no lanza aunque Firebase falle', () async {
    await expectLater(AnalyticsCore.login(1), completes);
  });

  test('ayudaAbierta manda ayuda_abierta con el id', () async {
    final enviados = <(String, Map<String, Object>)>[];
    final original = AnalyticsCore.enviarEvento;
    addTearDown(() => AnalyticsCore.enviarEvento = original);
    AnalyticsCore.enviarEvento = (n, p) async => enviados.add((n, p));

    await AnalyticsCore.ayudaAbierta('tienda');

    expect(enviados, hasLength(1));
    expect(enviados.single.$1, 'ayuda_abierta');
    expect(enviados.single.$2, {'ayuda': 'tienda'});
  });

  test('ayudaAbierta no lanza aunque Firebase falle', () async {
    await expectLater(AnalyticsCore.ayudaAbierta('tienda'), completes);
  });

  test('pistaVista manda pista_vista con la pista', () async {
    final enviados = <(String, Map<String, Object>)>[];
    final original = AnalyticsCore.enviarEvento;
    addTearDown(() => AnalyticsCore.enviarEvento = original);
    AnalyticsCore.enviarEvento = (n, p) async => enviados.add((n, p));

    await AnalyticsCore.pistaVista('tienda');

    expect(enviados, hasLength(1));
    expect(enviados.single.$1, 'pista_vista');
    expect(enviados.single.$2, {'pista': 'tienda'});
  });

  test('pistaVista no lanza aunque Firebase falle', () async {
    await expectLater(AnalyticsCore.pistaVista('tienda'), completes);
  });

  test('avisoActualizacion manda aviso_actualizacion con el paso', () async {
    final enviados = <(String, Map<String, Object>)>[];
    final original = AnalyticsCore.enviarEvento;
    addTearDown(() => AnalyticsCore.enviarEvento = original);
    AnalyticsCore.enviarEvento = (n, p) async => enviados.add((n, p));

    await AnalyticsCore.avisoActualizacion('ofrecida');

    expect(enviados.single.$1, 'aviso_actualizacion');
    expect(enviados.single.$2, {'paso': 'ofrecida'});
  });

  test('avisoActualizacion no lanza aunque Firebase falle', () async {
    await expectLater(AnalyticsCore.avisoActualizacion('ofrecida'), completes);
  });

  test('registro no lanza aunque Firebase falle', () async {
    await expectLater(AnalyticsCore.registro(1), completes);
  });

  group('embudo (T-107j)', () {
    final enviados = <(String, Map<String, Object>)>[];
    final ids = <String>[];
    final originalEnviar = AnalyticsCore.enviarEvento;
    final originalFijar = AnalyticsCore.fijarUsuario;

    setUp(() {
      enviados.clear();
      ids.clear();
      AnalyticsCore.enviarEvento = (n, p) async => enviados.add((n, p));
      AnalyticsCore.fijarUsuario = (id) async => ids.add(id);
    });

    tearDown(() {
      AnalyticsCore.enviarEvento = originalEnviar;
      AnalyticsCore.fijarUsuario = originalFijar;
    });

    test(
      'login: evento con metodo (correo por defecto) y fija el id',
      () async {
        await AnalyticsCore.login(7);
        await AnalyticsCore.login(7, metodo: 'google');

        expect(ids, ['7', '7']);
        expect(enviados[0].$1, 'login');
        expect(enviados[0].$2, {'metodo': 'correo'});
        expect(enviados[1].$2, {'metodo': 'google'});
      },
    );

    test(
      'registro: metodo y desde_invitado como si/no, y fija el id',
      () async {
        await AnalyticsCore.registro(7);
        await AnalyticsCore.registro(7, metodo: 'google', desdeInvitado: true);

        expect(ids, ['7', '7']);
        expect(enviados[0].$1, 'registro_completado');
        expect(enviados[0].$2, {'metodo': 'correo', 'desde_invitado': 'no'});
        expect(enviados[1].$2, {'metodo': 'google', 'desde_invitado': 'si'});
      },
    );

    test(
      'invitadoCreado: invitado_creado sin parámetros y fija el id',
      () async {
        await AnalyticsCore.invitadoCreado(9);

        expect(ids, ['9']);
        expect(enviados.single.$1, 'invitado_creado');
        expect(enviados.single.$2, isEmpty);
      },
    );

    test('no lanzan si enviarEvento lanza', () async {
      AnalyticsCore.enviarEvento = (n, p) async => throw Exception('x');
      await expectLater(AnalyticsCore.login(1), completes);
      await expectLater(AnalyticsCore.registro(1), completes);
      await expectLater(AnalyticsCore.invitadoCreado(1), completes);
    });

    test('no lanzan si fijarUsuario lanza', () async {
      AnalyticsCore.fijarUsuario = (id) async => throw Exception('x');
      await expectLater(AnalyticsCore.login(1), completes);
      await expectLater(AnalyticsCore.registro(1), completes);
      await expectLater(AnalyticsCore.invitadoCreado(1), completes);
    });
  });
}
