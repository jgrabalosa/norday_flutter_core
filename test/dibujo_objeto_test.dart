import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:norday_flutter_core/l10n/norday_core_localizations.dart';
import 'package:norday_flutter_core/theme/app_theme.dart';
import 'package:norday_flutter_core/theme/avatares.dart';
import 'package:norday_flutter_core/widgets/dibujo_comida.dart';
import 'package:norday_flutter_core/widgets/nori_vestida.dart';
import 'package:norday_flutter_core/widgets/objeto/dibujo_objeto.dart';
import 'package:norday_flutter_core/widgets/objeto_casa.dart';

/// T-129: una sola forma de dibujar un objeto.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  GoogleFonts.config.allowRuntimeFetching = false;

  Future<void> montar(WidgetTester tester, DibujoObjeto dibujo) async {
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('es'),
        localizationsDelegates: NordayCoreLocalizations.localizationsDelegates,
        supportedLocales: NordayCoreLocalizations.supportedLocales,
        theme: AppTheme.deTema(temaEquipadoNotifier.value),
        home: Scaffold(body: Center(child: dibujo)),
      ),
    );
  }

  testWidgets('sin código («Nada»): nada.png teñido con el texto', (
    tester,
  ) async {
    await montar(tester, const DibujoObjeto(categoria: 'cama'));
    final imagen = tester.widget<Image>(find.byType(Image));
    expect((imagen.image as AssetImage).assetName, 'assets/tienda/nada.png');
    expect(imagen.width, 32);
    expect(imagen.height, 32);
    expect(imagen.colorBlendMode, BlendMode.srcIn);
    expect(imagen.color, tokens(tester.element(find.byType(Image))).text);
    expect(find.byType(Icon), findsNothing);
    expect(find.byType(ObjetoCasa), findsNothing);
  });

  testWidgets('categoría Protección (la pausa): pausa.png al lado', (
    tester,
  ) async {
    await montar(
      tester,
      const DibujoObjeto(
        codigo: 'PAUSA_HABITO',
        categoria: 'Protección',
        lado: 40,
      ),
    );
    final imagen = tester.widget<Image>(find.byType(Image));
    expect((imagen.image as AssetImage).assetName, 'assets/tienda/pausa.png');
    expect(imagen.width, 40);
    expect(imagen.height, 40);
    expect(imagen.color, isNull);
    expect(find.byType(Icon), findsNothing);
  });

  testWidgets('una casilla de la casa: ObjetoCasa con tarjeta', (tester) async {
    await montar(
      tester,
      const DibujoObjeto(codigo: 'CAMA_X', categoria: 'cama'),
    );
    final casa = tester.widget<ObjetoCasa>(find.byType(ObjetoCasa));
    expect(casa.tarjeta, isTrue);
    expect(casa.sitio, 'cama');
    expect(casa.codigo, 'CAMA_X');
    expect(tester.getSize(find.byType(ObjetoCasa)), const Size(48, 48));
  });

  testWidgets('la comida: DibujoComida', (tester) async {
    await montar(
      tester,
      const DibujoObjeto(codigo: 'COMIDA_MANZANA', categoria: 'Consumible'),
    );
    final comida = tester.widget<DibujoComida>(find.byType(DibujoComida));
    expect(comida.codigo, 'COMIDA_MANZANA');
  });

  testWidgets('una prenda: NoriVestida con solo esa prenda', (tester) async {
    await montar(
      tester,
      const DibujoObjeto(codigo: 'PRENDA_GORRO', categoria: 'Cabeza'),
    );
    final nori = tester.widget<NoriVestida>(find.byType(NoriVestida));
    expect(nori.fase, 'CRIA');
    expect(nori.estado, 'feliz');
    expect(nori.tamano, 48);
    expect(nori.prendas!.value, {'Cabeza': 'PRENDA_GORRO'});
  });

  testWidgets('un avatar conocido: el PNG en un círculo', (tester) async {
    final codigo = catalogoAvatares.keys.first;
    await montar(tester, DibujoObjeto(codigo: codigo, categoria: 'Avatar'));
    expect(find.byType(CircleAvatar), findsOneWidget);
    expect(find.byType(Image), findsOneWidget);
  });

  testWidgets('un avatar desconocido: el icono de su categoría', (
    tester,
  ) async {
    await montar(
      tester,
      const DibujoObjeto(codigo: 'AVATAR_NO_EXISTE', categoria: 'Avatar'),
    );
    expect(find.byType(CircleAvatar), findsNothing);
    expect(tester.widget<Icon>(find.byType(Icon)).icon, LucideIcons.userRound);
  });

  testWidgets('una categoría desconocida: el icono de desconocida', (
    tester,
  ) async {
    await montar(
      tester,
      const DibujoObjeto(codigo: 'RARO', categoria: 'Inventada'),
    );
    expect(tester.widget<Icon>(find.byType(Icon)).icon, LucideIcons.package);
  });
}
