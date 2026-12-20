import 'package:flutter/foundation.dart';
import 'package:url_launcher/url_launcher.dart';

/// La política de privacidad de Norday, común a todas las apps. Es la misma
/// dirección que está dada de alta en Play Console: no se cambia aquí sin
/// cambiarla antes en la consola.
const String urlPoliticaPrivacidad = 'https://api.norday.app/privacidad.html';

/// Seam de test de [abrirPoliticaPrivacidad]: quién abre el `Uri`. En
/// producción, `url_launcher` en el navegador.
@visibleForTesting
Future<bool> Function(Uri) abrirEnlacePrivacidad = _abrirFuera;

@visibleForTesting
void reiniciarPoliticaPrivacidadParaTest() {
  abrirEnlacePrivacidad = _abrirFuera;
}

Future<bool> _abrirFuera(Uri uri) =>
    launchUrl(uri, mode: LaunchMode.externalApplication);

/// Abre [urlPoliticaPrivacidad] en el navegador. Devuelve `false` si no se
/// pudo (la pantalla lo avisa) y nunca lanza.
Future<bool> abrirPoliticaPrivacidad() async {
  try {
    return await abrirEnlacePrivacidad(Uri.parse(urlPoliticaPrivacidad));
  } catch (e) {
    debugPrint('Política de privacidad: no se pudo abrir: $e');
    return false;
  }
}
