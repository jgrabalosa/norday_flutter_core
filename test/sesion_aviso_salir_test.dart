import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:norday_flutter_core/l10n/norday_core_localizations.dart';
import 'package:norday_flutter_core/services/sesion_concentracion.dart';

/// El aviso fijo de la sesión dice la gracia de verdad: la de
/// `ReglasSesion`, 10 s por defecto (A17, T-270).
void main() {
  const esperado = {
    'es': 'Si sales más de 10 segundos, se acaba la sesión',
    'en': 'If you leave for more than 10 seconds, the session ends',
    'pt': 'Se saíres por mais de 10 segundos, a sessão acaba',
  };

  /// Con 10 minutos hechos, no volver no la pierde (D-155).
  const cuenta = {
    'es': 'Si no vuelves en 10 s, se acaba aquí. Lo hecho cuenta.',
    'en': "If you're not back in 10 s, it ends here. What you've done counts.",
    'pt': 'Se não voltares em 10 s, acaba aqui. O que fizeste conta.',
  };

  cuenta.forEach((idioma, texto) {
    test('sesionAvisoGraciaCuerpoCuenta, en $idioma', () {
      final l = lookupNordayCoreLocalizations(Locale(idioma));
      expect(l.sesionAvisoGraciaCuerpoCuenta(10), texto);
    });
  });

  esperado.forEach((idioma, texto) {
    test('sesionAvisoSalir con la gracia de siempre, en $idioma', () {
      final l = lookupNordayCoreLocalizations(Locale(idioma));
      final segundos = const ReglasSesion().gracia.inSeconds;
      expect(segundos, 10);
      expect(l.sesionAvisoSalir(segundos), texto);
    });
  });
}
