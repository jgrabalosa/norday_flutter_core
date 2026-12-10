import 'dart:async';

import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../l10n/mensajes_error.dart';
import '../l10n/norday_core_localizations.dart';
import '../models/usuario.dart';
import '../services/analytics_service.dart';
import '../services/manifiesto_compartido.dart';
import '../services/sesion_google.dart';
import '../services/sesion_invitado.dart';
import '../theme/app_theme.dart';
import '../theme/identidad_paleta.dart';
import '../theme/identidades_paleta.dart';
import '../widgets/fondo_identidad.dart';
import '../widgets/logo_google.dart';
import '../widgets/piezas_entrada.dart';
import 'eleccion_identidad_screen.dart';
import 'login_screen.dart';

/// La primera pantalla sin sesión (D-99): Nori y tres salidas — Google,
/// correo (el login de siempre) y empezar como invitado. Ver
/// docs/funcionamiento/cuenta-invitado.md.
class BienvenidaScreen extends StatefulWidget {
  /// Qué pantalla se abre cuando la sesión ya es buena (el mismo de
  /// `LoginScreen`).
  final Widget Function(BuildContext context, bool mostrarOnboarding)
  destinoTrasLogin;

  /// Adónde va el invitado. Con `null`, lo mismo que el login: si [posee] es
  /// `false`, `EleccionIdentidadScreen` y luego [destinoTrasLogin].
  final Widget Function(
    BuildContext context,
    bool esNuevo,
    bool? posee,
    int usuarioId,
  )?
  destinoTrasInvitado;

  /// Entrar como invitado. Sustituible en tests, donde no hay backend.
  @visibleForTesting
  static Future<({Usuario usuario, bool esNuevo, bool? posee})> Function()
  entrarComoInvitado = _entrarComoInvitadoReal;

  static Future<({Usuario usuario, bool esNuevo, bool? posee})>
  _entrarComoInvitadoReal() => SesionInvitado.entrarComoInvitadoEnLaApp();

  const BienvenidaScreen({
    super.key,
    required this.destinoTrasLogin,
    this.destinoTrasInvitado,
  });

  @override
  State<BienvenidaScreen> createState() => _BienvenidaScreenState();
}

enum _Opcion { google, invitado }

class _BienvenidaScreenState extends State<BienvenidaScreen> {
  static const double _ladoNori = 140;

  _Opcion? _enMarcha;
  String? _error;

  bool get _ocupado => _enMarcha != null;

  @override
  void initState() {
    super.initState();
    unawaited(asegurarManifiesto());
    unawaited(AnalyticsCore.bienvenidaVista());
  }

  void _irA(Widget Function(BuildContext) destino) {
    if (!mounted) return;
    Navigator.pushReplacement(context, MaterialPageRoute(builder: destino));
  }

  /// Igual que `LoginScreen`: si no posee identidad se intercala la elección.
  void _irADestinoPorDefecto(int usuarioId, bool esNuevo, bool? posee) {
    _irA(
      (ctx) => posee == false
          ? EleccionIdentidadScreen(
              usuarioId: usuarioId,
              alElegir: () => Navigator.pushReplacement(
                ctx,
                MaterialPageRoute(
                  builder: (ctx2) => widget.destinoTrasLogin(ctx2, esNuevo),
                ),
              ),
            )
          : widget.destinoTrasLogin(ctx, esNuevo),
    );
  }

  Future<void> _google() async {
    final l = NordayCoreLocalizations.of(context)!;
    unawaited(AnalyticsCore.bienvenidaOpcion('google'));
    setState(() {
      _enMarcha = _Opcion.google;
      _error = null;
    });
    try {
      // Mismo seam que el login: una sola puerta de Google para las dos.
      // ignore: invalid_use_of_visible_for_testing_member
      final r = await entrarConGoogleEnLaApp(LoginScreen.entrarConGoogle);
      if (r == null) {
        if (mounted) setState(() => _error = l.loginCancelado);
        return;
      }
      _irADestinoPorDefecto(r.usuarioId, r.esNuevo, r.posee);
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
      if (destino != null) {
        _irA((ctx) => destino(ctx, r.esNuevo, r.posee, usuarioId));
      } else {
        _irADestinoPorDefecto(usuarioId, r.esNuevo, r.posee);
      }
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

  Widget _cargando(Color color) => SizedBox(
    width: 20,
    height: 20,
    child: CircularProgressIndicator(strokeWidth: 2.4, color: color),
  );

  @override
  Widget build(BuildContext context) {
    final id = identidad(context);
    final t = tokens(context);
    final l = NordayCoreLocalizations.of(context)!;
    final tema = Theme.of(context).textTheme;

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
                      const CabeceraEntrada(lado: _ladoNori),
                      const SizedBox(height: 32),
                      if (_error != null) ...[
                        banderaError(context, id, _error!),
                        const SizedBox(height: 16),
                      ],
                      _botonGoogle(id, t, l),
                      const SizedBox(height: 12),
                      _botonCorreo(id, t, l),
                      const SizedBox(height: 12),
                      _enlaceInvitado(t, l),
                      const SizedBox(height: 4),
                      Text(
                        l.bienvenidaSinCuentaNota,
                        textAlign: TextAlign.center,
                        style: tema.bodySmall?.copyWith(color: t.textMuted),
                      ),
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

  Widget _botonGoogle(
    IdentidadPaleta id,
    TokensContextuales t,
    NordayCoreLocalizations l,
  ) {
    final enMarcha = _enMarcha == _Opcion.google;
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        onPressed: _ocupado ? null : _google,
        icon: enMarcha
            ? _cargando(t.tinta)
            : Container(
                width: 28,
                height: 28,
                alignment: Alignment.center,
                decoration: const BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                ),
                child: const LogoGoogle(lado: 18),
              ),
        label: enMarcha
            ? const SizedBox.shrink()
            : Text(l.loginContinuarGoogle),
        style: ElevatedButton.styleFrom(
          backgroundColor: t.primary,
          foregroundColor: t.tinta,
          padding: const EdgeInsets.symmetric(vertical: 15),
          shape: formaBoton(id),
          textStyle: Theme.of(context).textTheme.labelLarge,
        ),
      ),
    );
  }

  Widget _botonCorreo(
    IdentidadPaleta id,
    TokensContextuales t,
    NordayCoreLocalizations l,
  ) {
    return SizedBox(
      width: double.infinity,
      child: OutlinedButton.icon(
        onPressed: _ocupado ? null : _correo,
        icon: const Icon(LucideIcons.mail, size: 18),
        label: Text(l.bienvenidaEntrarCorreo),
        style: OutlinedButton.styleFrom(
          foregroundColor: t.text,
          side: BorderSide(color: t.textMuted.withValues(alpha: 0.45)),
          padding: const EdgeInsets.symmetric(vertical: 14),
          shape: formaBoton(id),
          textStyle: Theme.of(context).textTheme.labelLarge,
        ),
      ),
    );
  }

  Widget _enlaceInvitado(TokensContextuales t, NordayCoreLocalizations l) {
    final enMarcha = _enMarcha == _Opcion.invitado;
    return SizedBox(
      width: double.infinity,
      child: TextButton(
        onPressed: _ocupado ? null : _invitado,
        style: TextButton.styleFrom(
          minimumSize: const Size.fromHeight(48),
          foregroundColor: t.text,
        ),
        child: enMarcha
            ? _cargando(t.text)
            : Text(
                l.bienvenidaSinCuenta,
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  color: t.text,
                  decoration: TextDecoration.underline,
                  decorationColor: t.textMuted,
                ),
              ),
      ),
    );
  }
}
