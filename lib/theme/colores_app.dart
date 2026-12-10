import 'package:flutter/painting.dart';

/// Color de cada app del ecosistema (etiquetas de origen de Logros): fijo y el
/// mismo en todas las identidades. `null` si la app no se conoce.
Color? colorDeApp(String app) => switch (app) {
  'habitos' => const Color(0xFF5FA84A),
  'enfoque' => const Color(0xFF8C7BD6),
  'conocimiento' => const Color(0xFFD9663F),
  _ => null,
};
