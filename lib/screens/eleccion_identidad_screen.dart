import 'package:flutter/material.dart';
import '../l10n/norday_core_localizations.dart';
import '../l10n/mensajes_error.dart';
import '../services/api_error.dart';
import '../services/api_service_core.dart';
import '../services/celebracion_service.dart';
import '../theme/equipamiento.dart';
import '../theme/identidad_paleta.dart';
import '../theme/identidades_paleta.dart';
import '../widgets/estado_error.dart';
import '../theme/app_theme.dart';
import '../widgets/preview_identidad_tienda.dart';
import '../widgets/skeleton.dart';

/// Un punto del esqueleto del carrusel: círculo de 8 con el color de carga.
class _PuntoEsqueleto extends StatelessWidget {
  const _PuntoEsqueleto();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(horizontal: 4),
      child: SkeletonBox(width: 8, height: 8, radius: 4),
    );
  }
}

/// Una identidad del catálogo emparejada con el productoId que le asignó el
/// backend. Los productoId son autogenerados por la base de datos y cambian
/// entre instalaciones — el único identificador estable es el código, así que
/// el emparejamiento se hace aquí, no se cablea.
class _ItemIdentidad {
  final IdentidadPaleta identidad;
  final int productoId;
  const _ItemIdentidad(this.identidad, this.productoId);
}

/// Elección de identidad en el onboarding: el usuario ya está registrado y
/// tiene que salir con una identidad equipada, así que esta pantalla no
/// tiene salida (sin AppBar, sin retroceso). Un 409 al elegir no es un
/// error — significa que la red de seguridad del backend ya le dio una — y
/// se trata igual que el éxito: atraparlo en un error irresoluble sería peor.
class EleccionIdentidadScreen extends StatefulWidget {
  final int usuarioId;

  /// Se llama tras elegir con éxito. La app decide a dónde ir.
  final VoidCallback alElegir;

  /// Si no es `null`, debajo del botón sale el enlace «Ya tengo cuenta» y lo
  /// llama al pulsarlo. Qué pasa después lo decide la app.
  final VoidCallback? alTenerCuenta;

  const EleccionIdentidadScreen({
    super.key,
    required this.usuarioId,
    required this.alElegir,
    this.alTenerCuenta,
  });

  @override
  State<EleccionIdentidadScreen> createState() =>
      _EleccionIdentidadScreenState();
}

class _EleccionIdentidadScreenState extends State<EleccionIdentidadScreen> {
  // Profundidad primero por ser la identidad base de la app.
  static const _codigosIdentidad = [
    'TEMA_PROFUNDIDAD',
    'TEMA_NEOTOKYO_PLUS',
    'TEMA_DULCE',
  ];

  final PageController _controlador = PageController(viewportFraction: 0.84);
  int _paginaActual = 0;

  bool _cargandoCatalogo = true;
  Object? _fallocatalogo;
  List<_ItemIdentidad> _items = [];

  bool _enviando = false;
  String? _errorEleccion;

  @override
  void initState() {
    super.initState();
    _cargarCatalogo();
  }

  @override
  void dispose() {
    _controlador.dispose();
    super.dispose();
  }

  /// El productoId no está en catalogoIdentidades a propósito (ver
  /// identidad_paleta.dart: "nada de ids cableados en el cliente"), así que
  /// hace falta pedir el catálogo real y cruzar por código, igual que hace
  /// tienda_screen.dart en sentido inverso.
  Future<void> _cargarCatalogo() async {
    setState(() {
      _cargandoCatalogo = true;
      _fallocatalogo = null;
    });

    try {
      final catalogo = await ApiServiceCore.getCatalogoProductos();
      final porCodigo = <String, dynamic>{};
      for (final producto in catalogo) {
        final codigo = producto['codigo'] as String?;
        if (codigo != null) porCodigo[codigo] = producto;
      }

      final items = <_ItemIdentidad>[];
      for (final codigo in _codigosIdentidad) {
        final producto = porCodigo[codigo];
        final identidad = catalogoIdentidades[codigo];
        if (producto == null || identidad == null) continue;
        if (producto['activo'] != true) continue;
        items.add(_ItemIdentidad(identidad, producto['productoId'] as int));
      }

      if (!mounted) return;
      setState(() {
        _items = items;
        _cargandoCatalogo = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _cargandoCatalogo = false;
        _fallocatalogo = e;
      });
    }
  }

  Future<void> _elegir(NordayCoreLocalizations l) async {
    setState(() {
      _enviando = true;
      _errorEleccion = null;
    });

    final productoId = _items[_paginaActual].productoId;
    try {
      final logros = await ApiServiceCore.elegirIdentidad(
        widget.usuarioId,
        productoId,
      );
      // El backend ya la equipó, pero los notifiers que pintan la app siguen
      // como estaban desde el login, cuando el usuario no tenía ninguna. Sin
      // esto se entra con el aspecto por defecto aunque se haya elegido otro.
      aplicarIdentidadEquipada(_items[_paginaActual].identidad.codigo);
      if (!mounted) return;
      // La celebración va ANTES de alElegir(), no después: la pantalla sigue
      // montada, la identidad recién elegida ya está aplicada —así que el
      // diálogo se pinta con su piel— y al cerrarlo se navega. Después de
      // alElegir() caería encima del overlay de onboarding, que HomeShell
      // dispara en su primer frame para todo usuario nuevo.
      await CelebracionService.mostrar(logros);
      if (!mounted) return;
      widget.alElegir();
    } on ApiException catch (e) {
      if (e.codigoEstado == 409) {
        // Ya tiene una identidad (red de seguridad del backend): seguir
        // como si hubiera elegido, no dejar al usuario atascado aquí. Cuál
        // es no lo sabemos —no es necesariamente la que acaba de tocar—, así
        // que se relee del inventario para no entrar con el aspecto que no toca.
        await Equipamiento.cargarDeUsuarioSiSePuede(widget.usuarioId);
        if (!mounted) return;
        widget.alElegir();
        return;
      }
      if (!mounted) return;
      setState(() {
        _enviando = false;
        _errorEleccion = MensajesError.de(
          context,
          e,
          generico: l.identidadErrorGenerico,
        );
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _enviando = false;
        _errorEleccion = MensajesError.de(
          context,
          e,
          generico: l.identidadErrorGenerico,
        );
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = NordayCoreLocalizations.of(context)!;
    final huboFallo =
        _fallocatalogo != null || (!_cargandoCatalogo && _items.isEmpty);

    return PopScope(
      canPop: false,
      child: Scaffold(
        body: Stack(
          fit: StackFit.expand,
          children: [
            SafeArea(
              child: _cargandoCatalogo
                  ? _esqueletoEleccion()
                  : huboFallo
                  ? _vistaErrorCatalogo(l)
                  : _vistaCarrusel(l),
            ),
          ],
        ),
      ),
    );
  }

  /// Esqueleto de la carga del catálogo: título, subtítulo, la tarjeta del
  /// carrusel y los puntos.
  Widget _esqueletoEleccion() {
    return const SkeletonPulso(
      key: Key('esqueleto_eleccion'),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 20, vertical: 24),
        child: Column(
          children: [
            SkeletonBox(width: 220, height: 28),
            SizedBox(height: 8),
            SkeletonBox(width: 260, height: 14),
            SizedBox(height: 24),
            Expanded(child: SkeletonBox(height: 0, radius: AppRadius.lg)),
            SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _PuntoEsqueleto(),
                _PuntoEsqueleto(),
                _PuntoEsqueleto(),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _vistaErrorCatalogo(NordayCoreLocalizations l) {
    final fallo = _fallocatalogo;
    final texto = fallo != null
        ? MensajesError.de(context, fallo, generico: l.identidadErrorCatalogo)
        : l.identidadErrorCatalogo;

    return EstadoError(texto: texto, alReintentar: _cargarCatalogo);
  }

  Widget _vistaCarrusel(NordayCoreLocalizations l) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      child: Column(
        children: [
          Text(
            l.identidadTitulo,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.headlineLarge,
          ),
          const SizedBox(height: 8),
          Text(
            l.identidadSubtitulo,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 24),
          Expanded(
            child: PageView.builder(
              controller: _controlador,
              physics: _enviando ? const NeverScrollableScrollPhysics() : null,
              itemCount: _items.length,
              onPageChanged: (pagina) => setState(() => _paginaActual = pagina),
              itemBuilder: (context, indice) {
                final id = _items[indice].identidad;
                return Semantics(
                  label: '${l.identidadTitulo}: ${id.nombre}',
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 12,
                    ),
                    child: Center(
                      child: SingleChildScrollView(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            MaquetaPreviewIdentidad(identidad: id),
                            const SizedBox(height: AppSpacing.ms),
                            Text(
                              id.nombre,
                              style: Theme.of(context).textTheme.titleLarge,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (var i = 0; i < _items.length; i++)
                Container(
                  width: 8,
                  height: 8,
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: i == _paginaActual
                        ? tokens(context).primaryTrazo
                        : tokens(context).inactivo,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 20),
          Semantics(
            label:
                '${l.identidadElegir}: ${_items[_paginaActual].identidad.nombre}',
            button: true,
            child: ExcludeSemantics(
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _enviando ? null : () => _elegir(l),
                  child: _enviando
                      ? SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Theme.of(context).colorScheme.onPrimary,
                          ),
                        )
                      : Text(l.identidadElegir),
                ),
              ),
            ),
          ),
          if (widget.alTenerCuenta != null) ...[
            const SizedBox(height: 8),
            TextButton(
              onPressed: _enviando ? null : widget.alTenerCuenta,
              child: Text(
                l.identidadYaTengoCuenta,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          ],
          if (_errorEleccion != null) ...[
            const SizedBox(height: 12),
            Text(
              _errorEleccion!,
              textAlign: TextAlign.center,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ],
        ],
      ),
    );
  }
}
