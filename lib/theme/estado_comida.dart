import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Un estado de juego que deja una comida (T-080): Nori con hipo, o mimoso.
/// Es un juego encima de Nori: no cambia el ánimo ni nada del backend.
enum EstadoComida { hipo, mimoso }

/// El estado que deja la comida [codigo], o `null` si no deja ninguno.
EstadoComida? estadoDeComida(String? codigo) => switch (codigo) {
  'COMIDA_AGUA_GAS' => EstadoComida.hipo,
  'COMIDA_MIEL' => EstadoComida.mimoso,
  _ => null,
};

/// Cuánto dura el estado.
const Duration duracionEstadoComida = Duration(minutes: 10);

/// El reloj con el que se mira cuándo acaba un estado. Para los tests.
@visibleForTesting
DateTime Function() relojEstadoComida = DateTime.now;

/// El estado de Nori ahora mismo, o `null`. La escena y la mini Nori lo leen.
final ValueNotifier<EstadoComida?> estadoComidaNotifier = ValueNotifier(null);

/// El timer que quita el estado a su hora: uno solo, el del último estado.
Timer? _finEstado;

/// Para quién es el estado que está puesto (para borrar su clave al acabar).
int? _usuarioEstado;

String _clave(int usuarioId) => 'estado_comida_$usuarioId';

/// Una comida con estado la pone (y reinicia los 10 minutos); una normal no
/// hace nada. Se guarda por usuario en el móvil. Nunca lanza.
Future<void> registrarComidaEnEstado(int usuarioId, String? codigo) async {
  final estado = estadoDeComida(codigo);
  if (estado == null) return;
  final fin = relojEstadoComida().add(duracionEstadoComida);
  _poner(usuarioId, estado, fin);
  await _guardar(usuarioId, estado, fin);
}

/// Carga el estado guardado de [usuarioId], si aún no ha acabado. Si ya pasó,
/// o está mal escrito, lo quita y borra la clave. Nunca lanza.
Future<void> cargarEstadoComida(int usuarioId) async {
  try {
    final prefs = await SharedPreferences.getInstance();
    final guardado = prefs.getString(_clave(usuarioId));
    if (guardado == null) return;
    final partes = guardado.split('|');
    final estado = EstadoComida.values.where((e) => e.name == partes.first);
    final fin = partes.length == 2 ? DateTime.tryParse(partes[1]) : null;
    if (estado.isEmpty || fin == null || !fin.isAfter(relojEstadoComida())) {
      await prefs.remove(_clave(usuarioId));
      return;
    }
    _poner(usuarioId, estado.first, fin);
  } catch (_) {
    // Sin SharedPreferences, el estado vale para esta sesión.
  }
}

void _poner(int usuarioId, EstadoComida estado, DateTime fin) {
  _usuarioEstado = usuarioId;
  estadoComidaNotifier.value = estado;
  _finEstado?.cancel();
  final espera = fin.difference(relojEstadoComida());
  if (espera <= Duration.zero) {
    _terminar();
    return;
  }
  _finEstado = Timer(espera, _terminar);
}

Future<void> _guardar(int usuarioId, EstadoComida estado, DateTime fin) async {
  try {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _clave(usuarioId),
      '${estado.name}|${fin.toUtc().toIso8601String()}',
    );
  } catch (_) {
    // Sin guardar, vale para esta sesión.
  }
}

/// El fin del estado: lo quita y borra su clave.
void _terminar() {
  _finEstado?.cancel();
  _finEstado = null;
  estadoComidaNotifier.value = null;
  final id = _usuarioEstado;
  _usuarioEstado = null;
  if (id == null) return;
  unawaited(() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_clave(id));
    } catch (_) {}
  }());
}

/// Deja el estado como al arrancar: sin estado y sin timer. Para los tests.
/// No borra lo guardado en el móvil.
@visibleForTesting
void reiniciarEstadoComidaParaTest() {
  _finEstado?.cancel();
  _finEstado = null;
  _usuarioEstado = null;
  estadoComidaNotifier.value = null;
}
