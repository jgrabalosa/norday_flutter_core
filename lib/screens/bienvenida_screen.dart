import 'dart:async';

import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../l10n/mensajes_error.dart';
import '../l10n/norday_core_localizations.dart';
import '../l10n/textos_app.dart';
import '../models/usuario.dart';
import '../services/analytics_service.dart';
import '../services/manifiesto_compartido.dart';
import '../services/sesion_invitado.dart';
import '../theme/app_theme.dart';
import '../theme/identidad_paleta.dart';
import '../theme/identidades_paleta.dart';
import '../theme/tono_error.dart';
import '../widgets/boton_google.dart';
import '../widgets/fondo_identidad.dart';
import '../widgets/nori_marca.dart';
import '../widgets/superficie_identidad.dart';
import '../widgets/wordmark_identidad.dart';
import 'eleccion_identidad_screen.dart';
import 'login_screen.dart';

/// La primera pantalla sin sesión (D-99): Nori y tres salidas, en este orden:
/// Google, el correo (abre [LoginScreen]) y empezar sin cuenta (invitado).
/// Ver docs/funcionamiento/cuenta-invitado.md.
class BienvenidaScreen extends StatefulWidget {
  /// Qué pantalla se abre cuando la sesión ya es buena (el mismo que el de
  /// [LoginScreen]).
  final Widget Function(BuildContext context, bool mostrarOnboarding)
  destinoTrasLogin;

  /// Adónde va el invitado. Con `null`: la elección de identidad si
  /// [posee] es `false` y luego [destinoTrasLogin]; si no, [destinoTrasLogin].
  final Widget Function(
    BuildContext context,
    bool esNuevo,
    bool? posee,
    int usuarioId,
  )?
  destinoTrasInvitado;

  /// Entrar como invitado. Sustituible en tests.
  @visibleForTesting
  static Future<({Usuario usuario, bool esNuevo, bool? posee})> Function()
  entrarComoInvitado = SesionInvitado.entrarComoInvitadoEnLaApp;

  const BienvenidaScreen({
    super.key,
    required this.destinoTrasLogin,
    this.destinoTrasInvitado,
  });

  @override
  State<BienvenidaScreen> createState() => _BienvenidaScreenState();
}

enum _Opcion { google, correo, invitado }

class _BienvenidaScreenState extends State<BienvenidaScreen> {
  _Opcion? _enMarcha;
  String? _error;

  bool get _ocupada => _enMarcha != null;

  @override
  void initState() {
    super.initState();
    unawaited(asegurarManifiesto());
    unawaited(AnalyticsCore.bienvenidaVista());
  }

  void _irA(WidgetBuilder builder) {
    if (!mounted) return;
    Navigator.pushReplacement(context, MaterialPageRoute(builder: builder));
  }

  Future<void> _google() async {
    final l = NordayCoreLocalizations.of(context)!;
    unawaited(AnalyticsCore.bienvenidaOpcion('google'));
    setState(() {
      _enMarcha = _Opcion.google;
      _error = null;
    });
    try {
      // Mismo seam que el login: es una pieza de producción que los tests
      // sustituyen.
      // ignore: invalid_use_of_visible_for_testing_member
      final esNuevo = await LoginScreen.entrarConGoogle();
      if (esNuevo == null) {
        if (mounted) setState(() => _error = l.loginCancelado);
        return;
      }
      final r = await completarEntradaConGoogle(esNuevo);
      final usuarioId = r.usuarioId;
      final posee = usuarioId == null ? null : r.posee;
      _irA(
        (ctx) => posee == false
            ? EleccionIdentidadScreen(
                usuarioId: usuarioId!,
                alElegir: () => Navigator.pushReplacement(
                  ctx,
                  MaterialPageRoute(
                    builder: (ctx2) => widget.destinoTrasLogin(ctx2, esNuevo),
                  ),
                ),
              )
            : widget.destinoTrasLogin(ctx, esNuevo),
      );
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = MensajesError.de(context, e, generico: l.loginError);
        });
      }
    } finally {
      if (mounted) setState(() => _enMarcha = null);
    }
  }

  void _correo() {
    unawaited(AnalyticsCore.bienvenidaOpcion('correo'));
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => LoginScreen(destinoTrasLogin: widget.destinoTrasLogin),
      ),
    );
  }

  Future<void> _invitado() async {
    final l = NordayCoreLocalizations.of(context)!;
    unawaited(AnalyticsCore.bienvenidaOpcion('invitado'));
    setState(() {
      _enMarcha = _Opcion.invitado;
      _error = null;
    });
    try {
      final r = await BienvenidaScreen.entrarComoInvitado();
      final usuarioId = r.usuario.usuarioId;
      final destino = widget.destinoTrasInvitado;
      _irA((ctx) {
        if (destino != null) return destino(ctx, r.esNuevo, r.posee, usuarioId);
        if (r.posee == false) {
          return EleccionIdentidadScreen(
            usuarioId: usuarioId,
            alElegir: () => Navigator.pushReplacement(
              ctx,
              MaterialPageRoute(
                builder: (ctx2) => widget.destinoTrasLogin(ctx2, r.esNuevo),
              ),
            ),
          );
        }
        return widget.destinoTrasLogin(ctx, r.esNuevo);
      });
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = MensajesError.de(context, e, generico: l.loginError);
        });
      }
    } finally {
      if (mounted) setState(() => _enMarcha = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final id = identidad(context);
    final t = tokens(context);
    final l = NordayCoreLocalizations.of(context)!;
    final tema = Theme.of(context);

    return Scaffold(
      backgroundColor: t.bg,
      body: Stack(
        fit: StackFit.expand,
        children: [
          const FondoIdentidad(),
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 460),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      TextosApp.noriBienvenida?.call(context) ??
                          const NoriMarca(
                            tamano: 140,
                            intensidadHalo: 0.7,
                            vestida: true,
                          ),
                      const SizedBox(height: 8),
                      WordmarkIdentidad(
                        texto: TextosApp.nombreDe(context),
                        tamano: 26,
                        color: t.text,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        TextosApp.lemaLoginDe(context),
                        textAlign: TextAlign.center,
                        style: tema.textTheme.bodyMedium?.copyWith(
                          color: t.textMuted,
                        ),
                      ),
                      const SizedBox(height: 32),
                      if (_error != null) ...[
                        _banderaError(id, _error!),
                        const SizedBox(height: 12),
                      ],
                      BotonGoogle(
                        alPulsar: _ocupada ? null : _google,
                        texto: l.loginContinuarGoogle,
                        cargando: _enMarcha == _Opcion.google,
                      ),
                      const SizedBox(height: 12),
                      _botonCorreo(id, t, l),
                      const SizedBox(height: 12),
                      _enlaceInvitado(t, l),
                      const SizedBox(height: 4),
                      Text(
                        l.bienvenidaSinCuentaNota,
                        textAlign: TextAlign.center,
                        style: tema.textTheme.bodySmall?.copyWith(
                          color: t.textMuted,
                        ),
                      ),
                      if (TextosApp.pieBienvenidaDe(context)
                          case final pie?) ...[
                        const SizedBox(height: 16),
                        Text(
                          pie,
                          textAlign: TextAlign.center,
                          style: tema.textTheme.bodySmall?.copyWith(
                            color: t.textMuted,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _botonCorreo(
    IdentidadPaleta id,
    TokensContextuales t,
    NordayCoreLocalizations l,
  ) {
    final cargando = _enMarcha == _Opcion.correo;
    final estilo = OutlinedButton.styleFrom(
      foregroundColor: t.text,
      side: BorderSide(color: t.textMuted.withValues(alpha: 0.45)),
      padding: const EdgeInsets.symmetric(vertical: 14),
      shape: formaBotonIdentidad(id),
    );
    return SizedBox(
      width: double.infinity,
      child: cargando
          ? OutlinedButton(
              onPressed: null,
              style: estilo,
              child: const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            )
          : OutlinedButton.icon(
              onPressed: _ocupada ? null : _correo,
              style: estilo,
              icon: const Icon(LucideIcons.mail, size: 18),
              label: Text(l.bienvenidaEntrarCorreo),
            ),
    );
  }

  Widget _enlaceInvitado(TokensContextuales t, NordayCoreLocalizations l) {
    final cargando = _enMarcha == _Opcion.invitado;
    return SizedBox(
      width: double.infinity,
      child: TextButton(
        onPressed: _ocupada ? null : _invitado,
        style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
        child: cargando
            ? SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2, color: t.text),
              )
            : Text(
                l.bienvenidaSinCuenta,
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  color: t.text,
                  decoration: TextDecoration.underline,
                  decorationColor: t.text,
                ),
              ),
      ),
    );
  }

  /// El mismo aviso que el del login, con el tono de la identidad.
  Widget _banderaError(IdentidadPaleta id, String mensaje) {
    final tono = tonoError(context);
    final fila = Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(LucideIcons.circleAlert, size: 18, color: tono.borde),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            mensaje,
            style: Theme.of(
              context,
            ).textTheme.bodySmall?.copyWith(color: tono.texto, height: 1.35),
          ),
        ),
      ],
    );
    const relleno = EdgeInsets.all(12);

    return switch (id.forma) {
      FormaIdentidad.glass => Container(
        width: double.infinity,
        padding: relleno,
        decoration: BoxDecoration(
          color: tono.fondo,
          borderRadius: BorderRadius.circular(id.radioSecundario),
          border: Border.all(color: tono.borde.withValues(alpha: 0.55)),
        ),
        child: fila,
      ),
      FormaIdentidad.chamfer => Container(
        width: double.infinity,
        padding: relleno,
        decoration: ShapeDecoration(
          color: tono.fondo,
          shape: BordeChaflan(
            chaflan: id.chaflan,
            side: BorderSide(color: tono.borde),
          ),
        ),
        child: fila,
      ),
      FormaIdentidad.pill => Container(
        width: double.infinity,
        padding: relleno,
        decoration: BoxDecoration(
          color: tono.fondo,
          borderRadius: BorderRadius.circular(id.radioSecundario),
        ),
        child: fila,
      ),
    };
  }
}
