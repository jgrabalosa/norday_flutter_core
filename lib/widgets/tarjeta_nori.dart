import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../l10n/mensajes_mascota.dart';
import '../models/manifiesto_arte.dart';
import '../l10n/norday_core_localizations.dart';
import '../l10n/textos_app.dart';
import '../theme/app_theme.dart';
import '../theme/casa_nori.dart';
import '../theme/exterior_cuarto.dart';
import 'cuarto_en_pequeno.dart';
import 'fondo_identidad.dart';
import 'preparacion_tarjeta_nori.dart';

/// Lo que la pantalla de Nori entrega a quien comparte: la fase que está
/// viendo (puede ser otra que la que le toca por nivel), su nombre (vacío si
/// aún no tiene), su nivel y lo que se ve por la ventana. Es lo único que
/// `TarjetaNori` necesita pintar.
class DatosNori {
  /// Código de fase tal y como lo manda el backend (`HUEVO`, `CRIA`…).
  final String fase;
  final String nombre;
  final int nivel;

  /// Lo que se ve por la ventana del cuarto al pulsar «Compartir» (el
  /// `RelojExterior` de la pantalla). `null`: la tarjeta usa el de la hora.
  final EstadoExterior? exterior;

  const DatosNori({
    required this.fase,
    required this.nombre,
    required this.nivel,
    this.exterior,
  });
}

/// La postal de Nori para compartir: una imagen quieta de [ancho] × [alto]
/// lógicos (360 × 450, para capturarla a 1080 × 1350 con `pixelRatio` 3).
///
/// Arriba, el cuarto de Nori a sangre (360 × 360, `CuartoEnPequeno(aSangre:
/// true)`, sin techo): lo puesto, la ventana con el [exterior] y Nori quieta,
/// contenta y vestida. Debajo, su nombre, el nivel y la marca. Sin aro de XP
/// ni halo animado. No llama al backend: recibe todo por parámetros.
///
/// Para capturarla, primero `prepararTarjetaNori` y su resultado en
/// [preparacion]: así todo sale en el primer fotograma y lo que queda por
/// decodificar son `RenderImage`. Sin [preparacion] el cuarto se carga solo,
/// como en la Tienda: sirve para verla en un test o en pantalla, no para
/// capturarla al instante.
///
/// La marca de abajo es [marca]; sin ella, el nombre que la app registró en
/// `TextosApp.nombre` (o «Norday»). El core no conoce ninguna app.
///
/// [prendas], [manifiesto] e [imagen] son para los tests, como en
/// `NoriVestida`.
class TarjetaNori extends StatelessWidget {
  static const double ancho = 360;
  static const double alto = 450;

  final String fase;
  final String nombre;
  final int nivel;

  /// Sin uso desde T-153a (9-dic): la postal pinta el cuarto, que no tiene
  /// terrario. Se quitará cuando Habits deje de pasarlo.
  final bool nieve;
  final String? marca;

  /// Lo que el cuarto necesita ya cargado (ver `prepararTarjetaNori`).
  final PreparacionTarjetaNori? preparacion;

  /// Lo que se ve por la ventana; `null`: el de la hora de ahora.
  final EstadoExterior? exterior;

  final ValueListenable<Map<String, String>>? prendas;
  final ValueListenable<ManifiestoArte>? manifiesto;
  final Future<File?> Function(String ruta)? imagen;

  const TarjetaNori({
    super.key,
    required this.fase,
    required this.nombre,
    required this.nivel,
    this.nieve = false,
    this.marca,
    this.preparacion,
    this.exterior,
    this.prendas,
    this.manifiesto,
    this.imagen,
  });

  /// Atajo desde lo que entrega `MascotaScreen.alCompartir`.
  TarjetaNori.de(
    DatosNori datos, {
    Key? key,
    bool nieve = false,
    String? marca,
    PreparacionTarjetaNori? preparacion,
  }) : this(
         key: key,
         fase: datos.fase,
         nombre: datos.nombre,
         nivel: datos.nivel,
         nieve: nieve,
         marca: marca,
         preparacion: preparacion,
         exterior: datos.exterior,
       );

  @override
  Widget build(BuildContext context) {
    final t = tokens(context);
    final l = NordayCoreLocalizations.of(context)!;
    final titulo = nombre.trim().isEmpty
        ? MensajesMascota.fase(l, fase)
        : nombre.trim();
    final tema = Theme.of(context).textTheme;
    final prep = preparacion;

    return SizedBox(
      width: ancho,
      height: alto,
      child: ClipRect(
        child: Stack(
          fit: StackFit.expand,
          children: [
            // La base opaca: `FondoIdentidad` no la pinta (en la app la pone
            // el Scaffold), y sin ella el PNG sale con agujeros. Como en
            // `TarjetaCierreDia` de Habits.
            ColoredBox(color: t.bg),
            const FondoIdentidad(),
            Column(
              children: [
                SizedBox(
                  width: ancho,
                  height: ancho,
                  child: CuartoEnPequeno(
                    aSangre: true,
                    casa: prep?.casa ?? casaEquipadaNotifier.value,
                    fase: fase,
                    exterior: exterior ?? estadoExterior(DateTime.now()),
                    casillas: prep?.casillas,
                    ficheros: prep?.ficheros,
                    mascaraCristal: prep?.mascaraCristal,
                    prendas: prendas,
                    manifiesto: manifiesto,
                    imagen: imagen,
                  ),
                ),
                Expanded(
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.lg,
                          ),
                          child: Text(
                            titulo,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.center,
                            style: tema.titleLarge?.copyWith(color: t.text),
                          ),
                        ),
                        Text(
                          l.mascotaNivel(nivel),
                          style: tema.titleSmall?.copyWith(color: t.textMuted),
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          marca ?? TextosApp.nombreDe(context),
                          style: tema.labelMedium?.copyWith(
                            color: t.textMuted,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
