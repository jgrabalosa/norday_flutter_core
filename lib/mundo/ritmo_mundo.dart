import 'dart:async';

import 'package:flutter/scheduler.dart';

/// Marca el paso de un mundo que se mueve solo, con un tope de imágenes por
/// segundo.
///
/// No es un `Ticker` porque un `Ticker` pide una imagen en cada refresco de la
/// pantalla, aunque luego no se pinte nada nuevo: con un tope de 30 en un
/// móvil de 120 se gastaría casi lo mismo. Aquí, entre paso y paso, la app no
/// pide nada.
class RitmoMundo {
  RitmoMundo(this._alPaso);

  /// Lo más que puede durar un paso: tras una parada larga no se da un salto.
  static const double pasoMaximo = .1;

  /// Cuánto antes se pide la imagen, para que caiga en el refresco que toca y
  /// no en el siguiente.
  static const Duration _antelacion = Duration(milliseconds: 5);

  final void Function(double segundos) _alPaso;

  /// Imágenes por segundo como mucho; `null`, las que dé la pantalla.
  int? maximo;

  Timer? _espera;
  int? _pedida;
  Duration? _antes;
  bool _enMarcha = false;

  bool get enMarcha => _enMarcha;

  void arranca() {
    if (_enMarcha) return;
    _enMarcha = true;
    _antes = null;
    _pide();
  }

  void para() {
    _enMarcha = false;
    _espera?.cancel();
    _espera = null;
    final pedida = _pedida;
    if (pedida != null) {
      SchedulerBinding.instance.cancelFrameCallbackWithId(pedida);
      _pedida = null;
    }
  }

  void _pide() =>
      _pedida = SchedulerBinding.instance.scheduleFrameCallback(_alPintar);

  void _alPintar(Duration ahora) {
    _pedida = null;
    if (!_enMarcha) return;
    final antes = _antes;
    _antes = ahora;
    final dt = antes == null ? 0.0 : (ahora - antes).inMicroseconds / 1e6;
    _alPaso(dt.clamp(0.0, pasoMaximo));
    // [_alPaso] puede haberlo parado.
    if (!_enMarcha || _pedida != null) return;
    final tope = maximo;
    if (tope == null) {
      _pide();
      return;
    }
    final hueco = Duration(microseconds: 1000000 ~/ tope) - _antelacion;
    if (hueco <= Duration.zero) {
      _pide();
    } else {
      _espera = Timer(hueco, _pide);
    }
  }
}
