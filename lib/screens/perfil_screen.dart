import 'package:flutter/material.dart';
import '../l10n/norday_core_localizations.dart';
import '../l10n/mensajes_error.dart';
import '../l10n/textos_app.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../services/api_service_core.dart';
import '../services/contrasena.dart';
import '../services/politica_privacidad.dart';
import '../theme/app_theme.dart';
import '../widgets/avatar_usuario.dart';
import '../theme/identidad_paleta.dart';
import '../theme/identidades_paleta.dart';
import '../theme/tono_error.dart';
import '../widgets/aviso_error.dart';
import '../widgets/campo_identidad.dart';
import '../widgets/confirmar_cerrar_sesion.dart';
import '../widgets/fila_cuenta.dart';
import '../widgets/fondo_identidad.dart';
import '../widgets/guarda_a_nori.dart';
import '../widgets/selector_preferencias.dart';
import '../widgets/skeleton.dart';
import '../widgets/superficie_identidad.dart';
import '../widgets/titulo_con_firma.dart';
import 'bienvenida_screen.dart';
import 'login_screen.dart';

class PerfilScreen extends StatefulWidget {
  final int usuarioId;

  /// Se reenvía al [LoginScreen] al que se vuelve tras eliminar la cuenta:
  /// el paquete no sabe cuál es la pantalla principal de esta app.
  final Widget Function(BuildContext context, bool mostrarOnboarding)
  destinoTrasLogin;

  /// Se reenvía a [SelectorPreferencias.mostrarAvisosApp]. Falso por defecto:
  /// solo lo enciende la app cuyo backend manda esos avisos.
  final bool mostrarAvisosApp;

  /// Cierra la sesión (lo que hace después lo decide la app: a la bienvenida
  /// de cada una). Con él, el Perfil enseña «Cerrar sesión» sobre «Zona de
  /// peligro», que pide confirmar; sin él, o con un invitado, no sale (F3,
  /// 16-dic-2026: salió del Menú).
  final VoidCallback? alCerrarSesion;

  /// Seams de test: por defecto, el servicio.
  @visibleForTesting
  static Future<void> Function(
    int,
    String,
    String,
    String, {
    String? contrasena,
  })
  actualizarUsuario = ApiServiceCore.actualizarUsuario;
  @visibleForTesting
  static Future<void> Function(int, String, String) cambiarContrasena =
      ApiServiceCore.cambiarContrasena;

  const PerfilScreen({
    super.key,
    required this.usuarioId,
    required this.destinoTrasLogin,
    this.mostrarAvisosApp = false,
    this.alCerrarSesion,
  });

  @override
  State<PerfilScreen> createState() => _PerfilScreenState();
}

class _PerfilScreenState extends State<PerfilScreen> {
  final _nombreController = TextEditingController();
  final _usernameController = TextEditingController();
  final _emailController = TextEditingController();
  final _contrasenaActualController = TextEditingController();
  final _contrasenaNuevaController = TextEditingController();
  final _formContrasenaKey = GlobalKey<FormState>();

  bool _cargando = true;
  bool _esGoogle = false;
  bool _esInvitado = false;
  bool _cambiandoContrasena = false;
  bool _verContrasenas = false;
  bool _eliminando = false;

  @override
  void initState() {
    super.initState();
    _cargarDatos();
  }

  Future<void> _cargarDatos() async {
    final datos = await ApiServiceCore.getUsuarioLocal();
    if (datos != null && mounted) {
      _nombreController.text = datos['nombre'] ?? '';
      _usernameController.text = datos['username'] ?? '';
      _emailController.text = datos['email'] ?? '';
      _esGoogle = datos['proveedorAuth'] == 'GOOGLE';
      _esInvitado = datos['proveedorAuth'] == ApiServiceCore.proveedorInvitado;
    }
    if (mounted) setState(() => _cargando = false);
  }

  /// Abre «Guarda a Nori»; con la cuenta guardada se recargan los datos y el
  /// Perfil sale como el de cualquier cuenta.
  Future<void> _guardarCuenta() async {
    final resultado = await GuardaANori.mostrar(
      context,
      origen: 'perfil',
      destinoTrasLogin: widget.destinoTrasLogin,
    );
    if (resultado == ResultadoGuardaANori.guardada && mounted) {
      await _cargarDatos();
    }
  }

  /// Guarda nombre y email. Devuelve `null` si salió bien o el error, que la
  /// hoja enseña dentro (T-396). [contrasena], la actual, solo al cambiar el
  /// correo.
  Future<String?> _guardar({String? contrasena}) async {
    final l = NordayCoreLocalizations.of(context)!;
    try {
      await PerfilScreen.actualizarUsuario(
        widget.usuarioId,
        _nombreController.text.trim(),
        _usernameController.text.trim(),
        _emailController.text.trim(),
        contrasena: contrasena,
      );
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(l.perfilActualizado)));
      }
      return null;
    } catch (e) {
      final generico = contrasena == null
          ? l.perfilErrorGuardar
          : l.perfilErrorCorreo;
      if (!mounted) return generico;
      return MensajesError.de(context, e, generico: generico);
    }
  }

  /// Cambia la contraseña. Devuelve `null` si salió bien o el error, como
  /// [_guardar].
  Future<String?> _cambiarContrasena() async {
    final l = NordayCoreLocalizations.of(context)!;
    setState(() => _cambiandoContrasena = true);
    try {
      await PerfilScreen.cambiarContrasena(
        widget.usuarioId,
        _contrasenaActualController.text,
        _contrasenaNuevaController.text,
      );
      if (mounted) {
        _contrasenaActualController.clear();
        _contrasenaNuevaController.clear();
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(l.perfilPassActualizada)));
      }
      return null;
    } catch (e) {
      if (!mounted) return l.perfilErrorPass;
      return MensajesError.de(context, e, generico: l.perfilErrorPass);
    } finally {
      if (mounted) setState(() => _cambiandoContrasena = false);
    }
  }

  /// El error de una hoja que ya se ha cerrado: en la pantalla, como siempre.
  void _avisarSinHoja(String? error) {
    if (error == null || !mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error)));
  }

  Future<void> _confirmarEliminarCuenta() async {
    final l = NordayCoreLocalizations.of(context)!;
    // ── Primera confirmación ──
    final primera = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        // Un diálogo es lo protagonista del momento: cristal en Profundidad,
        // panel cortado en Neotokyo+ o píldora en Dulce. Sin esto sale con las
        // esquinas de Material y es la única superficie que no habla el idioma
        // de la identidad.
        shape: formaIdentidad(identidad(ctx), radio: identidad(ctx).radioHero),
        title: Text(
          _esInvitado ? l.perfilInvitadoBorrarTitulo : l.perfilEliminarTitulo,
        ),
        // Qué se pierde lo dice cada app ([TextosApp.eliminarCuenta]); el
        // invitado tiene un texto propio del core.
        content: Text(
          _esInvitado
              ? TextosApp.invitadoBorrarDe(ctx)
              : TextosApp.eliminarCuentaDe(ctx),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l.cancelar),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            // El tono de error de la identidad equipada, no un rojo fijo:
            // ver `tonoError`.
            child: Text(
              l.comunContinuar,
              style: Theme.of(
                context,
              ).textTheme.labelLarge?.copyWith(color: tonoError(context).texto),
            ),
          ),
        ],
      ),
    );
    if (primera != true || !mounted) return;

    // ── Segunda confirmación ──
    final segunda = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: formaIdentidad(identidad(ctx), radio: identidad(ctx).radioHero),
        title: Text(l.perfilUltimaConfirmacion),
        content: Text(l.perfilUltimaConfirmacionCuerpo),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l.perfilNoVolver),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: tonoError(context).borde,
              foregroundColor: tonoError(context).tinta,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(
              _esInvitado ? l.perfilInvitadoSiBorrar : l.perfilSiEliminar,
            ),
          ),
        ],
      ),
    );
    if (segunda != true || !mounted) return;

    setState(() => _eliminando = true);
    try {
      await ApiServiceCore.eliminarUsuario(widget.usuarioId);
      if (mounted) {
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(
            builder: (_) =>
                BienvenidaScreen(destinoTrasLogin: widget.destinoTrasLogin),
          ),
          (route) => false,
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() => _eliminando = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              MensajesError.de(context, e, generico: l.perfilErrorEliminar),
            ),
          ),
        );
      }
    }
  }

  @override
  void dispose() {
    _nombreController.dispose();
    _usernameController.dispose();
    _emailController.dispose();
    _contrasenaActualController.dispose();
    _contrasenaNuevaController.dispose();
    super.dispose();
  }

  /// Esqueleto de la carga: el avatar y las tarjetas de debajo.
  Widget _esqueletoPerfil() {
    return const SkeletonPulso(
      key: Key('esqueleto_perfil'),
      child: SingleChildScrollView(
        physics: NeverScrollableScrollPhysics(),
        padding: EdgeInsets.fromLTRB(
          AppSpacing.lg,
          AppSpacing.lg,
          AppSpacing.lg,
          AppSpacing.xl + AppSpacing.md,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(child: SkeletonBox(width: 96, height: 96, radius: 48)),
            SizedBox(height: AppSpacing.lg),
            SkeletonBox(height: 72, radius: AppRadius.lg),
            SizedBox(height: AppSpacing.ms),
            SkeletonBox(height: 72, radius: AppRadius.lg),
            SizedBox(height: AppSpacing.ms),
            SkeletonBox(height: 72, radius: AppRadius.lg),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = NordayCoreLocalizations.of(context)!;
    final t = tokens(context);
    final id = identidad(context);

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(title: Text(l.perfilTitulo)),
      body: Stack(
        fit: StackFit.expand,
        children: [
          const Positioned.fill(child: FondoIdentidad.habitacion()),
          _cargando
              ? SafeArea(child: _esqueletoPerfil())
              : SafeArea(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.lg,
                      AppSpacing.lg,
                      AppSpacing.lg,
                      AppSpacing.xl + AppSpacing.md,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Tu Nori, con su fase y lo que lleva puesto (T-032).
                        // Sin texto: el nombre ya está en la tarjeta de abajo.
                        Center(
                          child: Semantics(
                            label: l.perfilAvatarSemantica,
                            image: true,
                            child: const AvatarUsuario(radius: 48),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.lg),
                        SelectorPreferencias(
                          usuarioId: widget.usuarioId,
                          mostrarAvisosApp: widget.mostrarAvisosApp,
                        ),
                        const SizedBox(height: AppSpacing.ms),
                        if (_esInvitado)
                          _tarjetaGuardarCuenta(l, t, id)
                        else
                          _tarjetaDatos(l, t, id),
                        if (widget.alCerrarSesion != null && !_esInvitado) ...[
                          const SizedBox(height: AppSpacing.ms),
                          _botonCerrarSesion(l, t, id),
                        ],
                        const SizedBox(height: AppSpacing.ms),
                        _tarjetaZonaPeligro(l, id),
                        const SizedBox(height: AppSpacing.md),
                        _enlacePrivacidad(l, t),
                      ],
                    ),
                  ),
                ),
        ],
      ),
    );
  }

  /// Lo que ve un invitado en lugar de los datos y la contraseña.
  Widget _tarjetaGuardarCuenta(
    NordayCoreLocalizations l,
    TokensContextuales t,
    IdentidadPaleta id,
  ) {
    return SuperficieIdentidad(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TituloConFirma(
            titulo: Text(
              l.guardaTitulo,
              style: estiloTituloFirma(
                context,
                Theme.of(context).textTheme.titleLarge?.copyWith(color: t.text),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            TextosApp.invitadoPerfilDe(context),
            style: Theme.of(
              context,
            ).textTheme.bodyMedium?.copyWith(color: t.textMuted),
          ),
          const SizedBox(height: AppSpacing.md),
          FilledButton(
            onPressed: _guardarCuenta,
            style: FilledButton.styleFrom(
              backgroundColor: t.primary,
              foregroundColor: t.tinta,
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
              shape: formaBotonIdentidad(id),
            ),
            child: Text(l.perfilInvitadoGuardar),
          ),
        ],
      ),
    );
  }

  /// Los datos de la cuenta: una fila por dato; tocarla abre una hoja con el
  /// campo y «Guardar». Mismo lenguaje que las preferencias.
  Widget _tarjetaDatos(
    NordayCoreLocalizations l,
    TokensContextuales t,
    IdentidadPaleta id,
  ) {
    return SuperficieIdentidad(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          FilaCuenta(
            icono: LucideIcons.userRound,
            etiqueta: l.perfilLabelNombre,
            valor: _nombreController.text,
            alTocar: () => _editar(
              controlador: _nombreController,
              etiqueta: l.perfilLabelNombre,
              icono: LucideIcons.userRound,
              capitalizacion: TextCapitalization.words,
              validador: (v) =>
                  (v == null || v.trim().isEmpty) ? l.perfilNombreVacio : null,
            ),
          ),
          FilaCuenta(
            icono: LucideIcons.mail,
            etiqueta: l.perfilLabelEmail,
            valor: _emailController.text,
            ayuda: _esGoogle ? l.perfilGestionadoGoogle : null,
            alTocar: _esGoogle
                ? null
                : () => _editar(
                    controlador: _emailController,
                    etiqueta: l.perfilLabelEmail,
                    icono: LucideIcons.mail,
                    pideContrasena: true,
                    validador: (v) {
                      if (v == null || v.trim().isEmpty) {
                        return l.perfilEmailVacio;
                      }
                      if (!v.contains('@') || !v.contains('.')) {
                        return l.perfilEmailInvalido;
                      }
                      return null;
                    },
                  ),
          ),
          if (!_esGoogle)
            FilaCuenta(
              icono: LucideIcons.lock,
              etiqueta: l.perfilCambiarPass,
              alTocar: _editarContrasena,
            ),
        ],
      ),
    );
  }

  /// Hoja con el relleno del teclado y los lados a `AppSpacing.md`.
  Future<void> _hoja(WidgetBuilder contenido) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(
          AppSpacing.md,
          0,
          AppSpacing.md,
          MediaQuery.viewInsetsOf(ctx).bottom + AppSpacing.md,
        ),
        child: SingleChildScrollView(child: contenido(ctx)),
      ),
    );
  }

  /// Hoja de nombre o email: un campo sobre una copia del controlador y
  /// «Guardar cambios». Si el guardado falla, la fila vuelve a su valor. Con
  /// [pideContrasena] (el correo) lleva también la contraseña actual.
  Future<void> _editar({
    required TextEditingController controlador,
    required String etiqueta,
    required IconData icono,
    required String? Function(String?) validador,
    TextCapitalization capitalizacion = TextCapitalization.none,
    bool pideContrasena = false,
  }) async {
    final copia = TextEditingController(text: controlador.text);
    final contrasena = TextEditingController();
    var verContrasena = false;
    final clave = GlobalKey<FormState>();
    var enMarcha = false;
    String? error;
    await _hoja(
      (ctx) => StatefulBuilder(
        builder: (ctx, setHoja) {
          final l = NordayCoreLocalizations.of(ctx)!;
          final t = tokens(ctx);
          return Form(
            key: clave,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                CampoIdentidad(
                  controlador: copia,
                  etiqueta: etiqueta,
                  capitalizacion: capitalizacion,
                  prefijo: Icon(icono, size: 18),
                  validador: validador,
                ),
                if (pideContrasena) ...[
                  const SizedBox(height: AppSpacing.ms),
                  CampoIdentidad(
                    controlador: contrasena,
                    etiqueta: l.perfilPassActual,
                    oculto: !verContrasena,
                    prefijo: const Icon(LucideIcons.lock, size: 18),
                    sufijo: _ojo(
                      l,
                      t,
                      visible: verContrasena,
                      alPulsar: () =>
                          setHoja(() => verContrasena = !verContrasena),
                    ),
                    validador: (v) => (v == null || v.isEmpty)
                        ? l.perfilPassActualVacia
                        : null,
                  ),
                ],
                if (error != null) ...[
                  const SizedBox(height: AppSpacing.md),
                  AvisoError(error!),
                ],
                const SizedBox(height: AppSpacing.lg),
                FilledButton(
                  onPressed: enMarcha
                      ? null
                      : () async {
                          if (!clave.currentState!.validate()) return;
                          final anterior = controlador.text;
                          controlador.text = copia.text;
                          setHoja(() {
                            enMarcha = true;
                            error = null;
                          });
                          final fallo = await _guardar(
                            contrasena: pideContrasena ? contrasena.text : null,
                          );
                          if (fallo != null) controlador.text = anterior;
                          if (!ctx.mounted) return _avisarSinHoja(fallo);
                          setHoja(() {
                            enMarcha = false;
                            error = fallo;
                          });
                          if (fallo == null) Navigator.pop(ctx);
                        },
                  child: enMarcha
                      ? SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: t.tinta,
                          ),
                        )
                      : Text(l.perfilGuardarCambios),
                ),
              ],
            ),
          );
        },
      ),
    );
    // La copia no se libera aquí: la hoja aún anima su salida y la usa.
    if (mounted) setState(() {});
  }

  /// El ojo de una contraseña, con su nombre para TalkBack.
  Widget _ojo(
    NordayCoreLocalizations l,
    TokensContextuales t, {
    required bool visible,
    required VoidCallback alPulsar,
  }) => IconButton(
    icon: Icon(
      visible ? LucideIcons.eyeOff : LucideIcons.eye,
      size: 18,
      color: t.textMuted,
    ),
    tooltip: visible ? l.ocultarContrasena : l.verContrasena,
    onPressed: alPulsar,
  );

  /// Hoja de la contraseña: los dos campos de siempre y su botón.
  Future<void> _editarContrasena() async {
    String? error;
    await _hoja(
      (ctx) => StatefulBuilder(
        builder: (ctx, setHoja) {
          final l = NordayCoreLocalizations.of(ctx)!;
          final t = tokens(ctx);
          return Form(
            key: _formContrasenaKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  l.perfilCambiarPass,
                  style: Theme.of(
                    ctx,
                  ).textTheme.titleLarge?.copyWith(color: t.text),
                ),
                const SizedBox(height: AppSpacing.md),
                CampoIdentidad(
                  controlador: _contrasenaActualController,
                  etiqueta: l.perfilPassActual,
                  oculto: !_verContrasenas,
                  prefijo: const Icon(LucideIcons.lock, size: 18),
                  validador: (v) =>
                      (v == null || v.isEmpty) ? l.perfilPassActualVacia : null,
                ),
                const SizedBox(height: AppSpacing.ms),
                CampoIdentidad(
                  controlador: _contrasenaNuevaController,
                  etiqueta: l.perfilPassNueva,
                  oculto: !_verContrasenas,
                  prefijo: const Icon(LucideIcons.keyRound, size: 18),
                  sufijo: _ojo(
                    l,
                    t,
                    visible: _verContrasenas,
                    alPulsar: () =>
                        setHoja(() => _verContrasenas = !_verContrasenas),
                  ),
                  validador: (v) {
                    if (v == null || v.isEmpty) {
                      return l.perfilPassNuevaVacia;
                    }
                    if (!contrasenaValida(v)) {
                      return l.perfilMinimo8;
                    }
                    return null;
                  },
                ),
                if (error != null) ...[
                  const SizedBox(height: AppSpacing.md),
                  AvisoError(error!),
                ],
                const SizedBox(height: AppSpacing.lg),
                FilledButton(
                  onPressed: _cambiandoContrasena
                      ? null
                      : () async {
                          if (!_formContrasenaKey.currentState!.validate()) {
                            return;
                          }
                          final futuro = _cambiarContrasena();
                          setHoja(() => error = null);
                          final fallo = await futuro;
                          if (!ctx.mounted) return _avisarSinHoja(fallo);
                          setHoja(() => error = fallo);
                          if (fallo == null) Navigator.pop(ctx);
                        },
                  child: _cambiandoContrasena
                      ? SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: t.tinta,
                          ),
                        )
                      : Text(l.perfilCambiarPass),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  /// «Cerrar sesión», con lo de la cuenta (F3, 16-dic-2026). Neutro, no en el
  /// tono de error: salir no borra nada. Pide confirmar antes de llamar a
  /// [PerfilScreen.alCerrarSesion].
  Widget _botonCerrarSesion(
    NordayCoreLocalizations l,
    TokensContextuales t,
    IdentidadPaleta id,
  ) {
    return OutlinedButton.icon(
      key: const Key('perfil_cerrar_sesion'),
      style: OutlinedButton.styleFrom(
        foregroundColor: t.text,
        side: BorderSide(
          color: t.textMuted.withValues(alpha: AppOpacidad.bordeSuave),
        ),
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
        shape: formaBotonIdentidad(id),
      ),
      onPressed: () async {
        if (await confirmarCerrarSesion(context) && mounted) {
          widget.alCerrarSesion?.call();
        }
      },
      icon: const Icon(LucideIcons.logOut, size: 18),
      label: Text(l.menuCerrarSesionAccion),
    );
  }

  /// La política de privacidad, discreta, al final (Play la pide dentro de la
  /// app, además de en la ficha). Sale también al invitado. Abre
  /// [urlPoliticaPrivacidad] en el navegador.
  Widget _enlacePrivacidad(NordayCoreLocalizations l, TokensContextuales t) {
    return Center(
      child: TextButton.icon(
        key: const Key('perfil_privacidad'),
        style: TextButton.styleFrom(foregroundColor: t.textMuted),
        onPressed: () async {
          final abierta = await abrirPoliticaPrivacidad();
          if (!abierta && mounted) {
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text(l.perfilPrivacidadNoAbre)));
          }
        },
        icon: const Icon(LucideIcons.externalLink, size: 16),
        label: Text(l.perfilPoliticaPrivacidad),
      ),
    );
  }

  /// Eliminar la cuenta. Va en el tono de error de la identidad equipada —
  /// antes era `Colors.red` fijo, que se peleaba con las identidades. Ver
  /// `tonoError`.
  Widget _tarjetaZonaPeligro(NordayCoreLocalizations l, IdentidadPaleta id) {
    final tono = tonoError(context);

    return SuperficieIdentidad(
      filo: BorderSide(color: tono.borde.withValues(alpha: AppOpacidad.velo)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TituloConFirma(
            titulo: Text(
              l.perfilZonaPeligro,
              style: estiloTituloFirma(
                context,
                Theme.of(
                  context,
                ).textTheme.titleLarge?.copyWith(color: tono.texto),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              foregroundColor: tono.texto,
              side: BorderSide(color: tono.borde),
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
              shape: formaBotonIdentidad(id),
            ),
            onPressed: _eliminando ? null : _confirmarEliminarCuenta,
            icon: _eliminando
                ? SizedBox(
                    height: 18,
                    width: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: tono.borde,
                    ),
                  )
                : const Icon(LucideIcons.trash2, size: 18),
            label: Text(
              _esInvitado ? l.perfilInvitadoBorrar : l.perfilEliminarCuenta,
            ),
          ),
        ],
      ),
    );
  }
}
