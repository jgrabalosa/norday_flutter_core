/// Medallas de las series de logros, progreso por serie y agrupación de los
/// logros conseguidos por fecha. Dart puro, sin Flutter.
library;

enum Medalla {
  bronce,
  plata,
  oro,
  diamante;

  /// `"BRONCE"` → [bronce]… Null o desconocido → null.
  static Medalla? deCodigo(String? codigo) => switch (codigo) {
    'BRONCE' => Medalla.bronce,
    'PLATA' => Medalla.plata,
    'ORO' => Medalla.oro,
    'DIAMANTE' => Medalla.diamante,
    _ => null,
  };
}

/// El primer escalón sin conseguir de una serie.
class EscalonSiguiente {
  final String codigo;
  final int escalon;
  final Medalla? medalla;

  /// Null en series que no se cuentan por unidades (p. ej. `RITMO`).
  final int? faltan;

  const EscalonSiguiente({
    required this.codigo,
    required this.escalon,
    this.medalla,
    this.faltan,
  });

  factory EscalonSiguiente.fromJson(Map<String, dynamic> json) =>
      EscalonSiguiente(
        codigo: json['codigo'] as String,
        escalon: json['escalon'] as int,
        medalla: Medalla.deCodigo(json['medalla'] as String?),
        faltan: json['faltan'] as int?,
      );
}

/// Una entrada de `GET /gamificacion/logros/progreso/{id}`.
class ProgresoSerie {
  final String serie;

  /// Cómo se llama, si lo dice el servidor: para las series que no son fijas.
  /// Las que el core conoce llevan su propio texto traducido.
  final String? nombre;
  final String app;
  final int valor;

  /// La del escalón más alto conseguido; null si ninguno.
  final Medalla? medalla;

  /// Null si la serie está completa.
  final EscalonSiguiente? siguiente;

  const ProgresoSerie({
    required this.serie,
    this.nombre,
    required this.app,
    required this.valor,
    this.medalla,
    this.siguiente,
  });

  factory ProgresoSerie.fromJson(Map<String, dynamic> json) {
    final sig = json['siguiente'];
    final nombre = json['nombre'];
    return ProgresoSerie(
      serie: json['serie'] as String,
      nombre: nombre is String && nombre.trim().isNotEmpty ? nombre : null,
      app: json['app'] as String,
      valor: json['valor'] as int,
      medalla: Medalla.deCodigo(json['medalla'] as String?),
      siguiente: sig is Map<String, dynamic>
          ? EscalonSiguiente.fromJson(sig)
          : null,
    );
  }

  bool get completa => siguiente == null;
}

/// La fecha en que se consiguió un logro del usuario; null si falta o no se
/// entiende.
DateTime? fechaConseguido(dynamic logroUsuario) {
  if (logroUsuario is! Map) return null;
  final texto = logroUsuario['fechaConseguido'];
  if (texto is! String) return null;
  return DateTime.tryParse(texto);
}

/// Días naturales de [desde] a [hasta] (0 = el mismo día, 1 = ayer…), por su
/// fecha local. Se cuenta en UTC a propósito: entre dos medianoches locales
/// puede haber 23 o 25 horas por el cambio de hora, y `inDays` con 23 horas
/// daría 0 en vez de 1.
int diasNaturales(DateTime desde, DateTime hasta) {
  final d = desde.toLocal();
  final h = hasta.toLocal();
  return DateTime.utc(
    h.year,
    h.month,
    h.day,
  ).difference(DateTime.utc(d.year, d.month, d.day)).inDays;
}

class GruposConseguidos {
  final List<dynamic> semana;
  final List<dynamic> mes;
  final List<dynamic> antes;

  const GruposConseguidos({
    required this.semana,
    required this.mes,
    required this.antes,
  });
}

/// Reparte los logros conseguidos en esta semana (desde el lunes 00:00, hora
/// local), este mes (sin los de esta semana) y antes (el resto y los que no
/// tienen fecha). Cada grupo, del más reciente al más antiguo; sin fecha, al
/// final.
GruposConseguidos agruparConseguidos(
  List<dynamic> conseguidos,
  DateTime ahora,
) {
  final hoy = DateTime(ahora.year, ahora.month, ahora.day);
  final lunes = DateTime(hoy.year, hoy.month, hoy.day - (hoy.weekday - 1));

  final semana = <(DateTime, dynamic)>[];
  final mes = <(DateTime, dynamic)>[];
  final antes = <(DateTime?, dynamic)>[];

  for (final c in conseguidos) {
    final f = fechaConseguido(c)?.toLocal();
    if (f == null) {
      antes.add((null, c));
    } else if (!f.isBefore(lunes)) {
      semana.add((f, c));
    } else if (f.year == ahora.year && f.month == ahora.month) {
      mes.add((f, c));
    } else {
      antes.add((f, c));
    }
  }

  // `List.sort` no es estable: el índice original desempata.
  List<dynamic> ordenar(List<(DateTime?, dynamic)> grupo) {
    final indexado = [for (var i = 0; i < grupo.length; i++) (i, grupo[i])];
    indexado.sort((a, b) {
      final fa = a.$2.$1;
      final fb = b.$2.$1;
      if (fa == null && fb == null) return a.$1.compareTo(b.$1);
      if (fa == null) return 1;
      if (fb == null) return -1;
      final c = fb.compareTo(fa);
      return c != 0 ? c : a.$1.compareTo(b.$1);
    });
    return [for (final e in indexado) e.$2.$2];
  }

  return GruposConseguidos(
    semana: ordenar(semana),
    mes: ordenar(mes),
    antes: ordenar(antes),
  );
}
