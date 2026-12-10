import 'dart:async';

import '../theme/equipamiento.dart';
import 'analytics_service.dart';
import 'api_service_core.dart';
import 'notificaciones_service.dart';
import 'origen_instalacion_service.dart';
import 'sesion_invitado.dart';

/// Lo que hace la app tras entrar con Google (analytics, avisos, origen,
/// preferencias y equipamiento). Lo usan `LoginScreen` y `BienvenidaScreen`.
///
/// [entrar] es el flujo de Google (en las pantallas, el seam
/// `LoginScreen.entrarConGoogle`): `true` si la cuenta es nueva, `null` si no
/// llegó a completarse. Devuelve `null` en ese caso. Un error de [entrar] o
/// de lo posterior se propaga: quien llama decide.
///
/// [usuarioId] es 0 si no hay usuario local; entonces [posee] es `null`.
Future<({bool esNuevo, int usuarioId, bool? posee})?> entrarConGoogleEnLaApp(
  Future<bool?> Function() entrar,
) async {
  final esNuevo = await entrar();
  if (esNuevo == null) return null;
  final usuarioLocal = await ApiServiceCore.getUsuarioLocal();
  int? usuarioId;
  bool? posee;
  if (usuarioLocal != null && usuarioLocal['usuarioId'] != null) {
    usuarioId = usuarioLocal['usuarioId'] as int;
    if (esNuevo) {
      await AnalyticsCore.registro(usuarioId, metodo: 'google');
    } else {
      await AnalyticsCore.login(usuarioId, metodo: 'google');
    }
    await NotificacionesService.registrarSiHayPermiso(usuarioId, forzar: true);
    unawaited(OrigenInstalacionService.enviarSiHaceFalta(usuarioId));
    await sincronizarPreferenciasTrasEntrar(usuarioId);
    posee = await Equipamiento.cargarDeUsuarioSiSePuede(usuarioId);
  }
  // Sin usuarioId no se puede elegir identidad: se deja pasar y ya lo
  // resolverá el siguiente arranque.
  return (esNuevo: esNuevo, usuarioId: usuarioId ?? 0, posee: posee);
}
