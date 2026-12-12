import 'package:flutter/material.dart';

import '../l10n/norday_core_localizations.dart';
import '../theme/app_theme.dart';
import '../theme/identidades_paleta.dart';
import '../theme/mascota_refresh.dart';
import '../theme/paleta_cuarto.dart';
import '../theme/prendas.dart';
import 'nori_vestida.dart';
import 'superficie_identidad.dart';

/// La tarjeta de novedad: un diálogo centrado con un dibujo (Nori, por
/// defecto), título, texto, un botón principal y, si se quiere, «Ahora no».
///
/// Es la única: la bienvenida, el gorro, el permiso de avisos y «así fue tu
/// semana» de las apps, y «¡Nori estrena cuarto!» del cuarto, son esta tarjeta
/// con otro dibujo, otro texto y otro botón. Se enseña con [mostrar].
///
/// Por defecto lleva la identidad equipada ([SuperficieIdentidad]);
/// [TarjetaNovedad.enCuarto] es la variante del cuarto de Nori (D-107): crema,
/// radio [PaletaCuarto.radio] y la letra del cuarto, igual en las tres
/// identidades.
class TarjetaNovedad extends StatelessWidget {
  /// El título, centrado y como cabecera semántica.
  final String titulo;

  /// El texto bajo el título.
  final String texto;

  /// El texto del botón principal.
  final String textoBoton;

  /// Lo que hace el botón principal. `null` lo deja desactivado.
  final VoidCallback? alPulsar;

  /// El botón principal enseña un indicador de 20 y no se puede tocar (p. ej.
  /// mientras espera a la red).
  final bool cargando;

  /// Si sale el botón secundario «Ahora no».
  final bool conAhoraNo;

  /// Lo que hace «Ahora no». `null` cierra la tarjeta (`Navigator.pop`).
  final VoidCallback? alAhoraNo;

  /// El dibujo de arriba. `null` es Nori, con la fase y las prendas de la
  /// usuaria. Un dibujo propio (p. ej. Nori con un gorro) va aquí.
  final Widget? dibujo;

  /// El [dibujo] va arriba, a todo el ancho de la tarjeta y sin relleno,
  /// recortado con las esquinas de arriba. Su proporción la pone quien lo
  /// pasa.
  final bool dibujoASangre;

  /// Algo propio entre el texto y el botón (p. ej. las cifras de la semana).
  final Widget? contenido;

  /// La clave de la superficie de la tarjeta.
  final Key? claveSuperficie;

  /// Atrás no la cierra. Sin él, atrás hace lo mismo que «Ahora no» o, si no
  /// hay «Ahora no», cierra la tarjeta como tocar fuera.
  final bool bloqueante;

  final bool _enCuarto;

  const TarjetaNovedad({
    super.key,
    required this.titulo,
    required this.texto,
    required this.textoBoton,
    required this.alPulsar,
    this.cargando = false,
    this.conAhoraNo = true,
    this.alAhoraNo,
    this.dibujo,
    this.dibujoASangre = false,
    this.contenido,
    this.claveSuperficie,
    this.bloqueante = false,
  }) : _enCuarto = false;

  /// La variante del cuarto de Nori: fondo [PaletaCuarto.crema], borde
  /// [PaletaCuarto.borde], radio [PaletaCuarto.radio] y letra del cuarto.
  const TarjetaNovedad.enCuarto({
    super.key,
    required this.titulo,
    required this.texto,
    required this.textoBoton,
    required this.alPulsar,
    this.cargando = false,
    this.conAhoraNo = true,
    this.alAhoraNo,
    this.dibujo,
    this.dibujoASangre = false,
    this.contenido,
    this.claveSuperficie,
    this.bloqueante = false,
  }) : _enCuarto = true;

  /// Enseña la tarjeta que construye [constructor] como diálogo, con el fondo
  /// oscurecido y una entrada de fundido y escala (sin movimiento con «reducir
  /// movimiento»). Tocar fuera la cierra solo con [cerrarAlTocarFuera].
  static Future<T?> mostrar<T>(
    BuildContext context, {
    required WidgetBuilder constructor,
    bool cerrarAlTocarFuera = false,
  }) {
    final sinAnimar = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    return showGeneralDialog<T>(
      context: context,
      barrierDismissible: cerrarAlTocarFuera,
      barrierLabel: '',
      barrierColor: Colors.black.withValues(alpha: AppOpacidad.velo),
      transitionDuration: sinAnimar ? Duration.zero : AppMovimiento.medio,
      pageBuilder: (ctx, _, _) => constructor(ctx),
      transitionBuilder: (ctx, anim, _, child) {
        final curva = CurvedAnimation(parent: anim, curve: AppMovimiento.curva);
        return FadeTransition(
          opacity: curva,
          child: ScaleTransition(
            scale: Tween<double>(begin: 0.92, end: 1).animate(curva),
            child: child,
          ),
        );
      },
    );
  }

  void _ahoraNo(BuildContext context) {
    final f = alAhoraNo;
    if (f != null) {
      f();
    } else {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = NordayCoreLocalizations.of(context)!;
    final t = tokens(context);
    final texto0 = _enCuarto ? PaletaCuarto.textoCuarto() : null;
    final estiloTitulo = _enCuarto
        ? texto0!.headlineSmall?.copyWith(color: PaletaCuarto.tinta)
        : Theme.of(context).textTheme.headlineSmall?.copyWith(color: t.text);
    final estiloTexto = _enCuarto
        ? texto0!.bodyMedium?.copyWith(color: PaletaCuarto.tintaSuave)
        : Theme.of(context).textTheme.bodyMedium?.copyWith(color: t.textMuted);

    final arte = ExcludeSemantics(
      child:
          dibujo ??
          NoriVestida(
            fase: faseMascotaNotifier.value ?? 'CRIA',
            estado: 'feliz',
            tamano: 120,
            prendas: prendasEquipadasNotifier,
          ),
    );

    final cuerpo = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          header: true,
          child: Text(titulo, textAlign: TextAlign.center, style: estiloTitulo),
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(texto, textAlign: TextAlign.center, style: estiloTexto),
        if (contenido != null) ...[
          const SizedBox(height: AppSpacing.md),
          contenido!,
        ],
        const SizedBox(height: AppSpacing.lg),
        FilledButton(
          key: const ValueKey('novedad_boton'),
          style: _enCuarto ? PaletaCuarto.estiloBoton() : null,
          onPressed: (cargando || alPulsar == null) ? null : alPulsar,
          child: cargando
              ? SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: _enCuarto ? PaletaCuarto.crema : null,
                  ),
                )
              : Text(textoBoton),
        ),
        if (conAhoraNo) ...[
          const SizedBox(height: AppSpacing.xs),
          TextButton(
            key: const ValueKey('novedad_ahora_no'),
            style: _enCuarto
                ? TextButton.styleFrom(foregroundColor: PaletaCuarto.tinta)
                : null,
            onPressed: () => _ahoraNo(context),
            child: Text(l.novedadAhoraNo),
          ),
        ],
      ],
    );

    Widget contenidoTarjeta(EdgeInsets relleno) => dibujoASangre
        ? Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              arte,
              Padding(
                padding: EdgeInsets.fromLTRB(
                  AppSpacing.lg,
                  AppSpacing.md,
                  AppSpacing.lg,
                  AppSpacing.lg,
                ),
                child: cuerpo,
              ),
            ],
          )
        : Padding(
            padding: relleno,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(child: arte),
                const SizedBox(height: AppSpacing.md),
                cuerpo,
              ],
            ),
          );

    final Widget superficie;
    if (_enCuarto) {
      final radio = BorderRadius.circular(PaletaCuarto.radio);
      superficie = Container(
        key: claveSuperficie,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: PaletaCuarto.crema,
          borderRadius: radio,
        ),
        // El borde va encima de un dibujo a sangre.
        foregroundDecoration: BoxDecoration(
          borderRadius: radio,
          border: Border.all(color: PaletaCuarto.borde),
        ),
        child: contenidoTarjeta(const EdgeInsets.all(AppSpacing.lg)),
      );
    } else {
      final id = identidad(context);
      final forma = formaIdentidad(id, radio: id.radioHero);
      superficie = SuperficieIdentidad(
        key: claveSuperficie,
        protagonista: true,
        relleno: dibujoASangre
            ? EdgeInsets.zero
            : const EdgeInsets.all(AppSpacing.lg),
        child: dibujoASangre
            ? ClipPath(
                clipper: ShapeBorderClipper(shape: forma),
                child: contenidoTarjeta(EdgeInsets.zero),
              )
            : contenidoTarjeta(EdgeInsets.zero),
      );
    }

    final cierraAtras = !bloqueante && !conAhoraNo;
    return PopScope(
      canPop: cierraAtras,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop || bloqueante) return;
        if (conAhoraNo) _ahoraNo(context);
      },
      child: Material(
        type: MaterialType.transparency,
        child: SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: 460,
                  maxHeight: MediaQuery.sizeOf(context).height * 0.85,
                ),
                child: SingleChildScrollView(child: superficie),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
