import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:norday_flutter_core/widgets/objeto/cabecera_coleccion.dart';

void main() {
  Widget app({double escala = 1, VoidCallback? alTocar}) => MaterialApp(
    home: MediaQuery(
      data: MediaQueryData(textScaler: TextScaler.linear(escala)),
      child: Scaffold(
        body: Center(
          child: SizedBox(
            width: 360,
            child: CabeceraColeccion(
              imagen: 'coleccion_brote.png',
              nombre: 'Brote',
              linea: '1 de 13 tuyas',
              alTocar: alTocar,
            ),
          ),
        ),
      ),
    ),
  );

  testWidgets('3:1 a todo el ancho, con nombre y línea', (tester) async {
    await tester.pumpWidget(app());
    expect(
      tester.getSize(find.byType(CabeceraColeccion)),
      const Size(360, 120),
    );
    expect(find.text('Brote'), findsOneWidget);
    expect(find.text('1 de 13 tuyas'), findsOneWidget);
    expect(find.bySemanticsLabel('Brote. 1 de 13 tuyas'), findsOneWidget);
  });

  testWidgets('con letra grande el texto no se sale de su zona', (
    tester,
  ) async {
    await tester.pumpWidget(app(escala: 3));
    expect(tester.takeException(), isNull);
    final caja = tester.getRect(find.byType(CabeceraColeccion));
    final zona = caja.left + caja.width * CabeceraColeccion.anchoTexto;
    for (final texto in ['Brote', '1 de 13 tuyas']) {
      final r = tester.getRect(find.text(texto));
      expect(r.right, lessThanOrEqualTo(zona + 0.5));
      expect(r.top, greaterThanOrEqualTo(caja.top - 0.5));
      expect(r.bottom, lessThanOrEqualTo(caja.bottom + 0.5));
    }
  });

  testWidgets('con alTocar, tocar la cabecera lo llama', (tester) async {
    var veces = 0;
    await tester.pumpWidget(app(alTocar: () => veces++));
    await tester.tap(find.byType(CabeceraColeccion));
    expect(veces, 1);
  });
}
