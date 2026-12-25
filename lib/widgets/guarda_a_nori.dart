import 'dart:async';

import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../l10n/mensajes_error.dart';
import '../l10n/norday_core_localizations.dart';
import '../l10n/textos_app.dart';
import '../models/usuario.dart';
import '../services/analytics_service.dart';
import '../services/api_error.dart';
import '../screens/eleccion_identidad_screen.dart';
import '../services/api_service_core.dart';
import '../services/contrasena.dart';
import '../services/sesion_invitado.dart';
import '../theme/app_theme.dart';
import '../theme/equipamiento.dart';
import 'avatar_usuario.dart';
import '../theme/identidades_paleta.dart';
import '../theme/tono_error.dart';
import 'campo_identidad.dart';
import 'boton_google.dart';
import 'superficie_identidad.dart';

/// Cómo se cerró la hoja «Guarda a Nori».
enum ResultadoGuardaANori {
  /// La cuenta quedó guardada (Google o correo).
  guardada,

  /// «Más tarde», deslizar, tocar fuera o atrás.
  masTarde,

  /// Ya no se devuelve (el correo ocupado ahora se junta con el invitado y
  /// sale `guardada`). Se mantiene para no romper un `switch` de las apps.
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

  /// Juntar al invitado con una cuenta de correo existente. Sustituible en tests.
  @visibleForTesting
  static Future<Usuario> Function({
    required String email,
    required String contrasena,
  })
  juntarConCorreo = ApiServiceCore.juntarInvitado;

  /// Juntar al invitado con su cuenta de Google. `null` si cancela.
  @visibleForTesting
  static Future<Usuario?> Function() juntarConGoogle =
      ApiServiceCore.juntarInvitadoConGoogle;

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
    final navegador = Navigator.of(context, rootNavigator: true);
    final l = NordayCoreLocalizations.of(context)!;
    final t = tokens(context);
    final id = identidad(context);
    unawaited(AnalyticsCore.muroVisto(origen));

    final cierre = await showModalBottomSheet<_Cierre>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      backgroundColor: t.surface,
      shape: formaIdentidad(id, radio: id.radioHero),
      builder: (_) => _Hoja(origen: origen, destinoTrasLogin: destinoTrasLogin),
    );

    final salida = cierre?.resultado ?? ResultadoGuardaANori.masTarde;
    switch (salida) {
      case ResultadoGuardaANori.guardada:
        mensajero?.showSnackBar(SnackBar(content: Text(l.guardaAvisoGuardada)));
        if (cierre != null && cierre.juntada) {
          await _empezarDeNuevoConLaCuenta(
            navegador,
            cierre.usuarioId,
            destinoTrasLogin,
          );
        }
      case ResultadoGuardaANori.masTarde:
        unawaited(AnalyticsCore.muroMasTarde(origen));
      case ResultadoGuardaANori.otraCuenta:
        break;
    }
    return salida;
  }

  /// Al juntar, el usuario es otro: se carga lo de su cuenta (identidad,
  /// prendas, casa, preferencias) y la app vuelve a empezar como tras un
  /// login, quitando todas las pantallas. Si cargar falla se sigue igual.
  static Future<void> _empezarDeNuevoConLaCuenta(
    NavigatorState navegador,
    int usuarioId,
    Widget Function(BuildContext, bool) destinoTrasLogin,
  ) async {
    final posee = await Equipamiento.cargarDeUsuarioSiSePuede(usuarioId);
    try {
      await sincronizarPreferenciasTrasEntrar(usuarioId);
    } catch (_) {
      // Sin preferencias de la cuenta se sigue con lo que haya en local.
    }
    if (!navegador.mounted) return;
    unawaited(
      navegador.pushAndRemoveUntil(
        MaterialPageRoute<void>(
          builder: (_) => _destinoTrasEntrar(
            usuarioId: usuarioId,
            esNuevo: false,
            posee: posee,
            destinoTrasLogin: destinoTrasLogin,
          ),
        ),
        (_) => false,
      ),
    );
  }
}

/// Adónde ir tras una sesión buena: si el usuario no posee identidad
/// ([posee] == `false`) se intercala la elección antes del destino de la app;
/// con `null` («no se pudo averiguar») se deja pasar. Misma decisión que
/// `LoginScreen._irADestino`.
Widget _destinoTrasEntrar({
  required int usuarioId,
  required bool esNuevo,
  required bool? posee,
  required Widget Function(BuildContext, bool) destinoTrasLogin,
}) {
  return Builder(
    builder: (ctx) => posee == false
        ? EleccionIdentidadScreen(
            usuarioId: usuarioId,
            alElegir: () => Navigator.pushReplacement(
              ctx,
              MaterialPageRoute<void>(
                builder: (ctx2) => destinoTrasLogin(ctx2, esNuevo),
              ),
            ),
          )
        : destinoTrasLogin(ctx, esNuevo),
  );
}

/// Cómo se cierra la hoja: el resultado público, si fue una juntada y la
/// cuenta a la que se pasó.
class _Cierre {
  final ResultadoGuardaANori resultado;
  final bool juntada;
  final int usuarioId;
  const _Cierre(this.resultado, {this.juntada = false, this.usuarioId = 0});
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
      await _salioBien('google', usuario.usuarioId, juntada: false);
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
    if (!contrasenaValida(_contrasena.text)) {
      setState(() => _error = l.perfilMinimo8);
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
      await _salioBien('correo', usuario.usuarioId, juntada: false);
    } catch (e) {
      await _fallo(e, l, correo: email);
    }
  }

  Future<void> _salioBien(
    String metodo,
    int usuarioId, {
    required bool juntada,
  }) async {
    await AnalyticsCore.registro(
      usuarioId,
      metodo: metodo,
      desdeInvitado: true,
    );
    await AnalyticsCore.muroAceptado(widget.origen, metodo);
    if (!mounted) return;
    Navigator.pop(
      context,
      _Cierre(
        ResultadoGuardaANori.guardada,
        juntada: juntada,
        usuarioId: usuarioId,
      ),
    );
  }

  Future<void> _fallo(
    Object e,
    NordayCoreLocalizations l, {
    required String? correo,
  }) async {
    if (!mounted) return;
    if (e is ApiException && e.esConflicto) {
      setState(() => _convirtiendo = null);
      await _correoYaTieneCuenta(correo);
      return;
    }
    setState(() {
      _convirtiendo = null;
      _error = MensajesError.de(context, e, generico: l.loginError);
    });
  }

  /// El correo (o la cuenta de Google) ya tiene cuenta: el diálogo junta al
  /// invitado con ella. Con `null` («Usar otro correo») la hoja sigue.
  Future<void> _correoYaTieneCuenta(String? correo) async {
    final juntada = await showDialog<_Juntada>(
      context: context,
      builder: (_) => _DialogoJuntar(correo: correo),
    );
    if (juntada == null || !mounted) return;
    await _salioBien(juntada.metodo, juntada.usuarioId, juntada: true);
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
                TextosApp.invitadoGuardarDe(context),
                textAlign: TextAlign.center,
                style: tema.bodyMedium?.copyWith(
                  color: t.textMuted,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              BotonGoogle(
                alPulsar: _ocupada ? null : _conGoogle,
                texto: l.guardaConGoogle,
                cargando: _convirtiendo == _Via.google,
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
                    : () => Navigator.pop(
                        context,
                        const _Cierre(ResultadoGuardaANori.masTarde),
                      ),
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
        textoAyuda: l.perfilMinimo8,
        oculto: _ocultarContrasena,
        habilitado: !_ocupada,
        sufijo: IconButton(
          icon: Icon(
            _ocultarContrasena ? LucideIcons.eye : LucideIcons.eyeOff,
            size: 18,
            color: t.textMuted,
          ),
          tooltip: _ocultarContrasena ? l.verContrasena : l.ocultarContrasena,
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

class _Juntada {
  final String metodo;
  final int usuarioId;
  const _Juntada(this.metodo, this.usuarioId);
}

/// «Ese correo ya tiene cuenta»: entra en ella y lo del invitado se pasa.
/// Con correo pide la contraseña de esa cuenta; con Google, no hay campo.
class _DialogoJuntar extends StatefulWidget {
  final String? correo;
  const _DialogoJuntar({required this.correo});

  @override
  State<_DialogoJuntar> createState() => _DialogoJuntarState();
}

class _DialogoJuntarState extends State<_DialogoJuntar> {
  final _contrasena = TextEditingController();
  bool _ocultar = true;
  bool _ocupado = false;
  bool _conGoogle = false;
  String? _error;

  @override
  void dispose() {
    _contrasena.dispose();
    super.dispose();
  }

  /// Junta por correo (con la contraseña del campo) o, con [conGoogle], por
  /// Google: la cuenta hecha con Google no tiene contraseña.
  Future<void> _juntar({required bool conGoogle}) async {
    final l = NordayCoreLocalizations.of(context)!;
    final correo = widget.correo;
    final porCorreo = correo != null && !conGoogle;
    if (porCorreo && _contrasena.text.isEmpty) {
      setState(() => _error = l.loginError);
      return;
    }
    setState(() {
      _ocupado = true;
      _conGoogle = conGoogle;
      _error = null;
    });
    try {
      final usuario = porCorreo
          ? await GuardaANori.juntarConCorreo(
              email: correo,
              contrasena: _contrasena.text,
            )
          : await GuardaANori.juntarConGoogle();
      if (!mounted) return;
      if (usuario == null) {
        setState(() {
          _ocupado = false;
          _error = l.loginCancelado;
        });
        return;
      }
      Navigator.pop(
        context,
        _Juntada(porCorreo ? 'correo' : 'google', usuario.usuarioId),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _ocupado = false;
        _error = MensajesError.de(context, e, generico: l.loginError);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = NordayCoreLocalizations.of(context)!;
    final t = tokens(context);
    final tono = tonoError(context);
    final id = identidad(context);
    return PopScope(
      canPop: !_ocupado,
      child: AlertDialog(
        shape: formaIdentidad(id, radio: id.radioHero),
        title: Text(l.guardaCorreoOcupadoTitulo),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(l.guardaCorreoOcupadoTexto),
              if (widget.correo != null) ...[
                const SizedBox(height: AppSpacing.md),
                CampoIdentidad(
                  controlador: _contrasena,
                  etiqueta: l.loginLabelContrasena,
                  oculto: _ocultar,
                  habilitado: !_ocupado,
                  sufijo: IconButton(
                    icon: Icon(
                      _ocultar ? LucideIcons.eye : LucideIcons.eyeOff,
                      size: 18,
                      color: t.textMuted,
                    ),
                    tooltip: _ocultar ? l.verContrasena : l.ocultarContrasena,
                    onPressed: () => setState(() => _ocultar = !_ocultar),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                Text(
                  l.guardaJuntarGoogleNota,
                  style: Theme.of(
                    context,
                  ).textTheme.bodySmall?.copyWith(color: t.textMuted),
                ),
                const SizedBox(height: AppSpacing.sm),
                BotonGoogle(
                  alPulsar: _ocupado ? null : () => _juntar(conGoogle: true),
                  texto: l.guardaJuntarConGoogle,
                  cargando: _ocupado && _conGoogle,
                ),
              ],
              if (_error != null) ...[
                const SizedBox(height: AppSpacing.sm),
                Text(
                  _error!,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: tono.texto,
                    height: 1.35,
                  ),
                ),
              ],
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: _ocupado ? null : () => Navigator.pop(context),
            child: Text(l.guardaUsarOtro),
          ),
          FilledButton(
            onPressed: _ocupado ? null : () => _juntar(conGoogle: false),
            child: Text(l.guardaEntrarYTraer),
          ),
        ],
      ),
    );
  }
}
