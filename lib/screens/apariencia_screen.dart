import 'package:flutter/material.dart';

import '../l10n/catalogos_core.dart';
import '../l10n/mensajes_error.dart';
import '../l10n/norday_core_localizations.dart';
import '../models/escaparate_tienda.dart';
import '../services/api_service_core.dart';
import '../services/celebracion_service.dart';
import '../theme/app_theme.dart';
import '../theme/equipamiento.dart';
import '../theme/identidades_paleta.dart';
import '../widgets/estado_error.dart';
import '../widgets/fondo_identidad.dart';
import '../widgets/preview_identidad_tienda.dart';
import '../widgets/skeleton.dart';
import '../widgets/superficie_identidad.dart';
import 'tienda_screen.dart';

/// Apariencia (T-070a): la pantalla para cambiar de identidad. Enseña las
/// identidades que tienes, con una vista previa cada una; la equipada va marcada
/// «En uso». Tocar otra la equipa, como lo hace Colección. Abajo, si hay alguna
/// identidad que no tienes, un enlace al escaparate, en la pestaña Identidades.
///
/// La identidad la pone el backend (`Equipamiento.equiparTema`); esta pantalla
/// solo la elige y se repinta con `identidadEquipadaNotifier`.
class AparienciaScreen extends StatefulWidget {
  final int usuarioId;

  /// Cómo volver a la pantalla de Nori desde el escaparate (el de «Ver más»).
  final VoidCallback? alIrANori;

  const AparienciaScreen({super.key, required this.usuarioId, this.alIrANori});

  /// Seams de test: de dónde salen el catálogo y el inventario. En producción,
  /// el backend.
  @visibleForTesting
  static Future<List<dynamic>> Function() obtenerCatalogo =
      ApiServiceCore.getCatalogoProductos;

  @visibleForTesting
  static Future<List<dynamic>> Function(int) obtenerInventario =
      ApiServiceCore.getInventarioProductos;

  @visibleForTesting
  static void reiniciarParaTest() {
    obtenerCatalogo = ApiServiceCore.getCatalogoProductos;
    obtenerInventario = ApiServiceCore.getInventarioProductos;
  }

  @override
  State<AparienciaScreen> createState() => _AparienciaScreenState();
}

class _AparienciaScreenState extends State<AparienciaScreen> {
  bool _cargando = true;

  /// Ya cargó bien alguna vez; solo si no, un fallo sale como pantalla de error.
  bool _cargada = false;
  Object? _errorCarga;
  List<dynamic> _catalogo = const [];

  /// Los ids de producto que tienes, de cualquier categoría.
  Set<int> _tenidos = {};

  /// El producto que se está equipando; mientras, sus tarjetas no responden.
  int? _procesando;

  @override
  void initState() {
    super.initState();
    identidadEquipadaNotifier.addListener(_repintar);
    _cargarDatos();
  }

  @override
  void dispose() {
    identidadEquipadaNotifier.removeListener(_repintar);
    super.dispose();
  }

  void _repintar() {
    if (mounted) setState(() {});
  }

  Future<void> _cargarDatos() async {
    try {
      final catalogo = await AparienciaScreen.obtenerCatalogo();
      final inventario = await AparienciaScreen.obtenerInventario(
        widget.usuarioId,
      );
      final tenidos = <int>{
        for (final up in inventario)
          if (up['producto']?['productoId'] is int)
            up['producto']['productoId'] as int,
      };
      if (!mounted) return;
      setState(() {
        _catalogo = catalogo;
        _tenidos = tenidos;
        _cargando = false;
        _cargada = true;
        _errorCarga = null;
      });
    } catch (e) {
      if (!mounted) return;
      if (_cargada) {
        setState(() => _cargando = false);
        MensajesError.enSnackBar(
          context,
          e,
          generico: NordayCoreLocalizations.of(context)!.tiendaError,
        );
      } else {
        setState(() {
          _cargando = false;
          _errorCarga = e;
        });
      }
    }
  }

  void _reintentar() {
    setState(() {
      _cargando = true;
      _errorCarga = null;
    });
    _cargarDatos();
  }

  /// Las identidades que tienes, en el orden del catálogo.
  List<Map> get _tuyas => [
    for (final p in _catalogo)
      if (p is Map &&
          p['categoria'] == 'Tema' &&
          catalogoIdentidades[p['codigo']] != null &&
          _tenidos.contains(p['productoId']))
        p,
  ];

  /// ¿Hay alguna identidad del catálogo que no tienes?
  bool get _hayAjenas => _catalogo.any(
    (p) =>
        p is Map &&
        p['categoria'] == 'Tema' &&
        catalogoIdentidades[p['codigo']] != null &&
        !_tenidos.contains(p['productoId']),
  );

  /// Equipa la identidad. Un segundo toque mientras tanto no llama otra vez, ni
  /// uno dado antes de que la tarjeta se repinte con «En uso» (ya es la
  /// equipada: no hay nada que hacer).
  Future<void> _equipar(int productoId, String codigo) async {
    if (_procesando != null) return;
    if (identidadEquipadaNotifier.value.codigo == codigo) return;
    setState(() => _procesando = productoId);
    List<String> logros = const [];
    try {
      logros = await Equipamiento.equiparTema(
        widget.usuarioId,
        productoId,
        codigo,
      );
    } catch (e) {
      if (mounted) {
        MensajesError.enSnackBar(
          context,
          e,
          generico: NordayCoreLocalizations.of(context)!.tiendaError,
        );
      }
    } finally {
      if (mounted) setState(() => _procesando = null);
    }
    if (mounted) await CelebracionService.mostrar(logros);
  }

  /// Abre el escaparate en Identidades. Al volver, recarga: puede que haya
  /// comprado una.
  Future<void> _verMas() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => TiendaScreen(
          usuarioId: widget.usuarioId,
          escaparate: true,
          pestanaInicial: PestanaTienda.identidades,
          alIrANori: widget.alIrANori,
        ),
      ),
    );
    if (mounted) await _cargarDatos();
  }

  @override
  Widget build(BuildContext context) {
    final l = NordayCoreLocalizations.of(context)!;
    final t = tokens(context);
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: Text(l.aparienciaTitulo),
        // Transparente, como las pantallas del Menú: la nebulosa se ve.
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
      body: Stack(
        fit: StackFit.expand,
        children: [
          const Positioned.fill(child: FondoIdentidad.habitacion()),
          _cargando
              ? SafeArea(child: _esqueletoApariencia())
              : _errorCarga != null
              ? SafeArea(
                  child: EstadoError(
                    texto: MensajesError.de(
                      context,
                      _errorCarga!,
                      generico: l.tiendaError,
                    ),
                    alReintentar: _reintentar,
                  ),
                )
              : SafeArea(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(24, 16, 24, 48),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          l.aparienciaExplicacion,
                          style: Theme.of(
                            context,
                          ).textTheme.bodyMedium?.copyWith(color: t.textMuted),
                        ),
                        const SizedBox(height: 16),
                        for (final p in _tuyas) _tarjeta(l, p),
                        if (_hayAjenas)
                          Align(
                            alignment: Alignment.centerLeft,
                            child: TextButton(
                              onPressed: _verMas,
                              child: Text(l.aparienciaVerTienda),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
        ],
      ),
    );
  }

  /// Esqueleto de la carga: el texto de arriba y dos tarjetas del alto de una
  /// previa de verdad (428, medido en el test).
  Widget _esqueletoApariencia() {
    return const SkeletonPulso(
      key: Key('esqueleto_apariencia'),
      child: SingleChildScrollView(
        physics: NeverScrollableScrollPhysics(),
        padding: EdgeInsets.fromLTRB(24, 16, 24, 48),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SkeletonBox(height: 14),
            SizedBox(height: 8),
            SkeletonBox(width: 200, height: 14),
            SizedBox(height: 16),
            SkeletonBox(height: 428, radius: AppRadius.lg),
            SizedBox(height: 12),
            SkeletonBox(height: 428, radius: AppRadius.lg),
          ],
        ),
      ),
    );
  }

  /// Una identidad que tienes: su nombre, su vista previa y, si es la
  /// equipada, el borde de su color y «En uso».
  Widget _tarjeta(NordayCoreLocalizations l, Map producto) {
    final t = tokens(context);
    final productoId = producto['productoId'] as int;
    final codigo = producto['codigo'] as String;
    final identidadTema = catalogoIdentidades[codigo]!;
    final equipada = identidadEquipadaNotifier.value.codigo == codigo;
    final ocupada = _procesando == productoId;
    final texto = Theme.of(context).textTheme;

    return SuperficieIdentidad(
      key: ValueKey('apariencia_$productoId'),
      margen: const EdgeInsets.only(bottom: 12),
      relleno: const EdgeInsets.all(16),
      filo: equipada
          ? BorderSide(color: identidadTema.tokens.primaryTrazo, width: 2)
          : null,
      onTap: equipada || _procesando != null
          ? null
          : () => _equipar(productoId, codigo),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  CatalogosCore.producto(
                    context,
                    codigo,
                    producto['nombre'] as String? ?? '',
                  ),
                  style: texto.titleMedium?.copyWith(color: t.text),
                ),
              ),
              if (equipada)
                Text(
                  l.objetoEquipado,
                  style: texto.labelMedium?.copyWith(color: t.successText),
                ),
              if (ocupada)
                const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
            ],
          ),
          const SizedBox(height: 12),
          // La maqueta necesita su altura natural (la de la elección de
          // identidad, que la pone con `Expanded`); aquí se le da una fija.
          SizedBox(
            height: 320,
            child: MaquetaPreviewIdentidad(identidad: identidadTema),
          ),
        ],
      ),
    );
  }
}
