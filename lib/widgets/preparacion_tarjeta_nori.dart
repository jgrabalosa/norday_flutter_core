import 'dart:async';
import 'dart:io';

import 'package:flutter/widgets.dart';

import '../models/cuarto_nori.dart';
import '../services/arte_prendas_service.dart';
import '../services/manifiesto_compartido.dart';
import '../theme/casa_nori.dart';
import 'cuarto_en_pequeno.dart';
import 'cuarto_nori.dart' show rutaLuzCasa;

/// Por debajo de los 6 s que espera Habits antes de capturar.
const Duration plazoPiezaTarjetaNori = Duration(seconds: 4);

/// Lo que el cuarto de la postal carga asíncrono y la captura no puede
/// esperar por sí sola. Lo da [prepararTarjetaNori].
class PreparacionTarjetaNori {
  /// Lo puesto en el cuarto (sin pieza a prueba).
  final Map<String, String> casa;

  /// Las casillas del cuarto; `null` si no se pudieron leer.
  final CasillasCuarto? casillas;

  /// Casilla → fichero de su pieza.
  final Map<String, File> ficheros;

  /// La máscara del cristal, ya en la caché de imágenes; o `null`.
  final ImageProvider? mascaraCristal;

  const PreparacionTarjetaNori({
    required this.casa,
    required this.casillas,
    required this.ficheros,
    required this.mascaraCristal,
  });
}

/// Deja lista la postal de Nori: lee las casillas, baja en paralelo el fichero
/// de cada pieza puesta (como mucho [plazoPieza] cada una: pasado, sale sin
/// ella) y la máscara del cristal, y deja en la caché de imágenes la máscara y
/// la luz de la casa. Nunca lanza: lo que falle, no entra.
///
/// Con [casa] vacía no pide ni el manifiesto ni ficheros: solo las casillas y
/// la luz de la casa. [casa] `null`: `casaEquipadaNotifier.value`.
/// [cargarCasillas] e [imagen] son seams de test.
Future<PreparacionTarjetaNori> prepararTarjetaNori(
  BuildContext context, {
  Map<String, String>? casa,
  Future<CasillasCuarto> Function()? cargarCasillas,
  Future<File?> Function(String ruta)? imagen,
  Duration plazoPieza = plazoPiezaTarjetaNori,
}) async {
  final puesta = Map<String, String>.of(casa ?? casaEquipadaNotifier.value);

  CasillasCuarto? casillas;
  try {
    casillas = await (cargarCasillas ?? CasillasCuarto.cargar)();
  } catch (e) {
    debugPrint('prepararTarjetaNori: no se pudieron leer las casillas: $e');
  }

  final ficheros = <String, File>{};
  File? cristal;
  if (puesta.isNotEmpty) {
    try {
      await asegurarManifiesto();
    } catch (e) {
      debugPrint('prepararTarjetaNori: sin manifiesto: $e');
    }
    final pedir = imagen ?? ArtePrendasService().imagen;
    final objetos = manifiestoArteNotifier.value.objetos;

    Future<File?> bajar(String? ruta) async {
      if (ruta == null) return null;
      try {
        return await pedir(ruta).timeout(plazoPieza, onTimeout: () => null);
      } catch (_) {
        return null;
      }
    }

    final rutaCristal = rutaCristalDelCuarto(puesta);
    final sitios = [
      for (final c in casillasCasa)
        if (puesta[c] != null && casillaDisponible(c, puesta)) c,
    ];
    final resultados = await Future.wait([
      for (final c in sitios) bajar(objetos[puesta[c]]?.imagen),
      bajar(rutaCristal),
    ]);
    for (var i = 0; i < sitios.length; i++) {
      final f = resultados[i];
      if (f != null) ficheros[sitios[i]] = f;
    }
    cristal = resultados.last;
  }

  ImageProvider? mascara;
  if (cristal != null) {
    final proveedor = FileImage(cristal);
    if (context.mounted) {
      try {
        await precacheImage(proveedor, context);
        mascara = proveedor;
      } catch (_) {
        mascara = null;
      }
    }
  }
  if (context.mounted) {
    try {
      await precacheImage(
        const AssetImage(rutaLuzCasa, package: 'norday_flutter_core'),
        context,
      );
    } catch (_) {}
  }

  return PreparacionTarjetaNori(
    casa: puesta,
    casillas: casillas,
    ficheros: ficheros,
    mascaraCristal: mascara,
  );
}
