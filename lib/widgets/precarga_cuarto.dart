import 'dart:async';
import 'dart:io';

import 'package:flutter/widgets.dart';

import '../models/manifiesto_arte.dart';
import '../services/arte_prendas_service.dart';
import '../services/manifiesto_compartido.dart';
import '../theme/capas_nori.dart';
import '../theme/casa_nori.dart';
import '../theme/mascota_refresh.dart';
import '../theme/prendas.dart';
import 'cuarto_en_pequeno.dart' show rutasDelCuarto;

/// Las rutas de las prendas puestas que se pintan ahora (fase y estado de
/// Nori), según [manifiesto]. Las mismas que decide `NoriVestida`.
List<String> rutasDePrendasPuestas({
  required Map<String, String> puestas,
  required ManifiestoArte manifiesto,
  String? fase,
  String? estado,
}) {
  if (puestas.isEmpty) return const [];
  return [
    for (final c in capasNori(
      fase: fase,
      estado: estado,
      puestas: puestas,
      manifiesto: manifiesto,
    ).prendas)
      c.ruta,
  ];
}

final Map<int, Future<void>> _enMarcha = {};

/// Deja listo el cuarto de Nori antes de entrar en él (T-241): asegura el
/// manifiesto, resuelve el fichero de cada pieza de la casa puesta y de cada
/// prenda puesta (quedan en la caché común de `ArtePrendasService`) y los
/// decodifica en la caché de imágenes, al ancho de la pantalla.
///
/// Se llama con `unawaited` mientras el usuario está en otra pestaña. Nunca
/// lanza y no bloquea. Dos llamadas seguidas para el mismo [usuarioId] comparten
/// el trabajo en marcha. [imagen] y [casa]/[prendas] son seams de test.
Future<void> precargarCuarto(
  BuildContext context, {
  required int usuarioId,
  @visibleForTesting Future<File?> Function(String ruta)? imagen,
  @visibleForTesting Map<String, String>? casa,
  @visibleForTesting Map<String, String>? prendas,
}) {
  final enMarcha = _enMarcha[usuarioId];
  if (enMarcha != null) return enMarcha;
  late final Future<void> hecho;
  hecho = _precargar(context, imagen, casa, prendas).whenComplete(() {
    if (identical(_enMarcha[usuarioId], hecho)) _enMarcha.remove(usuarioId);
  });
  _enMarcha[usuarioId] = hecho;
  return hecho;
}

Future<void> _precargar(
  BuildContext context,
  Future<File?> Function(String ruta)? imagen,
  Map<String, String>? casa,
  Map<String, String>? prendas,
) async {
  try {
    // Lo que depende del contexto, antes de esperar nada.
    final ratio = MediaQuery.maybeDevicePixelRatioOf(context) ?? 1.0;
    final ancho = MediaQuery.maybeSizeOf(context)?.width ?? 400.0;
    final anchoPx = (ancho * ratio).ceil().clamp(1, 4096);

    await asegurarManifiesto();
    final manifiesto = manifiestoArteNotifier.value;
    final rutas = <String>{
      ...rutasDelCuarto(casa ?? casaEquipadaNotifier.value),
      ...rutasDePrendasPuestas(
        puestas: prendas ?? prendasEquipadasNotifier.value,
        manifiesto: manifiesto,
        fase: faseMascotaNotifier.value,
      ),
    };
    final pedir = imagen ?? ArtePrendasService().imagen;
    await Future.wait([
      for (final ruta in rutas)
        () async {
          try {
            final fichero = await pedir(ruta);
            if (fichero == null) return;
            ArtePrendasService.registrarEncontrada(ruta, fichero);
            if (!context.mounted) return;
            await precacheImage(
              ResizeImage(FileImage(fichero), width: anchoPx),
              context,
              onError: (_, _) {},
            );
          } catch (_) {
            // Una pieza que no llega se pinta luego como siempre.
          }
        }(),
    ]);
  } catch (e) {
    debugPrint('precargarCuarto: $e');
  }
}
