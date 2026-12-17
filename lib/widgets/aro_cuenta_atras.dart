import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../l10n/norday_core_localizations.dart';
import '../theme/app_theme.dart';
import '../theme/identidades_paleta.dart';
import 'anillo_identidad.dart';

/// La cuenta atrás de una sesión: el aro de la identidad equipada
/// ([AnilloIdentidad]: cristal en Profundidad, filo en Neotokyo+, lápiz en
/// Dulce), que se vacía según pasa el tiempo, y la cifra `mm:ss` en el
/// centro.
///
/// Solo pinta: recibe [restante] y [total] ya calculados (por ejemplo, de
/// `MotorSesion.restante` y `SesionConcentracion.duracionObjetivo`) y no sabe
/// para qué es la sesión.
///
/// La cifra redondea los segundos hacia arriba, como cualquier cuenta atrás:
/// `00:00` sale solo al final. El lector de pantalla oye los minutos que
/// faltan (también hacia arriba), no la cifra: cambiar de etiqueta cada
/// segundo lo volvería inservible.
///
/// Con [AroCuentaAtras.haciaArriba], el mismo aro cuenta hacia arriba (el
/// cronómetro, T-279): ver allí.
class AroCuentaAtras extends StatelessWidget {
  /// Lo que falta. Hacia arriba no se usa (vale cero).
  final Duration restante;

  /// La duración completa: con ella, el aro va lleno al empezar. Hacia
  /// arriba, [vuelta].
  final Duration total;

  /// Hacia arriba, lo que lleva la sesión (`MotorSesion.transcurrido`);
  /// `null` en la cuenta atrás.
  final Duration? transcurrido;

  /// Hacia arriba, dónde va el punto sobre el aro: la marca a partir de la
  /// cual la sesión cuenta (`ReglasSesion.minimoParaContar`). `null`, sin
  /// punto. En la cuenta atrás, siempre `null`.
  final Duration? marca;

  /// Diámetro exterior del aro.
  final double tamano;

  /// Lo que se quiera encima de la cifra, dentro del aro (Nori, por
  /// ejemplo). Tiene que caber: el aro no lo recorta.
  final Widget? centro;

  /// Estilo de la cifra, si la app quiere otro (Focus: más grande). Sin él,
  /// `displaySmall` en `t.text` con dígitos de ancho fijo, como siempre. Con
  /// él se usa tal cual: la escala de letra sigue limitada a ×1,3.
  final TextStyle? estiloCifra;

  /// Tope de la escala de letra de la cifra dentro del aro: con ×2 la cifra
  /// casi tocaba el trazo.
  static const double escalaMaximaCifra = 1.3;

  /// Hacia arriba, lo que dura una vuelta entera del aro.
  static const Duration vuelta = Duration(hours: 1);

  /// La clave del punto de [marca], para los tests.
  static const Key claveMarca = ValueKey('aro_cuenta_atras_marca');

  const AroCuentaAtras({
    super.key,
    required this.restante,
    required this.total,
    this.tamano = 240,
    this.centro,
    this.estiloCifra,
  }) : transcurrido = null,
       marca = null;

  /// El aro del cronómetro (T-279): cuenta hacia arriba desde cero.
  ///
  /// - La cifra es lo que lleva ([cifraHaciaArriba]): `mm:ss` y, desde la
  ///   hora, `h:mm:ss`.
  /// - El aro da una vuelta entera por [vuelta] (una hora) y al pasarla
  ///   vuelve a empezar, de golpe (no recorre la vuelta hacia atrás). En la
  ///   segunda hora la cifra ya dice `1:…`.
  /// - Un punto en el color de las monedas marca [marca] (por defecto, el
  ///   minuto 10: lo que pide `ReglasSesion` para que la sesión cuente). Solo
  ///   en la primera vuelta: en la segunda ya contó.
  /// - El lector de pantalla oye los minutos que lleva («Llevas 12
  ///   minutos»), no la cifra.
  const AroCuentaAtras.haciaArriba({
    super.key,
    required Duration this.transcurrido,
    this.marca = const Duration(minutes: 10),
    this.tamano = 240,
    this.centro,
    this.estiloCifra,
  }) : restante = Duration.zero,
       total = vuelta;

  /// La parte del aro que queda llena, de 0 a 1.
  static double fraccion(Duration restante, Duration total) {
    if (total <= Duration.zero) return 0;
    return (restante.inMilliseconds / total.inMilliseconds).clamp(0.0, 1.0);
  }

  /// Hacia arriba, la parte de la [vuelta] en curso que va llena: cero al
  /// empezar, entera justo a la hora (y a las dos, el tope del cronómetro) y
  /// otra vez casi vacía al pasarla.
  static double fraccionHaciaArriba(Duration transcurrido) {
    final ms = transcurrido.inMilliseconds;
    if (ms <= 0) return 0;
    final resto = ms % vuelta.inMilliseconds;
    return resto == 0 ? 1 : resto / vuelta.inMilliseconds;
  }

  /// `mm:ss`, con los segundos redondeados hacia arriba. Más de una hora
  /// sigue en minutos (`120:00`).
  static String cifra(Duration restante) {
    final ms = restante.inMilliseconds;
    final segundos = ms <= 0 ? 0 : (ms + 999) ~/ 1000;
    final mm = (segundos ~/ 60).toString().padLeft(2, '0');
    final ss = (segundos % 60).toString().padLeft(2, '0');
    return '$mm:$ss';
  }

  /// Hacia arriba: `mm:ss` con los segundos enteros que lleva (hacia abajo,
  /// como un cronómetro: `00:01` cuando ha pasado un segundo entero) y, desde
  /// la hora, `h:mm:ss` (`1:05:12`), como un reloj: con la vuelta de una
  /// hora, `65:12` no se lee de un vistazo.
  static String cifraHaciaArriba(Duration transcurrido) {
    final ms = transcurrido.inMilliseconds;
    final segundos = ms <= 0 ? 0 : ms ~/ 1000;
    final horas = segundos ~/ 3600;
    final mm = (segundos % 3600 ~/ 60).toString().padLeft(2, '0');
    final ss = (segundos % 60).toString().padLeft(2, '0');
    return horas == 0 ? '$mm:$ss' : '$horas:$mm:$ss';
  }

  /// Los minutos que oye el lector, redondeados hacia arriba.
  static int minutosParaLeer(Duration restante) {
    final ms = restante.inMilliseconds;
    return ms <= 0 ? 0 : (ms + 59999) ~/ 60000;
  }

  /// Hacia arriba, los minutos enteros que lleva (hacia abajo).
  static int minutosLlevados(Duration transcurrido) =>
      transcurrido.inMilliseconds <= 0 ? 0 : transcurrido.inMinutes;

  /// El centro del punto de [marca] desde la esquina de arriba a la izquierda
  /// del aro: en el centro del trazo de [grosor], a [marca] de una [vuelta]
  /// desde las 12, en el sentido del reloj.
  static Offset centroMarca(Duration marca, double tamano, double grosor) {
    final angulo = -math.pi / 2 + 2 * math.pi * fraccionHaciaArriba(marca);
    final radio = (tamano - grosor) / 2;
    return Offset(
      tamano / 2 + radio * math.cos(angulo),
      tamano / 2 + radio * math.sin(angulo),
    );
  }

  /// El radio del punto de la marca: algo menos que el trazo, y nunca menos
  /// de 3 para que se vea sobre el filo fino de Neotokyo+.
  static double radioMarca(double grosor) => math.max(3.0, grosor * 0.4);

  @override
  Widget build(BuildContext context) {
    final l = NordayCoreLocalizations.of(context)!;
    final t = tokens(context);
    final arriba = transcurrido;
    // La cifra es el rol de 32 de la escala; con dígitos de ancho fijo para
    // que no baile al cambiar cada segundo.
    final estilo =
        estiloCifra ??
        Theme.of(context).textTheme.displaySmall?.copyWith(
          color: t.text,
          fontFeatures: const [FontFeature.tabularFigures()],
        );
    final textoCifra = Text(
      arriba == null ? cifra(restante) : cifraHaciaArriba(arriba),
      style: estilo,
      textScaler: MediaQuery.textScalerOf(
        context,
      ).clamp(maxScaleFactor: escalaMaximaCifra),
    );
    final grosor = AnilloIdentidad.grosorTrazo(
      identidad(context).forma,
      tamano,
    );
    final m = marca;
    final conMarca = arriba != null && m != null && arriba < vuelta;
    return Semantics(
      container: true,
      label: arriba == null
          ? l.aroCuentaAtrasEtiqueta(minutosParaLeer(restante))
          : l.aroHaciaArribaEtiqueta(minutosLlevados(arriba)),
      excludeSemantics: true,
      child: SizedBox.square(
        dimension: tamano,
        child: Stack(
          alignment: Alignment.center,
          children: [
            _AroSuave(
              tamano: tamano,
              pct: arriba == null
                  ? fraccion(restante, total)
                  : fraccionHaciaArriba(arriba),
              total: total,
              saltaAlBajar: arriba != null,
            ),
            if (conMarca) _punto(t, m, grosor),
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (centro != null) ...[
                  centro!,
                  const SizedBox(height: AppSpacing.sm),
                ],
                if (arriba == null)
                  textoCifra
                else
                  // `1:59:59` es más ancha que `25:00`: si con la letra
                  // grande no cabe dentro del trazo, se encoge.
                  ConstrainedBox(
                    constraints: BoxConstraints(
                      maxWidth: math.max(
                        0.0,
                        tamano - 2 * (grosor + AppSpacing.sm),
                      ),
                    ),
                    child: FittedBox(fit: BoxFit.scaleDown, child: textoCifra),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  /// El punto de la marca, en el color de las monedas, encima del trazo.
  Widget _punto(TokensContextuales t, Duration marca, double grosor) {
    final c = centroMarca(marca, tamano, grosor);
    final r = radioMarca(grosor);
    return Positioned(
      left: c.dx - r,
      top: c.dy - r,
      child: SizedBox.square(
        key: claveMarca,
        dimension: 2 * r,
        child: DecoratedBox(
          decoration: BoxDecoration(color: t.points, shape: BoxShape.circle),
        ),
      ),
    );
  }
}

/// El aro, que cambia de sitio con suavidad cuando cambia el [total] (la
/// sesión se alarga): ese recorrido es un cambio que mueve algo, y dura
/// [AppMovimiento.medio]. Con «reducir movimiento», salta.
///
/// Con [saltaAlBajar] (hacia arriba), si el aro baja es que pasó de la hora y
/// vuelve a empezar: salta, sin recorrer la vuelta hacia atrás.
class _AroSuave extends StatefulWidget {
  final double tamano;
  final double pct;
  final Duration total;
  final bool saltaAlBajar;

  const _AroSuave({
    required this.tamano,
    required this.pct,
    required this.total,
    this.saltaAlBajar = false,
  });

  @override
  State<_AroSuave> createState() => _AroSuaveState();
}

class _AroSuaveState extends State<_AroSuave> {
  bool _cambioElTotal = false;
  bool _volvioAEmpezar = false;

  @override
  void didUpdateWidget(_AroSuave anterior) {
    super.didUpdateWidget(anterior);
    _cambioElTotal = anterior.total != widget.total;
    _volvioAEmpezar = widget.saltaAlBajar && widget.pct < anterior.pct;
  }

  @override
  Widget build(BuildContext context) {
    return AnilloIdentidad(
      tamano: widget.tamano,
      pct: widget.pct,
      duracion: _volvioAEmpezar
          ? Duration.zero
          : _cambioElTotal
          ? AppMovimiento.medio
          : const Duration(milliseconds: 700),
    );
  }
}
