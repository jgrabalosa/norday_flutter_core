import 'package:flutter_test/flutter_test.dart';
import 'package:norday_flutter_core/mundo/ritmo_mundo.dart';

void main() {
  /// Pasos en un segundo de una pantalla de [hercios].
  Future<int> pasos(WidgetTester tester, int? maximo, int hercios) async {
    var n = 0;
    final ritmo = RitmoMundo((_) => n++)..maximo = maximo;
    ritmo.arranca();
    await tester.pump();
    n = 0;
    for (var i = 0; i < hercios; i++) {
      await tester.pump(Duration(microseconds: 1000000 ~/ hercios));
    }
    ritmo.para();
    return n;
  }

  testWidgets('sin tope, uno por refresco', (tester) async {
    expect(await pasos(tester, null, 60), 60);
    expect(await pasos(tester, null, 120), 120);
  });

  testWidgets('con tope de 30, la mitad de una de 60 y un cuarto de una de '
      '120', (tester) async {
    expect(await pasos(tester, 30, 60), inInclusiveRange(29, 31));
    expect(await pasos(tester, 30, 120), inInclusiveRange(29, 31));
  });

  testWidgets('entre paso y paso no pide imágenes', (tester) async {
    final ritmo = RitmoMundo((_) {})..maximo = 30;
    ritmo.arranca();
    await tester.pump();
    expect(tester.binding.hasScheduledFrame, isFalse);
    ritmo.para();
  });

  testWidgets('tras una parada larga no da un salto', (tester) async {
    final dts = <double>[];
    final ritmo = RitmoMundo(dts.add)..arranca();
    await tester.pump();
    await tester.pump(const Duration(seconds: 5));
    expect(dts.last, RitmoMundo.pasoMaximo);
    ritmo.para();
  });

  testWidgets('parado, no queda nada pendiente', (tester) async {
    var n = 0;
    final ritmo = RitmoMundo((_) => n++)..maximo = 30;
    ritmo.arranca();
    await tester.pump();
    ritmo.para();
    final antes = n;
    await tester.pump(const Duration(seconds: 1));
    expect(n, antes);
    expect(ritmo.enMarcha, isFalse);
  });
}
