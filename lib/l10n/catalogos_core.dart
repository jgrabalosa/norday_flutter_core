import 'package:flutter/widgets.dart';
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
/// Motor: aquí solo viven los códigos genéricos del ecosistema (productos de
/// la tienda, niveles, categorías de logro y los logros que no saben de
/// dominio). Los logros propios de cada app se enchufan con
/// [registrarLogrosDeDominio]: el paquete no puede conocerlos, pero es él
/// quien pinta la pantalla de logros y las celebraciones. Lo mismo con los
/// productos propios, con [registrarProductosDeDominio].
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
    };
  }

  /// Busca primero en los logros del motor y luego en los que haya registrado
  /// la app. Si el código no está en ninguno de los dos, cae al nombre del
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
  static String logroCategoria(BuildContext context, String categoriaBackend) =>
      traducir(_logrosCategoria(context), categoriaBackend, categoriaBackend);

  static String logroNivel(BuildContext context, String nivelBackend) =>
      traducir(_logrosNivel(context), nivelBackend, nivelBackend);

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
      'MASCOTA_CRIA': l.logroMascotaCria,
      'MASCOTA_ADULTO': l.logroMascotaAdulto,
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
      'MASCOTA_CRIA': l.logroDescMascotaCria,
      'MASCOTA_ADULTO': l.logroDescMascotaAdulto,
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
