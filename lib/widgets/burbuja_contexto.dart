import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../theme/app_theme.dart';
import '../theme/identidad_paleta.dart';
import '../theme/identidades_paleta.dart';
import '../theme/paleta_cuarto.dart';

/// La frase corta que acompaña a la mascota, resuelta con la superficie de la
/// identidad equipada. No compone el texto: lo recibe hecho (ver
/// `MensajesMascota.contexto`), porque quién está en qué fase es dato de
/// pantalla y esto es sólo cómo se pinta.
///
/// Es el sitio donde más se nota que una identidad no es un repintado: la
/// misma frase sale en tarjeta de cristal, en panel cortado, en itálica
/// desnuda o en un post-it escrito a mano.
///
/// No anima nada — es texto que cambia cuando cambian los datos, no un gesto.
class BurbujaContexto extends StatelessWidget {
  final String texto;

  /// Color del texto, cuando la pantalla necesita que diga algo más que la
  /// frase. Sin él, cada forma pinta el suyo, que es lo que hacía siempre.
  final Color? color;

  /// Versión para el cuarto de Nori (D-107): una sola forma en las tres
  /// identidades, con la [PaletaCuarto] (fondo `cremaOpaca`, borde fino, radio
  /// 20, sin sombra ni cohete ni mayúsculas), letra de 16 del cuarto, color
  /// `tinta` (salvo que venga [color]) y un pico hacia Nori debajo.
  /// Por defecto `false`: la burbuja de siempre.
  final bool enCuarto;

  const BurbujaContexto({
    super.key,
    required this.texto,
    this.color,
    this.enCuarto = false,
  });

  @override
  Widget build(BuildContext context) {
    if (enCuarto) return _delCuarto();
    final id = identidad(context);
    final t = tokens(context);

    return switch (id.forma) {
      FormaIdentidad.glass => _cristal(id, t),
      FormaIdentidad.chamfer => _panelCortado(id, t),
      FormaIdentidad.pill => _postIt(id, t),
    };
  }

  static const _relleno = EdgeInsets.symmetric(horizontal: 16, vertical: 10);

  /// La burbuja del cuarto: una sola forma, sin mirar la identidad.
  Widget _delCuarto() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.ms,
          ),
          decoration: BoxDecoration(
            color: PaletaCuarto.cremaOpaca,
            borderRadius: BorderRadius.circular(PaletaCuarto.radio),
            border: Border.all(color: PaletaCuarto.borde),
          ),
          child: Text(
            texto,
            textAlign: TextAlign.center,
            style: PaletaCuarto.textoCuarto().bodyLarge?.copyWith(
              color: color ?? PaletaCuarto.tinta,
            ),
          ),
        ),
        // Sube 1 dp para tapar el borde de la burbuja: se ve una sola forma.
        Transform.translate(
          offset: const Offset(0, -1),
          child: const CustomPaint(
            key: ValueKey('burbuja_pico'),
            size: Size(16, 8),
            painter: _PicoPainter(),
          ),
        ),
      ],
    );
  }

  /// Profundidad — nota de cristal con una pegatina en la esquina. El
  /// degradado entre las dos superficies y el filo claro de arriba son lo que
  /// hace que parezca un panel con canto y no un rectángulo de color.
  Widget _cristal(IdentidadPaleta id, TokensContextuales t) {
    final tarjeta = Container(
      padding: _relleno,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(id.radioHero),
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [t.surface, t.surface2],
        ),
        border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.30),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Text(
        texto,
        textAlign: TextAlign.center,
        style: GoogleFonts.getFont(
          id.fontBody,
          fontSize: tamanoLectura(id, 14),
          height: 1.3,
          color: color ?? t.textMuted,
        ),
      ),
    );

    return Stack(
      // La pegatina sobresale del borde, así que el Stack no puede recortar.
      clipBehavior: Clip.none,
      children: [
        tarjeta,
        Positioned(top: -6, left: -4, child: _pegatina(t)),
      ],
    );
  }

  /// La pegatina de Profundidad: un cohete que asoma por la esquina de arriba
  /// a la izquierda, lo justo para que la nota parezca puesta a mano.
  Widget _pegatina(TokensContextuales t) {
    return Transform.rotate(
      // El cohete de Lucide apunta arriba-izquierda; se endereza un poco
      // para que salga hacia la esquina y no hacia el texto.
      angle: 0.5,
      child: Icon(LucideIcons.rocket, size: 20, color: t.streak),
    );
  }

  /// Neotokyo+ — panel con la esquina cortada, el mismo chaflán que la
  /// identidad usa en todo lo demás. Mayúsculas y tracking: es la única
  /// identidad que los admite, y sólo en [IdentidadPaleta.fontDisplay].
  Widget _panelCortado(IdentidadPaleta id, TokensContextuales t) {
    return CustomPaint(
      painter: _ChaflanPainter(
        relleno: t.surface,
        borde: t.primary.withValues(alpha: 0.70),
        chaflan: id.chaflan,
      ),
      child: Padding(
        padding: _relleno,
        child: Text(
          texto.toUpperCase(),
          textAlign: TextAlign.center,
          style: GoogleFonts.getFont(
            id.fontDisplay,
            fontSize: 12,
            height: 1.3,
            letterSpacing: id.espaciadoEtiquetaPara(12),
            fontWeight: FontWeight.w600,
            color: color ?? t.textMuted,
          ),
        ),
      ),
    );
  }

  /// Dulce — post-it, con sombra de color y escrito a mano. Éste es el uso
  /// único de [IdentidadPaleta.fontAcento] en la pantalla; si aparece en algún
  /// otro sitio, se está usando mal.
  Widget _postIt(IdentidadPaleta id, TokensContextuales t) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
      decoration: BoxDecoration(
        color: t.fondoNota,
        borderRadius: BorderRadius.circular(id.radioSecundario),
        boxShadow: [
          BoxShadow(
            color: t.primary.withValues(alpha: 0.28),
            blurRadius: 14,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Text(
        texto,
        textAlign: TextAlign.center,
        style: GoogleFonts.getFont(
          // La de acento es opcional en el modelo; sin ella, el cuerpo.
          id.fontAcento ?? id.fontBody,
          // Las manuscritas piden más cuerpo que una de palo para leerse
          // igual de bien.
          fontSize: 19,
          height: 1.2,
          color: color ?? t.text,
        ),
      ),
    );
  }
}

/// El pico de la burbuja del cuarto: triángulo hacia abajo, relleno de crema y
/// con sólo los dos lados inclinados trazados (el de arriba, sin trazo).
class _PicoPainter extends CustomPainter {
  const _PicoPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final der = Offset(size.width, 0);
    final punta = Offset(size.width / 2, size.height);
    canvas.drawPath(
      Path()
        ..lineTo(der.dx, der.dy)
        ..lineTo(punta.dx, punta.dy)
        ..close(),
      Paint()..color = PaletaCuarto.cremaOpaca,
    );
    canvas.drawPath(
      Path()
        ..lineTo(punta.dx, punta.dy)
        ..lineTo(der.dx, der.dy),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = PaletaCuarto.borde,
    );
  }

  @override
  bool shouldRepaint(_PicoPainter old) => false;
}

/// Rectángulo con las cuatro esquinas cortadas en recto. Se pinta relleno y
/// borde de una vez, en vez de clipar y dibujar el borde aparte: el `ClipPath`
/// recortaría la forma pero dejaría el trazo sin sitio donde caber.
class _ChaflanPainter extends CustomPainter {
  final Color relleno;
  final Color borde;
  final double chaflan;

  _ChaflanPainter({
    required this.relleno,
    required this.borde,
    required this.chaflan,
  });

  @override
  void paint(Canvas canvas, Size size) {
    // Con cajas muy bajas el corte se comería el lado entero.
    final c = chaflan.clamp(0.0, size.shortestSide / 2);
    final path = Path()
      ..moveTo(c, 0)
      ..lineTo(size.width - c, 0)
      ..lineTo(size.width, c)
      ..lineTo(size.width, size.height - c)
      ..lineTo(size.width - c, size.height)
      ..lineTo(c, size.height)
      ..lineTo(0, size.height - c)
      ..lineTo(0, c)
      ..close();

    canvas.drawPath(path, Paint()..color = relleno);
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2
        ..color = borde,
    );
  }

  @override
  bool shouldRepaint(_ChaflanPainter old) =>
      old.relleno != relleno || old.borde != borde || old.chaflan != chaflan;
}
