import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:norday_flutter_core/l10n/norday_core_localizations.dart';
import 'package:norday_flutter_core/services/sesion_concentracion.dart';

/// El aviso fijo de la sesión dice la gracia de verdad: la de
/// `ReglasSesion`, 10 s por defecto (A17, T-270).
void main() {
  const esperado = {
    'es': 'Si sales más de 10 segundos, pierdes la sesión',
    'en': 'If you leave for more than 10 seconds, you lose the session',
    'pt': 'Se saíres por mais de 10 segundos, perdes a sessão',
  };

  esperado.forEach((idioma, texto) {
    test('sesionAvisoSalir con la gracia de siempre, en $idioma', () {
      final l = lookupNordayCoreLocalizations(Locale(idioma));
      final segundos = const ReglasSesion().gracia.inSeconds;
      expect(segundos, 10);
      expect(l.sesionAvisoSalir(segundos), texto);
    });
  });
}
