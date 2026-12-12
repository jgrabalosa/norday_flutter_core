import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:norday_flutter_core/widgets/splash_generico.dart';

/// T-145: `SplashGenerico` gana una imagen de marca abajo (`rutaMarca`), como
/// la `branding` de `flutter_native_splash`, para que la pantalla de carga se
/// vea igual que la del sistema. Sin ella, todo como antes.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  GoogleFonts.config.allowRuntimeFetching = false;

  // Un asset cualquiera del paquete: aquí solo se mira dónde y a qué tamaño
  // se pinta, no qué dibujo es.
  const simbolo = 'assets/avatares/AVATAR_ZORRO.png';
  const marca = 'assets/avatares/AVATAR_GATO.png';
  const pantalla = Size(400, 800);

  Future<void> montar(WidgetTester tester, SplashGenerico<int> splash) async {
    tester.view.physicalSize = pantalla;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(home: splash));
  }

  /// Deja correr la duración mínima: si no, el test acaba con el temporizador
  /// pendiente.
  Future<void> acabar(WidgetTester tester) =>
      tester.pump(const Duration(milliseconds: 1300));

  SplashGenerico<int> splash({
    String? wordmark,
    String? rutaMarca,
    double? anchoMarca,
    double? altoMarca,
    double? margenInferiorMarca,
  }) {
    if (rutaMarca == null) {
      return SplashGenerico<int>(
        rutaImagen: simbolo,
        colorFondo: const Color(0xFF0A1628),
        anchoImagen: 288,
        wordmark: wordmark,
        tarea: () async => 0,
        onListo: (context, resultado) {},
      );
    }
    return SplashGenerico<int>(
      rutaImagen: simbolo,
      colorFondo: const Color(0xFF0A1628),
      anchoImagen: 288,
      wordmark: wordmark,
      rutaMarca: rutaMarca,
      anchoMarca: anchoMarca ?? 200,
      altoMarca: altoMarca ?? 80,
      margenInferiorMarca: margenInferiorMarca ?? 60,
      tarea: () async => 0,
      onListo: (context, resultado) {},
    );
  }

  Finder imagenDe(String asset) => find.byWidgetPredicate(
    (w) =>
        w is Image &&
        w.image is AssetImage &&
        (w.image as AssetImage).assetName == asset,
  );

  testWidgets(
    'sin rutaMarca: solo el símbolo, en el centro, el cuerpo de siempre',
    (tester) async {
      await montar(tester, splash());

      expect(find.byType(Image), findsOneWidget);
      expect(imagenDe(simbolo), findsOneWidget);
      // El cuerpo de siempre: el Center con la columna, sin Stack alrededor.
      expect(
        tester.widget<Scaffold>(find.byType(Scaffold)).body,
        isA<Center>(),
      );
      expect(tester.getCenter(imagenDe(simbolo)).dx, pantalla.width / 2);
      expect(tester.getSize(imagenDe(simbolo)).width, 288);
      await acabar(tester);
    },
  );

  testWidgets('sin rutaMarca y con wordmark: el wordmark sigue', (
    tester,
  ) async {
    await montar(tester, splash(wordmark: 'Norday'));

    expect(find.text('Norday'), findsOneWidget);
    expect(find.byType(Image), findsOneWidget);
    await acabar(tester);
  });

  testWidgets('con rutaMarca: la marca abajo, a 200 × 80 y a 60 del borde, '
      'y el símbolo en el centro de la pantalla', (tester) async {
    await montar(tester, splash(rutaMarca: marca));

    expect(imagenDe(marca), findsOneWidget);
    final caja = tester.getRect(imagenDe(marca));
    expect(caja.size, const Size(200, 80));
    expect(caja.bottom, pantalla.height - 60);
    expect(caja.center.dx, pantalla.width / 2);

    expect(tester.getCenter(imagenDe(simbolo)), pantalla.center(Offset.zero));
    await acabar(tester);
  });

  testWidgets('con rutaMarca: el tamaño y la distancia los pone la app', (
    tester,
  ) async {
    await montar(
      tester,
      splash(
        rutaMarca: marca,
        anchoMarca: 100,
        altoMarca: 40,
        margenInferiorMarca: 24,
      ),
    );

    final caja = tester.getRect(imagenDe(marca));
    expect(caja.size, const Size(100, 40));
    expect(caja.bottom, pantalla.height - 24);
    expect(caja.center.dx, pantalla.width / 2);
    expect(tester.getCenter(imagenDe(simbolo)), pantalla.center(Offset.zero));
    await acabar(tester);
  });
}
