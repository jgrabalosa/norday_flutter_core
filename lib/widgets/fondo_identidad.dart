import 'package:flutter/material.dart';

import '../theme/identidad_paleta.dart';
import '../theme/identidades_paleta.dart';
import 'capa_constelacion.dart';
import 'fondo_burbujas.dart';
import 'fondo_ciudad.dart';
import 'fondo_estelar.dart';

/// El fondo de la identidad equipada: la capa quieta, detrás de todo.
///
/// Es la ÚNICA puerta al fondo. Los dibujos de cada identidad no se exportan
/// en el barrel: una pantalla nueva no puede montar el cielo de Profundidad a
/// mano y saltarse el despacho, que es justo como se rompen las otras tres.
///
/// Necesita constraints ajustadas del padre —un `Positioned.fill`, un
/// `SizedBox.expand`—: un `CustomPaint` sin hijo y sin `size` no ocupa espacio
/// por sí mismo.
class FondoIdentidad extends StatelessWidget {
  /// Ver [NivelFondo].
  final NivelFondo nivel;

  /// Si encima hay texto o listas: el fondo no lleva nada que compita con las
  /// letras (D-158). En Profundidad, sin estrellas grandes; en Neotokyo+, sin
  /// las líneas de neón de las azoteas.
  final bool conTexto;

  /// Para una pantalla de mucho fondo y poco texto: la bienvenida, una sesión.
  const FondoIdentidad({super.key})
    : nivel = NivelFondo.mundo,
      conTexto = false;

  /// El de las pestañas del shell y demás pantallas de nivel 1 que se leen: el
  /// mismo mundo, a la misma luz, con [conTexto].
  const FondoIdentidad.conTexto({super.key})
    : nivel = NivelFondo.mundo,
      conTexto = true;

  /// El fondo del nivel 2. Ver [NivelFondo.habitacion]. Siempre se leen.
  const FondoIdentidad.habitacion({super.key})
    : nivel = NivelFondo.habitacion,
      conTexto = true;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<IdentidadPaleta>(
      valueListenable: identidadEquipadaNotifier,
      builder: (context, id, _) {
        final Widget adorno;
        switch (id.fondo) {
          case FondoIdentidadTipo.cielo:
            adorno = FondoEstelar(
              tokens: id.tokens,
              nivel: nivel,
              conDestacadas: !conTexto,
            );
          case FondoIdentidadTipo.ciudad:
            adorno = FondoCiudad(
              tokens: id.tokens,
              nivel: nivel,
              conCantos: !conTexto,
            );
          case FondoIdentidadTipo.acumulacion:
            adorno = FondoBurbujas(tokens: id.tokens, nivel: nivel);
        }
        // El color base va siempre debajo de los adornos (T-219, H-01): los
        // dibujos solo pintan lo suyo, y una pantalla con el `Scaffold`
        // transparente se quedaba sin fondo.
        return ColoredBox(color: id.tokens.bg, child: adorno);
      },
    );
  }
}

/// La capa que reacciona al progreso del día, POR DELANTE del contenido.
///
/// Va aparte del fondo porque en Profundidad las tarjetas tapaban la
/// constelación. Solo la usa Profundidad: el letrero de Neotokyo+ y el ramo
/// de Dulce tienen su sitio en la lista de Hoy (D-41: `LetreroDelDia` y
/// `RamoDelDia`, que monta la app), porque aquí se formaban detrás de los
/// hábitos.
///
/// Cada implementación pone su propio `IgnorePointer`: esta capa nunca debe
/// robar los toques de lo que hay debajo.
class CapaProgresoIdentidad extends StatelessWidget {
  /// Si la capa está encima de la pantalla Hoy. El estado de día cerrado de
  /// Profundidad sólo se pinta ahí: la capa también va encima de otras
  /// pestañas, y la pestaña la conoce la app, no el core.
  final bool enHoy;

  const CapaProgresoIdentidad({super.key, this.enHoy = false});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<IdentidadPaleta>(
      valueListenable: identidadEquipadaNotifier,
      builder: (context, id, _) {
        switch (id.fondo) {
          case FondoIdentidadTipo.cielo:
            return CapaConstelacion(tokens: id.tokens, enHoy: enHoy);
          case FondoIdentidadTipo.ciudad:
          case FondoIdentidadTipo.acumulacion:
            return const SizedBox.shrink();
        }
      },
    );
  }
}
