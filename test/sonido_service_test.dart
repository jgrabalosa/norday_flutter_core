import 'package:audioplayers/audioplayers.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:norday_flutter_core/norday_flutter_core.dart';

/// Los efectos (logro, completar) son sonidos de la interfaz: en Android
/// siguen el modo silencio y el volumen del sistema, no el de la música, no
/// quitan el foco a otra app y suenan a la mitad.
void main() {
  test('el contexto de los efectos es el de un sonido de la interfaz', () {
    final android = SonidoService.contextoEfectos.android;
    expect(android.usageType, AndroidUsageType.assistanceSonification);
    expect(android.contentType, AndroidContentType.sonification);
    expect(android.audioFocus, AndroidAudioFocus.none);
  });

  test('los efectos suenan a la mitad', () {
    expect(SonidoService.volumenEfectos, 0.5);
  });
}
