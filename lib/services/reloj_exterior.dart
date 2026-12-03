import 'dart:async';

import 'package:flutter/widgets.dart';

import '../theme/exterior_cuarto.dart';

/// Cada cuánto se recalcula el exterior mientras vive el reloj.
const Duration intervaloRelojExterior = Duration(minutes: 15);

/// El estado del exterior del cuarto de Nori según la hora (T-111b).
///
/// Lo calcula al crearse, al volver la app a primer plano y cada 15 minutos
/// con un `Timer`; solo avisa si el estado cambia. El reloj y la ubicación se
/// pasan en el constructor (en esta fase, sin ubicación: horas fijas). Hay que
/// llamar a [dispose] para parar el `Timer` y soltar el observador.
class RelojExterior extends ValueNotifier<EstadoExterior>
    with WidgetsBindingObserver {
  final DateTime Function() _ahora;

  /// Ubicación aproximada, o `null` (la fase 2 la pondrá; hoy siempre `null`).
  final double? latitud;
  final double? longitud;

  /// Si llueve. En esta fase nadie lo dice: siempre `false`.
  final bool lloviendo;

  /// Si nieva. Como [lloviendo]: en esta fase nadie lo dice, siempre `false`.
  final bool nevando;

  Timer? _timer;
  bool _vivo = true;

  RelojExterior({
    DateTime Function() ahora = DateTime.now,
    this.latitud,
    this.longitud,
    this.lloviendo = false,
    this.nevando = false,
    Duration intervalo = intervaloRelojExterior,
  }) : _ahora = ahora,
       super(
         estadoExterior(
           ahora(),
           latitud: latitud,
           longitud: longitud,
           lloviendo: lloviendo,
           nevando: nevando,
         ),
       ) {
    WidgetsBinding.instance.addObserver(this);
    _timer = Timer.periodic(intervalo, (_) => actualizar());
  }

  /// Recalcula con la hora de ahora. Nunca lanza.
  void actualizar() {
    if (!_vivo) return;
    // ValueNotifier no avisa si el valor es igual.
    value = estadoExterior(
      _ahora(),
      latitud: latitud,
      longitud: longitud,
      lloviendo: lloviendo,
      nevando: nevando,
    );
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) actualizar();
  }

  @override
  void dispose() {
    _vivo = false;
    _timer?.cancel();
    _timer = null;
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }
}
