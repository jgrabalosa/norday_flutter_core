import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:norday_flutter_core/widgets/objeto/icono_moneda.dart';

/// T-138: la moneda de marketing en lugar del icono de Lucide.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<void> montar(WidgetTester tester, Widget w) => tester.pumpWidget(
    MaterialApp(
      home: Scaffold(body: Center(child: w)),
    ),
  );

  testWidgets('16 por defecto, moneda.png, sin teñir y sin semántica', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await montar(tester, const IconoMoneda());
    final imagen = tester.widget<Image>(find.byType(Image));
    final proveedor = imagen.image as AssetImage;
    expect(proveedor.assetName, 'assets/tienda/moneda.png');
    expect(proveedor.package, 'norday_flutter_core');
    expect(tester.getSize(find.byType(Image)), const Size(16, 16));
    expect(imagen.color, isNull);
    expect(imagen.excludeFromSemantics, isTrue);
    expect(find.byType(Icon), findsNothing);
    handle.dispose();
  });

  testWidgets('respeta el lado', (tester) async {
    await montar(tester, const IconoMoneda(lado: 40));
    expect(tester.getSize(find.byType(Image)), const Size(40, 40));
  });
}
