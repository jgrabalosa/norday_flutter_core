import 'package:flutter/widgets.dart';
import '../models/logros_progreso.dart';
import 'norday_core_localizations.dart';

/// Traducción de los catálogos que manda el backend.
///
/// El backend envía `codigo` (RACHA_7, TEMA_OCEANO...) y el nombre en español
/// como caída. Aquí se traduce por código.
///
/// CAÍDA OBLIGATORIA: si el código no está traducido —o viene a null, que es
/// el caso de las categorías que crea el usuario— se muestra el nombre que
/// manda el backend tal cual. Nunca se enseña un código crudo ni una cadena
/// vacía.
///
/// Motor: aquí viven los códigos genéricos del ecosistema (productos de la
/// tienda, niveles, categorías de logro y los logros que no saben de dominio).
/// Excepción (T-088): también los textos de los logros de Habits y de Focus,
/// para que cada app nombre los de la otra. Lo que una app registre con
/// [registrarLogrosDeDominio] solo cubre los códigos que el core no conoce.
/// Lo mismo con los productos propios, con [registrarProductosDeDominio].
class CatalogosCore {
  const CatalogosCore._();

  static Map<String, String> Function(BuildContext)? _logrosDeDominio;
  static Map<String, String> Function(BuildContext)? _logrosDescDeDominio;
  static Map<String, String> Function(BuildContext)? _productosDeDominio;
  static Map<String, String> Function(BuildContext)? _productosDescDeDominio;
  static Map<String, String> Function(BuildContext)? _productosUsoDeDominio;

  /// La llama la app una vez al arrancar. Los mapas se piden con el
  /// [BuildContext] a mano porque las traducciones dependen del idioma
  /// activo, que cambia sin reiniciar la app.
  static void registrarLogrosDeDominio({
    required Map<String, String> Function(BuildContext) nombres,
    required Map<String, String> Function(BuildContext) descripciones,
  }) {
    _logrosDeDominio = nombres;
    _logrosDescDeDominio = descripciones;
  }

  /// Igual que [registrarLogrosDeDominio], para los productos propios de una
  /// app. Se llama una vez al arrancar.
  ///
  /// [usos] dice cómo se usa un consumible que no se gasta desde Colección
  /// sino desde una pantalla de la app. Colección enseña ese texto en vez
  /// del botón «Usar».
  static void registrarProductosDeDominio({
    required Map<String, String> Function(BuildContext) nombres,
    required Map<String, String> Function(BuildContext) descripciones,
    required Map<String, String> Function(BuildContext) usos,
  }) {
    _productosDeDominio = nombres;
    _productosDescDeDominio = descripciones;
    _productosUsoDeDominio = usos;
  }

  /// Cómo se usa un producto de la app, o `null` si se usa como siempre.
  static String? productoUso(BuildContext context, String? codigo) {
    if (codigo == null) return null;
    return _productosUsoDeDominio?.call(context)[codigo];
  }

  static String producto(
    BuildContext context,
    String? codigo,
    String nombreBackend,
  ) => traducir(
    _productos(context),
    codigo,
    traducir(
      _productosDeDominio?.call(context) ?? const {},
      codigo,
      nombreBackend,
    ),
  );

  static String productoDescripcion(
    BuildContext context,
    String? codigo,
    String descripcionBackend,
  ) => traducir(
    _productosDescripcion(context),
    codigo,
    traducir(
      _productosDescDeDominio?.call(context) ?? const {},
      codigo,
      descripcionBackend,
    ),
  );

  /// Nombre de una colección de temporada (`INVIERNO_2026`...). Misma caída
  /// que [producto]: código desconocido o `null`, el nombre del backend.
  static String coleccion(
    BuildContext context,
    String? codigo,
    String nombreBackend,
  ) => traducir(_colecciones(context), codigo, nombreBackend);

  static Map<String, String> _colecciones(BuildContext context) {
    final l = NordayCoreLocalizations.of(context)!;
    return {
      'INVIERNO_2026': l.coleccionInvierno,
      'NAVIDAD_2026': l.coleccionNavidad,
      'CASA': l.coleccionBasica,
      'BROTE': l.coleccionBrote,
    };
  }

  /// Busca primero en los logros que trae el core (los del motor y los de
  /// Habits y Focus, T-088) y luego en los que haya registrado la app. Lo del
  /// core manda: `registrarLogrosDeDominio` solo cubre los códigos que el core
  /// no conoce. Si el código no está en ninguno de los dos, cae al nombre del
  /// backend.
  static String logro(
    BuildContext context,
    String? codigo,
    String nombreBackend,
  ) => traducir(
    _logros(context),
    codigo,
    traducir(
      _logrosDeDominio?.call(context) ?? const {},
      codigo,
      nombreBackend,
    ),
  );

  static String logroDescripcion(
    BuildContext context,
    String? codigo,
    String descripcionBackend,
  ) => traducir(
    _logrosDescripcion(context),
    codigo,
    traducir(
      _logrosDescDeDominio?.call(context) ?? const {},
      codigo,
      descripcionBackend,
    ),
  );

  /// Categoría y nivel del logro no viajan por código: el backend manda el
  /// literal en español ('Constancia', 'Facil'). Se traducen por ese valor,
  /// que aquí hace de clave.
  ///
  /// La clave se busca sin distinguir mayúsculas ni tildes. Un valor que no se
  /// conoce y tiene pinta de código (`HABITOS`) da `''`: nunca se enseña crudo.
  static String logroCategoria(BuildContext context, String categoriaBackend) =>
      _traducirLogro(_logrosCategoria(context), categoriaBackend);

  /// Como [logroCategoria]; el nivel acepta además la medalla (`BRONCE` →
  /// «Bronce»).
  static String logroNivel(BuildContext context, String nivelBackend) {
    final mapa = _logrosNivel(context);
    final clave = _normalizar(nivelBackend);
    for (final e in mapa.entries) {
      if (_normalizar(e.key) == clave) return e.value;
    }
    if (Medalla.deCodigo(nivelBackend.toUpperCase()) != null) {
      final l = NordayCoreLocalizations.of(context)!;
      final nombre = switch (Medalla.deCodigo(nivelBackend.toUpperCase())!) {
        Medalla.bronce => l.medallaBronce,
        Medalla.plata => l.medallaPlata,
        Medalla.oro => l.medallaOro,
        Medalla.diamante => l.medallaDiamante,
      };
      return nombre.isEmpty
          ? nombre
          : nombre[0].toUpperCase() + nombre.substring(1);
    }
    return _sinCodigoCrudo(nivelBackend);
  }

  static String _traducirLogro(Map<String, String> mapa, String backend) {
    final clave = _normalizar(backend);
    for (final e in mapa.entries) {
      if (_normalizar(e.key) == clave) return e.value;
    }
    return _sinCodigoCrudo(backend);
  }

  static final _pintaDeCodigo = RegExp(r'^[A-Z0-9_]+$');

  static String _sinCodigoCrudo(String valor) =>
      _pintaDeCodigo.hasMatch(valor) ? '' : valor;

  static String _normalizar(String s) {
    const de = 'áàäâéèëêíìïîóòöôúùüû';
    const a = 'aaaaeeeeiiiioooouuuu';
    final b = StringBuffer();
    for (final c in s.toLowerCase().split('')) {
      final i = de.indexOf(c);
      b.write(i >= 0 ? a[i] : c);
    }
    return b.toString();
  }

  /// Origen de un logro tal como lo manda el backend (`origenApp`): `habitos`,
  /// `enfoque` o `null` si es compartido. Un logro sin el campo cuenta como
  /// compartido (T-088).
  static String? origenDeLogro(Map<dynamic, dynamic> logro) {
    final origen = logro['origenApp'];
    return origen is String ? origen : null;
  }

  /// Etiqueta pequeña del origen de un logro: «Habits», «Focus» o, si es
  /// compartido (`null`), «Las dos». Un valor que el core no conoce no tiene
  /// etiqueta (`null`), así que no se muestra nada.
  static String? etiquetaOrigenLogro(BuildContext context, String? origenApp) {
    final l = NordayCoreLocalizations.of(context)!;
    return switch (origenApp) {
      null => l.logroOrigenAmbas,
      'habitos' => l.logroOrigenHabits,
      'enfoque' => l.logroOrigenFocus,
      _ => null,
    };
  }

  /// Las apps cuyos logros cuentan en los compartidos, en este orden. Al salir
  /// Conocimiento con logros, se añade `'conocimiento'`.
  static const appsConLogros = ['habitos', 'enfoque'];

  /// Apps a las que pertenece un logro: la suya si `origenApp` es conocido,
  /// todas las de [appsConLogros] si es `null` (compartido), ninguna si es
  /// desconocido.
  static List<String> origenesDeLogro(Map<dynamic, dynamic> logro) {
    final origen = origenDeLogro(logro);
    if (origen == null) return appsConLogros;
    return appsConLogros.contains(origen) || origen == 'conocimiento'
        ? [origen]
        : [];
  }

  /// Nombre de una app para su etiqueta; `null` si no se conoce.
  static String? etiquetaApp(BuildContext context, String app) {
    final l = NordayCoreLocalizations.of(context)!;
    return switch (app) {
      'habitos' => l.logroOrigenHabits,
      'enfoque' => l.logroOrigenFocus,
      'conocimiento' => l.logroOrigenConocimiento,
      _ => null,
    };
  }

  /// La caída de siempre, expuesta para que los catálogos de dominio de cada
  /// app la reutilicen en vez de repetirla.
  static String traducir(
    Map<String, String> mapa,
    String? codigo,
    String nombreBackend,
  ) {
    if (codigo == null) return nombreBackend;
    return mapa[codigo] ?? nombreBackend;
  }

  /// Los logros que no saben de dominio: se ganan por existir, entrar con
  /// Google, valorar la app, conseguir una identidad o ver crecer a la
  /// mascota, no por nada que la app en concreto haga.
  static Map<String, String> _logros(BuildContext context) {
    final l = NordayCoreLocalizations.of(context)!;
    return {
      'BIENVENIDO': l.logroBienvenido,
      'PRIMEROS_PASOS': l.logroPrimerosPasos,
      'LOGIN_GOOGLE': l.logroLoginGoogle,
      'INTERACCION_RESENA': l.logroInteraccionResena,
      'IDENTIDAD_PROFUNDIDAD': l.logroIdentidadProfundidad,
      'IDENTIDAD_NEOTOKYO_PLUS': l.logroIdentidadNeotokyoPlus,
      'IDENTIDAD_DULCE': l.logroIdentidadDulce,
      'RECETARIO_3': l.logroRecetario3,
      'RECETARIO_COMPLETO': l.logroRecetarioCompleto,
      'MASCOTA_CRIA': l.logroMascotaCria,
      'MASCOTA_ADULTO': l.logroMascotaAdulto,
      'PRIMER_HABITO': l.logroHabitosPrimerHabito,
      'PRIMERA_CATEGORIA': l.logroHabitosPrimeraCategoria,
      'RACHA_3': l.logroHabitosRacha3,
      'RACHA_7': l.logroHabitosRacha7,
      'RACHA_RECUPERADA': l.logroHabitosRachaRecuperada,
      'RACHA_10': l.logroHabitosRacha10,
      'RACHA_15': l.logroHabitosRacha15,
      'RACHA_20': l.logroHabitosRacha20,
      'RACHA_25': l.logroHabitosRacha25,
      'RACHA_30': l.logroHabitosRacha30,
      'RACHA_35': l.logroHabitosRacha35,
      'RACHA_40': l.logroHabitosRacha40,
      'RACHA_45': l.logroHabitosRacha45,
      'RACHA_50': l.logroHabitosRacha50,
      'RACHA_55': l.logroHabitosRacha55,
      'RACHA_60': l.logroHabitosRacha60,
      'RACHA_65': l.logroHabitosRacha65,
      'RACHA_70': l.logroHabitosRacha70,
      'RACHA_75': l.logroHabitosRacha75,
      'RACHA_80': l.logroHabitosRacha80,
      'RACHA_85': l.logroHabitosRacha85,
      'RACHA_90': l.logroHabitosRacha90,
      'RACHA_100': l.logroHabitosRacha100,
      'RACHA_150': l.logroHabitosRacha150,
      'RACHA_200': l.logroHabitosRacha200,
      'RACHA_250': l.logroHabitosRacha250,
      'RACHA_300': l.logroHabitosRacha300,
      'RACHA_365': l.logroHabitosRacha365,
      'HABITOS_ACTIVOS_3': l.logroHabitosHabitosActivos3,
      'HABITOS_ACTIVOS_5': l.logroHabitosHabitosActivos5,
      'REGISTROS_100': l.logroHabitosRegistros100,
      'REGISTROS_500': l.logroHabitosRegistros500,
      'REGISTROS_1000': l.logroHabitosRegistros1000,
      'CATEGORIAS_3': l.logroHabitosCategorias3,
      'CATEGORIAS_5': l.logroHabitosCategorias5,
      'PRIMERA_NOTA': l.logroHabitosPrimeraNota,
      'RITMO_BUENO': l.logroHabitosRitmoBueno,
      'RITMO_FUERTE': l.logroHabitosRitmoFuerte,
      'RITMO_IMPARABLE': l.logroHabitosRitmoImparable,
      'RITMO_GENERAL_FUERTE': l.logroHabitosRitmoGeneralFuerte,
      'RITMO_TODOS': l.logroHabitosRitmoTodos,
      'RITMO_VUELTA': l.logroHabitosRitmoVuelta,
      'ENFOQUE_PRIMERA_SESION': l.logroEnfoquePrimeraSesion,
      'ENFOQUE_DIA': l.logroEnfoqueDia,
      'ENFOQUE_CON_DESTINO': l.logroEnfoqueConDestino,
      'ENFOQUE_DIAS_3': l.logroEnfoqueDias3,
      'ENFOQUE_DIAS_7': l.logroEnfoqueDias7,
      'ENFOQUE_DIAS_30': l.logroEnfoqueDias30,
      'ENFOQUE_DIAS_100': l.logroEnfoqueDias100,
      'ENFOQUE_RACHA_3': l.logroEnfoqueRacha3,
      'ENFOQUE_RACHA_7': l.logroEnfoqueRacha7,
      'ENFOQUE_RACHA_30': l.logroEnfoqueRacha30,
      'ENFOQUE_HORAS_5': l.logroEnfoqueHoras5,
      'ENFOQUE_HORAS_25': l.logroEnfoqueHoras25,
      'ENFOQUE_HORAS_100': l.logroEnfoqueHoras100,
      'ENFOQUE_HORAS_500': l.logroEnfoqueHoras500,
      'ENFOQUE_SESION_60': l.logroEnfoqueSesion60,
      'ENFOQUE_SESION_120': l.logroEnfoqueSesion120,
      'ENFOQUE_CUATRO': l.logroEnfoqueCuatro,
      'ENFOQUE_SIN_RENDIRSE': l.logroEnfoqueSinRendirse,
      'ENFOQUE_TOPE': l.logroEnfoqueTope,
      'ENFOQUE_MANANA': l.logroEnfoqueManana,
      'ENFOQUE_NOCHE': l.logroEnfoqueNoche,
    };
  }

  static Map<String, String> _logrosDescripcion(BuildContext context) {
    final l = NordayCoreLocalizations.of(context)!;
    return {
      'BIENVENIDO': l.logroDescBienvenido,
      'PRIMEROS_PASOS': l.logroDescPrimerosPasos,
      'LOGIN_GOOGLE': l.logroDescLoginGoogle,
      'INTERACCION_RESENA': l.logroDescInteraccionResena,
      'IDENTIDAD_PROFUNDIDAD': l.logroDescIdentidadProfundidad,
      'IDENTIDAD_NEOTOKYO_PLUS': l.logroDescIdentidadNeotokyoPlus,
      'IDENTIDAD_DULCE': l.logroDescIdentidadDulce,
      'RECETARIO_3': l.logroDescRecetario3,
      'RECETARIO_COMPLETO': l.logroDescRecetarioCompleto,
      'MASCOTA_CRIA': l.logroDescMascotaCria,
      'MASCOTA_ADULTO': l.logroDescMascotaAdulto,
      'PRIMER_HABITO': l.logroDescHabitosPrimerHabito,
      'PRIMERA_CATEGORIA': l.logroDescHabitosPrimeraCategoria,
      'RACHA_3': l.logroDescHabitosRacha3,
      'RACHA_7': l.logroDescHabitosRacha7,
      'RACHA_RECUPERADA': l.logroDescHabitosRachaRecuperada,
      'RACHA_10': l.logroDescHabitosRacha10,
      'RACHA_15': l.logroDescHabitosRacha15,
      'RACHA_20': l.logroDescHabitosRacha20,
      'RACHA_25': l.logroDescHabitosRacha25,
      'RACHA_30': l.logroDescHabitosRacha30,
      'RACHA_35': l.logroDescHabitosRacha35,
      'RACHA_40': l.logroDescHabitosRacha40,
      'RACHA_45': l.logroDescHabitosRacha45,
      'RACHA_50': l.logroDescHabitosRacha50,
      'RACHA_55': l.logroDescHabitosRacha55,
      'RACHA_60': l.logroDescHabitosRacha60,
      'RACHA_65': l.logroDescHabitosRacha65,
      'RACHA_70': l.logroDescHabitosRacha70,
      'RACHA_75': l.logroDescHabitosRacha75,
      'RACHA_80': l.logroDescHabitosRacha80,
      'RACHA_85': l.logroDescHabitosRacha85,
      'RACHA_90': l.logroDescHabitosRacha90,
      'RACHA_100': l.logroDescHabitosRacha100,
      'RACHA_150': l.logroDescHabitosRacha150,
      'RACHA_200': l.logroDescHabitosRacha200,
      'RACHA_250': l.logroDescHabitosRacha250,
      'RACHA_300': l.logroDescHabitosRacha300,
      'RACHA_365': l.logroDescHabitosRacha365,
      'HABITOS_ACTIVOS_3': l.logroDescHabitosHabitosActivos3,
      'HABITOS_ACTIVOS_5': l.logroDescHabitosHabitosActivos5,
      'REGISTROS_100': l.logroDescHabitosRegistros100,
      'REGISTROS_500': l.logroDescHabitosRegistros500,
      'REGISTROS_1000': l.logroDescHabitosRegistros1000,
      'CATEGORIAS_3': l.logroDescHabitosCategorias3,
      'CATEGORIAS_5': l.logroDescHabitosCategorias5,
      'PRIMERA_NOTA': l.logroDescHabitosPrimeraNota,
      'RITMO_BUENO': l.logroDescHabitosRitmoBueno,
      'RITMO_FUERTE': l.logroDescHabitosRitmoFuerte,
      'RITMO_IMPARABLE': l.logroDescHabitosRitmoImparable,
      'RITMO_GENERAL_FUERTE': l.logroDescHabitosRitmoGeneralFuerte,
      'RITMO_TODOS': l.logroDescHabitosRitmoTodos,
      'RITMO_VUELTA': l.logroDescHabitosRitmoVuelta,
      'ENFOQUE_PRIMERA_SESION': l.logroDescEnfoquePrimeraSesion,
      'ENFOQUE_DIA': l.logroDescEnfoqueDia,
      'ENFOQUE_CON_DESTINO': l.logroDescEnfoqueConDestino,
      'ENFOQUE_DIAS_3': l.logroDescEnfoqueDias3,
      'ENFOQUE_DIAS_7': l.logroDescEnfoqueDias7,
      'ENFOQUE_DIAS_30': l.logroDescEnfoqueDias30,
      'ENFOQUE_DIAS_100': l.logroDescEnfoqueDias100,
      'ENFOQUE_RACHA_3': l.logroDescEnfoqueRacha3,
      'ENFOQUE_RACHA_7': l.logroDescEnfoqueRacha7,
      'ENFOQUE_RACHA_30': l.logroDescEnfoqueRacha30,
      'ENFOQUE_HORAS_5': l.logroDescEnfoqueHoras5,
      'ENFOQUE_HORAS_25': l.logroDescEnfoqueHoras25,
      'ENFOQUE_HORAS_100': l.logroDescEnfoqueHoras100,
      'ENFOQUE_HORAS_500': l.logroDescEnfoqueHoras500,
      'ENFOQUE_SESION_60': l.logroDescEnfoqueSesion60,
      'ENFOQUE_SESION_120': l.logroDescEnfoqueSesion120,
      'ENFOQUE_CUATRO': l.logroDescEnfoqueCuatro,
      'ENFOQUE_SIN_RENDIRSE': l.logroDescEnfoqueSinRendirse,
      'ENFOQUE_TOPE': l.logroDescEnfoqueTope,
      'ENFOQUE_MANANA': l.logroDescEnfoqueManana,
      'ENFOQUE_NOCHE': l.logroDescEnfoqueNoche,
    };
  }

  static Map<String, String> _productos(BuildContext context) {
    final l = NordayCoreLocalizations.of(context)!;
    return {
      'ESCUDO_RACHA': l.prodEscudoRacha,
      'AVATAR_ZORRO': l.prodAvatarZorro,
      'AVATAR_GATO': l.prodAvatarGato,
      'AVATAR_BUHO': l.prodAvatarBuho,
      'AVATAR_PANDA': l.prodAvatarPanda,
      'AVATAR_TORTUGA': l.prodAvatarTortuga,
      'AVATAR_PERRO': l.prodAvatarPerro,
      'AVATAR_CONEJO': l.prodAvatarConejo,
      'AVATAR_KOALA': l.prodAvatarKoala,
      'AVATAR_PINGUINO': l.prodAvatarPinguino,
      'AVATAR_LEON': l.prodAvatarLeon,
      'COMIDA_BASICA': l.prodComidaBasica,
      'COMIDA_AGUA_FRESCA': l.prodComidaAguaFresca,
      'COMIDA_CHOCOLATE': l.prodComidaChocolate,
      'COMIDA_TURRON': l.prodComidaTurron,
      'COMIDA_AGUA_GAS': l.prodComidaAguaGas,
      'COMIDA_MIEL': l.prodComidaMiel,
      'PRENDA_GORRO_LANA': l.prodPrendaGorroLana,
      'PRENDA_BUFANDA': l.prodPrendaBufanda,
      'PRENDA_GORRO_NOEL': l.prodPrendaGorroNoel,
      'PRENDA_TRAJE_NOEL': l.prodPrendaTrajeNoel,
      'FONDO_ATARDECER': l.prodFondoAtardecer,
      'FONDO_LLUVIA': l.prodFondoLluvia,
      'OBJETO_ALFOMBRA_REDONDA': l.prodObjetoAlfombraRedonda,
      'OBJETO_COJIN_GRANDE': l.prodObjetoCojinGrande,
      'OBJETO_ESTERA_HOJAS': l.prodObjetoEsteraHojas,
      'OBJETO_MONSTERA': l.prodObjetoMonstera,
      'OBJETO_BONSAI': l.prodObjetoBonsai,
      'OBJETO_GIRASOL': l.prodObjetoGirasol,
      'OBJETO_LAMPARA_PIE': l.prodObjetoLamparaPie,
      'OBJETO_PILA_LIBROS': l.prodObjetoPilaLibros,
      'OBJETO_FAROLILLO': l.prodObjetoFarolillo,
      'OBJETO_BANDERINES': l.prodObjetoBanderines,
      'OBJETO_LUCES_INVIERNO': l.prodObjetoLucesInvierno,
    };
  }

  static Map<String, String> _productosDescripcion(BuildContext context) {
    final l = NordayCoreLocalizations.of(context)!;
    return {
      'ESCUDO_RACHA': l.prodDescEscudoRacha,
      'TEMA_PROFUNDIDAD': l.prodDescTemaProfundidad,
      'TEMA_NEOTOKYO_PLUS': l.prodDescTemaNeotokyoPlus,
      'TEMA_DULCE': l.prodDescTemaDulce,
      'AVATAR_ZORRO': l.prodDescAvatarZorro,
      'AVATAR_GATO': l.prodDescAvatarGato,
      'AVATAR_BUHO': l.prodDescAvatarBuho,
      'AVATAR_PANDA': l.prodDescAvatarPanda,
      'AVATAR_TORTUGA': l.prodDescAvatarTortuga,
      'AVATAR_PERRO': l.prodDescAvatarPerro,
      'AVATAR_CONEJO': l.prodDescAvatarConejo,
      'AVATAR_KOALA': l.prodDescAvatarKoala,
      'AVATAR_PINGUINO': l.prodDescAvatarPinguino,
      'AVATAR_LEON': l.prodDescAvatarLeon,
      'COMIDA_BASICA': l.prodDescComidaBasica,
      'COMIDA_AGUA_FRESCA': l.prodDescComidaAguaFresca,
      'COMIDA_CHOCOLATE': l.prodDescComidaChocolate,
      'COMIDA_TURRON': l.prodDescComidaTurron,
      'COMIDA_AGUA_GAS': l.prodDescComidaAguaGas,
      'COMIDA_MIEL': l.prodDescComidaMiel,
      'PRENDA_GORRO_LANA': l.prodDescPrendaGorroLana,
      'PRENDA_BUFANDA': l.prodDescPrendaBufanda,
      'PRENDA_GORRO_NOEL': l.prodDescPrendaGorroNoel,
      'PRENDA_TRAJE_NOEL': l.prodDescPrendaTrajeNoel,
      'FONDO_ATARDECER': l.prodDescFondoAtardecer,
      'FONDO_LLUVIA': l.prodDescFondoLluvia,
      'OBJETO_ALFOMBRA_REDONDA': l.prodDescObjetoAlfombraRedonda,
      'OBJETO_COJIN_GRANDE': l.prodDescObjetoCojinGrande,
      'OBJETO_ESTERA_HOJAS': l.prodDescObjetoEsteraHojas,
      'OBJETO_MONSTERA': l.prodDescObjetoMonstera,
      'OBJETO_BONSAI': l.prodDescObjetoBonsai,
      'OBJETO_GIRASOL': l.prodDescObjetoGirasol,
      'OBJETO_LAMPARA_PIE': l.prodDescObjetoLamparaPie,
      'OBJETO_PILA_LIBROS': l.prodDescObjetoPilaLibros,
      'OBJETO_FAROLILLO': l.prodDescObjetoFarolillo,
      'OBJETO_BANDERINES': l.prodDescObjetoBanderines,
      'OBJETO_LUCES_INVIERNO': l.prodDescObjetoLucesInvierno,
    };
  }

  static Map<String, String> _logrosCategoria(BuildContext context) {
    final l = NordayCoreLocalizations.of(context)!;
    return {
      'Inicio': l.logroCatInicio,
      'Constancia': l.logroCatConstancia,
      'Volumen': l.logroCatVolumen,
      'Variedad': l.logroCatVariedad,
      'Exploración': l.logroCatExploracion,
      'Identidad': l.logroCatIdentidad,
      'Mascota': l.logroCatMascota,
      'Ritmo': l.logroCatRitmo,
    };
  }

  // Sin tilde en las claves: así es como llegan de los initializers.
  static Map<String, String> _logrosNivel(BuildContext context) {
    final l = NordayCoreLocalizations.of(context)!;
    return {
      'Facil': l.nivelFacil,
      'Medio': l.nivelMedio,
      'Dificil': l.nivelDificil,
    };
  }
}
