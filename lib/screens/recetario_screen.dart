import 'dart:async';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../l10n/catalogos_core.dart';
import '../l10n/frases_comida.dart';
import '../l10n/mensajes_error.dart';
import '../l10n/norday_core_localizations.dart';
import '../services/analytics_service.dart';
import '../services/api_service_core.dart';
import '../theme/app_theme.dart';
import '../widgets/barra_progreso.dart';
import '../widgets/dibujo_comida.dart';
import '../widgets/estado_error.dart';
import '../widgets/estado_vacio.dart';
import '../widgets/fondo_identidad.dart';
import '../widgets/skeleton.dart';
import '../widgets/superficie_identidad.dart';

/// El recetario de Nori (T-108b): cada comida que ha probado, con una frase de
/// recuerdo, y las que faltan como una silueta con «???» y una pista. Es un
/// objetivo, no una obligación: sin rachas, sin avisos y sin «ahora o nunca».
class RecetarioScreen extends StatefulWidget {
  final int usuarioId;

  const RecetarioScreen({super.key, required this.usuarioId});

  @override
  State<RecetarioScreen> createState() => _RecetarioScreenState();
}

class _RecetarioScreenState extends State<RecetarioScreen> {
  List<Map<String, dynamic>> _entradas = const [];
  bool _cargando = true;
  Object? _error;

  @override
  void initState() {
    super.initState();
    unawaited(AnalyticsCore.recetarioAbierto());
    _cargar();
  }

  Future<void> _cargar() async {
    setState(() {
      _cargando = true;
      _error = null;
    });
    try {
      final entradas = await ApiServiceCore.getRecetario(widget.usuarioId);
      if (!mounted) return;
      setState(() {
        _entradas = entradas;
        _cargando = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e;
        _cargando = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = NordayCoreLocalizations.of(context)!;
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: Text(l.recetarioTitulo),
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
      body: Stack(
        fit: StackFit.expand,
        children: [
          const Positioned.fill(child: FondoIdentidad.habitacion()),
          SafeArea(
            child: _cargando
                ? _esqueletoRecetario()
                : _error != null
                ? _vistaError(l)
                : _vistaRecetario(l),
          ),
        ],
      ),
    );
  }

  /// Esqueleto de la carga: la línea de progreso, la barra y 2 × 2 tarjetas.
  Widget _esqueletoRecetario() {
    Widget fila() => const Row(
      children: [
        Expanded(child: SkeletonBox(height: 180, radius: AppRadius.lg)),
        SizedBox(width: AppSpacing.ms),
        Expanded(child: SkeletonBox(height: 180, radius: AppRadius.lg)),
      ],
    );
    return SkeletonPulso(
      key: const Key('esqueleto_recetario'),
      child: SingleChildScrollView(
        physics: const NeverScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.md,
          AppSpacing.sm,
          AppSpacing.md,
          0,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SkeletonBox(width: 160, height: 16),
            const SizedBox(height: 8),
            const SkeletonBox(height: 6),
            const SizedBox(height: 16),
            fila(),
            const SizedBox(height: AppSpacing.ms),
            fila(),
          ],
        ),
      ),
    );
  }

  Widget _vistaError(NordayCoreLocalizations l) {
    return EstadoError(
      texto: MensajesError.de(context, _error!, generico: l.errorGenerico),
      alReintentar: _cargar,
    );
  }

  Widget _vistaRecetario(NordayCoreLocalizations l) {
    if (_entradas.isEmpty) {
      return EstadoVacio(
        titulo: l.recetarioVacioTitulo,
        texto: l.recetarioVacioTexto,
      );
    }
    final total = _entradas.length;
    final probadas = _entradas.where((e) => e['probada'] == true).length;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.sm,
        AppSpacing.md,
        0,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l.recetarioProgreso(probadas, total),
            key: const ValueKey('recetario_progreso'),
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          BarraProgreso(valor: total == 0 ? 0.0 : probadas / total),
          const SizedBox(height: 16),
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.only(bottom: 24),
              itemCount: (total + 1) ~/ 2,
              separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.ms),
              itemBuilder: (context, i) => IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(child: _tarjeta(l, _entradas[2 * i])),
                    const SizedBox(width: AppSpacing.ms),
                    Expanded(
                      child: 2 * i + 1 < total
                          ? _tarjeta(l, _entradas[2 * i + 1])
                          : const SizedBox.shrink(),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _fechaCorta(DateTime dia) => DateFormat.MMMd(
    Localizations.localeOf(context).toLanguageTag(),
  ).format(dia);

  Widget _tarjeta(NordayCoreLocalizations l, Map<String, dynamic> e) {
    final t = tokens(context);
    final estilos = Theme.of(context).textTheme;
    final codigo = e['codigo'] as String? ?? '';
    final probada = e['probada'] == true;

    if (!probada) {
      final aLaVenta = e['aLaVenta'] == true;
      return SuperficieIdentidad(
        key: ValueKey('recetario_$codigo'),
        relleno: const EdgeInsets.all(12),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            DibujoComida(codigo: codigo, tamano: 48, silueta: true),
            const SizedBox(height: 12),
            Text(
              l.recetarioSinProbar,
              style: estilos.titleSmall?.copyWith(color: t.textMuted),
            ),
            const SizedBox(height: 4),
            Text(
              aLaVenta ? l.recetarioPistaTienda : l.recetarioPistaTemporada,
              textAlign: TextAlign.center,
              style: estilos.bodySmall?.copyWith(color: t.textMuted),
            ),
          ],
        ),
      );
    }

    final nombre = CatalogosCore.producto(
      context,
      codigo,
      e['nombre'] as String? ?? '',
    );
    final recuerdo = recuerdoDeComida(l, codigo);
    final primera = DateTime.tryParse(e['primeraVez'] as String? ?? '');
    final veces = (e['veces'] as num?)?.toInt() ?? 0;
    return SuperficieIdentidad(
      key: ValueKey('recetario_$codigo'),
      relleno: const EdgeInsets.all(12),
      child: Column(
        children: [
          DibujoComida(codigo: codigo, tamano: 48),
          const SizedBox(height: 8),
          Text(
            nombre,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: estilos.titleMedium?.copyWith(color: t.text),
          ),
          if (recuerdo != null) ...[
            const SizedBox(height: 4),
            Text(
              recuerdo,
              textAlign: TextAlign.center,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: estilos.bodySmall,
            ),
          ],
          const Spacer(),
          if (primera != null)
            Text(
              l.recetarioProbo(_fechaCorta(primera.toLocal())),
              textAlign: TextAlign.center,
              style: estilos.bodySmall?.copyWith(color: t.textMuted),
            ),
          Text(
            l.recetarioVeces(veces),
            textAlign: TextAlign.center,
            style: estilos.bodySmall?.copyWith(color: t.textMuted),
          ),
        ],
      ),
    );
  }
}
