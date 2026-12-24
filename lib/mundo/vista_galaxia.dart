import 'package:flutter/material.dart';

import 'galaxia_arte.dart';
import 'galaxia_cuentas.dart';
import 'galaxia_escena.dart';
import 'galaxia_pintor.dart';
import 'ritmo_mundo.dart';

/// La galaxia de Profundidad, viva: gira, le nacen estrellas y se puede tocar
/// una constelación para verla de cerca.
///
/// Solo sabe de números: cuántas [piezas] hay y qué constelación ([grupo]) se
/// mira. Qué es una pieza, los nombres y los textos los pone la app.
///
/// Se para sola si no se ve (otra pestaña, otra pantalla encima, la app
/// detrás) y se queda quieta con «reducir movimiento».
class VistaGalaxia extends StatefulWidget {
  const VistaGalaxia({
    super.key,
    required this.arte,
    required this.piezas,
    this.grupo,
    this.alTocar,
    this.arriba = 0,
    this.abajo = 0,
    this.maximoImagenes,
    this.quieta = false,
    this.deprisa = false,
    this.descripcion,
  });

  final ArteGalaxia arte;

  /// Cuántas hay, de 1 a [maximoPiezasGalaxia]. Una más hace nacer una
  /// estrella.
  final int piezas;

  /// La constelación que se mira de cerca (la primera es la 0).
  final int? grupo;

  /// Se ha tocado una constelación, o fuera de todas o de la que se miraba
  /// (`null`).
  final ValueChanged<int?>? alTocar;

  /// Lo que tapan arriba y abajo los textos y los mandos, para no poner nada
  /// importante debajo.
  final double arriba;
  final double abajo;

  /// Imágenes por segundo como mucho; `null`, las que dé la pantalla.
  final int? maximoImagenes;

  /// Sin movimiento.
  final bool quieta;

  /// Si [piezas] cambia de corrido (un deslizador): sin nacimientos.
  final bool deprisa;

  /// Lo que lee TalkBack.
  final String? descripcion;

  @override
  State<VistaGalaxia> createState() => _VistaGalaxiaState();
}

class _Aviso extends ChangeNotifier {
  void repinta() => notifyListeners();
}

class _VistaGalaxiaState extends State<VistaGalaxia> {
  late EscenaGalaxia _escena = _nueva();
  late final RitmoMundo _ritmo = RitmoMundo(_paso);
  final _Aviso _aviso = _Aviso();
  bool _sinMovimiento = false;
  bool _seVe = true;

  EscenaGalaxia _nueva() =>
      EscenaGalaxia(widget.arte.datos, piezas: widget.piezas);

  bool get _quieta => widget.quieta || _sinMovimiento;

  @override
  void initState() {
    super.initState();
    widget.arte.addListener(_aviso.repinta);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sinMovimiento = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    _seVe = TickerMode.valuesOf(context).enabled;
    _alDia();
  }

  @override
  void didUpdateWidget(VistaGalaxia old) {
    super.didUpdateWidget(old);
    if (old.arte != widget.arte) {
      old.arte.removeListener(_aviso.repinta);
      widget.arte.addListener(_aviso.repinta);
      _escena = _nueva();
    }
    _alDia();
  }

  @override
  void dispose() {
    _ritmo.para();
    widget.arte.removeListener(_aviso.repinta);
    _aviso.dispose();
    super.dispose();
  }

  /// Pasa a la escena lo que pide el widget y arranca o para el movimiento.
  void _alDia() {
    _escena
      ..quieta = _quieta
      ..deprisa = widget.deprisa
      ..mira(widget.grupo)
      ..pon(widget.piezas);
    _ritmo.maximo = widget.maximoImagenes;
    if (_quieta || !_seVe) {
      _ritmo.para();
      _escena.avanza(0);
    } else {
      _ritmo.arranca();
    }
    widget.arte.pide(_escena.fondos);
    _aviso.repinta();
  }

  void _paso(double dt) {
    _escena.avanza(dt);
    widget.arte.pide(_escena.fondos);
    _aviso.repinta();
  }

  void _toque(TapUpDetails d) {
    final alTocar = widget.alTocar;
    if (alTocar == null) return;
    alTocar(widget.grupo != null ? null : _escena.enPunto(d.localPosition));
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      image: true,
      label: widget.descripcion,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapUp: widget.alTocar == null ? null : _toque,
        child: LayoutBuilder(
          builder: (context, limites) {
            _escena.mide(
              limites.biggest,
              arriba: widget.arriba,
              abajo: widget.abajo,
            );
            // La vista quieta no da pasos: el encuadre depende del tamaño.
            if (_quieta) _escena.avanza(0);
            return RepaintBoundary(
              child: CustomPaint(
                size: limites.biggest,
                isComplex: true,
                willChange: !_quieta,
                painter: PintorGalaxia(
                  arte: widget.arte,
                  escena: _escena,
                  repaint: _aviso,
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
