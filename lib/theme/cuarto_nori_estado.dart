import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/cuarto_nori.dart';

/// El código de la pieza de serie de cada casilla y fondo del cuarto: el
/// relleno provisional, hasta que haya arte.
const String codigoPiezaProvisional = 'provisional';

/// Lo que hay puesto en el cuarto: casilla o fondo → código. Tiene TODAS las
/// casillas y fondos del JSON (de momento, todas «provisional»); está vacío
/// hasta que se llama a [aplicarCuartoEquipado] con las casillas cargadas.
///
/// Como el de la casa (`casaEquipadaNotifier`), pero todavía no habla con el
/// backend.
final ValueNotifier<Map<String, String>> cuartoEquipadoNotifier = ValueNotifier(
  const {},
);

/// Aplica lo puesto en el cuarto. Solo se queda con las casillas y fondos que
/// existen en [casillas]; lo que falta es «provisional». Publica un mapa que no
/// se puede modificar desde fuera y no avisa si no ha cambiado.
void aplicarCuartoEquipado(
  CasillasCuarto casillas,
  Map<String, String> cuarto,
) {
  final nuevo = Map<String, String>.unmodifiable({
    for (final id in casillas.ids) id: cuarto[id] ?? codigoPiezaProvisional,
  });
  if (mapEquals(nuevo, cuartoEquipadoNotifier.value)) return;
  cuartoEquipadoNotifier.value = nuevo;
}

/// La clave de la copia local del cuarto de un usuario.
String claveCopiaCuarto(int usuarioId) => 'cuarto_nori_$usuarioId';

/// Guarda lo puesto en el cuarto como copia local: solo lo que no es
/// provisional, o nada (se quita la clave) si todo lo es. Un fallo de prefs
/// nunca rompe nada: solo se pierde la copia.
Future<void> guardarCopiaCuarto(
  int usuarioId,
  Map<String, String> cuarto,
) async {
  final distinto = {
    for (final e in cuarto.entries)
      if (e.value != codigoPiezaProvisional) e.key: e.value,
  };
  try {
    final prefs = await SharedPreferences.getInstance();
    if (distinto.isEmpty) {
      await prefs.remove(claveCopiaCuarto(usuarioId));
    } else {
      await prefs.setString(claveCopiaCuarto(usuarioId), jsonEncode(distinto));
    }
  } catch (_) {
    // Sin copia local, el cuarto vuelve a lo provisional sin red.
  }
}

/// Lee la copia local del cuarto del usuario (solo casillas que existen) y la
/// aplica. Sin copia o con una corrupta, todo queda «provisional».
Future<void> aplicarCopiaCuarto(CasillasCuarto casillas, int usuarioId) async {
  var copia = const <String, String>{};
  try {
    final prefs = await SharedPreferences.getInstance();
    final texto = prefs.getString(claveCopiaCuarto(usuarioId));
    final json = texto == null ? null : jsonDecode(texto);
    if (json is Map) {
      copia = {
        for (final id in casillas.ids)
          if (json[id] is String) id: json[id] as String,
      };
    }
  } catch (_) {
    // Copia ilegible: se trata como si no hubiera.
  }
  aplicarCuartoEquipado(casillas, copia);
}
