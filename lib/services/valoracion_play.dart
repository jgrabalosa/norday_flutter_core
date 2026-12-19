import 'package:flutter/foundation.dart';
import 'package:in_app_review/in_app_review.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Motor: pedir la valoración de Google Play (D-132). Una sola vez por móvil
/// y app; cuándo, lo decide cada app (Habits, tras el primer día completado
/// o desde el tercer día tras un check; Focus, tras la tercera sesión que
/// cuenta).
///
/// La tarjeta de Google sale tal cual, como piden sus normas
/// (developer.android.com/guide/playcore/in-app-review): nada de preguntas
/// antes ni durante, nada encima y ningún botón que la lance. Google además
/// decide si la enseña (tiene un cupo) y no dice si salió ni si se puntuó:
/// por eso «pedida» es solo que se llamó, y no se insiste nunca.
///
/// La marca es del dispositivo, no de la cuenta: cerrar sesión no la borra.
/// Nunca lanza.
class ValoracionPlay {
  const ValoracionPlay._();

  static const claveHecha = 'valoracion_play_pedida';

  /// Lo que abre la tarjeta. Sustituible en tests.
  @visibleForTesting
  static Future<void> Function() solicitar = _conInAppReview;

  @visibleForTesting
  static void reiniciarParaTest() {
    solicitar = _conInAppReview;
  }

  static Future<void> _conInAppReview() async {
    final review = InAppReview.instance;
    // `requestReview()` no dice si se enseñó la tarjeta ni si se puntuó.
    if (await review.isAvailable()) await review.requestReview();
  }

  /// Si ya se pidió en este móvil.
  static Future<bool> yaPedida() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(claveHecha) ?? false;
  }

  /// La pide si aún no se pidió en este móvil. Devuelve `true` si la pidió
  /// ahora (para que la app apunte su evento), `false` si ya estaba pedida.
  /// La marca se pone antes de llamar a Google: si falla, no se insiste.
  static Future<bool> pedirSiToca() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      if (prefs.getBool(claveHecha) ?? false) return false;
      await prefs.setBool(claveHecha, true);
      try {
        await solicitar();
      } catch (e) {
        debugPrint('Valoración de Play: no se pudo pedir: $e');
      }
      return true;
    } catch (e) {
      debugPrint('Valoración de Play: $e');
      return false;
    }
  }
}
