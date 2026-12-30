import 'dart:async';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/api_service_core.dart';
import '../theme/mascota_assets.dart';
import '../theme/estado_comida.dart';
import '../theme/mascota_refresh.dart';
import 'halo_identidad.dart';
import 'mascota_animada_viva.dart';

/// La Nori pequeña que va en una fila de la app, en su sitio (D-158). La
/// ilustración y su animación de reposo salen de `MascotaAnimadaViva`, el mismo
/// widget que usa la pantalla grande: aquí no se decide nada sobre fases ni
/// estados.
///
/// Hasta la D-158 flotaba por encima de la lista de Hoy y tapaba lo que hubiera
/// debajo.
class MiniMascota extends StatefulWidget {
  final int usuarioId;

  /// Lado de la caja.
  final double tamano;

  /// Al tocarla. Sin él, es un dibujo y el lector de pantalla no la lee.
  final VoidCallback? alTocar;

  const MiniMascota({
    super.key,
    required this.usuarioId,
    this.tamano = tamanoNominal,
    this.alTocar,
  });

  /// El lado de siempre: más que los 48 que pide un botón, sin que su fila
  /// crezca de más.
  static const double tamanoNominal = 56;

  @override
  State<MiniMascota> createState() => _MiniMascotaState();
}

class _MiniMascotaState extends State<MiniMascota>
    with AutomaticKeepAliveClientMixin {
  /// El halo aquí es un apunte, no el foco que es en la pantalla de mascota.
  static const double _intensidadHalo = 0.55;

  String? _estado;
  String? _fase;
  bool _oculta = false;

  /// Si ya hay una lectura buena. Hasta entonces, su hueco vacío: así nada da
  /// un salto ni sale, sin red, un huevo llorando que no es tu Nori.
  bool _leida = false;

  /// Va dentro de una lista: al salir de la pantalla no se pierde, y al volver
  /// no se pide otra vez.
  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _inicializar();
    // El estado de la comida (T-080) se carga también aquí: la mini Nori vive
    // fuera de la pantalla de Nori.
    unawaited(cargarEstadoComida(widget.usuarioId));
    // La mini-mascota vive fuera de la pantalla que provoca el cambio, así
    // que sin esta señal se quedaría con el ánimo del último `_inicializar()`.
    refrescoMascotaNotifier.addListener(_onRefrescoSolicitado);
  }

  @override
  void dispose() {
    refrescoMascotaNotifier.removeListener(_onRefrescoSolicitado);
    super.dispose();
  }

  void _onRefrescoSolicitado() => _inicializar();

  Future<void> _inicializar() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    final oculta = prefs.getBool('mini_mascota_oculta') ?? false;
    if (oculta != _oculta) setState(() => _oculta = oculta);
    try {
      final data = await ApiServiceCore.getMascota(widget.usuarioId);
      final String? fase = data['fase'];
      // Para el avatar (T-032): solo con una lectura buena.
      faseMascotaNotifier.value = fase;
      if (!mounted) return;
      setState(() {
        _estado = animoDeMascota(data);
        _fase = fase;
        _leida = true;
      });
    } catch (_) {
      // Si falla, se queda como estaba; el próximo aviso lo intenta otra vez.
    }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    if (_oculta) return const SizedBox.shrink();

    final caja = SizedBox.square(
      dimension: widget.tamano,
      child: !_leida
          ? null
          : Stack(
              alignment: Alignment.center,
              // El halo se derrama un poco fuera de la caja.
              clipBehavior: Clip.none,
              children: [
                HaloIdentidad(
                  tamano: widget.tamano,
                  intensidad: _intensidadHalo,
                ),
                ValueListenableBuilder<EstadoComida?>(
                  valueListenable: estadoComidaNotifier,
                  builder: (context, estadoComida, _) => MascotaAnimadaViva(
                    fase: _fase,
                    estado: _estado,
                    tamano: widget.tamano,
                    vestida: true,
                    estadoComida: estadoComida,
                  ),
                ),
              ],
            ),
    );

    final alTocar = widget.alTocar;
    if (alTocar == null) return ExcludeSemantics(child: caja);
    return ValueListenableBuilder<String?>(
      valueListenable: nombreMascotaNotifier,
      builder: (context, nombre, hijo) => Semantics(
        button: true,
        label: nombre ?? 'Nori',
        onTap: alTocar,
        excludeSemantics: true,
        child: hijo,
      ),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: alTocar,
        child: caja,
      ),
    );
  }
}
