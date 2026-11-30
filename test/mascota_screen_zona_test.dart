import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:norday_flutter_core/l10n/norday_core_localizations.dart';
import 'package:norday_flutter_core/screens/mascota_screen.dart';
import 'package:norday_flutter_core/services/api_service_core.dart';
import 'package:norday_flutter_core/services/manifiesto_compartido.dart';
import 'package:norday_flutter_core/theme/casa_nori.dart';
import 'package:norday_flutter_core/theme/mascota_refresh.dart';
import 'package:norday_flutter_core/theme/prendas.dart';
import 'package:norday_flutter_core/theme/identidades_paleta.dart';
import 'package:norday_flutter_core/theme/progreso_dia.dart';
import 'package:norday_flutter_core/widgets/escena_nori.dart';
import 'package:norday_flutter_core/widgets/mascota_animada_viva.dart';
import 'package:norday_flutter_core/widgets/tarjeta_nori.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// T-065a1: la pantalla de Nori en modo zona (`disenoZona: true`). Vive en su
/// propio fichero, con su backend falso, para no tocar el de la pantalla de
/// hoy (`mascota_screen_test.dart`).

const _usuarioId = 7;

/// El backend que la pantalla pide: la mascota, el inventario (con comida) y
/// el saldo de puntos (`/gamificacion/saldo/<id>`).
class _Backend {
  int saldo = 42;

  /// Si es true, el saldo responde con un error.
  bool saldoCaido = false;

  Future<http.Response> responder(http.Request r) async {
    final ruta = r.url.toString().replaceFirst(ApiServiceCore.baseUrl, '');
    if (ruta == '/gamificacion/saldo/$_usuarioId' && saldoCaido) {
      return http.Response('', 500);
    }
    if (ruta == '/mascota/$_usuarioId') {
      return _json({
        'nombre': 'Pepa',
        'nivel': 2,
        'xpEnNivelActual': 5,
        'xpParaSiguienteNivel': 20,
        'fase': 'CRIA',
        'faseReal': 'CRIA',
        'animo': 'feliz',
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
    if (ruta == '/gamificacion/saldo/$_usuarioId') {
      return _json({'saldo': saldo});
    }
    return http.Response('', 404);
  }

  static http.Response _json(Object cuerpo) => http.Response(
    jsonEncode(cuerpo),
    200,
    headers: {'content-type': 'application/json; charset=utf-8'},
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  GoogleFonts.config.allowRuntimeFetching = false;

  late _Backend backend;
  final falso = MockClient((peticion) => backend.responder(peticion));
  http.runWithClient(() => ApiServiceCore.cliente, () => falso);

  final identidadInicial = identidadEquipadaNotifier.value;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    FlutterSecureStorage.setMockInitialValues({'token': 'tok'});
    aplicarPrendasEquipadas(const {});
    aplicarCasaEquipada(const {});
    aplicarIdentidadEquipada('TEMA_PROFUNDIDAD');
    limpiarProgresoDia();
    backend = _Backend();
  });

  tearDown(() {
    aplicarPrendasEquipadas(const {});
    aplicarCasaEquipada(const {});
    aplicarIdentidadEquipada(identidadInicial.codigo);
    limpiarProgresoDia();
    faseMascotaNotifier.value = null;
    reiniciarManifiestoParaTest();
  });

  /// Deja acabar las cargas y las transiciones. No `pumpAndSettle`: Nori
  /// respira en bucle.
  Future<void> asentar(WidgetTester tester) async {
    for (var i = 0; i < 5; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  /// Monta la pantalla, con las animaciones apagadas y restaurando la vista al
  /// acabar el test. Por defecto, 520 × 900: la fuente de los tests da a cada
  /// letra un ancho de 1 em, y en 360 la tarjeta y el panel no caben (ver el
  /// grupo de 360 × 640, que lo mide aparte).
  Future<void> montar(
    WidgetTester tester, {
    bool disenoZona = true,
    VoidCallback? alVerHabitos,
    Future<void> Function(DatosNori)? alCompartir,
    String idioma = 'es',
    Size pantalla = const Size(520, 900),
  }) async {
    tester.view.physicalSize = pantalla;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        locale: Locale(idioma),
        localizationsDelegates: NordayCoreLocalizations.localizationsDelegates,
        supportedLocales: NordayCoreLocalizations.supportedLocales,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(disableAnimations: true),
          child: child!,
        ),
        home: Scaffold(
          body: MascotaScreen(
            usuarioId: _usuarioId,
            embebida: true,
            disenoZona: disenoZona,
            alVerHabitos: alVerHabitos,
            alCompartir: alCompartir,
          ),
        ),
      ),
    );
    await asentar(tester);
  }

  group('con disenoZona: false, la pantalla de hoy', () {
    testWidgets('no hay escena y sale el botón de alimentar de siempre', (
      tester,
    ) async {
      await montar(tester, disenoZona: false);
      expect(find.byType(EscenaNori), findsNothing);
      expect(find.textContaining('Alimentar'), findsOneWidget);
    });
  });

  group('con disenoZona: true', () {
    testWidgets('escena, barra, panel y los cuatro botones', (tester) async {
      await montar(tester);
      expect(find.byType(EscenaNori), findsOneWidget);
      expect(find.text('Casa'), findsOneWidget);
      expect(find.text('Jardín'), findsOneWidget);
      expect(find.text('Pepa'), findsOneWidget);
      expect(find.text('Casa: 0 de 5 sitios'), findsOneWidget);
      expect(find.text('Comer'), findsOneWidget);
      expect(find.text('Vestir'), findsOneWidget);
      expect(find.text('Decorar'), findsOneWidget);
      expect(find.text('Tienda'), findsOneWidget);
    });

    testWidgets('el saldo de puntos sale de la barra', (tester) async {
      await montar(tester);
      expect(find.text('42'), findsOneWidget);
    });

    testWidgets('si el saldo falla, la pantalla sigue sin el número', (
      tester,
    ) async {
      backend.saldoCaido = true;
      await montar(tester);
      expect(find.text('42'), findsNothing);
      expect(find.text('Comer'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('el contador de la casa cuenta los sitios puestos', (
      tester,
    ) async {
      await montar(tester);
      aplicarCasaEquipada(const {'Fondo': 'FONDO_LLUVIA'});
      await tester.pump();
      expect(find.text('Casa: 1 de 5 sitios'), findsOneWidget);
    });

    testWidgets('tocar Jardín enseña «Pronto»', (tester) async {
      await montar(tester);
      await tester.tap(find.text('Jardín'));
      await tester.pump();
      expect(find.text('Pronto'), findsOneWidget);
    });

    testWidgets('Comer, Vestir y Decorar aún no están encendidos', (
      tester,
    ) async {
      await montar(tester);
      for (final texto in ['Comer', 'Vestir', 'Decorar']) {
        final boton = tester.widget<OutlinedButton>(
          find.ancestor(
            of: find.text(texto),
            matching: find.byType(OutlinedButton),
          ),
        );
        expect(boton.onPressed, isNull, reason: texto);
      }
    });

    testWidgets('el botón de compartir sale en la barra con alCompartir', (
      tester,
    ) async {
      await montar(tester, alCompartir: (_) async {});
      expect(find.byTooltip('Compartir a Nori'), findsOneWidget);
    });

    testWidgets('sin alCompartir no sale el botón de compartir', (
      tester,
    ) async {
      await montar(tester);
      expect(find.byTooltip('Compartir a Nori'), findsNothing);
    });

    testWidgets('Nori es la de siempre, con la reacción y el toque', (
      tester,
    ) async {
      await montar(tester);
      final nori = tester.widget<MascotaAnimadaViva>(
        find.byType(MascotaAnimadaViva),
      );
      expect(nori.vestida, isTrue);
      expect(nori.permiteToque, isTrue);
      expect(nori.reaccion, isNotNull);
    });
  });

  group('la tarjeta del momento', () {
    /// Lo que pone la tarjeta en español, en cada identidad.
    const textos = {
      'TEMA_PROFUNDIDAD': (
        sinEmpezar:
            'Nori mira el cielo: tu constelación de hoy aún está a oscuras.',
        completa: '¡Constelación completa! Nori no para de mirarla.',
        medias1:
            'Nori ha contado las estrellas de tu constelación: ¡falta una!',
        mediasN: 'Nori ha contado las estrellas de tu constelación: ¡faltan 2!',
      ),
      'TEMA_NEOTOKYO_PLUS': (
        sinEmpezar: 'Nori espera en la ventana: la ciudad aún está apagada.',
        completa: '¡Toda la ciudad encendida! Nori está que no cabe en sí.',
        medias1: 'Nori ha visto encenderse otra ventana. ¡Falta una!',
        mediasN: 'Nori ha visto encenderse otra ventana. ¡Faltan 2!',
      ),
      'TEMA_DULCE': (
        sinEmpezar: 'Nori ha dejado el jarrón listo para el ramo de hoy.',
        completa: '¡Ramo completo! Nori lo ha puesto en la ventana.',
        medias1: 'Nori ha puesto otra flor en el ramo. ¡Falta una!',
        mediasN: 'Nori ha puesto otra flor en el ramo. ¡Faltan 2!',
      ),
    };

    for (final e in textos.entries) {
      final t = e.value;
      testWidgets('${e.key}: sin empezar, a medias (1 y 2) y completa', (
        tester,
      ) async {
        aplicarIdentidadEquipada(e.key);
        publicarProgresoDia(hechos: 0, total: 3, fecha: DateTime(2026, 11, 30));
        await montar(tester, alVerHabitos: () {});
        expect(find.text(t.sinEmpezar), findsOneWidget);

        publicarProgresoDia(hechos: 2, total: 3, fecha: DateTime(2026, 11, 30));
        await tester.pump();
        expect(find.text(t.medias1), findsOneWidget);

        publicarProgresoDia(hechos: 1, total: 3, fecha: DateTime(2026, 11, 30));
        await tester.pump();
        expect(find.text(t.mediasN), findsOneWidget);

        publicarProgresoDia(hechos: 3, total: 3, fecha: DateTime(2026, 11, 30));
        await tester.pump();
        expect(find.text(t.completa), findsOneWidget);
      });
    }

    testWidgets('sin hábitos, su texto', (tester) async {
      publicarProgresoDia(hechos: 0, total: 0, fecha: DateTime(2026, 11, 30));
      await montar(tester);
      expect(
        find.text('Hoy no tienes hábitos. Nori descansa contigo.'),
        findsOneWidget,
      );
    });

    testWidgets(
      '«Ver mis hábitos» llama a alVerHabitos sin empezar y a medias',
      (tester) async {
        var veces = 0;
        publicarProgresoDia(hechos: 0, total: 3, fecha: DateTime(2026, 11, 30));
        await montar(tester, alVerHabitos: () => veces++);
        await tester.tap(find.text('Ver mis hábitos'));
        await tester.pump();
        expect(veces, 1);

        publicarProgresoDia(hechos: 1, total: 3, fecha: DateTime(2026, 11, 30));
        await tester.pump();
        expect(find.text('Ver mis hábitos'), findsOneWidget);
      },
    );

    testWidgets('sin alVerHabitos, el botón no sale', (tester) async {
      publicarProgresoDia(hechos: 0, total: 3, fecha: DateTime(2026, 11, 30));
      await montar(tester);
      expect(find.text('Ver mis hábitos'), findsNothing);
    });

    testWidgets(
      'completa o sin hábitos: solo «Luego», nunca «Ver mis hábitos»',
      (tester) async {
        publicarProgresoDia(hechos: 3, total: 3, fecha: DateTime(2026, 11, 30));
        await montar(tester, alVerHabitos: () {});
        expect(find.text('Ver mis hábitos'), findsNothing);
        expect(find.text('Luego'), findsOneWidget);
      },
    );

    testWidgets('«Luego» la recoge; vuelve cuando cambia el progreso', (
      tester,
    ) async {
      publicarProgresoDia(hechos: 1, total: 3, fecha: DateTime(2026, 11, 30));
      await montar(tester, alVerHabitos: () {});
      expect(find.textContaining('¡faltan 2!'), findsOneWidget);

      await tester.tap(find.text('Luego'));
      await tester.pump();
      expect(find.textContaining('¡faltan 2!'), findsNothing);

      // El mismo valor no la devuelve; uno distinto, sí.
      publicarProgresoDia(hechos: 1, total: 3, fecha: DateTime(2026, 11, 30));
      await tester.pump();
      expect(find.textContaining('¡faltan 2!'), findsNothing);

      publicarProgresoDia(hechos: 2, total: 3, fecha: DateTime(2026, 11, 30));
      await tester.pump();
      expect(find.textContaining('falta una'), findsOneWidget);
    });
  });

  group('en 360 × 640, en las tres identidades', () {
    for (final codigo in [
      'TEMA_PROFUNDIDAD',
      'TEMA_NEOTOKYO_PLUS',
      'TEMA_DULCE',
    ]) {
      for (final caso in const [
        (hechos: 0, total: 3),
        (hechos: 1, total: 3),
        (hechos: 3, total: 3),
        (hechos: 0, total: 0),
      ]) {
        testWidgets('$codigo con ${caso.hechos} de ${caso.total}, sin '
            'excepciones ni desbordes', (tester) async {
          aplicarIdentidadEquipada(codigo);
          publicarProgresoDia(
            hechos: caso.hechos,
            total: caso.total,
            fecha: DateTime(2026, 11, 30),
          );
          aplicarCasaEquipada(const {'Fondo': 'FONDO_ATARDECER'});
          await montar(
            tester,
            alVerHabitos: () {},
            alCompartir: (_) async {},
            pantalla: const Size(360, 640),
          );
          expect(tester.takeException(), isNull);
          expect(find.byType(EscenaNori), findsOneWidget);
        });
      }
    }
  });
}
