import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

/// Las seis comidas de Nori (T-079a), en el orden de la hoja Comer.
const List<String> codigosComida = [
  'COMIDA_BASICA',
  'COMIDA_AGUA_FRESCA',
  'COMIDA_CHOCOLATE',
  'COMIDA_TURRON',
  'COMIDA_AGUA_GAS',
  'COMIDA_MIEL',
];

/// Si [producto] es una comida: su código es una de [codigosComida], o es un
/// consumible con código `COMIDA_…` (una comida nueva del backend).
bool esComida(Map producto) {
  final codigo = producto['codigo'];
  if (codigo is! String) return false;
  if (codigosComida.contains(codigo)) return true;
  return producto['categoria'] == 'Consumible' && codigo.startsWith('COMIDA_');
}

/// El icono de una comida. Una comida que no se conoce, la manzana de siempre.
IconData iconoComida(String codigo) => switch (codigo) {
  'COMIDA_BASICA' => LucideIcons.cherry,
  'COMIDA_AGUA_FRESCA' => LucideIcons.droplet,
  'COMIDA_CHOCOLATE' => LucideIcons.coffee,
  'COMIDA_TURRON' => LucideIcons.candy,
  'COMIDA_AGUA_GAS' => LucideIcons.glassWater,
  'COMIDA_MIEL' => LucideIcons.flower,
  _ => LucideIcons.apple,
};

/// La reacción de Nori a una comida (T-079b): las partículas que sueltan al
/// comerla. Cada comida tiene la suya.
enum ParticulaComida { gotas, semillas, vapor, migas, burbujas, corazones }

/// La partícula de la comida [codigo] (el `codigoConsumido` de la respuesta), o
/// `null` si no se conoce.
ParticulaComida? particulaDe(String? codigo) => switch (codigo) {
  'COMIDA_AGUA_FRESCA' => ParticulaComida.gotas,
  'COMIDA_BASICA' => ParticulaComida.semillas,
  'COMIDA_CHOCOLATE' => ParticulaComida.vapor,
  'COMIDA_TURRON' => ParticulaComida.migas,
  'COMIDA_AGUA_GAS' => ParticulaComida.burbujas,
  'COMIDA_MIEL' => ParticulaComida.corazones,
  _ => null,
};
