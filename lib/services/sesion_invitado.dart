import 'dart:async';

import '../models/usuario.dart';
import '../theme/equipamiento.dart';
import 'analytics_service.dart';
import 'api_service_core.dart';
import 'idioma_service.dart';
import 'notificaciones_service.dart';
import 'como_nos_conociste.dart';
import 'origen_instalacion_service.dart';
import 'zona_service.dart';

/// Tras iniciar sesión, el backend manda la última palabra sobre las
/// preferencias (puede haberlas cambiado desde otro dispositivo). En un alta
/// nueva aún no hay nada guardado, así que se propone la zona del dispositivo.
///
/// Lo usan `LoginScreen` y [SesionInvitado].
Future<void> sincronizarPreferenciasTrasEntrar(int usuarioId) async {
  await IdiomaService.reintentarPendiente(usuarioId);
  await ZonaService.reintentarPendiente(usuarioId);
  try {
    final prefs = await ApiServiceCore.getPreferencias(usuarioId);
    await IdiomaService.sincronizarDesdeBackend(prefs['idioma']);
    await ZonaService.sincronizarDesdeBackend(prefs['zonaHoraria']);
  } catch (_) {
    // Sin conexion se sigue con lo que haya en local
  }
  await ZonaService.inicializarSiHaceFalta(usuarioId: usuarioId);
}

/// Lo que se hace tras una entrada buena con Google: analytics, avisos,
/// origen, preferencias y `Equipamiento`. [esNuevo] es el resultado del flujo
/// de Google. Sin usuario local, [usuarioId] y [posee] vienen a `null` y quien
/// llama deja pasar (ya lo resolverá el siguiente arranque).
///
/// Lo usan `LoginScreen` y `BienvenidaScreen`.
Future<({int? usuarioId, bool? posee})> completarEntradaConGoogle(
  bool esNuevo,
) async {
  final usuarioLocal = await ApiServiceCore.getUsuarioLocal();
  if (usuarioLocal == null || usuarioLocal['usuarioId'] == null) {
    return (usuarioId: null, posee: null);
  }
  final usuarioId = usuarioLocal['usuarioId'] as int;
  if (esNuevo) {
    await AnalyticsCore.registro(usuarioId, metodo: 'google');
  } else {
    await AnalyticsCore.login(usuarioId, metodo: 'google');
  }
  await NotificacionesService.registrarSiHayPermiso(usuarioId, forzar: true);
  unawaited(OrigenInstalacionService.enviarSiHaceFalta(usuarioId));
  unawaited(ComoNosConociste.enviarPendiente());
  await sincronizarPreferenciasTrasEntrar(usuarioId);
  final posee = await Equipamiento.cargarDeUsuarioSiSePuede(usuarioId);
  return (usuarioId: usuarioId, posee: posee);
}

/// Arrancar la app sin login: todo lo que hace el login tras entrar, pero
/// para un invitado. Ver docs/funcionamiento/cuenta-invitado.md.
class SesionInvitado {
  const SesionInvitado._();

  /// Entra como invitado y hace lo mismo que `LoginScreen` tras una sesión
  /// buena. [esNuevo] es que no había invitado guardado antes de llamar;
  /// [posee] es `null` si no se pudo averiguar (ver
  /// `Equipamiento.cargarDeUsuarioSiSePuede`). Sin red o con un 5xx lanza la
  /// `ApiException` de `entrarComoInvitado`: quien llama decide.
  static Future<({Usuario usuario, bool esNuevo, bool? posee})>
  entrarComoInvitadoEnLaApp() async {
    final esNuevo = !await ApiServiceCore.hayInvitadoGuardado();
    final usuario = await ApiServiceCore.entrarComoInvitado();
    if (esNuevo) {
      await AnalyticsCore.invitadoCreado(usuario.usuarioId);
    } else {
      await AnalyticsCore.login(usuario.usuarioId, metodo: 'invitado');
    }
    await NotificacionesService.registrarSiHayPermiso(
      usuario.usuarioId,
      forzar: true,
    );
    unawaited(OrigenInstalacionService.enviarSiHaceFalta(usuario.usuarioId));
    unawaited(ComoNosConociste.enviarPendiente());
    await sincronizarPreferenciasTrasEntrar(usuario.usuarioId);
    final posee = await Equipamiento.cargarDeUsuarioSiSePuede(
      usuario.usuarioId,
    );
    return (usuario: usuario, esNuevo: esNuevo, posee: posee);
  }
}
