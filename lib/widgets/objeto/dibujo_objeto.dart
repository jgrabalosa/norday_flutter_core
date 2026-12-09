import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../theme/app_theme.dart';
import '../../theme/avatares.dart';
import '../../theme/casa_nori.dart';
import '../../theme/prendas.dart';
import '../dibujo_comida.dart';
import '../nori_vestida.dart';
import '../objeto_casa.dart';

/// La categoría que el backend manda para la comida.
const String categoriaComida = 'Consumible';

/// El icono de cada categoría que no tiene dibujo propio (los mismos que usa
/// la Tienda).
const Map<String, IconData> _iconosCategoria = {
  'Tema': LucideIcons.palette,
  'Avatar': LucideIcons.userRound,
  categoriaComida: LucideIcons.apple,
};

/// Una categoría que este cliente aún no conozca.
const IconData _iconoCategoriaDesconocida = LucideIcons.package;

/// Una sola forma de dibujar cualquier objeto (D-95): «Nada», una pieza de la
/// casa, una comida, una prenda, un avatar o, si no se conoce, el icono de su
/// categoría. Las reglas salen de lo que hacían las hojas del cuarto y la
/// Tienda, por este orden:
///
/// 1. [codigo] nulo («Nada»): `nada.png` teñido con el texto.
///    La categoría `Protección` (la pausa): `pausa.png`.
/// 2. Una casilla de [casillasCasa]: [ObjetoCasa] con `tarjeta: true`.
/// 3. [categoriaComida]: [DibujoComida].
/// 4. Una prenda ([sitiosPrenda]): [NoriVestida] con solo esa prenda.
/// 5. `Avatar` conocido en [catalogoAvatares]: el PNG en un círculo.
/// 6. Lo demás: el icono de su categoría.
class DibujoObjeto extends StatefulWidget {
  final String? codigo;
  final String categoria;

  /// Lado del dibujo, en puntos.
  final double lado;

  const DibujoObjeto({
    super.key,
    this.codigo,
    required this.categoria,
    this.lado = 48,
  });

  @override
  State<DibujoObjeto> createState() => _DibujoObjetoState();
}

class _DibujoObjetoState extends State<DibujoObjeto> {
  ValueNotifier<Map<String, String>>? _prendas;

  /// Solo la prenda de este objeto, en un notifier que sobrevive a los
  /// repintados y se rehace si cambia el código o el sitio.
  ValueNotifier<Map<String, String>> _soloPrenda(String sitio, String codigo) {
    final actual = _prendas;
    if (actual != null &&
        actual.value[sitio] == codigo &&
        actual.value.length == 1) {
      return actual;
    }
    actual?.dispose();
    return _prendas = ValueNotifier(Map.unmodifiable({sitio: codigo}));
  }

  @override
  void dispose() {
    _prendas?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = tokens(context);
    final codigo = widget.codigo;
    final categoria = widget.categoria;
    final lado = widget.lado;
    if (codigo == null) {
      return Image.asset(
        'assets/tienda/nada.png',
        package: 'norday_flutter_core',
        width: 32,
        height: 32,
        color: t.text,
        colorBlendMode: BlendMode.srcIn,
        filterQuality: FilterQuality.medium,
        excludeFromSemantics: true,
      );
    }
    if (categoria == 'Protección') {
      return Image.asset(
        'assets/tienda/pausa.png',
        package: 'norday_flutter_core',
        width: lado,
        height: lado,
        filterQuality: FilterQuality.medium,
        excludeFromSemantics: true,
      );
    }
    if (casillasCasa.contains(categoria)) {
      return SizedBox(
        width: lado,
        height: lado,
        child: ObjetoCasa(codigo: codigo, sitio: categoria, tarjeta: true),
      );
    }
    if (categoria == categoriaComida) {
      return DibujoComida(codigo: codigo);
    }
    if (sitiosPrenda.contains(categoria)) {
      return SizedBox(
        width: lado,
        height: lado,
        child: NoriVestida(
          fase: 'CRIA',
          estado: 'feliz',
          tamano: lado,
          prendas: _soloPrenda(categoria, codigo),
        ),
      );
    }
    final avatar = categoria == 'Avatar' ? catalogoAvatares[codigo] : null;
    if (avatar != null) {
      return CircleAvatar(
        radius: lado / 3,
        backgroundColor: fondoAvatar,
        // El PNG cuadrado no llena el círculo: se deja aire alrededor.
        child: Image.asset(
          avatar.asset,
          package: 'norday_flutter_core',
          width: lado / 2,
          height: lado / 2,
        ),
      );
    }
    return Icon(
      _iconosCategoria[categoria] ?? _iconoCategoriaDesconocida,
      size: 32,
      color: t.text,
    );
  }
}
