import '../models/logros_progreso.dart';
import 'api_error.dart';
import 'api_service_core.dart';

/// De dónde saca la pantalla de Logros sus datos; se sustituye en los tests
/// para probarla sin red.
class FuenteLogros {
  final Future<int> Function(int usuarioId) saldo;
  final Future<List<dynamic>> Function(int usuarioId) catalogo;
  final Future<List<dynamic>> Function(int usuarioId) conseguidos;

  /// null = sin series (backend viejo o error): la pantalla no las enseña.
  final Future<List<ProgresoSerie>?> Function(int usuarioId) progreso;

  const FuenteLogros({
    required this.saldo,
    required this.catalogo,
    required this.conseguidos,
    required this.progreso,
  });

  static const FuenteLogros api = FuenteLogros(
    saldo: ApiServiceCore.getSaldoPuntos,
    catalogo: _catalogoConRespaldo,
    conseguidos: ApiServiceCore.getLogrosUsuario,
    progreso: _progresoOVacio,
  );

  /// El catálogo por usuario; un backend viejo contesta 404 y se usa el de
  /// siempre. Cualquier otro error se relanza.
  static Future<List<dynamic>> _catalogoConRespaldo(int usuarioId) async {
    try {
      return await ApiServiceCore.getCatalogoLogrosUsuario(usuarioId);
    } on ApiException catch (e) {
      if (e.codigoEstado == 404) return ApiServiceCore.getCatalogoLogros();
      rethrow;
    }
  }

  /// El progreso por series; ante cualquier `ApiException`, null.
  static Future<List<ProgresoSerie>?> _progresoOVacio(int usuarioId) async {
    try {
      return await ApiServiceCore.getProgresoLogros(usuarioId);
    } on ApiException {
      return null;
    }
  }
}
