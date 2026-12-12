import 'package:flutter/painting.dart';

import '../models/logros_progreso.dart';

/// Colores de las medallas: fijos y los mismos en todas las identidades, para
/// que el oro se lea como oro en cualquier tema.
class ColoresMedalla {
  final Color fondo;
  final Color texto;

  const ColoresMedalla._(this.fondo, this.texto);

  static const _bronce = ColoresMedalla._(Color(0xFFF5C4B3), Color(0xFF712B13));
  static const _plata = ColoresMedalla._(Color(0xFFD3D1C7), Color(0xFF444441));
  static const _oro = ColoresMedalla._(Color(0xFFFAC775), Color(0xFF633806));
  static const _diamante = ColoresMedalla._(
    Color(0xFFB5D4F4),
    Color(0xFF0C447C),
  );

  static ColoresMedalla de(Medalla m) => switch (m) {
    Medalla.bronce => _bronce,
    Medalla.plata => _plata,
    Medalla.oro => _oro,
    Medalla.diamante => _diamante,
  };

  /// El color de la barra de progreso hacia esa medalla.
  static Color barra(Medalla m) => switch (m) {
    Medalla.bronce => const Color(0xFFD85A30),
    Medalla.plata => const Color(0xFF888780),
    Medalla.oro => const Color(0xFFEF9F27),
    Medalla.diamante => const Color(0xFF378ADD),
  };
}
