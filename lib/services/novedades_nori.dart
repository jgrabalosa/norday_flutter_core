import 'package:shared_preferences/shared_preferences.dart';

/// Lo «nuevo» de la hoja de Nori: lo que el usuario tiene y todavía no ha
/// visto en una hoja (T-066).
///
/// Guarda, en `SharedPreferences` y por usuario, los códigos ya vistos.
/// - La PRIMERA vez que se pregunta, todo lo que ya se tiene se da por visto:
///   sin esto, al estrenar la pantalla saldría todo como nuevo.
/// - Después, lo que entra en el inventario y no está visto es nuevo, hasta que
///   [marcarVistas] lo da por visto (la hoja lo llama al enseñarlo).
///
/// No conoce el catálogo ni el dominio: trabaja con códigos.
class NovedadesNori {
  /// La clave de un usuario. Una por usuario: dos cuentas en el mismo móvil no
  /// comparten lo visto.
  static String clave(int usuarioId) => 'novedades_nori_vistas_$usuarioId';

  final int usuarioId;

  const NovedadesNori(this.usuarioId);

  /// De [tenidos] (los códigos del inventario), cuáles son nuevos.
  Future<Set<String>> nuevas(Iterable<String> tenidos) async {
    final prefs = await SharedPreferences.getInstance();
    final guardadas = prefs.getStringList(clave(usuarioId));
    if (guardadas == null) {
      await prefs.setStringList(clave(usuarioId), tenidos.toSet().toList());
      return const {};
    }
    final vistas = guardadas.toSet();
    return tenidos.where((c) => !vistas.contains(c)).toSet();
  }

  /// Da por vistos [codigos].
  Future<void> marcarVistas(Iterable<String> codigos) async {
    final prefs = await SharedPreferences.getInstance();
    final vistas =
        (prefs.getStringList(clave(usuarioId)) ?? const <String>[]).toSet()
          ..addAll(codigos);
    await prefs.setStringList(clave(usuarioId), vistas.toList());
  }
}
