import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:norday_flutter_core/norday_flutter_core.dart';

/// Ejemplo de T-111a/b: el cuarto de Nori con piezas provisionales y el
/// exterior por la hora, a pantalla completa. No es una app de Norday ni se publica: los textos van literales.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Edge-to-edge: el techo queda por detrás de la barra de estado.
  await SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      systemNavigationBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
    ),
  );
  final casillas = await CasillasCuarto.cargar();
  runApp(EjemploCuarto(casillas: casillas));
}

class EjemploCuarto extends StatelessWidget {
  final CasillasCuarto casillas;
  const EjemploCuarto({super.key, required this.casillas});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      localizationsDelegates: NordayCoreLocalizations.localizationsDelegates,
      supportedLocales: NordayCoreLocalizations.supportedLocales,
      home: PantallaCuarto(casillas: casillas),
    );
  }
}

class PantallaCuarto extends StatefulWidget {
  final CasillasCuarto casillas;
  const PantallaCuarto({super.key, required this.casillas});

  @override
  State<PantallaCuarto> createState() => _PantallaCuartoState();
}

class _PantallaCuartoState extends State<PantallaCuarto> {
  static const _maqueta = AssetImage('assets/cuarto_nori_v13_tarde.jpg');
  bool _panel = false;
  bool _maquetaPuesta = false;
  bool _bordes = false;

  /// Sin ubicación (la fase 2 la pondrá): horas fijas en la hora del móvil.
  final RelojExterior _reloj = RelojExterior(ahora: DateTime.now);

  /// `null` = Automático (el del reloj); si no, el que se fuerza.
  EstadoExterior? _forzado;

  @override
  void dispose() {
    _reloj.dispose();
    super.dispose();
  }

  static const _nombres = {
    EstadoExterior.amanecer: 'Amanecer',
    EstadoExterior.tarde: 'Tarde',
    EstadoExterior.noche: 'Noche',
    EstadoExterior.lluvia: 'Lluvia',
    EstadoExterior.nieve: 'Nieve',
  };

  @override
  Widget build(BuildContext context) {
    final arriba = MediaQuery.paddingOf(context).top;
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          ValueListenableBuilder<EstadoExterior>(
            valueListenable: _reloj,
            builder: (context, automatico, _) => CuartoNori(
              exterior: _forzado ?? automatico,
              luzPorHora: true,
              provisionales: true,
              casillas: widget.casillas,
              nori: LayoutBuilder(
                // Nori cría sonriente, como la pinta la pantalla de Nori.
                builder: (context, caja) => Align(
                  alignment: Alignment.bottomCenter,
                  child: MascotaAnimadaViva(
                    fase: 'CRIA',
                    estado: 'feliz',
                    tamano: caja.maxWidth < caja.maxHeight
                        ? caja.maxWidth
                        : caja.maxHeight,
                    vestida: true,
                  ),
                ),
              ),
              botones: const _Botones(),
              hoja: const _HojaRelleno(),
              depuracion: DepuracionCuarto(
                superposicion: _maquetaPuesta ? _maqueta : null,
                opacidad: 0.5,
                bordes: _bordes,
              ),
            ),
          ),
          Positioned(
            top: arriba + 4,
            right: 4,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                IconButton.filledTonal(
                  tooltip: 'Depuración',
                  iconSize: 18,
                  visualDensity: VisualDensity.compact,
                  onPressed: () => setState(() => _panel = !_panel),
                  icon: const Icon(Icons.bug_report_outlined),
                ),
                if (_panel)
                  Card(
                    child: SizedBox(
                      width: 220,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          SwitchListTile(
                            dense: true,
                            title: const Text('Maqueta 50 %'),
                            value: _maquetaPuesta,
                            onChanged: (v) =>
                                setState(() => _maquetaPuesta = v),
                          ),
                          SwitchListTile(
                            dense: true,
                            title: const Text('Bordes'),
                            value: _bordes,
                            onChanged: (v) => setState(() => _bordes = v),
                          ),
                          ListTile(
                            dense: true,
                            title: const Text('Exterior'),
                            trailing: DropdownButton<EstadoExterior?>(
                              value: _forzado,
                              underline: const SizedBox.shrink(),
                              items: [
                                const DropdownMenuItem(
                                  value: null,
                                  child: Text('Automático'),
                                ),
                                for (final e in EstadoExterior.values)
                                  DropdownMenuItem(
                                    value: e,
                                    child: Text(_nombres[e]!),
                                  ),
                              ],
                              onChanged: (v) => setState(() => _forzado = v),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Cinco círculos color crema, sin acción.
class _Botones extends StatelessWidget {
  const _Botones();

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, caja) {
        final d = caja.maxHeight;
        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            for (var i = 0; i < 5; i++)
              Container(
                width: d,
                height: d,
                decoration: const BoxDecoration(
                  color: Color(0xFFFFF3DC),
                  shape: BoxShape.circle,
                ),
              ),
          ],
        );
      },
    );
  }
}

/// La hoja de relleno de la maqueta: borde redondeado arriba, asa y tres
/// bloques grises.
class _HojaRelleno extends StatelessWidget {
  const _HojaRelleno();

  @override
  Widget build(BuildContext context) {
    final k = MediaQuery.sizeOf(context).width / 1080;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(56 * k)),
      ),
      child: SingleChildScrollView(
        physics: const NeverScrollableScrollPhysics(),
        child: Padding(
          padding: EdgeInsets.all(32 * k),
          child: Column(
            children: [
              Container(
                width: 120 * k,
                height: 12 * k,
                decoration: BoxDecoration(
                  color: const Color(0xFFD0D0D0),
                  borderRadius: BorderRadius.circular(6 * k),
                ),
              ),
              for (var i = 0; i < 3; i++)
                Container(
                  margin: EdgeInsets.only(top: 32 * k),
                  height: 140 * k,
                  decoration: BoxDecoration(
                    color: const Color(0xFFE6E6E6),
                    borderRadius: BorderRadius.circular(24 * k),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
