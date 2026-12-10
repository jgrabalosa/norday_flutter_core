import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:norday_flutter_core/norday_flutter_core.dart';
import 'package:norday_flutter_core/models/manifiesto_arte.dart';
import 'package:norday_flutter_core/services/manifiesto_compartido.dart';
import 'package:norday_flutter_core/services/retrato_widget_nori.dart';
import 'package:norday_flutter_core/theme/capas_nori.dart';

/// El retrato de Nori del widget (T-009i): la decisión de capas, el recorte
/// común y cuándo se dibuja.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const gorro = PrendaArte(
    sitio: 'cabeza',
    fases: ['cria'],
    subidaBrote: {'cria': 24},
    imagenes: {'cria': 'prendas/gorro_cria.webp'},
  );
  const traje = PrendaArte(
    sitio: 'cuerpo',
    fases: ['cria'],
    imagenes: {'cria': 'prendas/traje_cria.webp'},
  );
  const casco = PrendaArte(
    sitio: 'cabeza',
    fases: ['cria'],
    oculta: ['brote'],
    imagenes: {'cria': 'prendas/casco_cria.webp'},
  );
  const manifiesto = ManifiestoArte(
    version: 1,
    prendas: {'GORRO': gorro, 'TRAJE': traje, 'CASCO': casco},
  );

  group('capasNori', () {
    test(
      'las caras de comer usan la ropa de «sonriente» y su propio cuerpo',
      () {
        const conEstado = PrendaArte(
          sitio: 'cabeza',
          fases: ['cria'],
          imagenes: {'cria_sonriente': 'prendas/gorro_cria_sonriente.webp'},
        );
        const m = ManifiestoArte(version: 1, prendas: {'GORRO_E': conEstado});
        final c = capasNori(
          fase: 'CRIA',
          estado: estadoComiendoBocado,
          puestas: const {'Cabeza': 'GORRO_E'},
          manifiesto: m,
        );
        expect(c.prendas.map((p) => p.ruta), [
          'prendas/gorro_cria_sonriente.webp',
        ]);
        expect(
          c.cuerpo,
          assetCuerpoMascota(fase: 'CRIA', estado: estadoComiendoBocado),
        );
      },
    );

    test('sin prendas devuelve el dibujo de siempre', () {
      final c = capasNori(
        fase: 'CRIA',
        estado: 'feliz',
        puestas: const {},
        manifiesto: manifiesto,
      );
      expect(c.cuerpo, assetMascota(fase: 'CRIA', estado: 'feliz'));
      expect(c.prendas, isEmpty);
      expect(c.brote, isNull);
      expect(c.subida, 0);
    });

    test('Cuerpo y Cabeza, en su orden, con el cuerpo canónico y el brote', () {
      final c = capasNori(
        fase: 'CRIA',
        estado: 'feliz',
        puestas: const {'Cabeza': 'GORRO', 'Cuerpo': 'TRAJE'},
        manifiesto: manifiesto,
      );
      expect(c.prendas.map((p) => p.sitio), ['Cuerpo', 'Cabeza']);
      expect(c.prendas.map((p) => p.codigo), ['TRAJE', 'GORRO']);
      expect(c.prendas.map((p) => p.ruta), [
        'prendas/traje_cria.webp',
        'prendas/gorro_cria.webp',
      ]);
      expect(c.cuerpo, assetCuerpoMascota(fase: 'CRIA', estado: 'feliz'));
      expect(c.brote, assetBroteMascota(fase: 'CRIA', estado: 'feliz'));
    });

    test('una prenda que oculta el brote lo quita', () {
      final c = capasNori(
        fase: 'CRIA',
        estado: 'feliz',
        puestas: const {'Cabeza': 'CASCO'},
        manifiesto: manifiesto,
      );
      expect(c.prendas, hasLength(1));
      expect(c.brote, isNull);
    });

    test('la subida del brote es la de la fase', () {
      final c = capasNori(
        fase: 'CRIA',
        estado: 'feliz',
        puestas: const {'Cabeza': 'GORRO'},
        manifiesto: manifiesto,
      );
      expect(c.subida, 24);
    });

    test('una prenda que no es de esa fase no toca', () {
      final c = capasNori(
        fase: 'ADULTO',
        estado: 'feliz',
        puestas: const {'Cabeza': 'GORRO'},
        manifiesto: manifiesto,
      );
      expect(c.prendas, isEmpty);
      expect(c.cuerpo, assetMascota(fase: 'ADULTO', estado: 'feliz'));
    });

    test('con `disponible`, lo que no llegó no cuenta ni oculta el brote', () {
      final c = capasNori(
        fase: 'CRIA',
        estado: 'feliz',
        puestas: const {'Cabeza': 'CASCO'},
        manifiesto: manifiesto,
        disponible: (_) => false,
      );
      expect(c.prendas, isEmpty);
      expect(c.brote, isNull); // sin prendas: el dibujo de siempre
    });
  });

  group('cajaComun', () {
    Uint8List imagen(int lado, List<(int, int)> pintados) {
      final b = Uint8List(lado * lado * 4);
      for (final (x, y) in pintados) {
        b[(y * lado + x) * 4 + 3] = 255;
      }
      return b;
    }

    test('contiene lo visible de las dos, cuadrada y con margen', () {
      // A: x 20..39, y 40..49 · B: x 30..59, y 45..54 → unión x 20..59, y 40..54.
      final a = imagen(100, [(20, 40), (39, 49)]);
      final b = imagen(100, [(30, 45), (59, 54)]);
      final caja = RetratoWidgetNori.cajaComun(
        rgba: [a, b],
        ancho: 100,
        alto: 100,
      );
      // Lado mayor 40 → 40 * 1.08 = 43.2 → 44.
      expect(caja.lado, 44);
      expect(caja.x, lessThanOrEqualTo(20));
      expect(caja.x + caja.lado, greaterThanOrEqualTo(60));
      expect(caja.y, lessThanOrEqualTo(40));
      expect(caja.y + caja.lado, greaterThanOrEqualTo(55));
      // Centrada sobre la unión (40, 47.5).
      expect(caja.x + caja.lado / 2, closeTo(40, 1));
      expect(caja.y + caja.lado / 2, closeTo(47.5, 1));
    });

    test('no se sale del lienzo', () {
      final a = imagen(100, [(0, 0), (99, 10)]);
      final caja = RetratoWidgetNori.cajaComun(
        rgba: [a],
        ancho: 100,
        alto: 100,
      );
      expect(caja.lado, 100);
      expect(caja.x, 0);
      expect(caja.y, 0);

      final b = imagen(100, [(0, 0), (9, 9)]);
      final c2 = RetratoWidgetNori.cajaComun(rgba: [b], ancho: 100, alto: 100);
      expect(c2.x, greaterThanOrEqualTo(0));
      expect(c2.y, greaterThanOrEqualTo(0));
      expect(c2.x + c2.lado, lessThanOrEqualTo(100));
    });

    test('el alfa bajo no cuenta y sin nada visible es el lienzo entero', () {
      final b = Uint8List(10 * 10 * 4);
      b[3] = 8; // en el umbral: no cuenta
      final caja = RetratoWidgetNori.cajaComun(rgba: [b], ancho: 10, alto: 10);
      expect(caja, (x: 0, y: 0, lado: 10));
    });
  });

  group('WidgetNori y el retrato', () {
    late Map<String, Object?> guardado;
    late int repintados;
    late int composiciones;
    late bool falla;
    late Set<String> pintadas;
    late Directory carpeta;

    setUp(() {
      guardado = {};
      repintados = 0;
      composiciones = 0;
      falla = false;
      pintadas = {};
      carpeta = Directory.systemTemp.createTempSync('retrato_nori_');
      WidgetNori.reiniciarParaTest();
      reiniciarManifiestoParaTest();
      prendasEquipadasNotifier.value = const {};
      WidgetNori.guardarClave = (c, v) async {
        if (v == null) {
          guardado.remove(c);
        } else {
          guardado[c] = v;
        }
      };
      WidgetNori.repintar = (_) async => repintados++;
      WidgetNori.carpetaRetratos = () async => carpeta;
      WidgetNori.componerRetratos =
          ({required fase, required puestas, required manifiesto}) async {
            composiciones++;
            if (falla) throw StateError('no se pudo');
            return RetratosComponidos(
              rutas: {
                for (final a in RetratoWidgetNori.animos)
                  a: '${carpeta.path}/nori_$a.png',
              },
              pintadas: pintadas,
            );
          };
    });

    tearDown(() {
      WidgetNori.reiniciarParaTest();
      prendasEquipadasNotifier.value = const {};
      reiniciarManifiestoParaTest();
      if (carpeta.existsSync()) carpeta.deleteSync(recursive: true);
    });

    Future<void> iniciar() async {
      WidgetNori.iniciar(nombreAndroid: 'NoriWidgetProvider');
      await WidgetNori.pendiente;
      guardado.clear();
      repintados = 0;
    }

    const mascota = {'fase': 'CRIA', 'animo': 'feliz', 'nombre': 'Brote'};

    List<String> clavesImagen() =>
        guardado.keys
            .where(
              (k) => k.startsWith('nori_imagen_') && k != 'nori_imagen_cuarto',
            )
            .toList()
          ..sort();

    test('tras leer la mascota escribe las cinco claves y repinta', () async {
      await iniciar();
      WidgetNori.alLeerMascota(mascota);
      await WidgetNori.pendiente;

      expect(clavesImagen(), [
        'nori_imagen_dormida',
        'nori_imagen_exultante',
        'nori_imagen_fase',
        'nori_imagen_feliz',
        'nori_imagen_triste',
      ]);
      expect(guardado['nori_imagen_fase'], 'CRIA');
      expect(guardado['nori_imagen_feliz'], '${carpeta.path}/nori_feliz.png');
      expect(repintados, 1);
    });

    test('un cambio de prendas vuelve a dibujar; la misma firma, no', () async {
      await iniciar();
      WidgetNori.alLeerMascota(mascota);
      await WidgetNori.pendiente;
      expect(composiciones, 1);

      // Misma firma: otra lectura no dibuja.
      WidgetNori.alLeerMascota(mascota);
      await WidgetNori.pendiente;
      expect(composiciones, 1);

      // Cambian las prendas (la firma lleva las puestas).
      prendasEquipadasNotifier.value = const {'Cabeza': 'GORRO'};
      await WidgetNori.pendiente;
      expect(composiciones, 2);

      // Se repite el mismo valor: nada.
      prendasEquipadasNotifier.value = Map.of(const {'Cabeza': 'GORRO'});
      await WidgetNori.pendiente;
      expect(composiciones, 2);

      // Cambia el manifiesto y ahora la prenda sí toca: otra firma.
      manifiestoArteNotifier.value = manifiesto;
      await WidgetNori.pendiente;
      expect(composiciones, 3);
    });

    test('una prenda que faltó se reintenta en el siguiente cambio', () async {
      prendasEquipadasNotifier.value = const {'Cabeza': 'GORRO'};
      manifiestoArteNotifier.value = manifiesto;
      await iniciar();
      WidgetNori.alLeerMascota(mascota);
      await WidgetNori.pendiente;
      expect(composiciones, 1); // no pintó nada: la prenda faltó

      WidgetNori.alLeerMascota(mascota);
      await WidgetNori.pendiente;
      expect(composiciones, 2);

      pintadas = {'prendas/gorro_cria.webp'};
      WidgetNori.alLeerMascota(mascota);
      await WidgetNori.pendiente;
      expect(composiciones, 3);

      WidgetNori.alLeerMascota(mascota);
      await WidgetNori.pendiente;
      expect(composiciones, 3);
    });

    test('sin lectura de la mascota, un cambio de prendas no dibuja', () async {
      await iniciar();
      prendasEquipadasNotifier.value = const {'Cabeza': 'GORRO'};
      await WidgetNori.pendiente;
      expect(composiciones, 0);
    });

    test('si componer falla se borran las cinco y no lanza', () async {
      await iniciar();
      WidgetNori.alLeerMascota(mascota);
      await WidgetNori.pendiente;
      expect(clavesImagen(), hasLength(5));

      falla = true;
      repintados = 0;
      prendasEquipadasNotifier.value = const {'Cabeza': 'GORRO'};
      await WidgetNori.pendiente;

      expect(clavesImagen(), isEmpty);
      expect(repintados, 1);
      // El resto del contrato sigue ahí.
      expect(guardado['nori_fase'], 'CRIA');
    });

    test('alCerrarSesion borra las claves y la carpeta', () async {
      await iniciar();
      WidgetNori.alLeerMascota(mascota);
      await WidgetNori.pendiente;
      File('${carpeta.path}/nori_feliz.png').writeAsBytesSync([1]);
      expect(clavesImagen(), hasLength(5));

      await WidgetNori.alCerrarSesion();

      expect(clavesImagen(), isEmpty);
      expect(carpeta.existsSync(), isFalse);

      // Y se olvida la fase: un cambio de prendas ya no dibuja.
      final antes = composiciones;
      prendasEquipadasNotifier.value = const {'Cabeza': 'GORRO'};
      await WidgetNori.pendiente;
      expect(composiciones, antes);
    });
  });
}
