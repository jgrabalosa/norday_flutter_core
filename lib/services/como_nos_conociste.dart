import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../screens/como_nos_conociste_screen.dart';
import 'api_service_core.dart';

/// Motor: «¿Cómo nos conociste?» (D-132). Una pregunta de un toque que cada
/// app enseña al final de su bienvenida, una vez por móvil y app. La
/// respuesta va suelta al backend (`POST /api/como-nos-conociste`, V51): la
/// opción, la app (`X-Norday-App`) y la fecha, sin el usuario. Marketing la
/// suma en sus vistas.
///
/// Las marcas son del dispositivo, no de la cuenta: cerrar sesión no las
/// borra. Nunca lanza: medir no puede romper la bienvenida que lo dispara.
class ComoNosConociste {
  const ComoNosConociste._();

  /// Los códigos de `OpcionComoConocio` del backend, en el orden en que
  /// salen (el de marketing, pedido del 16-dic-2026).
  static const opciones = [
    'INSTAGRAM',
    'TIKTOK',
    'YOUTUBE',
    'THREADS',
    'PINTEREST',
    'GOOGLE_PLAY',
    'RECOMENDACION',
    'LINKEDIN',
    'OTRO',
  ];

  /// «Saltar», o volver atrás: también se guarda.
  static const saltado = 'SALTADO';

  static const claveHecho = 'como_nos_conociste_hecho';

  /// La respuesta que aún no ha llegado al backend.
  static const clavePendiente = 'como_nos_conociste_pendiente';

  /// Lo manda al backend. Sustituible en tests.
  @visibleForTesting
  static Future<void> Function(String opcion) enviarAlBackend =
      ApiServiceCore.registrarComoNosConociste;

  @visibleForTesting
  static void reiniciarParaTest() {
    enviarAlBackend = ApiServiceCore.registrarComoNosConociste;
  }

  /// Si ya se preguntó en este móvil (con respuesta o saltada).
  static Future<bool> yaPreguntado() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(claveHecho) ?? false;
  }

  /// Enseña la pregunta si aún no se hizo en este móvil y manda la
  /// respuesta. Vuelve cuando la pantalla se ha cerrado; si ya se había
  /// preguntado, vuelve enseguida (y reintenta lo pendiente).
  static Future<void> preguntarSiToca(BuildContext context) async {
    final navegador = Navigator.of(context);
    final prefs = await SharedPreferences.getInstance();
    if (prefs.getBool(claveHecho) ?? false) {
      await enviarPendiente();
      return;
    }
    final opcion = await navegador.push<String>(
      MaterialPageRoute(builder: (_) => const ComoNosConocisteScreen()),
    );
    final respuesta = opciones.contains(opcion) ? opcion! : saltado;
    await prefs.setString(clavePendiente, respuesta);
    await prefs.setBool(claveHecho, true);
    await enviarPendiente();
  }

  /// Manda la respuesta pendiente, si la hay. Si falla, se queda para el
  /// siguiente intento (el próximo login o la próxima vez que se llame).
  static Future<void> enviarPendiente() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final pendiente = prefs.getString(clavePendiente);
      if (pendiente == null) return;
      await enviarAlBackend(pendiente);
      await prefs.remove(clavePendiente);
    } catch (e) {
      debugPrint('¿Cómo nos conociste?: no se envió: $e');
    }
  }
}
