import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:norday_flutter_core/l10n/norday_core_localizations.dart';
import 'package:norday_flutter_core/screens/mascota_screen.dart';
import 'package:norday_flutter_core/screens/recetario_screen.dart';
import 'package:norday_flutter_core/services/analytics_service.dart';
import 'package:norday_flutter_core/services/api_service_core.dart';
import 'package:norday_flutter_core/theme/casa_nori.dart';
import 'package:norday_flutter_core/theme/estado_comida.dart';
import 'package:norday_flutter_core/theme/identidades_paleta.dart';
import 'package:norday_flutter_core/theme/mascota_refresh.dart';
import 'package:norday_flutter_core/theme/paleta_cuarto.dart';
import 'package:norday_flutter_core/theme/prendas.dart';
import 'package:norday_flutter_core/theme/progreso_dia.dart';
import 'package:norday_flutter_core/services/manifiesto_compartido.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// T-108b: la primera vez que Nori come algo (tarjetita flotante y evento) y la
/// entrada al recetario desde la hoja Comer.
const _usuarioId = 7;

http.Response _json(Object cuerpo) => http.Response(
  jsonEncode(cuerpo),
  200,
  headers: {'content-type': 'application/json; charset=utf-8'},
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  GoogleFonts.config.allowRuntimeFetching = false;

  var primeraVez = true;
  var recetarioCaido = false;
  final falso = MockClient((r) async {
    final ruta = r.url.toString().replaceFirst(ApiServiceCore.baseUrl, '');
    if (ruta == '/mascota/$_usuarioId') {
      return _json({
        'nombre': 'Pepa',
        'nivel': 2,
        'xpEnNivelActual': 5,
        'xpParaSiguienteNivel': 20,
        'fase': 'CRIA',
        'faseReal': 'CRIA',
        'animo': 'feliz',
        'comidasHoy': 0,
        'comidasMaxDia': 3,
      });
    }
    if (ruta == '/gamificacion/productos/usuario/$_usuarioId') {
      return _json([
        {
          'cantidad': 3,
          'producto': {
            'productoId': 1,
            'codigo': 'COMIDA_BASICA',
            'nombre': 'Comida',
            'categoria': 'Consumible',
          },
        },
      ]);
    }
    if (ruta == '/gamificacion/saldo/$_usuarioId') return _json({'saldo': 42});
    if (ruta == '/gamificacion/productos/catalogo') return _json([]);
    if (ruta == '/gamificacion/recetario/$_usuarioId') {
      if (recetarioCaido) return http.Response('', 500);
      return _json([
        for (var i = 0; i < 6; i++)
          {
            'codigo': 'COMIDA_$i',
            'nombre': 'Comida $i',
            'probada': i < 2,
            'primeraVez': i < 2 ? '2026-12-03T12:00:00Z' : null,
            'veces': i < 2 ? 3 : 0,
            'aLaVenta': true,
          },
      ]);
    }
    if (r.method == 'POST' &&
        ruta.startsWith('/gamificacion/productos/usar/')) {
      return _json({
        'codigoConsumido': 'COMIDA_BASICA',
        'subioNivel': false,
        'nivelNuevo': 0,
        'xpGanada': 0,
        'primeraVez': primeraVez,
      });
    }
    return http.Response('', 404);
  });
  http.runWithClient(() => ApiServiceCore.cliente, () => falso);

  final eventos = <(String, Map<String, Object>)>[];
  final enviarOriginal = AnalyticsCore.enviarEvento;
  final identidadInicial = identidadEquipadaNotifier.value;

  setUp(() {
    primeraVez = true;
    recetarioCaido = false;
    eventos.clear();
    SharedPreferences.setMockInitialValues({});
    FlutterSecureStorage.setMockInitialValues({'token': 'tok'});
    AnalyticsCore.enviarEvento = (n, p) async => eventos.add((n, p));
    aplicarPrendasEquipadas(const {});
    aplicarCasaEquipada(const {});
    aplicarIdentidadEquipada('TEMA_PROFUNDIDAD');
    limpiarProgresoDia();
  });

  tearDown(() {
    AnalyticsCore.enviarEvento = enviarOriginal;
    aplicarPrendasEquipadas(const {});
    aplicarCasaEquipada(const {});
    aplicarIdentidadEquipada(identidadInicial.codigo);
    limpiarProgresoDia();
    faseMascotaNotifier.value = null;
    reiniciarManifiestoParaTest();
    reiniciarEstadoComidaParaTest();
  });

  Future<void> asentar(WidgetTester tester) async {
    for (var i = 0; i < 5; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  Future<void> abrirComer(WidgetTester tester) async {
    tester.view.physicalSize = const Size(520, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('es'),
        localizationsDelegates: NordayCoreLocalizations.localizationsDelegates,
        supportedLocales: NordayCoreLocalizations.supportedLocales,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(disableAnimations: true),
          child: child!,
        ),
        home: const Scaffold(
          body: MascotaScreen(
            usuarioId: _usuarioId,
            embebida: true,
            disenoZona: true,
          ),
        ),
      ),
    );
    await asentar(tester);
    await tester.tap(find.text('Comer'));
    await tester.pump(const Duration(milliseconds: 400));
    await asentar(tester);
  }

  Future<void> comer(WidgetTester tester) async {
    await tester.tap(find.byKey(const ValueKey('tarjeta_COMIDA_BASICA')));
    await masticar(tester);
  }

  testWidgets('comer con primeraVez: true enseña la tarjetita y manda '
      'recetario_nueva', (tester) async {
    await abrirComer(tester);
    await comer(tester);

    expect(find.text('¡Nuevo en el libro de comidas!'), findsOneWidget);
    expect(
      find.text('Las bayas del bosque saben a paseo largo.'),
      findsOneWidget,
    );
    expect(eventos.where((e) => e.$1 == 'recetario_nueva').map((e) => e.$2), [
      {'comida': 'COMIDA_BASICA'},
    ]);
  });

  testWidgets('la tarjetita va con la paleta del cuarto, no con la identidad '
      '(D-107)', (tester) async {
    aplicarIdentidadEquipada('TEMA_PROFUNDIDAD');
    await abrirComer(tester);
    await comer(tester);

    final tarjeta = find.byKey(const ValueKey('tarjeta_recetario_nuevo'));
    final caja = tester.widget<DecoratedBox>(
      find.descendant(of: tarjeta, matching: find.byType(DecoratedBox)).first,
    );
    final deco = caja.decoration as BoxDecoration;
    expect(deco.color, PaletaCuarto.cremaOpaca);
    expect((deco.border as Border).top.color, PaletaCuarto.borde);
    expect(deco.borderRadius, BorderRadius.circular(PaletaCuarto.radio));
    final titulo = tester.widget<Text>(
      find.text('¡Nuevo en el libro de comidas!'),
    );
    expect(titulo.style?.color, PaletaCuarto.tinta);
  });

  testWidgets('tocar la tarjetita abre el recetario', (tester) async {
    await abrirComer(tester);
    await comer(tester);
    await tester.tap(find.text('¡Nuevo en el libro de comidas!'));
    await asentar(tester);
    expect(find.byType(RecetarioScreen), findsOneWidget);
  });

  testWidgets('la tarjetita cuelga bajo la barra del cuarto y queda encima '
      'de la hoja Comer abierta (T-133)', (tester) async {
    await abrirComer(tester);
    await comer(tester);

    final tarjeta = find.byKey(const ValueKey('tarjeta_recetario_nuevo'));
    expect(tarjeta.hitTestable(), findsOneWidget);
    // La barra lleva el nombre de Nori: la tarjetita empieza por debajo.
    final barra = tester.getRect(find.text('Pepa').first);
    expect(tester.getRect(tarjeta).top, greaterThan(barra.bottom));
  });

  testWidgets('la tarjetita queda bajo la barra desplegada (T-154b)', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({
      MascotaScreen.claveBarraDesplegada: true,
    });
    await abrirComer(tester);
    await comer(tester);

    final tarjeta = find.byKey(const ValueKey('tarjeta_recetario_nuevo'));
    expect(find.text('Nivel 2'), findsOneWidget);
    expect(tarjeta.hitTestable(), findsOneWidget);
    expect(
      tester.getRect(tarjeta).top,
      greaterThan(tester.getRect(find.text('Nivel 2')).bottom),
    );
  });

  testWidgets('si se despliega la barra con la tarjetita, sigue debajo '
      '(T-154b)', (tester) async {
    await abrirComer(tester);
    await comer(tester);

    final tarjeta = find.byKey(const ValueKey('tarjeta_recetario_nuevo'));
    final antes = tester.getRect(tarjeta).top;
    await tester.tap(find.text('Pepa').first);
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text('Nivel 2'), findsOneWidget);
    expect(tarjeta.hitTestable(), findsOneWidget);
    final despues = tester.getRect(tarjeta).top;
    expect(despues, greaterThan(antes));
    expect(despues, greaterThan(tester.getRect(find.text('Nivel 2')).bottom));
  });

  testWidgets('con primeraVez: false no sale nada nuevo', (tester) async {
    primeraVez = false;
    await abrirComer(tester);
    await comer(tester);

    expect(find.text('¡Nuevo en el libro de comidas!'), findsNothing);
    expect(eventos.where((e) => e.$1 == 'recetario_nueva'), isEmpty);
  });

  testWidgets('la fila del libro de comidas enseña «2 de 6» y al tocarla '
      'abre el libro (T-205)', (tester) async {
    await abrirComer(tester);
    final fila = find.byKey(const ValueKey('hoja_libro_comidas'));
    expect(fila, findsOneWidget);
    expect(
      find.descendant(of: fila, matching: find.text('2 de 6')),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey('boton_recetario')), findsNothing);

    await tester.ensureVisible(fila);
    await tester.tap(fila);
    await asentar(tester);
    expect(find.byType(RecetarioScreen), findsOneWidget);
  });

  testWidgets('si el recetario falla, la fila del libro sale sin lo probado', (
    tester,
  ) async {
    recetarioCaido = true;
    await abrirComer(tester);
    final fila = find.byKey(const ValueKey('hoja_libro_comidas'));
    expect(fila, findsOneWidget);
    expect(
      find.descendant(
        of: fila,
        matching: find.textContaining(RegExp(r'\d+ de \d+')),
      ),
      findsNothing,
    );
  });
}

/// Da tiempo a que Nori coma (las caras de comer, unos 2 s) y reaccione: la
/// frase y las partículas salen después de masticar (marketing, 10-dic).
Future<void> masticar(WidgetTester tester) async {
  await tester.pump(const Duration(milliseconds: 300));
  await tester.pump(const Duration(milliseconds: 2100));
}
