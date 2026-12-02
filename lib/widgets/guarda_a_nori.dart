import 'dart:async';

import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../l10n/mensajes_error.dart';
import '../l10n/norday_core_localizations.dart';
import '../models/usuario.dart';
import '../screens/login_screen.dart';
import '../services/analytics_service.dart';
import '../services/api_error.dart';
import '../services/api_service_core.dart';
import '../theme/app_theme.dart';
import '../theme/avatares.dart';
import '../theme/identidades_paleta.dart';
import '../theme/tono_error.dart';
import 'campo_identidad.dart';
import 'logo_google.dart';
import 'superficie_identidad.dart';

/// Cómo se cerró la hoja «Guarda a Nori».
enum ResultadoGuardaANori {
  /// La cuenta quedó guardada (Google o correo).
  guardada,

  /// «Más tarde», deslizar, tocar fuera o atrás.
  masTarde,

  /// El correo ya tenía cuenta y la persona eligió entrar en ella: el
  /// invitado se olvidó y se abrió el login.
  otraCuenta,
}

/// La hoja con la que el invitado guarda su cuenta. Empuja a Google y deja el
/// correo como segunda opción. Ver `docs/funcionamiento/cuenta-invitado.md`.
///
/// Motor: no sabe dónde se abre ni por qué; [mostrar] recibe el `origen` de
/// quien la abre y lo pasa tal cual a los eventos.
class GuardaANori {
  GuardaANori._();

  /// La llamada a Google. Sustituible en tests.
  @visibleForTesting
  static Future<Usuario?> Function() convertirConGoogle =
      ApiServiceCore.convertirInvitadoConGoogle;

  /// Abre la hoja. Si la sesión no es de invitado no abre nada, no manda
  /// eventos y devuelve `null`.
  static Future<ResultadoGuardaANori?> mostrar(
    BuildContext context, {
    required String origen,
    required Widget Function(BuildContext, bool) destinoTrasLogin,
  }) async {
    if (!await ApiServiceCore.esInvitado()) return null;
    if (!context.mounted) return null;

    final mensajero = ScaffoldMessenger.maybeOf(context);
    final l = NordayCoreLocalizations.of(context)!;
    final t = tokens(context);
    final id = identidad(context);
    unawaited(AnalyticsCore.muroVisto(origen));

    final resultado = await showModalBottomSheet<ResultadoGuardaANori>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      backgroundColor: t.surface,
      shape: formaIdentidad(id, radio: id.radioHero),
      builder: (_) => _Hoja(origen: origen, destinoTrasLogin: destinoTrasLogin),
    );

    final salida = resultado ?? ResultadoGuardaANori.masTarde;
    switch (salida) {
      case ResultadoGuardaANori.guardada:
        mensajero?.showSnackBar(SnackBar(content: Text(l.guardaAvisoGuardada)));
      case ResultadoGuardaANori.masTarde:
        unawaited(AnalyticsCore.muroMasTarde(origen));
      case ResultadoGuardaANori.otraCuenta:
        break;
    }
    return salida;
  }
}

enum _Via { google, correo }

class _Hoja extends StatefulWidget {
  final String origen;
  final Widget Function(BuildContext, bool) destinoTrasLogin;

  const _Hoja({required this.origen, required this.destinoTrasLogin});

  @override
  State<_Hoja> createState() => _HojaState();
}

class _HojaState extends State<_Hoja> {
  final _nombre = TextEditingController();
  final _email = TextEditingController();
  final _contrasena = TextEditingController();
  bool _formularioAbierto = false;
  bool _ocultarContrasena = true;
  _Via? _convirtiendo;
  String? _error;

  bool get _ocupada => _convirtiendo != null;

  @override
  void dispose() {
    _nombre.dispose();
    _email.dispose();
    _contrasena.dispose();
    super.dispose();
  }

  Future<void> _conGoogle() async {
    final l = NordayCoreLocalizations.of(context)!;
    setState(() {
      _convirtiendo = _Via.google;
      _error = null;
    });
    try {
      final usuario = await GuardaANori.convertirConGoogle();
      if (!mounted) return;
      if (usuario == null) {
        setState(() {
          _convirtiendo = null;
          _error = l.loginCancelado;
        });
        return;
      }
      await _salioBien('google', usuario.usuarioId);
    } catch (e) {
      await _fallo(e, l, correo: null);
    }
  }

  Future<void> _conCorreo() async {
    final l = NordayCoreLocalizations.of(context)!;
    final email = _email.text.trim();
    if (email.isEmpty || _contrasena.text.isEmpty) {
      setState(() => _error = l.loginError);
      return;
    }
    setState(() {
      _convirtiendo = _Via.correo;
      _error = null;
    });
    try {
      final nombre = _nombre.text.trim();
      final usuario = await ApiServiceCore.convertirInvitado(
        nombre: nombre.isEmpty ? null : nombre,
        email: email,
        contrasena: _contrasena.text,
      );
      if (!mounted) return;
      await _salioBien('correo', usuario.usuarioId);
    } catch (e) {
      await _fallo(e, l, correo: email);
    }
  }

  Future<void> _salioBien(String metodo, int usuarioId) async {
    await AnalyticsCore.registro(
      usuarioId,
      metodo: metodo,
      desdeInvitado: true,
    );
    await AnalyticsCore.muroAceptado(widget.origen, metodo);
    if (!mounted) return;
    Navigator.pop(context, ResultadoGuardaANori.guardada);
  }

  Future<void> _fallo(
    Object e,
    NordayCoreLocalizations l, {
    required String? correo,
  }) async {
    if (!mounted) return;
    if (e is ApiException && e.esConflicto) {
      setState(() => _convirtiendo = null);
      await _correoYaTieneCuenta(l, correo);
      return;
    }
    setState(() {
      _convirtiendo = null;
      _error = MensajesError.de(context, e, generico: l.loginError);
    });
  }

  Future<void> _correoYaTieneCuenta(
    NordayCoreLocalizations l,
    String? correo,
  ) async {
    final entrar = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: formaIdentidad(identidad(ctx), radio: identidad(ctx).radioHero),
        title: Text(l.guardaCorreoOcupadoTitulo),
        content: Text(l.guardaCorreoOcupadoTexto),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l.guardaUsarOtro),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l.guardaEntrarEnEsa),
          ),
        ],
      ),
    );
    if (entrar != true || !mounted) return;

    // Olvida al invitado: lo hecho en este móvil sin cuenta se pierde.
    await ApiServiceCore.logout();
    if (!mounted) return;
    final navegador = Navigator.of(context);
    navegador.pop(ResultadoGuardaANori.otraCuenta);
    unawaited(
      navegador.pushAndRemoveUntil(
        MaterialPageRoute(
          builder: (_) => LoginScreen(
            destinoTrasLogin: widget.destinoTrasLogin,
            emailInicial: correo,
          ),
        ),
        (_) => false,
      ),
    );
  }

  Widget _cargando(Color color) => SizedBox(
    width: 18,
    height: 18,
    child: CircularProgressIndicator(strokeWidth: 2, color: color),
  );

  @override
  Widget build(BuildContext context) {
    final l = NordayCoreLocalizations.of(context)!;
    final t = tokens(context);
    final id = identidad(context);
    final tema = Theme.of(context).textTheme;
    final forma =
        formaIdentidad(id, radio: id.radioSecundario) as OutlinedBorder;

    return PopScope(
      canPop: !_ocupada,
      child: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(
            AppSpacing.lg,
            0,
            AppSpacing.lg,
            AppSpacing.lg + MediaQuery.viewInsetsOf(context).bottom,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Center(child: AvatarUsuario(radius: 32)),
              const SizedBox(height: AppSpacing.md),
              Text(
                l.guardaTitulo,
                textAlign: TextAlign.center,
                style: tema.headlineSmall?.copyWith(color: t.text),
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                l.guardaTexto,
                textAlign: TextAlign.center,
                style: tema.bodyMedium?.copyWith(
                  color: t.textMuted,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              FilledButton(
                onPressed: _ocupada ? null : _conGoogle,
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: forma,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _convirtiendo == _Via.google
                        ? _cargando(Theme.of(context).colorScheme.onPrimary)
                        : const LogoGoogle(lado: 18),
                    const SizedBox(width: AppSpacing.sm),
                    Text(l.guardaConGoogle),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              if (!_formularioAbierto)
                TextButton(
                  onPressed: _ocupada
                      ? null
                      : () => setState(() => _formularioAbierto = true),
                  child: Text(l.guardaConCorreo),
                )
              else
                ..._formulario(l, t, forma),
              if (_error != null) ...[
                const SizedBox(height: AppSpacing.sm),
                _aviso(_error!),
              ],
              const SizedBox(height: AppSpacing.sm),
              TextButton(
                onPressed: _ocupada
                    ? null
                    : () =>
                          Navigator.pop(context, ResultadoGuardaANori.masTarde),
                style: TextButton.styleFrom(foregroundColor: t.textMuted),
                child: Text(l.guardaMasTarde),
              ),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _formulario(
    NordayCoreLocalizations l,
    TokensContextuales t,
    OutlinedBorder forma,
  ) {
    return [
      CampoIdentidad(
        controlador: _nombre,
        etiqueta: l.perfilLabelNombre,
        capitalizacion: TextCapitalization.words,
        habilitado: !_ocupada,
      ),
      const SizedBox(height: AppSpacing.sm),
      CampoIdentidad(
        controlador: _email,
        etiqueta: l.perfilLabelEmail,
        teclado: TextInputType.emailAddress,
        habilitado: !_ocupada,
      ),
      const SizedBox(height: AppSpacing.sm),
      CampoIdentidad(
        controlador: _contrasena,
        etiqueta: l.loginLabelContrasena,
        oculto: _ocultarContrasena,
        habilitado: !_ocupada,
        sufijo: IconButton(
          icon: Icon(
            _ocultarContrasena ? LucideIcons.eye : LucideIcons.eyeOff,
            size: 18,
            color: t.textMuted,
          ),
          onPressed: () =>
              setState(() => _ocultarContrasena = !_ocultarContrasena),
        ),
      ),
      const SizedBox(height: AppSpacing.md),
      FilledButton(
        onPressed: _ocupada ? null : _conCorreo,
        style: FilledButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: 14),
          shape: forma,
        ),
        child: _convirtiendo == _Via.correo
            ? _cargando(Theme.of(context).colorScheme.onPrimary)
            : Text(l.guardaGuardar),
      ),
    ];
  }

  Widget _aviso(String mensaje) {
    final tono = tonoError(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(LucideIcons.circleAlert, size: 18, color: tono.borde),
        const SizedBox(width: AppSpacing.sm),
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
  }
}
