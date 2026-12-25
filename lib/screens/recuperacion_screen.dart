import 'package:flutter/material.dart';
import '../l10n/norday_core_localizations.dart';
import '../l10n/mensajes_error.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../theme/app_theme.dart';
import '../theme/identidad_paleta.dart';
import '../theme/identidades_paleta.dart';
import '../theme/tono_error.dart';
import '../services/api_service_core.dart';
import '../services/contrasena.dart';

class RecuperacionScreen extends StatefulWidget {
  const RecuperacionScreen({super.key});

  @override
  State<RecuperacionScreen> createState() => _RecuperacionScreenState();
}

class _RecuperacionScreenState extends State<RecuperacionScreen> {
  final _emailController = TextEditingController();
  final _codigoController = TextEditingController();
  final _contrasenaController = TextEditingController();

  bool _codigoEnviado = false;
  bool _loading = false;
  bool _obscurePassword = true;
  String? _error;

  Future<void> _enviarCodigo() async {
    final l = NordayCoreLocalizations.of(context)!;
    if (_emailController.text.trim().isEmpty) {
      setState(() => _error = l.recEscribeEmail);
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      await ApiServiceCore.solicitarCodigoRecuperacion(
        _emailController.text.trim(),
      );
      if (mounted) setState(() => _codigoEnviado = true);
    } catch (e) {
      if (mounted) {
        setState(
          () =>
              _error = MensajesError.de(context, e, generico: l.recErrorEnviar),
        );
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _restablecer() async {
    final l = NordayCoreLocalizations.of(context)!;
    if (_codigoController.text.trim().isEmpty ||
        _contrasenaController.text.isEmpty) {
      setState(() => _error = l.recRellenaCampos);
      return;
    }
    if (!contrasenaValida(_contrasenaController.text)) {
      setState(() => _error = l.perfilMinimo8);
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      await ApiServiceCore.restablecerContrasena(
        _emailController.text.trim(),
        _codigoController.text.trim(),
        _contrasenaController.text,
      );
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(l.recRestablecida)));
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        setState(
          () => _error = MensajesError.de(context, e, generico: l.recError),
        );
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  void dispose() {
    _emailController.dispose();
    _codigoController.dispose();
    _contrasenaController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = NordayCoreLocalizations.of(context)!;
    final t = tokens(context);
    return Scaffold(
      appBar: AppBar(title: Text(l.recTitulo)),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 8),
              Icon(LucideIcons.keyRound, size: 48, color: t.primary),
              const SizedBox(height: 16),
              Text(
                _codigoEnviado ? l.recCodigoEnviado : l.recIntro,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyLarge,
              ),
              const SizedBox(height: 24),

              // Email
              TextField(
                controller: _emailController,
                enabled: !_codigoEnviado,
                keyboardType: TextInputType.emailAddress,
                decoration: InputDecoration(
                  labelText: l.perfilLabelEmail,
                  border: const OutlineInputBorder(),
                ),
              ),

              if (_codigoEnviado) ...[
                const SizedBox(height: 12),

                // Código
                TextField(
                  controller: _codigoController,
                  keyboardType: TextInputType.number,
                  maxLength: 6,
                  decoration: InputDecoration(
                    labelText: l.recLabelCodigo,
                    border: const OutlineInputBorder(),
                    counterText: '',
                  ),
                ),
                const SizedBox(height: 12),

                // Nueva contraseña
                TextField(
                  controller: _contrasenaController,
                  obscureText: _obscurePassword,
                  decoration: InputDecoration(
                    labelText: l.perfilPassNueva,
                    helperText: l.perfilMinimo8,
                    border: const OutlineInputBorder(),
                    suffixIcon: IconButton(
                      icon: Icon(
                        _obscurePassword ? LucideIcons.eye : LucideIcons.eyeOff,
                      ),
                      tooltip: _obscurePassword
                          ? l.verContrasena
                          : l.ocultarContrasena,
                      onPressed: () =>
                          setState(() => _obscurePassword = !_obscurePassword),
                    ),
                  ),
                ),
              ],

              const SizedBox(height: 16),

              // Error
              if (_error != null)
                Container(
                  padding: const EdgeInsets.all(12),
                  margin: const EdgeInsets.only(bottom: 16),
                  decoration: BoxDecoration(
                    color: tonoError(context).fondo,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    _error!,
                    style: TextStyle(color: tonoError(context).texto),
                  ),
                ),

              // Botón principal
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _loading
                      ? null
                      : (_codigoEnviado ? _restablecer : _enviarCodigo),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: t.primary,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: _loading
                      ? CircularProgressIndicator(color: t.tinta)
                      : Text(
                          _codigoEnviado
                              ? l.recBotonRestablecer
                              : l.recBotonEnviar,
                          style: TextStyle(
                            color: t.tinta,
                            fontSize: tamanoLectura(identidad(context), 16),
                          ),
                        ),
                ),
              ),

              if (_codigoEnviado) ...[
                const SizedBox(height: 8),
                TextButton(
                  onPressed: _loading ? null : _enviarCodigo,
                  child: Text(l.recReenviar),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
