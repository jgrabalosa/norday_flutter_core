import 'package:flutter/material.dart';

import '../l10n/norday_core_localizations.dart';
import '../services/analytics_service.dart';
import '../services/widget_nori.dart';
import '../theme/app_theme.dart';
import '../theme/avatares.dart';
import '../theme/progreso_dia.dart';

/// Cómo se cerró la hoja que ofrece el widget de Nori.
enum ResultadoHojaWidget {
  /// Pulsó «Añadir a Nori» y el sistema recibió la petición.
  anadir,

  /// Pulsó «Ahora no».
  ahoraNo,

  /// Cerró sin decidir: deslizar, tocar fuera, atrás o «Entendido».
  cerrada,
}

/// La hoja inferior que ofrece el widget de Nori para la pantalla de inicio.
///
/// Dónde y cuándo se ofrece lo decide la app; [origen] (`menu`, `cierre_dia`,
/// `semana`...) solo viaja a los eventos de analítica. Motor: no conoce
/// hábitos, solo la cuenta del día de [progresoDiaNotifier].
class HojaWidgetNori {
  HojaWidgetNori._();

  static Future<ResultadoHojaWidget> mostrar(
    BuildContext context, {
    required String origen,
    bool conAhoraNo = false,
  }) async {
    final puede = await WidgetNori.puedeAnclar();
    if (!context.mounted) return ResultadoHojaWidget.cerrada;
    final t = tokens(context);
    AnalyticsCore.widgetOfrecido(origen);
    final r = await showModalBottomSheet<ResultadoHojaWidget>(
      context: context,
      isScrollControlled: true,
      backgroundColor: t.surface,
      builder: (_) => _ContenidoHoja(
        origen: origen,
        conAhoraNo: conAhoraNo,
        puedeAnclar: puede,
      ),
    );
    return r ?? ResultadoHojaWidget.cerrada;
  }
}

class _ContenidoHoja extends StatefulWidget {
  final String origen;
  final bool conAhoraNo;
  final bool puedeAnclar;

  const _ContenidoHoja({
    required this.origen,
    required this.conAhoraNo,
    required this.puedeAnclar,
  });

  @override
  State<_ContenidoHoja> createState() => _ContenidoHojaState();
}

class _ContenidoHojaState extends State<_ContenidoHoja> {
  late bool _mostrarPasos = !widget.puedeAnclar;
  bool _ocupado = false;

  Future<void> _anadir() async {
    if (_ocupado) return;
    setState(() => _ocupado = true);
    AnalyticsCore.widgetAnadirPulsado(widget.origen);
    final ok = await WidgetNori.anclar();
    if (!mounted) return;
    if (ok) {
      Navigator.pop(context, ResultadoHojaWidget.anadir);
    } else {
      setState(() {
        _ocupado = false;
        _mostrarPasos = true;
      });
    }
  }

  void _ahoraNo() {
    AnalyticsCore.widgetAhoraNo(widget.origen);
    Navigator.pop(context, ResultadoHojaWidget.ahoraNo);
  }

  @override
  Widget build(BuildContext context) {
    final t = tokens(context);
    final l = NordayCoreLocalizations.of(context)!;
    final texto = Theme.of(context).textTheme;

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Center(child: _VistaPrevia()),
            const SizedBox(height: 24),
            Text(
              l.hojaWidgetTitulo,
              textAlign: TextAlign.center,
              style: texto.headlineSmall?.copyWith(color: t.text),
            ),
            const SizedBox(height: 8),
            Text(
              l.hojaWidgetTexto,
              textAlign: TextAlign.center,
              style: TextStyle(color: t.textMuted),
            ),
            const SizedBox(height: 24),
            if (_mostrarPasos) ...[
              _Paso(numero: 1, texto: l.hojaWidgetPaso1),
              const SizedBox(height: 12),
              _Paso(numero: 2, texto: l.hojaWidgetPaso2),
              const SizedBox(height: 12),
              _Paso(numero: 3, texto: l.hojaWidgetPaso3),
              const SizedBox(height: 24),
              FilledButton(
                onPressed: () =>
                    Navigator.pop(context, ResultadoHojaWidget.cerrada),
                child: Text(l.hojaWidgetEntendido),
              ),
            ] else
              FilledButton(
                onPressed: _ocupado ? null : _anadir,
                child: Text(l.hojaWidgetAnadir),
              ),
            if (widget.conAhoraNo) ...[
              const SizedBox(height: 8),
              TextButton(
                onPressed: _ahoraNo,
                style: TextButton.styleFrom(foregroundColor: t.textMuted),
                child: Text(l.hojaWidgetAhoraNo),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Un dibujo orientativo del widget: no tiene que ser idéntico al nativo.
class _VistaPrevia extends StatelessWidget {
  const _VistaPrevia();

  @override
  Widget build(BuildContext context) {
    final t = tokens(context);
    final l = NordayCoreLocalizations.of(context)!;
    return ExcludeSemantics(
      child: Container(
        width: 120,
        height: 120,
        decoration: BoxDecoration(
          color: t.bg,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: t.textMuted.withValues(alpha: 0.3)),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const AvatarUsuario(radius: 32),
            const SizedBox(height: 8),
            ValueListenableBuilder<ProgresoDia>(
              valueListenable: progresoDiaNotifier,
              builder: (context, p, _) => Text(
                l.widgetNoriProgresoCorto('${p.hechos}', '${p.total}'),
                style: TextStyle(
                  color: t.text,
                  fontWeight: FontWeight.w700,
                  fontSize: 16,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Paso extends StatelessWidget {
  final int numero;
  final String texto;

  const _Paso({required this.numero, required this.texto});

  @override
  Widget build(BuildContext context) {
    final t = tokens(context);
    return Row(
      children: [
        CircleAvatar(
          radius: 14,
          backgroundColor: t.primary,
          child: Text(
            '$numero',
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(texto, style: TextStyle(color: t.text)),
        ),
      ],
    );
  }
}
