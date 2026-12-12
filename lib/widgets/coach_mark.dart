import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// Rectángulo en coordenadas globales del elemento al que apunta [ancla],
/// o null si todavía no está pintado.
///
/// Que devuelva null no es un error: un elemento fuera de pantalla o aún sin
/// medir no tiene rectángulo. Quien llame decide qué hacer —esperar al
/// siguiente frame, o saltarse el paso—, pero nunca debe asumir que hay uno.
Rect? rectDeAncla(
  GlobalKey ancla, {
  EdgeInsets holgura = const EdgeInsets.all(8),
}) {
  final render = ancla.currentContext?.findRenderObject();
  if (render is! RenderBox || !render.hasSize) return null;
  return holgura.inflateRect(render.localToGlobal(Offset.zero) & render.size);
}

/// Una marca del recorrido guiado: vela la pantalla, recorta el elemento
/// señalado y lo explica en una tarjeta.
///
/// Hay dos clases de paso y la diferencia no es cosmética:
///
/// - **De acción** ([textoBoton] nulo): sin botón. Se avanza haciendo lo que
///   se señala, y por eso el hueco deja pasar los toques al elemento real de
///   debajo. Un botón aquí ofrecería saltarse la acción, y saltársela vacía
///   el recorrido: lo que se recuerda es lo que se hizo, no lo que se leyó.
/// - **De explicación** ([textoBoton] puesto): no hay nada que hacer, así que
///   sí hay botón. El hueco NO deja pasar toques: solo responde el botón (y
///   «Saltar», si lo hay). Si no, un toque en lo señalado llevaría a otra
///   pantalla —la pista de Hoy abría el detalle del hábito—.
///
/// La tarjeta va siempre en la mitad contraria al foco. Regla tonta a
/// propósito: así nunca tapa lo señalado y no salta de sitio de forma
/// impredecible entre pasos.
///
/// La caja es la misma que la de la tarjeta de bienvenida de cada app a
/// propósito: para el usuario, la bienvenida y el recorrido son una sola
/// secuencia, y dos cajas distintas la parten en dos. Lo que la separa de la
/// app no es su forma sino el velo que tiene debajo.
class CoachMark extends StatelessWidget {
  /// Qué se recorta. Null vela la pantalla entera, sin agujero.
  final Rect? foco;
  final String titulo;
  final String cuerpo;

  /// Null en los pasos de acción. Ver la nota de clase.
  final String? textoBoton;
  final VoidCallback? onBoton;

  final String? textoSaltar;
  final VoidCallback? onSaltar;

  final double radio;

  /// Posición del paso dentro del recorrido y cuántos hay, para los puntitos
  /// de progreso. Con [total] menor o igual a 1 no se pintan.
  final int paso;
  final int total;

  const CoachMark({
    super.key,
    required this.foco,
    required this.titulo,
    required this.cuerpo,
    this.textoBoton,
    this.onBoton,
    this.textoSaltar,
    this.onSaltar,
    this.radio = AppRadius.md,
    this.paso = 0,
    this.total = 0,
  });

  @override
  Widget build(BuildContext context) {
    final t = tokens(context);
    final pantalla = MediaQuery.sizeOf(context);

    return Material(
      // `transparency`, no un color transparente: son cosas distintas. El
      // render de Material hace `absorbHitTest: type != transparency`, así que
      // con el tipo por defecto se queda TODOS los toques de su superficie,
      // agujero incluido, y ningún paso de acción puede completarse nunca.
      // Con este tipo el `color` sobra y no se admite.
      type: MaterialType.transparency,
      child: Stack(
        children: [
          IgnorePointer(
            child: _Velo(foco: foco, radio: radio, colorAro: t.points),
          ),
          ..._barreras(pantalla),
          _tarjetaColocada(context, t, pantalla),
        ],
      ),
    );
  }

  /// La tarjeta, pegada al hueco: encima o debajo según dónde quepa más, con
  /// un pico que lo señala.
  ///
  /// Estuvo en la mitad contraria al foco, que era más fácil de calcular y
  /// resultó ser el problema: se leía en una punta de la pantalla y había que
  /// actuar en la otra. Las herramientas de recorridos coinciden en poner el
  /// texto junto al elemento que describe, y ningún anillo por brillante que
  /// sea salva esa distancia.
  ///
  /// Se coloca por el borde que da al hueco —`top` si va debajo, `bottom` si
  /// va encima—, así que crece alejándose de él y no hace falta medir su alto
  /// para saber dónde ponerla.
  ///
  /// Sin hueco no hay a qué pegarse: se centra, como un aviso cualquiera.
  Widget _tarjetaColocada(
    BuildContext context,
    TokensContextuales t,
    Size pantalla,
  ) {
    final f = foco;
    if (f == null) {
      return Positioned.fill(
        child: Center(child: SafeArea(child: _tarjeta(context, t, null))),
      );
    }

    const separacion = 12.0;
    final debajo = (pantalla.height - f.bottom) > f.top;
    // Lo que queda entre el hueco y el borde de la pantalla, menos el pico y
    // un respiro para no pegarse al filo.
    final hueco = debajo ? pantalla.height - f.bottom : f.top;
    final alto = hueco - separacion - 32;

    return Positioned(
      left: 0,
      right: 0,
      top: debajo ? f.bottom + separacion : null,
      bottom: debajo ? null : pantalla.height - f.top + separacion,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: debajo
            ? [_pico(t, pantalla, f, true), _tarjeta(context, t, alto)]
            : [_tarjeta(context, t, alto), _pico(t, pantalla, f, false)],
      ),
    );
  }

  /// El pico, alineado con el centro de lo señalado y sin salirse de la
  /// tarjeta ni de la pantalla.
  Widget _pico(TokensContextuales t, Size pantalla, Rect f, bool haciaArriba) {
    const ancho = 20.0;
    const margen = 16.0;
    const respiro = 12.0;
    final minimo = margen + respiro;
    final maximo = pantalla.width - margen - respiro - ancho;
    final izquierda = maximo <= minimo
        ? minimo
        : (f.center.dx - ancho / 2).clamp(minimo, maximo);

    return Padding(
      padding: EdgeInsets.only(left: izquierda),
      // Se monta dos píxeles sobre la tarjeta para tapar el trozo de borde
      // que quedaría cruzándole la base. Es un desplazamiento pintado, no de
      // colocación: en el Column sigue ocupando su alto.
      child: Transform.translate(
        offset: Offset(0, haciaArriba ? 2 : -2),
        child: CustomPaint(
          size: const Size(ancho, 9),
          painter: _Pico(
            color: t.surface,
            borde: t.points,
            haciaArriba: haciaArriba,
          ),
        ),
      ),
    );
  }

  /// Cuatro rectángulos opacos alrededor del hueco, y nada encima del hueco en
  /// los pasos de acción: ahí el elemento señalado sigue siendo pulsable. No
  /// se intercepta el toque para reenviarlo, sencillamente no hay nada en medio.
  /// El velo va bajo un IgnorePointer por lo mismo.
  ///
  /// Un paso con botón es distinto: también absorbe el hueco, para que solo
  /// responda el botón. Ver la nota de la clase.
  List<Widget> _barreras(Size pantalla) {
    Widget absorber() =>
        GestureDetector(behavior: HitTestBehavior.opaque, onTap: () {});

    final f = foco;
    // Un paso con botón es de explicación: no hay nada que tocar debajo, y un
    // toque que atravesara el hueco llevaría a otra pantalla (la pista de Hoy
    // abría el detalle del hábito). Solo responde el botón.
    if (f == null || textoBoton != null) {
      return [Positioned.fill(child: absorber())];
    }

    final arriba = f.top.clamp(0.0, pantalla.height);
    final abajo = f.bottom.clamp(0.0, pantalla.height);
    return [
      Positioned(left: 0, right: 0, top: 0, height: arriba, child: absorber()),
      Positioned(left: 0, right: 0, top: abajo, bottom: 0, child: absorber()),
      Positioned(
        left: 0,
        top: arriba,
        width: f.left.clamp(0.0, pantalla.width),
        height: abajo - arriba,
        child: absorber(),
      ),
      Positioned(
        left: f.right.clamp(0.0, pantalla.width),
        right: 0,
        top: arriba,
        height: abajo - arriba,
        child: absorber(),
      ),
    ];
  }

  /// [altoMaximo] es el sitio que queda entre el hueco y el borde. Null cuando
  /// la tarjeta va centrada y no hay tal límite.
  Widget _tarjeta(
    BuildContext context,
    TokensContextuales t,
    double? altoMaximo,
  ) {
    return Container(
      // Mismo lenguaje que la tarjeta de bienvenida de la app —superficie,
      // esquinas, sombra, puntitos, botón— pero no su tamaño: aquí comparte
      // pantalla con el hueco y tiene que caber al lado.
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: t.surface,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        // El filo lleva el terciario de la identidad. La sombra de color va
        // sin desplazamiento y muy abierta: no es una sombra, es la luz que
        // la tarjeta derrama sobre el velo. La negra sigue debajo dándole
        // peso, como en la tarjeta de bienvenida de la app.
        border: Border.all(color: t.points, width: 2),
        boxShadow: [
          BoxShadow(color: t.points.withValues(alpha: 0.35), blurRadius: 28),
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.25),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: _conAlto(
        altoMaximo,
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (total > 1) ...[_puntos(t), const SizedBox(height: 16)],
            Text(
              titulo,
              textAlign: TextAlign.center,
              style: Theme.of(
                context,
              ).textTheme.headlineSmall?.copyWith(color: t.text),
            ),
            const SizedBox(height: 12),
            Text(
              cuerpo,
              textAlign: TextAlign.center,
              style: TextStyle(color: t.textMuted),
            ),
            if (textoBoton != null) ...[
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: onBoton,
                  child: Text(textoBoton!),
                ),
              ),
            ],
            if (textoSaltar != null) ...[
              SizedBox(height: textoBoton == null ? 16 : 4),
              TextButton(
                onPressed: onSaltar,
                child: Text(textoSaltar!, style: TextStyle(color: t.textMuted)),
              ),
            ],
          ],
        ),
      ),
    );
  }

  /// Limita el alto de la tarjeta a lo que queda libre y deja hacer scroll si
  /// no cabe, en vez de desbordar. Pasa con textos largos, pantallas cortas o
  /// el tipo de letra del sistema en grande.
  Widget _conAlto(double? altoMaximo, Widget contenido) {
    if (altoMaximo == null) return contenido;
    // El alto que llega es el hueco disponible; aquí dentro ya se ha gastado
    // el padding de la tarjeta.
    final disponible = altoMaximo - 44;
    if (disponible < 80) return contenido;
    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: disponible),
      child: SingleChildScrollView(child: contenido),
    );
  }

  /// Los puntitos de progreso, calcados de los de la tarjeta de bienvenida de
  /// la app.
  Widget _puntos(TokensContextuales t) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(
        total,
        (i) => AnimatedContainer(
          duration: AppMovimiento.corto,
          width: 8,
          height: 8,
          margin: const EdgeInsets.symmetric(horizontal: 4),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: i == paso ? t.primaryTrazo : t.inactivo,
          ),
        ),
      ),
    );
  }
}

/// El velo y su pulso.
///
/// Va aparte para que [CoachMark] siga sin estado: lo único que se anima es
/// esto, y así el resto del widget se reconstruye cuando quiera sin arrastrar
/// un AnimationController.
class _Velo extends StatefulWidget {
  final Rect? foco;
  final Color colorAro;
  final double radio;

  const _Velo({
    required this.foco,
    required this.radio,
    required this.colorAro,
  });

  @override
  State<_Velo> createState() => _VeloState();
}

class _VeloState extends State<_Velo> with SingleTickerProviderStateMixin {
  late final AnimationController _pulso = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Con «reducir movimiento» el aro se queda quieto en su punto más visible.
    if (MediaQuery.disableAnimationsOf(context)) {
      _pulso.stop();
      _pulso.value = 1;
    } else if (!_pulso.isAnimating) {
      _pulso.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _pulso.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _pulso,
      builder: (context, _) => CustomPaint(
        size: MediaQuery.sizeOf(context),
        painter: _VeloConAgujero(
          colorAro: widget.colorAro,
          foco: widget.foco,
          radio: widget.radio,
          pulso: _pulso.value,
        ),
      ),
    );
  }
}

class _VeloConAgujero extends CustomPainter {
  final Rect? foco;
  final double radio;
  final double pulso;
  final Color colorAro;

  const _VeloConAgujero({
    required this.colorAro,
    required this.foco,
    required this.radio,
    required this.pulso,
  });

  static const double _opacidad = 0.72;

  @override
  void paint(Canvas canvas, Size size) {
    final pintura = Paint()..color = Colors.black.withValues(alpha: _opacidad);
    final velo = Path()..addRect(Offset.zero & size);

    final f = foco;
    if (f == null) {
      canvas.drawPath(velo, pintura);
      return;
    }

    final hueco = RRect.fromRectAndRadius(f, Radius.circular(radio));
    canvas.drawPath(
      Path.combine(PathOperation.difference, velo, Path()..addRRect(hueco)),
      pintura,
    );

    // Un anillo que crece y se desvanece alrededor del hueco. Lo señalado
    // suele estar en un borde de la pantalla —la barra de abajo, un botón
    // flotante— y sin esto cuesta encontrarlo.
    canvas.drawRRect(
      hueco.inflate(4 + 8 * pulso),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = colorAro.withValues(alpha: 0.55 * (1 - pulso)),
    );
  }

  @override
  bool shouldRepaint(_VeloConAgujero viejo) =>
      viejo.foco != foco ||
      viejo.radio != radio ||
      viejo.pulso != pulso ||
      viejo.colorAro != colorAro;
}

/// El pico de la tarjeta. Relleno de su mismo color, para que se lea como un
/// saliente suyo, y con el filo del borde en sus dos laderas. La base no lleva
/// filo: ahí no hay pico, hay tarjeta.
class _Pico extends CustomPainter {
  final Color color;
  final Color borde;
  final bool haciaArriba;

  const _Pico({
    required this.color,
    required this.borde,
    required this.haciaArriba,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final laderas = Path();
    if (haciaArriba) {
      laderas
        ..moveTo(0, size.height)
        ..lineTo(size.width / 2, 0)
        ..lineTo(size.width, size.height);
    } else {
      laderas
        ..moveTo(0, 0)
        ..lineTo(size.width / 2, size.height)
        ..lineTo(size.width, 0);
    }

    canvas.drawPath(Path.from(laderas)..close(), Paint()..color = color);
    canvas.drawPath(
      laderas,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..strokeJoin = StrokeJoin.round
        ..color = borde,
    );
  }

  @override
  bool shouldRepaint(_Pico viejo) =>
      viejo.color != color ||
      viejo.borde != borde ||
      viejo.haciaArriba != haciaArriba;
}
