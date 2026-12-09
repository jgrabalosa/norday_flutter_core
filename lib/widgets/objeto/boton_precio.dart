import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../l10n/norday_core_localizations.dart';
import '../../theme/app_theme.dart';
import '../../theme/identidades_paleta.dart';
import '../superficie_identidad.dart';
import 'icono_moneda.dart';

/// El botón de compra, uno solo para toda la app: lleva únicamente el precio
/// (icono de monedas y cifra), sin verbo. Tres estados: con saldo, gratis, y
/// apagado con lo que falta. Relleno con el color principal de la identidad y
/// su tinta, con la forma de la identidad.
class BotonPrecio extends StatelessWidget {
  final int precio;
  final int saldo;

  /// Lo que hace al tocarlo; solo se llama si el estado es activo.
  final VoidCallback? alComprar;

  /// Mientras el backend contesta: la ruedecita en lugar del contenido, y no
  /// se puede tocar.
  final bool comprando;

  /// El alto mínimo (40 por defecto; la franja de prueba, 48).
  final double alto;

  const BotonPrecio({
    super.key,
    required this.precio,
    required this.saldo,
    required this.alComprar,
    this.comprando = false,
    this.alto = 40,
  });

  @override
  Widget build(BuildContext context) {
    final l = NordayCoreLocalizations.of(context)!;
    final t = tokens(context);
    final id = identidad(context);
    final locale = Localizations.localeOf(context).toString();
    final gratis = precio <= 0;
    final faltan = gratis ? 0 : precio - saldo;
    final alcanza = faltan <= 0;
    final estilo = Theme.of(context).textTheme.labelLarge;

    final etiqueta = gratis
        ? l.objetoConseguirGratis
        : alcanza
        ? l.objetoComprarPor(l.objetoPrecio(precio))
        : l.objetoTeFaltan(faltan);

    final Widget contenido;
    if (comprando) {
      contenido = const SizedBox(
        width: 20,
        height: 20,
        child: CircularProgressIndicator(strokeWidth: 2),
      );
    } else if (gratis) {
      contenido = Text(l.objetoGratis, style: estilo);
    } else {
      contenido = Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Apagado: con la misma opacidad que el resto del botón (la del
          // color de deshabilitado que da el tema).
          Builder(
            builder: (context) => Opacity(
              opacity: alcanza ? 1 : (IconTheme.of(context).color?.a ?? 1),
              child: const IconoMoneda(),
            ),
          ),
          const SizedBox(width: AppSpacing.xs),
          Flexible(
            child: Text(
              alcanza
                  ? NumberFormat.decimalPattern(locale).format(precio)
                  : l.objetoTeFaltanCorto(faltan),
              style: estilo,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      );
    }

    final activo = alcanza && !comprando && alComprar != null;
    return Semantics(
      button: true,
      enabled: activo,
      label: etiqueta,
      // ExcludeSemantics quita la acción del FilledButton: TalkBack la
      // necesita aquí para poder pulsarlo.
      onTap: activo ? alComprar : null,
      child: ExcludeSemantics(
        child: FilledButton(
          style: ButtonStyle(
            minimumSize: WidgetStatePropertyAll(Size(48, alto)),
            // Apagado: los colores de deshabilitado que ya da el tema.
            backgroundColor: WidgetStateProperty.resolveWith(
              (s) => s.contains(WidgetState.disabled) ? null : t.primary,
            ),
            foregroundColor: WidgetStateProperty.resolveWith(
              (s) => s.contains(WidgetState.disabled) ? null : t.tinta,
            ),
            shape: WidgetStatePropertyAll(
              formaIdentidad(id, radio: id.radioSecundario) as OutlinedBorder,
            ),
          ),
          onPressed: activo ? alComprar : null,
          child: contenido,
        ),
      ),
    );
  }
}
