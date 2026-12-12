import 'dart:math' as math;

/// Lo que se ve por la ventana del cuarto de Nori (T-111b).
///
/// `tarde` es el de día. `lluvia` y `nieve` solo salen de día: de noche manda
/// `noche`. Si nieva y llueve a la vez, `nieve`.
enum EstadoExterior { amanecer, tarde, noche, lluvia, nieve }

// ── La regla (diseño de marketing, decidido por Quim el 2-dic) ──────────────
// Todas las horas de la regla, juntas. Se ajustan con Quim.

/// Con sol: el amanecer empieza tanto ANTES de la salida del sol…
const Duration antelacionAmanecer = Duration(minutes: 45);

/// …y dura hasta tanto DESPUÉS de la salida.
const Duration duracionAmanecerTrasSalida = Duration(hours: 1);

/// Con sol: la noche empieza tanto DESPUÉS de la puesta del sol.
const Duration retrasoNocheTrasPuesta = Duration(minutes: 45);

/// Sin sol (sin ubicación o latitud polar), en hora local, en minutos desde la
/// medianoche: el amanecer va de 7:00 a 9:00…
const int minutoFijoAmanecer = 7 * 60;
const int minutoFijoTarde = 9 * 60;

/// …y la noche, de 20:30 hasta el amanecer.
const int minutoFijoNoche = 20 * 60 + 30;

/// La refracción del estándar de salida y puesta (90° 50′).
const double _zenitOficial = 90.833;

/// Salida y puesta del sol del día [dia] (se mira su año, mes y día) en
/// ([latitud], [longitud]) en grados (longitud positiva al este), en UTC.
///
/// Algoritmo de la NOAA (Solar Calculator) con la refracción estándar de
/// 0,833°. Función pura, sin red. Devuelve `null` si ese día el sol no sale o
/// no se pone (latitudes polares) o si las coordenadas no valen.
///
/// Las horas pueden caer en el día UTC anterior o siguiente a [dia] según la
/// longitud.
({DateTime salida, DateTime puesta})? solDelDia(
  DateTime dia,
  double latitud,
  double longitud,
) {
  if (!latitud.isFinite ||
      !longitud.isFinite ||
      latitud.abs() > 90 ||
      longitud.abs() > 180) {
    return null;
  }
  final medianoche = DateTime.utc(dia.year, dia.month, dia.day);
  final jd0 = medianoche.millisecondsSinceEpoch / 86400000.0 + 2440587.5;

  // Primera pasada con el sol de las 12:00 UTC; después se afina con el del
  // propio instante de la salida y de la puesta.
  final inicial = _minutosSol(jd0 + 0.5, latitud, longitud);
  if (inicial == null) return null;
  final salida =
      _minutosSol(jd0 + inicial.salida / 1440, latitud, longitud)?.salida ??
      inicial.salida;
  final puesta =
      _minutosSol(jd0 + inicial.puesta / 1440, latitud, longitud)?.puesta ??
      inicial.puesta;
  DateTime hora(double minutos) =>
      medianoche.add(Duration(microseconds: (minutos * 60e6).round()));
  return (salida: hora(salida), puesta: hora(puesta));
}

/// Salida y puesta en minutos UTC desde la medianoche del día que contiene
/// [jd], con la posición del sol en [jd]. `null` si no hay (polar).
({double salida, double puesta})? _minutosSol(
  double jd,
  double latitud,
  double longitud,
) {
  double rad(double g) => g * math.pi / 180;
  double deg(double r) => r * 180 / math.pi;

  final t = (jd - 2451545.0) / 36525.0;
  final l0 =
      (280.46646 + t * (36000.76983 + t * 0.0003032)) % 360; // longitud media
  final m = 357.52911 + t * (35999.05029 - 0.0001537 * t); // anomalía media
  final e = 0.016708634 - t * (0.000042037 + 0.0000001267 * t);
  final c =
      math.sin(rad(m)) * (1.914602 - t * (0.004817 + 0.000014 * t)) +
      math.sin(rad(2 * m)) * (0.019993 - 0.000101 * t) +
      math.sin(rad(3 * m)) * 0.000289;
  final omega = 125.04 - 1934.136 * t;
  final lambda = l0 + c - 0.00569 - 0.00478 * math.sin(rad(omega));
  final eps0 =
      23 +
      (26 + (21.448 - t * (46.815 + t * (0.00059 - t * 0.001813))) / 60) / 60;
  final eps = eps0 + 0.00256 * math.cos(rad(omega));
  final decl = math.asin(math.sin(rad(eps)) * math.sin(rad(lambda)));
  final y = math.pow(math.tan(rad(eps) / 2), 2).toDouble();
  final ecuacionTiempo =
      4 *
      deg(
        y * math.sin(2 * rad(l0)) -
            2 * e * math.sin(rad(m)) +
            4 * e * y * math.sin(rad(m)) * math.cos(2 * rad(l0)) -
            0.5 * y * y * math.sin(4 * rad(l0)) -
            1.25 * e * e * math.sin(2 * rad(m)),
      );

  final lat = rad(latitud);
  final cosHa =
      math.cos(rad(_zenitOficial)) / (math.cos(lat) * math.cos(decl)) -
      math.tan(lat) * math.tan(decl);
  if (!cosHa.isFinite || cosHa < -1 || cosHa > 1) return null;
  final ha = deg(math.acos(cosHa));
  return (
    salida: 720 - 4 * (longitud + ha) - ecuacionTiempo,
    puesta: 720 - 4 * (longitud - ha) - ecuacionTiempo,
  );
}

/// Lo que se ve por la ventana en [ahora].
///
/// Con [latitud] y [longitud] (y salida y puesta ese día) manda el sol; sin
/// ellas, o en latitudes polares, las horas fijas en la hora local del móvil.
/// Si no es de noche: con [nevando], `nieve`; si no, con [lloviendo], `lluvia`.
/// Función pura que nunca lanza:
/// lo que falle, horas fijas.
EstadoExterior estadoExterior(
  DateTime ahora, {
  double? latitud,
  double? longitud,
  bool lloviendo = false,
  bool nevando = false,
}) {
  EstadoExterior base;
  try {
    base = _estadoBase(ahora, latitud, longitud);
  } catch (_) {
    base = _estadoHorasFijas(ahora);
  }
  if (base == EstadoExterior.noche) return base;
  if (nevando) return EstadoExterior.nieve;
  if (lloviendo) return EstadoExterior.lluvia;
  return base;
}

EstadoExterior _estadoBase(DateTime ahora, double? latitud, double? longitud) {
  if (latitud != null && longitud != null) {
    final utc = ahora.toUtc();
    // El día solar del lugar: la hora UTC corrida por la longitud (15° = 1 h).
    final diaSolar = utc.add(Duration(minutes: (longitud * 4).round()));
    final sol = solDelDia(diaSolar, latitud, longitud);
    if (sol != null) {
      if (utc.isBefore(sol.salida.subtract(antelacionAmanecer))) {
        return EstadoExterior.noche;
      }
      if (utc.isBefore(sol.salida.add(duracionAmanecerTrasSalida))) {
        return EstadoExterior.amanecer;
      }
      if (utc.isBefore(sol.puesta.add(retrasoNocheTrasPuesta))) {
        return EstadoExterior.tarde;
      }
      return EstadoExterior.noche;
    }
  }
  return _estadoHorasFijas(ahora);
}

EstadoExterior _estadoHorasFijas(DateTime ahora) {
  final local = ahora.toLocal();
  final minuto = local.hour * 60 + local.minute;
  if (minuto < minutoFijoAmanecer) return EstadoExterior.noche;
  if (minuto < minutoFijoTarde) return EstadoExterior.amanecer;
  if (minuto < minutoFijoNoche) return EstadoExterior.tarde;
  return EstadoExterior.noche;
}
