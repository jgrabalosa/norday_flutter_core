import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'norday_core_localizations_en.dart';
import 'norday_core_localizations_es.dart';
import 'norday_core_localizations_pt.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of NordayCoreLocalizations
/// returned by `NordayCoreLocalizations.of(context)`.
///
/// Applications need to include `NordayCoreLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/norday_core_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: NordayCoreLocalizations.localizationsDelegates,
///   supportedLocales: NordayCoreLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the NordayCoreLocalizations.supportedLocales
/// property.
abstract class NordayCoreLocalizations {
  NordayCoreLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static NordayCoreLocalizations? of(BuildContext context) {
    return Localizations.of<NordayCoreLocalizations>(
      context,
      NordayCoreLocalizations,
    );
  }

  static const LocalizationsDelegate<NordayCoreLocalizations> delegate =
      _NordayCoreLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('es'),
    Locale('pt'),
  ];

  /// No description provided for @hojaNada.
  ///
  /// In es, this message translates to:
  /// **'Nada'**
  String get hojaNada;

  /// Última tarjeta de Vestir y Decorar en la pantalla de Nori: abre la Tienda (T-155)
  ///
  /// In es, this message translates to:
  /// **'Más en la tienda'**
  String get hojaMasEnTienda;

  /// Última tarjeta de la hoja Comer: abre la Tienda en «Comida y pausas» (T-155)
  ///
  /// In es, this message translates to:
  /// **'Comprar comida'**
  String get hojaComprarComida;

  /// Enlace de la cabecera de la hoja Comer: abre la Tienda en «Comida y pausas» (T-177). El «›» lo pone el widget
  ///
  /// In es, this message translates to:
  /// **'Comprar'**
  String get hojaComprar;

  /// Enlace de la cabecera de Vestir y Decorar: abre la Tienda (T-177). El «›» lo pone el widget
  ///
  /// In es, this message translates to:
  /// **'Tienda'**
  String get hojaTienda;

  /// Frase de la hoja Comer cuando no te queda comida (T-155)
  ///
  /// In es, this message translates to:
  /// **'No te queda comida. Hay más en la tienda.'**
  String get hojaSinComida;

  /// Pestaña única de la hoja Comer de la pantalla de Nori
  ///
  /// In es, this message translates to:
  /// **'Comida'**
  String get hojaComida;

  /// Tarjeta de la hoja Comer que compra más comida (sale a la venta hoy)
  ///
  /// In es, this message translates to:
  /// **'Comprar más'**
  String get hojaComprarMas;

  /// No description provided for @hojaEnUso.
  ///
  /// In es, this message translates to:
  /// **'En uso'**
  String get hojaEnUso;

  /// No description provided for @hojaLoTienes.
  ///
  /// In es, this message translates to:
  /// **'Lo tienes'**
  String get hojaLoTienes;

  /// No description provided for @hojaNuevo.
  ///
  /// In es, this message translates to:
  /// **'Nuevo'**
  String get hojaNuevo;

  /// No description provided for @hojaDejar.
  ///
  /// In es, this message translates to:
  /// **'Dejar'**
  String get hojaDejar;

  /// No description provided for @hojaComprarPoner.
  ///
  /// In es, this message translates to:
  /// **'Comprar y poner'**
  String get hojaComprarPoner;

  /// No description provided for @hojaPrecio.
  ///
  /// In es, this message translates to:
  /// **'{n, plural, =1{1 moneda} other{{n} monedas}}'**
  String hojaPrecio(int n);

  /// No description provided for @hojaTienes.
  ///
  /// In es, this message translates to:
  /// **'Tienes {n}'**
  String hojaTienes(int n);

  /// No description provided for @hojaPruebaPrecio.
  ///
  /// In es, this message translates to:
  /// **'{nombre} · {precio, plural, =1{1 moneda} other{{precio} monedas}}'**
  String hojaPruebaPrecio(String nombre, int precio);

  /// No description provided for @hojaPruebaQuedarian.
  ///
  /// In es, this message translates to:
  /// **'{n, plural, =1{Te quedaría 1 moneda} other{Te quedarían {n} monedas}}'**
  String hojaPruebaQuedarian(int n);

  /// No description provided for @casillaAlfombra.
  ///
  /// In es, this message translates to:
  /// **'Alfombra'**
  String get casillaAlfombra;

  /// No description provided for @casillaPlanta.
  ///
  /// In es, this message translates to:
  /// **'Planta'**
  String get casillaPlanta;

  /// No description provided for @casillaLamparaLeer.
  ///
  /// In es, this message translates to:
  /// **'Lámpara de leer'**
  String get casillaLamparaLeer;

  /// No description provided for @casillaCama.
  ///
  /// In es, this message translates to:
  /// **'Cama'**
  String get casillaCama;

  /// No description provided for @casillaMesilla.
  ///
  /// In es, this message translates to:
  /// **'Mesilla'**
  String get casillaMesilla;

  /// No description provided for @casillaDespertador.
  ///
  /// In es, this message translates to:
  /// **'Despertador'**
  String get casillaDespertador;

  /// No description provided for @casillaLibreria.
  ///
  /// In es, this message translates to:
  /// **'Librería'**
  String get casillaLibreria;

  /// No description provided for @casillaSillon.
  ///
  /// In es, this message translates to:
  /// **'Sillón'**
  String get casillaSillon;

  /// No description provided for @casillaLamparaTecho.
  ///
  /// In es, this message translates to:
  /// **'Lámpara de techo'**
  String get casillaLamparaTecho;

  /// Nombre de la casilla de la ventana del cuarto de Nori
  ///
  /// In es, this message translates to:
  /// **'Ventana'**
  String get casillaVentana;

  /// No description provided for @casillaCortina.
  ///
  /// In es, this message translates to:
  /// **'Cortina'**
  String get casillaCortina;

  /// No description provided for @casillaPared.
  ///
  /// In es, this message translates to:
  /// **'Pared'**
  String get casillaPared;

  /// No description provided for @casillaSuelo.
  ///
  /// In es, this message translates to:
  /// **'Suelo'**
  String get casillaSuelo;

  /// No description provided for @casillaTecho.
  ///
  /// In es, this message translates to:
  /// **'Techo'**
  String get casillaTecho;

  /// No description provided for @casaProbando.
  ///
  /// In es, this message translates to:
  /// **'Probando'**
  String get casaProbando;

  /// Nombre del producto FONDO_ATARDECER (fondo de la casa)
  ///
  /// In es, this message translates to:
  /// **'Atardecer'**
  String get prodFondoAtardecer;

  /// Nombre del producto FONDO_LLUVIA (fondo de la casa)
  ///
  /// In es, this message translates to:
  /// **'Lluvia'**
  String get prodFondoLluvia;

  /// Descripción del producto FONDO_ATARDECER
  ///
  /// In es, this message translates to:
  /// **'El cielo se tiñe de naranja detrás de la casa.'**
  String get prodDescFondoAtardecer;

  /// Descripción del producto FONDO_LLUVIA
  ///
  /// In es, this message translates to:
  /// **'Llueve fuera; dentro, Nori está a gusto.'**
  String get prodDescFondoLluvia;

  /// Nombre del objeto OBJETO_ALFOMBRA_REDONDA (la casa)
  ///
  /// In es, this message translates to:
  /// **'Alfombra redonda'**
  String get prodObjetoAlfombraRedonda;

  /// Descripción del objeto OBJETO_ALFOMBRA_REDONDA
  ///
  /// In es, this message translates to:
  /// **'Redonda y mullida: el primer regalo de la casa.'**
  String get prodDescObjetoAlfombraRedonda;

  /// Nombre del objeto OBJETO_COJIN_GRANDE (la casa)
  ///
  /// In es, this message translates to:
  /// **'Cojín grande'**
  String get prodObjetoCojinGrande;

  /// Descripción del objeto OBJETO_COJIN_GRANDE
  ///
  /// In es, this message translates to:
  /// **'Para hundirse en él toda la tarde.'**
  String get prodDescObjetoCojinGrande;

  /// Nombre del objeto OBJETO_ESTERA_HOJAS (la casa)
  ///
  /// In es, this message translates to:
  /// **'Estera de hojas'**
  String get prodObjetoEsteraHojas;

  /// Descripción del objeto OBJETO_ESTERA_HOJAS
  ///
  /// In es, this message translates to:
  /// **'Tejida con hojas; huele a campo.'**
  String get prodDescObjetoEsteraHojas;

  /// Nombre del objeto OBJETO_MONSTERA (la casa)
  ///
  /// In es, this message translates to:
  /// **'Monstera en maceta'**
  String get prodObjetoMonstera;

  /// Descripción del objeto OBJETO_MONSTERA
  ///
  /// In es, this message translates to:
  /// **'Hojas grandes con agujeros. Nori la riega.'**
  String get prodDescObjetoMonstera;

  /// Nombre del objeto OBJETO_BONSAI (la casa)
  ///
  /// In es, this message translates to:
  /// **'Bonsái'**
  String get prodObjetoBonsai;

  /// Descripción del objeto OBJETO_BONSAI
  ///
  /// In es, this message translates to:
  /// **'Un árbol pequeño que pide paciencia.'**
  String get prodDescObjetoBonsai;

  /// Nombre del objeto OBJETO_GIRASOL (la casa)
  ///
  /// In es, this message translates to:
  /// **'Girasol en maceta'**
  String get prodObjetoGirasol;

  /// Descripción del objeto OBJETO_GIRASOL
  ///
  /// In es, this message translates to:
  /// **'Siempre mira hacia la luz, como Nori.'**
  String get prodDescObjetoGirasol;

  /// Nombre del objeto OBJETO_LAMPARA_PIE (la casa)
  ///
  /// In es, this message translates to:
  /// **'Lámpara de pie'**
  String get prodObjetoLamparaPie;

  /// Descripción del objeto OBJETO_LAMPARA_PIE
  ///
  /// In es, this message translates to:
  /// **'Luz cálida para leer junto a Nori.'**
  String get prodDescObjetoLamparaPie;

  /// Nombre del objeto OBJETO_PILA_LIBROS (la casa)
  ///
  /// In es, this message translates to:
  /// **'Pila de libros'**
  String get prodObjetoPilaLibros;

  /// Descripción del objeto OBJETO_PILA_LIBROS
  ///
  /// In es, this message translates to:
  /// **'Los que Nori ha leído y los que leerá.'**
  String get prodDescObjetoPilaLibros;

  /// Nombre del objeto OBJETO_FAROLILLO (la casa)
  ///
  /// In es, this message translates to:
  /// **'Farolillo'**
  String get prodObjetoFarolillo;

  /// Descripción del objeto OBJETO_FAROLILLO
  ///
  /// In es, this message translates to:
  /// **'Una lucecita de papel para las noches.'**
  String get prodDescObjetoFarolillo;

  /// Nombre del objeto OBJETO_BANDERINES (la casa)
  ///
  /// In es, this message translates to:
  /// **'Banderines'**
  String get prodObjetoBanderines;

  /// Descripción del objeto OBJETO_BANDERINES
  ///
  /// In es, this message translates to:
  /// **'De colores, para que cada día parezca fiesta.'**
  String get prodDescObjetoBanderines;

  /// Nombre del objeto OBJETO_LUCES_INVIERNO (la casa)
  ///
  /// In es, this message translates to:
  /// **'Luces de invierno'**
  String get prodObjetoLucesInvierno;

  /// Descripción del objeto OBJETO_LUCES_INVIERNO
  ///
  /// In es, this message translates to:
  /// **'Una guirnalda de luces para los días cortos.'**
  String get prodDescObjetoLucesInvierno;

  /// Botón de la pantalla de Nori: dar de comer
  ///
  /// In es, this message translates to:
  /// **'Comer'**
  String get casaComer;

  /// Botón de la pantalla de Nori: compartir a Nori
  ///
  /// In es, this message translates to:
  /// **'Compartir'**
  String get casaCompartir;

  /// Botón de la pantalla de Nori: vestir a Nori
  ///
  /// In es, this message translates to:
  /// **'Vestir'**
  String get casaVestir;

  /// El despertador sin mesilla: aviso de Decorar y de la Tienda (T-176)
  ///
  /// In es, this message translates to:
  /// **'Necesita una mesilla'**
  String get casaNecesitaMesilla;

  /// Enlace junto a «Necesita una mesilla» en Decorar: cambia a la pestaña Mesilla; el › lo pone el widget (T-176)
  ///
  /// In es, this message translates to:
  /// **'Ir a Mesilla'**
  String get casaIrAMesilla;

  /// Botón de la pantalla de Nori: decorar la casa
  ///
  /// In es, this message translates to:
  /// **'Decorar'**
  String get casaDecorar;

  /// Botón de la tarjeta del momento: ir a los hábitos
  ///
  /// In es, this message translates to:
  /// **'Ver mis hábitos'**
  String get momentoVerHabitos;

  /// Botón de la tarjeta del momento: recogerla hasta que cambie el progreso
  ///
  /// In es, this message translates to:
  /// **'Luego'**
  String get momentoLuego;

  /// Tarjeta del momento: el día no tiene hábitos
  ///
  /// In es, this message translates to:
  /// **'Hoy no tienes hábitos. Nori descansa contigo.'**
  String get momentoSinHabitos;

  /// Profundidad: ningún hábito hecho hoy
  ///
  /// In es, this message translates to:
  /// **'Nori mira el cielo: tu constelación de hoy aún está a oscuras.'**
  String get momentoCieloSinEmpezar;

  /// Profundidad: a medias, n hábitos por hacer
  ///
  /// In es, this message translates to:
  /// **'{n, plural, =1{Nori ha contado las estrellas de tu constelación: ¡falta una!} other{Nori ha contado las estrellas de tu constelación: ¡faltan {n}!}}'**
  String momentoCieloMedias(int n);

  /// Profundidad: día completo
  ///
  /// In es, this message translates to:
  /// **'¡Constelación completa! Nori no para de mirarla.'**
  String get momentoCieloCompleta;

  /// Neotokyo+: ningún hábito hecho hoy
  ///
  /// In es, this message translates to:
  /// **'Nori espera en la ventana: la ciudad aún está apagada.'**
  String get momentoCiudadSinEmpezar;

  /// Neotokyo+: a medias, n hábitos por hacer
  ///
  /// In es, this message translates to:
  /// **'{n, plural, =1{Nori ha visto encenderse otra ventana. ¡Falta una!} other{Nori ha visto encenderse otra ventana. ¡Faltan {n}!}}'**
  String momentoCiudadMedias(int n);

  /// Neotokyo+: día completo
  ///
  /// In es, this message translates to:
  /// **'¡Toda la ciudad encendida! Nori está que no cabe en sí.'**
  String get momentoCiudadCompleta;

  /// Dulce: ningún hábito hecho hoy
  ///
  /// In es, this message translates to:
  /// **'Nori ha dejado el jarrón listo para el ramo de hoy.'**
  String get momentoRamoSinEmpezar;

  /// Dulce: a medias, n hábitos por hacer
  ///
  /// In es, this message translates to:
  /// **'{n, plural, =1{Nori ha puesto otra flor en el ramo. ¡Falta una!} other{Nori ha puesto otra flor en el ramo. ¡Faltan {n}!}}'**
  String momentoRamoMedias(int n);

  /// Dulce: día completo
  ///
  /// In es, this message translates to:
  /// **'¡Ramo completo! Nori lo ha puesto en la ventana.'**
  String get momentoRamoCompleta;

  /// Caída neutra del nombre de la app. Cada app pone el suyo con TextosApp.nombre
  ///
  /// In es, this message translates to:
  /// **'Norday'**
  String get appTitulo;

  /// No description provided for @idioma.
  ///
  /// In es, this message translates to:
  /// **'Idioma'**
  String get idioma;

  /// No description provided for @zonaHoraria.
  ///
  /// In es, this message translates to:
  /// **'Zona horaria'**
  String get zonaHoraria;

  /// No description provided for @preferencias.
  ///
  /// In es, this message translates to:
  /// **'Preferencias'**
  String get preferencias;

  /// No description provided for @idiomaEs.
  ///
  /// In es, this message translates to:
  /// **'Español'**
  String get idiomaEs;

  /// No description provided for @idiomaEn.
  ///
  /// In es, this message translates to:
  /// **'Inglés'**
  String get idiomaEn;

  /// No description provided for @idiomaPt.
  ///
  /// In es, this message translates to:
  /// **'Portugués'**
  String get idiomaPt;

  /// No description provided for @guardar.
  ///
  /// In es, this message translates to:
  /// **'Guardar'**
  String get guardar;

  /// No description provided for @cancelar.
  ///
  /// In es, this message translates to:
  /// **'Cancelar'**
  String get cancelar;

  /// Título del diálogo que pide confirmar antes de cerrar sesión desde el Menú
  ///
  /// In es, this message translates to:
  /// **'¿Cerrar sesión?'**
  String get menuCerrarSesionTitulo;

  /// La entrada de salida del Menú y el botón que confirma el cierre de sesión
  ///
  /// In es, this message translates to:
  /// **'Cerrar sesión'**
  String get menuCerrarSesionAccion;

  /// No description provided for @zonaDetectada.
  ///
  /// In es, this message translates to:
  /// **'Detectada de tu dispositivo'**
  String get zonaDetectada;

  /// No description provided for @logroBienvenido.
  ///
  /// In es, this message translates to:
  /// **'Bienvenido/a'**
  String get logroBienvenido;

  /// No description provided for @logroLoginGoogle.
  ///
  /// In es, this message translates to:
  /// **'Conectado con Google'**
  String get logroLoginGoogle;

  /// No description provided for @logroPrimerosPasos.
  ///
  /// In es, this message translates to:
  /// **'Primeros pasos'**
  String get logroPrimerosPasos;

  /// No description provided for @logroInteraccionResena.
  ///
  /// In es, this message translates to:
  /// **'Tu opinión cuenta'**
  String get logroInteraccionResena;

  /// No description provided for @logroIdentidadProfundidad.
  ///
  /// In es, this message translates to:
  /// **'Bajo las estrellas'**
  String get logroIdentidadProfundidad;

  /// No description provided for @logroIdentidadNeotokyoPlus.
  ///
  /// In es, this message translates to:
  /// **'Luces de neón'**
  String get logroIdentidadNeotokyoPlus;

  /// No description provided for @logroIdentidadDulce.
  ///
  /// In es, this message translates to:
  /// **'Con cariño'**
  String get logroIdentidadDulce;

  /// No description provided for @logroMascotaCria.
  ///
  /// In es, this message translates to:
  /// **'Ha salido del cascarón'**
  String get logroMascotaCria;

  /// No description provided for @logroMascotaAdulto.
  ///
  /// In es, this message translates to:
  /// **'Nori ha crecido'**
  String get logroMascotaAdulto;

  /// No description provided for @prodEscudoRacha.
  ///
  /// In es, this message translates to:
  /// **'Escudo de racha'**
  String get prodEscudoRacha;

  /// No description provided for @prodComidaBasica.
  ///
  /// In es, this message translates to:
  /// **'Bayas del bosque'**
  String get prodComidaBasica;

  /// Nombre del producto COMIDA_AGUA_FRESCA (la hoja Comer)
  ///
  /// In es, this message translates to:
  /// **'Agua fresca'**
  String get prodComidaAguaFresca;

  /// Nombre del producto COMIDA_CHOCOLATE (la hoja Comer)
  ///
  /// In es, this message translates to:
  /// **'Chocolate caliente'**
  String get prodComidaChocolate;

  /// Nombre del producto COMIDA_TURRON (la hoja Comer)
  ///
  /// In es, this message translates to:
  /// **'Turrón'**
  String get prodComidaTurron;

  /// Nombre del producto COMIDA_AGUA_GAS (la hoja Comer)
  ///
  /// In es, this message translates to:
  /// **'Agua con gas'**
  String get prodComidaAguaGas;

  /// Nombre del producto COMIDA_MIEL (la hoja Comer)
  ///
  /// In es, this message translates to:
  /// **'Miel de flor'**
  String get prodComidaMiel;

  /// Frase de Nori al dar agua fresca (provisional, hasta los textos de marketing)
  ///
  /// In es, this message translates to:
  /// **'¡Fresquita! Mis hojas lo agradecen.'**
  String get fraseComidaAguaFresca;

  /// Frase de Nori al dar bayas del bosque (provisional, hasta los textos de marketing)
  ///
  /// In es, this message translates to:
  /// **'Bayas del bosque… saben a paseo.'**
  String get fraseComidaBasica;

  /// Frase de Nori al dar chocolate caliente (provisional, hasta los textos de marketing)
  ///
  /// In es, this message translates to:
  /// **'Calentito por dentro, como una manta.'**
  String get fraseComidaChocolate;

  /// Frase de Nori al dar turrón (provisional, hasta los textos de marketing)
  ///
  /// In es, this message translates to:
  /// **'¡Turrón! Ya huele a Navidad.'**
  String get fraseComidaTurron;

  /// Frase de Nori al dar agua con gas (provisional, hasta los textos de marketing)
  ///
  /// In es, this message translates to:
  /// **'¡Burbujas! Creo que… ¡hip!'**
  String get fraseComidaAguaGas;

  /// Frase de Nori al dar miel de flor (provisional, hasta los textos de marketing)
  ///
  /// In es, this message translates to:
  /// **'Miel de flor… qué dulce eres conmigo.'**
  String get fraseComidaMiel;

  /// Línea bajo el nombre de Nori mientras tiene hipo (agua con gas, 10 min). Juego, no ánimo.
  ///
  /// In es, this message translates to:
  /// **'Con hipo'**
  String get estadoComidaHipo;

  /// Línea bajo el nombre de Nori mientras está mimoso (miel de flor, 10 min). Juego, no ánimo.
  ///
  /// In es, this message translates to:
  /// **'Mimoso'**
  String get estadoComidaMimoso;

  /// Cabecera de la hoja Comer: las comidas probadas frente al total del libro de comidas
  ///
  /// In es, this message translates to:
  /// **'{n} de {total} probadas'**
  String comerProbadas(int n, int total);

  /// Cabecera de la hoja Comer: las comidas de hoy frente al tope del día
  ///
  /// In es, this message translates to:
  /// **'Hoy: {n} de {max}'**
  String comerHoyDe(int n, int max);

  /// Hoja Comer: encabezado de los puntos de las comidas del día
  ///
  /// In es, this message translates to:
  /// **'Hoy puede comer'**
  String get comerHoyPuede;

  /// Hoja Comer: cuántas comidas le quedan hoy
  ///
  /// In es, this message translates to:
  /// **'{n} más'**
  String comerQuedan(int n);

  /// Hoja Comer: ya no le queda ninguna comida hoy
  ///
  /// In es, this message translates to:
  /// **'Por hoy ya ha comido'**
  String get comerHoyListo;

  /// Hoja Comer: fila que abre el libro de comidas
  ///
  /// In es, this message translates to:
  /// **'El libro de comidas'**
  String get comerLibro;

  /// Pista de la primera vez en el cuarto de Nori, sobre los botones
  ///
  /// In es, this message translates to:
  /// **'Este es el cuarto de Nori. Con estos botones le das de comer, lo vistes y decoras su cuarto.'**
  String get pistaCuarto;

  /// Pista tras la primera comida, en la hoja Comer sobre el libro de comidas
  ///
  /// In es, this message translates to:
  /// **'¡Su primera comida! Cada comida nueva queda en su libro de comidas.'**
  String get pistaPrimeraComida;

  /// No description provided for @preferenciasSubtitulo.
  ///
  /// In es, this message translates to:
  /// **'Idioma y zona horaria'**
  String get preferenciasSubtitulo;

  /// No description provided for @sonido.
  ///
  /// In es, this message translates to:
  /// **'Sonido'**
  String get sonido;

  /// No description provided for @avisosApp.
  ///
  /// In es, this message translates to:
  /// **'Avisos de Norday'**
  String get avisosApp;

  /// No description provided for @avisosAppAyuda.
  ///
  /// In es, this message translates to:
  /// **'Como mucho dos a la semana: cuando llevas días sin pasar o una semana se queda a medias. Tus recordatorios no cambian.'**
  String get avisosAppAyuda;

  /// No description provided for @avisosAppErrorGuardar.
  ///
  /// In es, this message translates to:
  /// **'No se ha podido guardar el cambio. Prueba de nuevo.'**
  String get avisosAppErrorGuardar;

  /// No description provided for @cambiarZona.
  ///
  /// In es, this message translates to:
  /// **'Cambiar zona horaria'**
  String get cambiarZona;

  /// No description provided for @buscarZona.
  ///
  /// In es, this message translates to:
  /// **'Buscar zona'**
  String get buscarZona;

  /// No description provided for @sinResultados.
  ///
  /// In es, this message translates to:
  /// **'Sin resultados'**
  String get sinResultados;

  /// No description provided for @preferenciasGuardadas.
  ///
  /// In es, this message translates to:
  /// **'Preferencias actualizadas'**
  String get preferenciasGuardadas;

  /// No description provided for @comunCerrar.
  ///
  /// In es, this message translates to:
  /// **'Cerrar'**
  String get comunCerrar;

  /// No description provided for @comunContinuar.
  ///
  /// In es, this message translates to:
  /// **'Continuar'**
  String get comunContinuar;

  /// No description provided for @mascotaTitulo.
  ///
  /// In es, this message translates to:
  /// **'Nori'**
  String get mascotaTitulo;

  /// No description provided for @mascotaFaseHuevo.
  ///
  /// In es, this message translates to:
  /// **'Huevo'**
  String get mascotaFaseHuevo;

  /// No description provided for @mascotaFaseCria.
  ///
  /// In es, this message translates to:
  /// **'Cría'**
  String get mascotaFaseCria;

  /// No description provided for @mascotaFaseAdulto.
  ///
  /// In es, this message translates to:
  /// **'Adulto'**
  String get mascotaFaseAdulto;

  /// No description provided for @mascotaPonleNombre.
  ///
  /// In es, this message translates to:
  /// **'Ponle nombre'**
  String get mascotaPonleNombre;

  /// No description provided for @mascotaHintNombre.
  ///
  /// In es, this message translates to:
  /// **'El nombre de tu Nori'**
  String get mascotaHintNombre;

  /// No description provided for @mascotaErrorNombre.
  ///
  /// In es, this message translates to:
  /// **'No se ha podido guardar el nombre. Inténtalo de nuevo.'**
  String get mascotaErrorNombre;

  /// No description provided for @mascotaAlimentar.
  ///
  /// In es, this message translates to:
  /// **'Alimentar'**
  String get mascotaAlimentar;

  /// Etiqueta de accesibilidad del botón de compartir la postal de Nori, en la esquina de la escena.
  ///
  /// In es, this message translates to:
  /// **'Compartir a Nori'**
  String get mascotaCompartir;

  /// No description provided for @mascotaErrorAlimentar.
  ///
  /// In es, this message translates to:
  /// **'No se ha podido dar de comer a Nori. Inténtalo de nuevo.'**
  String get mascotaErrorAlimentar;

  /// Aviso cuando Nori ya ha comido el máximo de hoy. n: comidas del día.
  ///
  /// In es, this message translates to:
  /// **'¡Nori está lleno! Hoy ya ha comido {n} veces y no le cabe ni una baya más. Mañana, más.'**
  String mascotaLleno(int n);

  /// Etiqueta para el lector de pantalla de la pastilla del nombre en la barra plegada del cuarto: despliega el nivel y la experiencia
  ///
  /// In es, this message translates to:
  /// **'Mostrar nivel'**
  String get cuartoBarraMostrarNivel;

  /// Etiqueta para el lector de pantalla del botón que recoge la barra desplegada del cuarto
  ///
  /// In es, this message translates to:
  /// **'Ocultar nivel'**
  String get cuartoBarraOcultarNivel;

  /// Nombre en la pastilla de la barra plegada del cuarto cuando la mascota no tiene apodo
  ///
  /// In es, this message translates to:
  /// **'Nori'**
  String get cuartoBarraNori;

  /// No description provided for @mascotaNivel.
  ///
  /// In es, this message translates to:
  /// **'Nivel {n}'**
  String mascotaNivel(int n);

  /// No description provided for @mascotaXp.
  ///
  /// In es, this message translates to:
  /// **'{actual}/{total} XP'**
  String mascotaXp(int actual, int total);

  /// Frase de contexto bajo la mascota. Se compone con la fase ya traducida, el nivel y uno de los mascotaAnimo*.
  ///
  /// In es, this message translates to:
  /// **'{fase} · Nivel {nivel} · {animo}'**
  String mascotaContexto(String fase, int nivel, String animo);

  /// No description provided for @mascotaAnimoHuevo.
  ///
  /// In es, this message translates to:
  /// **'a punto de romper el cascarón'**
  String get mascotaAnimoHuevo;

  /// No description provided for @mascotaAnimoFeliz.
  ///
  /// In es, this message translates to:
  /// **'a gusto contigo'**
  String get mascotaAnimoFeliz;

  /// No description provided for @mascotaAnimoAtencion.
  ///
  /// In es, this message translates to:
  /// **'echando una cabezada'**
  String get mascotaAnimoAtencion;

  /// No description provided for @mascotaAnimoTriste.
  ///
  /// In es, this message translates to:
  /// **'te espera'**
  String get mascotaAnimoTriste;

  /// No description provided for @mascotaAnimoTranquila.
  ///
  /// In es, this message translates to:
  /// **'sin novedad'**
  String get mascotaAnimoTranquila;

  /// No description provided for @mascotaAnimoExultante.
  ///
  /// In es, this message translates to:
  /// **'radiante'**
  String get mascotaAnimoExultante;

  /// No description provided for @mascotaSubidaNivel.
  ///
  /// In es, this message translates to:
  /// **'¡Nivel {n}!'**
  String mascotaSubidaNivel(int n);

  /// No description provided for @plantillaBeberAgua.
  ///
  /// In es, this message translates to:
  /// **'Beber agua'**
  String get plantillaBeberAgua;

  /// No description provided for @detLogrosDe.
  ///
  /// In es, this message translates to:
  /// **'{n} de {total} logros'**
  String detLogrosDe(int n, int total);

  /// No description provided for @perfilTitulo.
  ///
  /// In es, this message translates to:
  /// **'Mi cuenta'**
  String get perfilTitulo;

  /// Lo que dice el lector de pantalla del avatar de arriba de Mi cuenta: la mascota del usuario, con su fase y sus prendas.
  ///
  /// In es, this message translates to:
  /// **'Tu Nori'**
  String get perfilAvatarSemantica;

  /// No description provided for @perfilActualizado.
  ///
  /// In es, this message translates to:
  /// **'Perfil actualizado ✅'**
  String get perfilActualizado;

  /// No description provided for @perfilErrorGuardar.
  ///
  /// In es, this message translates to:
  /// **'No se ha podido guardar el perfil. Inténtalo de nuevo.'**
  String get perfilErrorGuardar;

  /// No description provided for @perfilPassActualizada.
  ///
  /// In es, this message translates to:
  /// **'Contraseña actualizada ✅'**
  String get perfilPassActualizada;

  /// No description provided for @perfilErrorPass.
  ///
  /// In es, this message translates to:
  /// **'No se ha podido cambiar la contraseña. Revisa los datos e inténtalo de nuevo.'**
  String get perfilErrorPass;

  /// No description provided for @perfilErrorCorreo.
  ///
  /// In es, this message translates to:
  /// **'No se ha podido cambiar el correo. Revisa la contraseña, o puede que ese correo ya tenga cuenta.'**
  String get perfilErrorCorreo;

  /// TalkBack: el ojo de un campo de contraseña oculto
  ///
  /// In es, this message translates to:
  /// **'Ver la contraseña'**
  String get verContrasena;

  /// TalkBack: el ojo de un campo de contraseña a la vista
  ///
  /// In es, this message translates to:
  /// **'Ocultar la contraseña'**
  String get ocultarContrasena;

  /// TalkBack: cada estrella de «¿Cómo te ha ido?»
  ///
  /// In es, this message translates to:
  /// **'{n, plural, =1{1 estrella} other{{n} estrellas}}'**
  String valEstrellas(int n);

  /// No description provided for @perfilErrorEliminar.
  ///
  /// In es, this message translates to:
  /// **'No se ha podido eliminar la cuenta. Inténtalo de nuevo.'**
  String get perfilErrorEliminar;

  /// No description provided for @perfilEliminarTitulo.
  ///
  /// In es, this message translates to:
  /// **'¿Eliminar tu cuenta?'**
  String get perfilEliminarTitulo;

  /// Caída neutra de la primera confirmación de borrado de cuenta. Cada app pone el suyo con TextosApp.eliminarCuenta
  ///
  /// In es, this message translates to:
  /// **'Se borrarán para siempre tu cuenta de Norday y todo lo que guarda en cada una de sus apps: tu progreso, tus logros y tus monedas.\n\nEsta acción no se puede deshacer.'**
  String get perfilEliminarCuerpo;

  /// No description provided for @perfilUltimaConfirmacion.
  ///
  /// In es, this message translates to:
  /// **'Última confirmación'**
  String get perfilUltimaConfirmacion;

  /// No description provided for @perfilUltimaConfirmacionCuerpo.
  ///
  /// In es, this message translates to:
  /// **'¿Seguro que quieres borrarla? Tu cuenta y todos tus datos se eliminarán de forma definitiva.'**
  String get perfilUltimaConfirmacionCuerpo;

  /// No description provided for @perfilNoVolver.
  ///
  /// In es, this message translates to:
  /// **'No, volver'**
  String get perfilNoVolver;

  /// No description provided for @perfilSiEliminar.
  ///
  /// In es, this message translates to:
  /// **'Sí, eliminar mi cuenta'**
  String get perfilSiEliminar;

  /// No description provided for @perfilLabelNombre.
  ///
  /// In es, this message translates to:
  /// **'Nombre'**
  String get perfilLabelNombre;

  /// No description provided for @perfilLabelUsuario.
  ///
  /// In es, this message translates to:
  /// **'Nombre de usuario'**
  String get perfilLabelUsuario;

  /// No description provided for @perfilLabelEmail.
  ///
  /// In es, this message translates to:
  /// **'Correo'**
  String get perfilLabelEmail;

  /// No description provided for @perfilNombreVacio.
  ///
  /// In es, this message translates to:
  /// **'El nombre no puede estar vacío'**
  String get perfilNombreVacio;

  /// No description provided for @perfilUsuarioVacio.
  ///
  /// In es, this message translates to:
  /// **'El nombre de usuario no puede estar vacío'**
  String get perfilUsuarioVacio;

  /// No description provided for @perfilEmailVacio.
  ///
  /// In es, this message translates to:
  /// **'El correo no puede estar vacío'**
  String get perfilEmailVacio;

  /// No description provided for @perfilEmailInvalido.
  ///
  /// In es, this message translates to:
  /// **'Introduce un correo válido'**
  String get perfilEmailInvalido;

  /// No description provided for @perfilGestionadoGoogle.
  ///
  /// In es, this message translates to:
  /// **'Gestionado por tu cuenta de Google'**
  String get perfilGestionadoGoogle;

  /// No description provided for @perfilGuardarCambios.
  ///
  /// In es, this message translates to:
  /// **'Guardar cambios'**
  String get perfilGuardarCambios;

  /// No description provided for @perfilPassActual.
  ///
  /// In es, this message translates to:
  /// **'Contraseña actual'**
  String get perfilPassActual;

  /// No description provided for @perfilPassNueva.
  ///
  /// In es, this message translates to:
  /// **'Nueva contraseña'**
  String get perfilPassNueva;

  /// No description provided for @perfilPassActualVacia.
  ///
  /// In es, this message translates to:
  /// **'Introduce tu contraseña actual'**
  String get perfilPassActualVacia;

  /// No description provided for @perfilPassNuevaVacia.
  ///
  /// In es, this message translates to:
  /// **'Introduce la nueva contraseña'**
  String get perfilPassNuevaVacia;

  /// No description provided for @perfilMinimo8.
  ///
  /// In es, this message translates to:
  /// **'Mínimo 8 caracteres'**
  String get perfilMinimo8;

  /// No description provided for @perfilCambiarPass.
  ///
  /// In es, this message translates to:
  /// **'Cambiar contraseña'**
  String get perfilCambiarPass;

  /// No description provided for @perfilZonaPeligro.
  ///
  /// In es, this message translates to:
  /// **'Zona de peligro'**
  String get perfilZonaPeligro;

  /// No description provided for @perfilEliminarCuenta.
  ///
  /// In es, this message translates to:
  /// **'Eliminar mi cuenta'**
  String get perfilEliminarCuenta;

  /// Enlace al final del Perfil que abre la política de privacidad en el navegador
  ///
  /// In es, this message translates to:
  /// **'Política de privacidad'**
  String get perfilPoliticaPrivacidad;

  /// No description provided for @perfilPrivacidadNoAbre.
  ///
  /// In es, this message translates to:
  /// **'No se ha podido abrir el navegador.'**
  String get perfilPrivacidadNoAbre;

  /// Caída neutra del lema del login. Cada app pone el suyo con TextosApp.lemaLogin
  ///
  /// In es, this message translates to:
  /// **'Un poco cada día, a tu manera'**
  String get loginTagline;

  /// No description provided for @loginIniciarSesion.
  ///
  /// In es, this message translates to:
  /// **'Iniciar sesión'**
  String get loginIniciarSesion;

  /// No description provided for @loginRegistrarse.
  ///
  /// In es, this message translates to:
  /// **'Registrarse'**
  String get loginRegistrarse;

  /// No description provided for @loginCrearCuenta.
  ///
  /// In es, this message translates to:
  /// **'Crear cuenta'**
  String get loginCrearCuenta;

  /// No description provided for @loginContinuarGoogle.
  ///
  /// In es, this message translates to:
  /// **'Continuar con Google'**
  String get loginContinuarGoogle;

  /// No description provided for @loginO.
  ///
  /// In es, this message translates to:
  /// **'o'**
  String get loginO;

  /// No description provided for @loginLabelContrasena.
  ///
  /// In es, this message translates to:
  /// **'Contraseña'**
  String get loginLabelContrasena;

  /// No description provided for @loginOlvidasteContrasena.
  ///
  /// In es, this message translates to:
  /// **'¿Olvidaste tu contraseña?'**
  String get loginOlvidasteContrasena;

  /// No description provided for @loginError.
  ///
  /// In es, this message translates to:
  /// **'No se ha podido completar. Revisa tus datos e inténtalo de nuevo.'**
  String get loginError;

  /// No description provided for @loginCancelado.
  ///
  /// In es, this message translates to:
  /// **'No se completó el inicio de sesión. Inténtalo de nuevo.'**
  String get loginCancelado;

  /// No description provided for @guardaTitulo.
  ///
  /// In es, this message translates to:
  /// **'Guarda a Nori'**
  String get guardaTitulo;

  /// No description provided for @guardaTexto.
  ///
  /// In es, this message translates to:
  /// **'Ahora Nori y tus hábitos solo están en este móvil. Entra con Google y quedan guardados en tu cuenta: si cambias de móvil o borras la app, siguen ahí.'**
  String get guardaTexto;

  /// No description provided for @guardaConGoogle.
  ///
  /// In es, this message translates to:
  /// **'Guardar con Google'**
  String get guardaConGoogle;

  /// No description provided for @guardaConCorreo.
  ///
  /// In es, this message translates to:
  /// **'Prefiero usar mi correo'**
  String get guardaConCorreo;

  /// No description provided for @guardaGuardar.
  ///
  /// In es, this message translates to:
  /// **'Guardar'**
  String get guardaGuardar;

  /// No description provided for @guardaMasTarde.
  ///
  /// In es, this message translates to:
  /// **'Más tarde'**
  String get guardaMasTarde;

  /// No description provided for @guardaAvisoGuardada.
  ///
  /// In es, this message translates to:
  /// **'Nori está a salvo en tu cuenta'**
  String get guardaAvisoGuardada;

  /// No description provided for @guardaCorreoOcupadoTitulo.
  ///
  /// In es, this message translates to:
  /// **'Ese correo ya tiene cuenta'**
  String get guardaCorreoOcupadoTitulo;

  /// No description provided for @guardaCorreoOcupadoTexto.
  ///
  /// In es, this message translates to:
  /// **'Entra en ella y lo que has hecho aquí sin cuenta se pasa a tu cuenta.'**
  String get guardaCorreoOcupadoTexto;

  /// No description provided for @guardaUsarOtro.
  ///
  /// In es, this message translates to:
  /// **'Usar otro correo'**
  String get guardaUsarOtro;

  /// Botón principal del diálogo del correo ocupado: entra en esa cuenta y trae lo hecho sin cuenta.
  ///
  /// In es, this message translates to:
  /// **'Entrar y traer lo de aquí'**
  String get guardaEntrarYTraer;

  /// Nota sobre el botón de Google en el diálogo del correo ocupado: esa cuenta puede no tener contraseña.
  ///
  /// In es, this message translates to:
  /// **'¿Creaste esa cuenta con Google?'**
  String get guardaJuntarGoogleNota;

  /// Botón del diálogo del correo ocupado que junta al invitado con esa cuenta mediante Google.
  ///
  /// In es, this message translates to:
  /// **'Continuar con Google'**
  String get guardaJuntarConGoogle;

  /// No description provided for @recTitulo.
  ///
  /// In es, this message translates to:
  /// **'Recuperar contraseña'**
  String get recTitulo;

  /// No description provided for @recIntro.
  ///
  /// In es, this message translates to:
  /// **'Escribe el correo de tu cuenta y te enviaremos un código para restablecer la contraseña.'**
  String get recIntro;

  /// No description provided for @recCodigoEnviado.
  ///
  /// In es, this message translates to:
  /// **'Revisa tu correo. Si esa dirección tiene cuenta, te hemos enviado un código de 6 dígitos (caduca en 15 minutos).'**
  String get recCodigoEnviado;

  /// No description provided for @recLabelCodigo.
  ///
  /// In es, this message translates to:
  /// **'Código de 6 dígitos'**
  String get recLabelCodigo;

  /// No description provided for @recEscribeEmail.
  ///
  /// In es, this message translates to:
  /// **'Escribe tu correo'**
  String get recEscribeEmail;

  /// No description provided for @recRellenaCampos.
  ///
  /// In es, this message translates to:
  /// **'Rellena el código y la nueva contraseña'**
  String get recRellenaCampos;

  /// No description provided for @recBotonEnviar.
  ///
  /// In es, this message translates to:
  /// **'Enviar código'**
  String get recBotonEnviar;

  /// No description provided for @recBotonRestablecer.
  ///
  /// In es, this message translates to:
  /// **'Restablecer contraseña'**
  String get recBotonRestablecer;

  /// No description provided for @recReenviar.
  ///
  /// In es, this message translates to:
  /// **'Reenviar código'**
  String get recReenviar;

  /// No description provided for @recRestablecida.
  ///
  /// In es, this message translates to:
  /// **'Contraseña restablecida ✅ Ya puedes iniciar sesión'**
  String get recRestablecida;

  /// No description provided for @recErrorEnviar.
  ///
  /// In es, this message translates to:
  /// **'No se ha podido enviar el código. Inténtalo de nuevo.'**
  String get recErrorEnviar;

  /// No description provided for @recError.
  ///
  /// In es, this message translates to:
  /// **'No se ha podido restablecer la contraseña. Revisa el código e inténtalo de nuevo.'**
  String get recError;

  /// No description provided for @navHoy.
  ///
  /// In es, this message translates to:
  /// **'Hoy'**
  String get navHoy;

  /// No description provided for @dashCompletados.
  ///
  /// In es, this message translates to:
  /// **'COMPLETADOS'**
  String get dashCompletados;

  /// No description provided for @puntos.
  ///
  /// In es, this message translates to:
  /// **'monedas'**
  String get puntos;

  /// Lo que sube flotando al ganar monedas
  ///
  /// In es, this message translates to:
  /// **'{n, plural, =1{+1 moneda} other{+{n} monedas}}'**
  String monedasGanadas(int n);

  /// Lo ganado, delante del dibujo de la moneda (LineaGanado, D-127: sin la palabra; TalkBack lee ganadoPremio o monedasGanadas)
  ///
  /// In es, this message translates to:
  /// **'+{monedas}'**
  String ganadoMonedas(int monedas);

  /// La XP de Nori ganada, detrás de la moneda y las monedas (LineaGanado)
  ///
  /// In es, this message translates to:
  /// **'· +{xp} XP'**
  String ganadoXp(int xp);

  /// Lo que lee TalkBack de LineaGanado con monedas y XP (lo que se ve es «+25», la moneda y «· +5 XP»)
  ///
  /// In es, this message translates to:
  /// **'{monedas, plural, =1{+1 moneda · +{xp} XP} other{+{monedas} monedas · +{xp} XP}}'**
  String ganadoPremio(int monedas, int xp);

  /// No description provided for @tiendaTitulo.
  ///
  /// In es, this message translates to:
  /// **'Tienda'**
  String get tiendaTitulo;

  /// No description provided for @tiendaCatalogo.
  ///
  /// In es, this message translates to:
  /// **'Catálogo'**
  String get tiendaCatalogo;

  /// No description provided for @tiendaComprar.
  ///
  /// In es, this message translates to:
  /// **'Comprar'**
  String get tiendaComprar;

  /// No description provided for @tiendaEquipar.
  ///
  /// In es, this message translates to:
  /// **'Equipar'**
  String get tiendaEquipar;

  /// No description provided for @tiendaEquipado.
  ///
  /// In es, this message translates to:
  /// **'Equipado'**
  String get tiendaEquipado;

  /// No description provided for @tiendaPrecio.
  ///
  /// In es, this message translates to:
  /// **'{n, plural, =1{1 moneda} other{{n} monedas}}'**
  String tiendaPrecio(int n);

  /// No description provided for @tiendaPrecioConCantidad.
  ///
  /// In es, this message translates to:
  /// **'{precio, plural, =1{1 moneda} other{{precio} monedas}} · tienes {n}'**
  String tiendaPrecioConCantidad(int precio, int n);

  /// No description provided for @tiendaTeFaltan.
  ///
  /// In es, this message translates to:
  /// **'{n, plural, =1{Te falta 1 moneda} other{Te faltan {n} monedas}}'**
  String tiendaTeFaltan(int n);

  /// No description provided for @tiendaError.
  ///
  /// In es, this message translates to:
  /// **'No se ha podido completar la operación. Inténtalo de nuevo.'**
  String get tiendaError;

  /// No description provided for @tiendaPreviewNavHabitos.
  ///
  /// In es, this message translates to:
  /// **'Hábitos'**
  String get tiendaPreviewNavHabitos;

  /// No description provided for @tiendaPreviewNavPerfil.
  ///
  /// In es, this message translates to:
  /// **'Perfil'**
  String get tiendaPreviewNavPerfil;

  /// Pestaña de Nori en la barra de abajo de la vista previa de una identidad.
  ///
  /// In es, this message translates to:
  /// **'Nori'**
  String get tiendaPreviewNavNori;

  /// Pestaña del menú en la barra de abajo de la vista previa de una identidad.
  ///
  /// In es, this message translates to:
  /// **'Menú'**
  String get tiendaPreviewNavMenu;

  /// No description provided for @tiendaPreviewHabito2.
  ///
  /// In es, this message translates to:
  /// **'Meditar 5 min'**
  String get tiendaPreviewHabito2;

  /// No description provided for @logrosTitulo.
  ///
  /// In es, this message translates to:
  /// **'Logros'**
  String get logrosTitulo;

  /// No description provided for @logrosPorcentaje.
  ///
  /// In es, this message translates to:
  /// **'{n}%'**
  String logrosPorcentaje(int n);

  /// No description provided for @logrosPuntos.
  ///
  /// In es, this message translates to:
  /// **'{n, plural, =1{+1 moneda} other{+{n} monedas}}'**
  String logrosPuntos(int n);

  /// Frase de Nori en Logros cuando aún no hay ningún logro conseguido.
  ///
  /// In es, this message translates to:
  /// **'Aquí irán tus logros. ¡El primero llega pronto!'**
  String get logrosNoriPrimero;

  /// Frase de Nori en Logros: cuántos logros lleva el usuario.
  ///
  /// In es, this message translates to:
  /// **'{n, plural, =1{Llevas 1 logro.} other{Llevas {n} logros.}}'**
  String logrosNoriLlevas(int n);

  /// Frase de Nori en Logros: lo que falta para el siguiente escalón más cercano.
  ///
  /// In es, this message translates to:
  /// **'{n, plural, =1{¡Te falta 1 para el siguiente!} other{¡Te faltan {n} para el siguiente!}}'**
  String logrosNoriTeFaltan(int n);

  /// Frase de Nori en Logros cuando no hay un siguiente escalón que contar.
  ///
  /// In es, this message translates to:
  /// **'¡Vamos a por más!'**
  String get logrosNoriSigue;

  /// Título de la sección de logros conseguidos.
  ///
  /// In es, this message translates to:
  /// **'Conseguido'**
  String get logrosSeccionConseguido;

  /// Subtítulo del grupo de logros conseguidos esta semana.
  ///
  /// In es, this message translates to:
  /// **'Esta semana'**
  String get logrosGrupoSemana;

  /// Subtítulo del grupo de logros conseguidos este mes (sin los de esta semana).
  ///
  /// In es, this message translates to:
  /// **'Este mes'**
  String get logrosGrupoMes;

  /// Subtítulo del grupo de logros conseguidos antes de este mes.
  ///
  /// In es, this message translates to:
  /// **'Antes'**
  String get logrosGrupoAntes;

  /// Botón que despliega el grupo «Antes».
  ///
  /// In es, this message translates to:
  /// **'{n, plural, =1{Ver 1 logro más antiguo} other{Ver {n} logros más antiguos}}'**
  String logrosVerAnteriores(int n);

  /// Línea de una serie con medalla: el metal y lo que falta para la siguiente («Bronce · Te faltan 2 para la plata»).
  ///
  /// In es, this message translates to:
  /// **'{metal} · {resto}'**
  String logrosMetalYResto(String metal, String resto);

  /// Fecha de un logro conseguido hoy.
  ///
  /// In es, this message translates to:
  /// **'Hoy'**
  String get logrosHoy;

  /// Fecha de un logro conseguido ayer.
  ///
  /// In es, this message translates to:
  /// **'Ayer'**
  String get logrosAyer;

  /// Línea bajo un logro conseguido: cuándo y de qué categoría.
  ///
  /// In es, this message translates to:
  /// **'{fecha} · {categoria}'**
  String logrosFechaCategoria(String fecha, String categoria);

  /// Título de la sección de logros que faltan.
  ///
  /// In es, this message translates to:
  /// **'Por conseguir'**
  String get logrosSeccionPorConseguir;

  /// Título de la sección de series de logros, cada una con su medalla.
  ///
  /// In es, this message translates to:
  /// **'Tus series'**
  String get logrosSeccionSeries;

  /// Nombre de la serie DIAS_HABITO.
  ///
  /// In es, this message translates to:
  /// **'Días con un mismo hábito'**
  String get logrosSerieDiasHabito;

  /// Nombre de la serie REGISTROS.
  ///
  /// In es, this message translates to:
  /// **'Registros'**
  String get logrosSerieRegistros;

  /// Nombre de la serie HABITOS_ACTIVOS.
  ///
  /// In es, this message translates to:
  /// **'Hábitos activos'**
  String get logrosSerieHabitosActivos;

  /// Nombre de la serie CATEGORIAS.
  ///
  /// In es, this message translates to:
  /// **'Categorías'**
  String get logrosSerieCategorias;

  /// Nombre de la serie RITMO.
  ///
  /// In es, this message translates to:
  /// **'Ritmo de un hábito'**
  String get logrosSerieRitmo;

  /// Nombre de la serie ENFOQUE_DIAS.
  ///
  /// In es, this message translates to:
  /// **'Días con Focus'**
  String get logrosSerieEnfoqueDias;

  /// Nombre de la serie ENFOQUE_SEGUIDOS.
  ///
  /// In es, this message translates to:
  /// **'Días seguidos con Focus'**
  String get logrosSerieEnfoqueSeguidos;

  /// Nombre de la serie ENFOQUE_HORAS.
  ///
  /// In es, this message translates to:
  /// **'Horas de Focus'**
  String get logrosSerieEnfoqueHoras;

  /// Nombre de la serie ENFOQUE_SESION.
  ///
  /// In es, this message translates to:
  /// **'Sesión más larga (min)'**
  String get logrosSerieEnfoqueSesion;

  /// Nombre de la serie CONO_MEMORIA (Norday Conocimiento).
  ///
  /// In es, this message translates to:
  /// **'Retos recordados tras 7 días'**
  String get logrosSerieConoMemoria;

  /// Nombre de la serie CONO_ACIERTOS (Norday Conocimiento).
  ///
  /// In es, this message translates to:
  /// **'Retos acertados'**
  String get logrosSerieConoAciertos;

  /// Nombre de la serie CONO_RACHA (Norday Conocimiento).
  ///
  /// In es, this message translates to:
  /// **'Racha de curiosidad'**
  String get logrosSerieConoRacha;

  /// Nombre de la serie CONO_DIAS (Norday Conocimiento).
  ///
  /// In es, this message translates to:
  /// **'Días leyendo o repasando'**
  String get logrosSerieConoDias;

  /// Nombre de la serie CONO_PILDORAS (Norday Conocimiento).
  ///
  /// In es, this message translates to:
  /// **'Píldoras leídas'**
  String get logrosSerieConoPildoras;

  /// Nombre de la serie CONO_RUTAS (Norday Conocimiento).
  ///
  /// In es, this message translates to:
  /// **'Colecciones completas'**
  String get logrosSerieConoRutas;

  /// Nombre del metal de la medalla de bronce, bajo el número.
  ///
  /// In es, this message translates to:
  /// **'bronce'**
  String get medallaBronce;

  /// Nombre del metal de la medalla de plata, bajo el número.
  ///
  /// In es, this message translates to:
  /// **'plata'**
  String get medallaPlata;

  /// Nombre del metal de la medalla de oro, bajo el número.
  ///
  /// In es, this message translates to:
  /// **'oro'**
  String get medallaOro;

  /// Nombre del metal de la medalla de diamante, bajo el número.
  ///
  /// In es, this message translates to:
  /// **'diamante'**
  String get medallaDiamante;

  /// El bronce, con artículo, para frases como «Te faltan 3 para el bronce».
  ///
  /// In es, this message translates to:
  /// **'el bronce'**
  String get medallaConArticuloBronce;

  /// La plata, con artículo, para frases como «Te faltan 3 para la plata».
  ///
  /// In es, this message translates to:
  /// **'la plata'**
  String get medallaConArticuloPlata;

  /// El oro, con artículo, para frases como «Te faltan 3 para el oro».
  ///
  /// In es, this message translates to:
  /// **'el oro'**
  String get medallaConArticuloOro;

  /// El diamante, con artículo, para frases como «Te faltan 3 para el diamante».
  ///
  /// In es, this message translates to:
  /// **'el diamante'**
  String get medallaConArticuloDiamante;

  /// Fila de serie: lo que falta para el siguiente escalón del mismo metal.
  ///
  /// In es, this message translates to:
  /// **'{n, plural, =1{Te falta 1 para el siguiente} other{Te faltan {n} para el siguiente}}'**
  String logrosTeFaltanSiguiente(int n);

  /// Fila de serie: lo que falta para la siguiente medalla, de otro metal.
  ///
  /// In es, this message translates to:
  /// **'{n, plural, =1{Te falta 1 para {medalla}} other{Te faltan {n} para {medalla}}}'**
  String logrosTeFaltanMedalla(int n, String medalla);

  /// Fila de serie que no se cuenta por unidades: el logro que viene y su medalla.
  ///
  /// In es, this message translates to:
  /// **'Siguiente: {nombre}, {medalla}'**
  String logrosSiguienteEs(String nombre, String medalla);

  /// Fila de serie sin más escalones.
  ///
  /// In es, this message translates to:
  /// **'Serie completa'**
  String get logrosSerieCompleta;

  /// No description provided for @valTitulo.
  ///
  /// In es, this message translates to:
  /// **'Valoración'**
  String get valTitulo;

  /// No description provided for @valEditar.
  ///
  /// In es, this message translates to:
  /// **'Editar valoración'**
  String get valEditar;

  /// No description provided for @valComoTeSentiste.
  ///
  /// In es, this message translates to:
  /// **'¿Cómo te sentiste?'**
  String get valComoTeSentiste;

  /// No description provided for @valHintNota.
  ///
  /// In es, this message translates to:
  /// **'Añade una nota (opcional)'**
  String get valHintNota;

  /// No description provided for @celLogroDesbloqueado.
  ///
  /// In es, this message translates to:
  /// **'¡Logro desbloqueado!'**
  String get celLogroDesbloqueado;

  /// No description provided for @celGenial.
  ///
  /// In es, this message translates to:
  /// **'¡Genial!'**
  String get celGenial;

  /// Enlace de la celebración de un logro: cierra el diálogo y abre la pantalla de Logros.
  ///
  /// In es, this message translates to:
  /// **'Ver mis logros'**
  String get celVerLogros;

  /// No description provided for @logroDescPrimerosPasos.
  ///
  /// In es, this message translates to:
  /// **'Completa tu primer hábito'**
  String get logroDescPrimerosPasos;

  /// No description provided for @logroDescBienvenido.
  ///
  /// In es, this message translates to:
  /// **'Personaliza tu perfil de usuario'**
  String get logroDescBienvenido;

  /// No description provided for @logroDescLoginGoogle.
  ///
  /// In es, this message translates to:
  /// **'Inicia sesión usando tu cuenta de Google'**
  String get logroDescLoginGoogle;

  /// No description provided for @logroDescInteraccionResena.
  ///
  /// In es, this message translates to:
  /// **'Interactúa con la valoración de la app en Google Play'**
  String get logroDescInteraccionResena;

  /// No description provided for @logroDescIdentidadProfundidad.
  ///
  /// In es, this message translates to:
  /// **'Consigue la identidad Profundidad'**
  String get logroDescIdentidadProfundidad;

  /// No description provided for @logroDescIdentidadNeotokyoPlus.
  ///
  /// In es, this message translates to:
  /// **'Consigue la identidad Neotokyo+'**
  String get logroDescIdentidadNeotokyoPlus;

  /// No description provided for @logroDescIdentidadDulce.
  ///
  /// In es, this message translates to:
  /// **'Consigue la identidad Dulce'**
  String get logroDescIdentidadDulce;

  /// No description provided for @logroDescMascotaCria.
  ///
  /// In es, this message translates to:
  /// **'Nori pasa de huevo a cría'**
  String get logroDescMascotaCria;

  /// No description provided for @logroDescMascotaAdulto.
  ///
  /// In es, this message translates to:
  /// **'Nori pasa de cría a adulto'**
  String get logroDescMascotaAdulto;

  /// No description provided for @prodDescEscudoRacha.
  ///
  /// In es, this message translates to:
  /// **'Protege tu racha durante 1 día si olvidas completar tu hábito'**
  String get prodDescEscudoRacha;

  /// No description provided for @prodDescTemaProfundidad.
  ///
  /// In es, this message translates to:
  /// **'Un viaje espacial entre constelaciones, estrellas fugaces y cohetes'**
  String get prodDescTemaProfundidad;

  /// No description provided for @prodDescTemaNeotokyoPlus.
  ///
  /// In es, this message translates to:
  /// **'Neón sobre negro, ángulos cortados y letra técnica'**
  String get prodDescTemaNeotokyoPlus;

  /// No description provided for @prodDescTemaDulce.
  ///
  /// In es, this message translates to:
  /// **'Rosa suave, formas de píldora y un guiño manuscrito'**
  String get prodDescTemaDulce;

  /// No description provided for @prodDescComidaBasica.
  ///
  /// In es, this message translates to:
  /// **'Bayas del bosque para Nori: alimentan y dan experiencia.'**
  String get prodDescComidaBasica;

  /// No description provided for @prodDescComidaAguaFresca.
  ///
  /// In es, this message translates to:
  /// **'Agua fresca para Nori: alimenta y da experiencia.'**
  String get prodDescComidaAguaFresca;

  /// No description provided for @prodDescComidaChocolate.
  ///
  /// In es, this message translates to:
  /// **'Chocolate caliente para Nori: alimenta y da experiencia.'**
  String get prodDescComidaChocolate;

  /// No description provided for @prodDescComidaTurron.
  ///
  /// In es, this message translates to:
  /// **'Turrón para Nori: alimenta y da experiencia.'**
  String get prodDescComidaTurron;

  /// No description provided for @prodDescComidaAguaGas.
  ///
  /// In es, this message translates to:
  /// **'Agua con gas para Nori: alimenta y da experiencia.'**
  String get prodDescComidaAguaGas;

  /// No description provided for @prodDescComidaMiel.
  ///
  /// In es, this message translates to:
  /// **'Miel de flor para Nori: alimenta y da experiencia.'**
  String get prodDescComidaMiel;

  /// Nombre de la prenda PRENDA_GORRO_LANA (Nori vestida)
  ///
  /// In es, this message translates to:
  /// **'Gorro de lana'**
  String get prodPrendaGorroLana;

  /// Nombre de la prenda PRENDA_BUFANDA (Nori vestida)
  ///
  /// In es, this message translates to:
  /// **'Bufanda de rayas'**
  String get prodPrendaBufanda;

  /// Nombre de la prenda PRENDA_GORRO_NOEL (Nori vestida)
  ///
  /// In es, this message translates to:
  /// **'Gorro de Papá Noel'**
  String get prodPrendaGorroNoel;

  /// Nombre de la prenda PRENDA_TRAJE_NOEL (Nori vestida)
  ///
  /// In es, this message translates to:
  /// **'Traje de Papá Noel'**
  String get prodPrendaTrajeNoel;

  /// Descripción de la prenda PRENDA_GORRO_LANA
  ///
  /// In es, this message translates to:
  /// **'Para las mañanas frías. El brote sigue asomando.'**
  String get prodDescPrendaGorroLana;

  /// Descripción de la prenda PRENDA_BUFANDA
  ///
  /// In es, this message translates to:
  /// **'Calentita, a rayas y con flecos.'**
  String get prodDescPrendaBufanda;

  /// Descripción de la prenda PRENDA_GORRO_NOEL
  ///
  /// In es, this message translates to:
  /// **'Con borla. Tapa el brote.'**
  String get prodDescPrendaGorroNoel;

  /// Descripción de la prenda PRENDA_TRAJE_NOEL
  ///
  /// In es, this message translates to:
  /// **'Rojo, con cinturón y hebilla dorada. Se ve desde que Nori es cría.'**
  String get prodDescPrendaTrajeNoel;

  /// Nombre de la colección INVIERNO_2026
  ///
  /// In es, this message translates to:
  /// **'Invierno'**
  String get coleccionInvierno;

  /// Nombre de la colección NAVIDAD_2026
  ///
  /// In es, this message translates to:
  /// **'Navidad'**
  String get coleccionNavidad;

  /// Nombre de la colección CASA: las piezas básicas del cuarto, las del primer día
  ///
  /// In es, this message translates to:
  /// **'Básica'**
  String get coleccionBasica;

  /// Nombre de la colección BROTE de piezas del cuarto
  ///
  /// In es, this message translates to:
  /// **'Brote'**
  String get coleccionBrote;

  /// Sitio de las prendas de Nori: la cabeza
  ///
  /// In es, this message translates to:
  /// **'Cabeza'**
  String get mascotaSitioCabeza;

  /// Pestaña de Vestir donde se elige la fase de Nori (huevo, cría, adulto)
  ///
  /// In es, this message translates to:
  /// **'Fase'**
  String get mascotaSitioFase;

  /// Sitio de las prendas de Nori: el cuerpo
  ///
  /// In es, this message translates to:
  /// **'Cuerpo'**
  String get mascotaSitioCuerpo;

  /// Título del vestidor de Nori
  ///
  /// In es, this message translates to:
  /// **'Vestidor'**
  String get vestidorTitulo;

  /// Opción para quitar la prenda de un sitio
  ///
  /// In es, this message translates to:
  /// **'Nada'**
  String get vestidorNada;

  /// Aviso de una prenda que aún no se ve en la fase actual de Nori
  ///
  /// In es, this message translates to:
  /// **'Se verá cuando Nori sea {fase}'**
  String vestidorSeVeraCuando(String fase);

  /// Sección de la tienda con las prendas de Nori
  ///
  /// In es, this message translates to:
  /// **'Nori'**
  String get tiendaSeccionNori;

  /// Fin de una colección de temporada
  ///
  /// In es, this message translates to:
  /// **'Hasta el {fecha}'**
  String tiendaHastaEl(String fecha);

  /// Etiqueta de una prenda sin coste en monedas
  ///
  /// In es, this message translates to:
  /// **'Gratis'**
  String get tiendaGratis;

  /// Etiqueta de un producto que el usuario ya tiene
  ///
  /// In es, this message translates to:
  /// **'Tuyo'**
  String get tiendaTuyo;

  /// La compra se rechazó (409: fuera de temporada, hay que actualizar la app o ya es tuyo) y la tienda se ha recargado
  ///
  /// In es, this message translates to:
  /// **'No se ha podido comprar. Hemos puesto la tienda al día.'**
  String get tiendaCompraRechazada;

  /// Título de la pantalla para cambiar de identidad
  ///
  /// In es, this message translates to:
  /// **'Apariencia'**
  String get aparienciaTitulo;

  /// Explicación corta debajo del título de Apariencia
  ///
  /// In es, this message translates to:
  /// **'Elige cómo se ve tu Norday: los colores, las letras y el mundo de Nori.'**
  String get aparienciaExplicacion;

  /// Enlace de Apariencia a las identidades de la tienda
  ///
  /// In es, this message translates to:
  /// **'Ver más identidades en la tienda'**
  String get aparienciaVerTienda;

  /// Botón para ver una prenda puesta en Nori antes de comprarla
  ///
  /// In es, this message translates to:
  /// **'Probar'**
  String get tiendaProbar;

  /// Pestaña del escaparate con las prendas de Nori
  ///
  /// In es, this message translates to:
  /// **'Nori'**
  String get tiendaPestanaNori;

  /// Pestaña del escaparate con los fondos y los objetos de la casa
  ///
  /// In es, this message translates to:
  /// **'Casa'**
  String get tiendaPestanaCasa;

  /// Pestaña del escaparate con los temas y los avatares
  ///
  /// In es, this message translates to:
  /// **'Identidades'**
  String get tiendaPestanaIdentidades;

  /// Pestaña del escaparate con la comida y lo demás
  ///
  /// In es, this message translates to:
  /// **'Comida y pausas'**
  String get tiendaPestanaComida;

  /// Pestaña del escaparate con la comida, cuando el catálogo no trae ninguna pausa (app sin pausas)
  ///
  /// In es, this message translates to:
  /// **'Comida'**
  String get tiendaPestanaComidaSola;

  /// Título de la franja del escaparate con la temporada y lo nuevo
  ///
  /// In es, this message translates to:
  /// **'Temporada y novedades'**
  String get tiendaTemporadaNovedades;

  /// Título de la franja del escaparate y de su cabecera: lo de temporada
  ///
  /// In es, this message translates to:
  /// **'Temporada'**
  String get tiendaTemporada;

  /// Pista de TalkBack de una cabecera plegada de la Tienda («Toca dos veces para desplegar»); en minúscula
  ///
  /// In es, this message translates to:
  /// **'desplegar'**
  String get tiendaDesplegar;

  /// Pista de TalkBack de una cabecera abierta de la Tienda («Toca dos veces para plegar»); en minúscula
  ///
  /// In es, this message translates to:
  /// **'plegar'**
  String get tiendaPlegar;

  /// Etiqueta de una novedad en la franja del escaparate
  ///
  /// In es, this message translates to:
  /// **'Nuevo'**
  String get tiendaNuevo;

  /// Insignia de un producto de la temporada en la franja del escaparate
  ///
  /// In es, this message translates to:
  /// **'Temporada'**
  String get tiendaInsigniaTemporada;

  /// Texto de una pestaña del escaparate sin nada a la venta
  ///
  /// In es, this message translates to:
  /// **'Aquí no hay nada a la venta ahora mismo.'**
  String get tiendaPestanaVacia;

  /// Cuántas piezas de una colección tiene el usuario, junto al nombre de la colección en la Tienda
  ///
  /// In es, this message translates to:
  /// **'{tuyas} de {total} tuyas'**
  String tiendaColeccionTuyas(int tuyas, int total);

  /// Junto al nombre de una colección cuando el usuario ya tiene todas sus piezas («Básica · tuya entera»)
  ///
  /// In es, this message translates to:
  /// **'tuya entera'**
  String get tiendaColeccionEntera;

  /// Botón que despliega una colección plegada de la Tienda (la Básica)
  ///
  /// In es, this message translates to:
  /// **'Ver las {n}'**
  String tiendaVerTodas(int n);

  /// Ficha del filtro por casilla de la pestaña Casa de la Tienda que enseña todas las casillas
  ///
  /// In es, this message translates to:
  /// **'Todas'**
  String get tiendaFiltroTodas;

  /// Botón de la ficha de la Tienda tras comprar algo: lleva al cuarto de Nori con ello puesto
  ///
  /// In es, this message translates to:
  /// **'Ponérmelo ahora'**
  String get tiendaPonermeloAhora;

  /// Botón de la ficha de la Tienda que la cierra y vuelve a la Tienda
  ///
  /// In es, this message translates to:
  /// **'Seguir mirando'**
  String get tiendaSeguirMirando;

  /// No description provided for @logroCatInicio.
  ///
  /// In es, this message translates to:
  /// **'Inicio'**
  String get logroCatInicio;

  /// No description provided for @logroCatConstancia.
  ///
  /// In es, this message translates to:
  /// **'Constancia'**
  String get logroCatConstancia;

  /// No description provided for @logroCatVolumen.
  ///
  /// In es, this message translates to:
  /// **'Volumen'**
  String get logroCatVolumen;

  /// No description provided for @logroCatVariedad.
  ///
  /// In es, this message translates to:
  /// **'Variedad'**
  String get logroCatVariedad;

  /// No description provided for @logroCatExploracion.
  ///
  /// In es, this message translates to:
  /// **'Exploración'**
  String get logroCatExploracion;

  /// No description provided for @logroCatIdentidad.
  ///
  /// In es, this message translates to:
  /// **'Identidad'**
  String get logroCatIdentidad;

  /// No description provided for @logroCatMascota.
  ///
  /// In es, this message translates to:
  /// **'Nori'**
  String get logroCatMascota;

  /// No description provided for @logroCatRitmo.
  ///
  /// In es, this message translates to:
  /// **'Ritmo'**
  String get logroCatRitmo;

  /// No description provided for @logroCatMemoria.
  ///
  /// In es, this message translates to:
  /// **'Memoria'**
  String get logroCatMemoria;

  /// No description provided for @nivelFacil.
  ///
  /// In es, this message translates to:
  /// **'Fácil'**
  String get nivelFacil;

  /// No description provided for @nivelMedio.
  ///
  /// In es, this message translates to:
  /// **'Medio'**
  String get nivelMedio;

  /// No description provided for @nivelDificil.
  ///
  /// In es, this message translates to:
  /// **'Difícil'**
  String get nivelDificil;

  /// No description provided for @logrosSubtitulo.
  ///
  /// In es, this message translates to:
  /// **'{descripcion}\n{categoria} · {nivel}'**
  String logrosSubtitulo(String descripcion, String categoria, String nivel);

  /// No description provided for @errorSinConexion.
  ///
  /// In es, this message translates to:
  /// **'Sin conexión. Comprueba tu red e inténtalo de nuevo.'**
  String get errorSinConexion;

  /// No description provided for @errorTimeout.
  ///
  /// In es, this message translates to:
  /// **'La conexión ha tardado demasiado. Inténtalo de nuevo.'**
  String get errorTimeout;

  /// No description provided for @errorServidor.
  ///
  /// In es, this message translates to:
  /// **'El servidor no responde bien ahora mismo. Inténtalo en unos minutos.'**
  String get errorServidor;

  /// No description provided for @errorSesionCaducada.
  ///
  /// In es, this message translates to:
  /// **'Tu sesión ha caducado. Vuelve a iniciar sesión.'**
  String get errorSesionCaducada;

  /// No description provided for @errorRespuesta.
  ///
  /// In es, this message translates to:
  /// **'El servidor ha respondido algo que no esperábamos. Inténtalo de nuevo.'**
  String get errorRespuesta;

  /// No description provided for @errorGenerico.
  ///
  /// In es, this message translates to:
  /// **'No se ha podido completar la operación. Inténtalo de nuevo.'**
  String get errorGenerico;

  /// No description provided for @loginCredenciales.
  ///
  /// In es, this message translates to:
  /// **'Correo o contraseña incorrectos.'**
  String get loginCredenciales;

  /// No description provided for @identidadTitulo.
  ///
  /// In es, this message translates to:
  /// **'Elige tu identidad'**
  String get identidadTitulo;

  /// No description provided for @identidadSubtitulo.
  ///
  /// In es, this message translates to:
  /// **'Así se verá tu app. Desliza para ver las tres; las demás se compran luego en la tienda.'**
  String get identidadSubtitulo;

  /// No description provided for @identidadElegir.
  ///
  /// In es, this message translates to:
  /// **'Elegir esta'**
  String get identidadElegir;

  /// No description provided for @identidadYaTengoCuenta.
  ///
  /// In es, this message translates to:
  /// **'Ya tengo cuenta'**
  String get identidadYaTengoCuenta;

  /// No description provided for @perfilInvitadoTexto.
  ///
  /// In es, this message translates to:
  /// **'Ahora Nori y tus hábitos solo están en este móvil. Guárdalos en tu cuenta para no perderlos.'**
  String get perfilInvitadoTexto;

  /// No description provided for @perfilInvitadoGuardar.
  ///
  /// In es, this message translates to:
  /// **'Guardar mi cuenta'**
  String get perfilInvitadoGuardar;

  /// No description provided for @perfilInvitadoBorrar.
  ///
  /// In es, this message translates to:
  /// **'Borrar mis datos'**
  String get perfilInvitadoBorrar;

  /// No description provided for @perfilInvitadoBorrarTitulo.
  ///
  /// In es, this message translates to:
  /// **'¿Borrar tus datos?'**
  String get perfilInvitadoBorrarTitulo;

  /// No description provided for @perfilInvitadoBorrarCuerpo.
  ///
  /// In es, this message translates to:
  /// **'Se borrarán Nori, tus hábitos y todo lo que has hecho. Como aún no tienes cuenta, no se podrán recuperar.'**
  String get perfilInvitadoBorrarCuerpo;

  /// No description provided for @perfilInvitadoSiBorrar.
  ///
  /// In es, this message translates to:
  /// **'Sí, borrar mis datos'**
  String get perfilInvitadoSiBorrar;

  /// No description provided for @identidadErrorGenerico.
  ///
  /// In es, this message translates to:
  /// **'No se ha podido guardar tu elección.'**
  String get identidadErrorGenerico;

  /// No description provided for @identidadErrorCatalogo.
  ///
  /// In es, this message translates to:
  /// **'No se han podido cargar las identidades.'**
  String get identidadErrorCatalogo;

  /// No description provided for @reintentar.
  ///
  /// In es, this message translates to:
  /// **'Reintentar'**
  String get reintentar;

  /// No description provided for @tiendaAyudaEtiqueta.
  ///
  /// In es, this message translates to:
  /// **'Ayuda sobre la tienda'**
  String get tiendaAyudaEtiqueta;

  /// No description provided for @tiendaAyuda.
  ///
  /// In es, this message translates to:
  /// **'Gasta aquí tus monedas: comida para Nori, identidades, ropa y más.'**
  String get tiendaAyuda;

  /// No description provided for @tiendaPista.
  ///
  /// In es, this message translates to:
  /// **'Aquí gastas tus monedas. La comida le da experiencia a Nori.'**
  String get tiendaPista;

  /// No description provided for @ayudaSaberMas.
  ///
  /// In es, this message translates to:
  /// **'Saber más →'**
  String get ayudaSaberMas;

  /// No description provided for @logroRecetario3.
  ///
  /// In es, this message translates to:
  /// **'Paladar curioso'**
  String get logroRecetario3;

  /// No description provided for @logroDescRecetario3.
  ///
  /// In es, this message translates to:
  /// **'Prueba 3 comidas distintas'**
  String get logroDescRecetario3;

  /// No description provided for @logroRecetarioCompleto.
  ///
  /// In es, this message translates to:
  /// **'Recetario completo'**
  String get logroRecetarioCompleto;

  /// No description provided for @logroDescRecetarioCompleto.
  ///
  /// In es, this message translates to:
  /// **'Prueba todas las comidas de Nori'**
  String get logroDescRecetarioCompleto;

  /// Frase de recuerdo de Nori en su recetario: agua fresca (provisional, hasta los textos de marketing)
  ///
  /// In es, this message translates to:
  /// **'El agua fresca sabe a mañana de lluvia.'**
  String get recuerdoComidaAguaFresca;

  /// Frase de recuerdo en el recetario: bayas del bosque (provisional, hasta los textos de marketing)
  ///
  /// In es, this message translates to:
  /// **'Las bayas del bosque saben a paseo largo.'**
  String get recuerdoComidaBasica;

  /// Frase de recuerdo en el recetario: chocolate caliente (provisional, hasta los textos de marketing)
  ///
  /// In es, this message translates to:
  /// **'El chocolate caliente sabe a manta y ventana empañada.'**
  String get recuerdoComidaChocolate;

  /// Frase de recuerdo en el recetario: turrón (provisional, hasta los textos de marketing)
  ///
  /// In es, this message translates to:
  /// **'El turrón sabe a mesa llena y risas.'**
  String get recuerdoComidaTurron;

  /// Frase de recuerdo en el recetario: agua con gas (provisional, hasta los textos de marketing)
  ///
  /// In es, this message translates to:
  /// **'El agua con gas hace cosquillas por dentro. ¡Hip!'**
  String get recuerdoComidaAguaGas;

  /// Frase de recuerdo en el recetario: miel de flor (provisional, hasta los textos de marketing)
  ///
  /// In es, this message translates to:
  /// **'La miel de flor sabe a tarde de sol en el jardín.'**
  String get recuerdoComidaMiel;

  /// No description provided for @recetarioTitulo.
  ///
  /// In es, this message translates to:
  /// **'El libro de comidas de Nori'**
  String get recetarioTitulo;

  /// Comidas probadas frente al total del recetario
  ///
  /// In es, this message translates to:
  /// **'{n} de {total}'**
  String recetarioProgreso(int n, int total);

  /// Botón de la hoja Comer que abre el recetario, con la cuenta
  ///
  /// In es, this message translates to:
  /// **'El recetario de Nori · {n} de {total}'**
  String recetarioEntrada(int n, int total);

  /// Fecha de la primera vez que Nori probó la comida
  ///
  /// In es, this message translates to:
  /// **'La probó el {fecha}'**
  String recetarioProbo(String fecha);

  /// Veces que Nori se ha comido esa comida
  ///
  /// In es, this message translates to:
  /// **'{n, plural, =1{Se la ha comido 1 vez} other{Se la ha comido {n} veces}}'**
  String recetarioVeces(int n);

  /// Título del recetario cuando no tiene ninguna entrada
  ///
  /// In es, this message translates to:
  /// **'Aún no hay comidas'**
  String get recetarioVacioTitulo;

  /// Texto del recetario cuando no tiene ninguna entrada
  ///
  /// In es, this message translates to:
  /// **'Cuando Nori pruebe una comida, aparecerá aquí.'**
  String get recetarioVacioTexto;

  /// No description provided for @recetarioSinProbar.
  ///
  /// In es, this message translates to:
  /// **'???'**
  String get recetarioSinProbar;

  /// No description provided for @recetarioPistaTienda.
  ///
  /// In es, this message translates to:
  /// **'En la tienda'**
  String get recetarioPistaTienda;

  /// No description provided for @recetarioPistaTemporada.
  ///
  /// In es, this message translates to:
  /// **'Vuelve en su temporada'**
  String get recetarioPistaTemporada;

  /// No description provided for @recetarioNuevo.
  ///
  /// In es, this message translates to:
  /// **'¡Nuevo en el libro de comidas!'**
  String get recetarioNuevo;

  /// No description provided for @constelacionPolar.
  ///
  /// In es, this message translates to:
  /// **'Estrella Polar'**
  String get constelacionPolar;

  /// No description provided for @constelacionPunteros.
  ///
  /// In es, this message translates to:
  /// **'Los Punteros'**
  String get constelacionPunteros;

  /// No description provided for @constelacionCinturon.
  ///
  /// In es, this message translates to:
  /// **'Cinturón de Orión'**
  String get constelacionCinturon;

  /// No description provided for @constelacionCruzSur.
  ///
  /// In es, this message translates to:
  /// **'Cruz del Sur'**
  String get constelacionCruzSur;

  /// No description provided for @constelacionCasiopea.
  ///
  /// In es, this message translates to:
  /// **'Casiopea'**
  String get constelacionCasiopea;

  /// No description provided for @constelacionLira.
  ///
  /// In es, this message translates to:
  /// **'Lira'**
  String get constelacionLira;

  /// No description provided for @constelacionOsaMayor.
  ///
  /// In es, this message translates to:
  /// **'Osa Mayor'**
  String get constelacionOsaMayor;

  /// No description provided for @constelacionOrion.
  ///
  /// In es, this message translates to:
  /// **'Orión'**
  String get constelacionOrion;

  /// No description provided for @ramoUnaRosa.
  ///
  /// In es, this message translates to:
  /// **'Una rosa'**
  String get ramoUnaRosa;

  /// No description provided for @ramoDetalle.
  ///
  /// In es, this message translates to:
  /// **'Un mimo'**
  String get ramoDetalle;

  /// No description provided for @ramoRamillete.
  ///
  /// In es, this message translates to:
  /// **'Un ramillete'**
  String get ramoRamillete;

  /// No description provided for @ramoCampo.
  ///
  /// In es, this message translates to:
  /// **'Flores para ti'**
  String get ramoCampo;

  /// No description provided for @ramoPrimavera.
  ///
  /// In es, this message translates to:
  /// **'Un ramo que sonríe'**
  String get ramoPrimavera;

  /// No description provided for @ramoJardin.
  ///
  /// In es, this message translates to:
  /// **'Jardín en flor'**
  String get ramoJardin;

  /// No description provided for @ramoFiesta.
  ///
  /// In es, this message translates to:
  /// **'Ramo de ensueño'**
  String get ramoFiesta;

  /// No description provided for @ramoGrande.
  ///
  /// In es, this message translates to:
  /// **'El ramo más bonito'**
  String get ramoGrande;

  /// No description provided for @letreroLuna.
  ///
  /// In es, this message translates to:
  /// **'La luna'**
  String get letreroLuna;

  /// No description provided for @letreroTaza.
  ///
  /// In es, this message translates to:
  /// **'La taza'**
  String get letreroTaza;

  /// No description provided for @letreroGato.
  ///
  /// In es, this message translates to:
  /// **'El gato'**
  String get letreroGato;

  /// No description provided for @letreroRamen.
  ///
  /// In es, this message translates to:
  /// **'El ramen'**
  String get letreroRamen;

  /// No description provided for @letreroTorii.
  ///
  /// In es, this message translates to:
  /// **'El torii'**
  String get letreroTorii;

  /// No description provided for @letreroOla.
  ///
  /// In es, this message translates to:
  /// **'La ola'**
  String get letreroOla;

  /// No description provided for @letreroKoi.
  ///
  /// In es, this message translates to:
  /// **'El koi'**
  String get letreroKoi;

  /// No description provided for @letreroNori.
  ///
  /// In es, this message translates to:
  /// **'Nori'**
  String get letreroNori;

  /// Lo que lee el lector de pantalla en IndicadorNivel cuando quien lo usa no pone su propia etiqueta.
  ///
  /// In es, this message translates to:
  /// **'Nivel {n} de 5'**
  String indicadorNivel(int n);

  /// Pantalla de actualización obligatoria: título
  ///
  /// In es, this message translates to:
  /// **'Hay una versión nueva'**
  String get actualizacionTitulo;

  /// Pantalla de actualización obligatoria: explicación. Caída neutra; cada app pone la suya con TextosApp.actualizacionObligatoria
  ///
  /// In es, this message translates to:
  /// **'Para seguir usando Norday, actualiza la app. Tu progreso se queda tal cual.'**
  String get actualizacionTexto;

  /// Pantalla de actualización obligatoria: botón
  ///
  /// In es, this message translates to:
  /// **'Actualizar ahora'**
  String get actualizacionBoton;

  /// Aviso de versión nueva descargada (SnackBar): texto
  ///
  /// In es, this message translates to:
  /// **'Hay una versión nueva lista.'**
  String get avisoActualizacionTexto;

  /// Aviso de versión nueva descargada (SnackBar): acción que instala y reabre la app
  ///
  /// In es, this message translates to:
  /// **'Reiniciar'**
  String get avisoActualizacionReiniciar;

  /// Tarjeta de versión recomendada: título
  ///
  /// In es, this message translates to:
  /// **'Hay una versión nueva'**
  String get versionRecomendadaTitulo;

  /// Tarjeta de versión recomendada: texto
  ///
  /// In es, this message translates to:
  /// **'Trae mejoras para ti y para Nori. Se actualiza en un momento desde Google Play.'**
  String get versionRecomendadaTexto;

  /// Tarjeta de versión recomendada: botón que abre Google Play
  ///
  /// In es, this message translates to:
  /// **'Actualizar'**
  String get versionRecomendadaActualizar;

  /// Tarjeta de versión recomendada: botón que la cierra; no vuelve hasta la siguiente versión recomendada
  ///
  /// In es, this message translates to:
  /// **'Ahora no'**
  String get versionRecomendadaAhoraNo;

  /// Sesión con bloqueo suave: aviso fijo en la pantalla de la sesión. La app pasa los segundos de la gracia (ReglasSesion.gracia, 10 por defecto)
  ///
  /// In es, this message translates to:
  /// **'Si sales más de {segundos} segundos, se acaba la sesión'**
  String sesionAvisoSalir(int segundos);

  /// Notificación local al salir de la app durante una sesión: título
  ///
  /// In es, this message translates to:
  /// **'Vuelve a tu sesión'**
  String get sesionAvisoGraciaTitulo;

  /// Notificación local al salir de la app durante una sesión que aún no llega al mínimo (10 min): cuerpo
  ///
  /// In es, this message translates to:
  /// **'Si no vuelves en {segundos} s, la pierdes.'**
  String sesionAvisoGraciaCuerpo(int segundos);

  /// Notificación local al salir de la app con el mínimo ya hecho (10 min): si no vuelve, la sesión acaba y cuenta hasta ahí (D-155). Cuerpo
  ///
  /// In es, this message translates to:
  /// **'Si no vuelves en {segundos} s, se acaba aquí. Lo hecho cuenta.'**
  String sesionAvisoGraciaCuerpoCuenta(int segundos);

  /// Notificación local al llegar a la meta de una sesión: título
  ///
  /// In es, this message translates to:
  /// **'Sesión completada'**
  String get sesionAvisoFinTitulo;

  /// Notificación local al llegar a la meta de una sesión: cuerpo
  ///
  /// In es, this message translates to:
  /// **'Has llegado al final. Entra para ver el resultado.'**
  String get sesionAvisoFinCuerpo;

  /// Lector de pantalla del aro de cuenta atrás: minutos que faltan, redondeados hacia arriba
  ///
  /// In es, this message translates to:
  /// **'{minutos, plural, =0{Tiempo cumplido} =1{Queda 1 minuto} other{Quedan {minutos} minutos}}'**
  String aroCuentaAtrasEtiqueta(int minutos);

  /// Lo que oye el lector de pantalla cuando Nori lleva prendas: sus nombres, separados por comas.
  ///
  /// In es, this message translates to:
  /// **'Lleva: {prendas}'**
  String noriLleva(String prendas);

  /// Widget de Nori: texto cuando aún no hay nada hecho hoy.
  ///
  /// In es, this message translates to:
  /// **'Empieza cuando quieras'**
  String get widgetNoriEmpieza;

  /// Widget de Nori: texto cuando no hay sesión ni cuenta: invita a abrir la app.
  ///
  /// In es, this message translates to:
  /// **'Abre Norday y conoce a Nori'**
  String get widgetNoriSinSesion;

  /// Widget de Nori: texto cuando el progreso de hoy está completo.
  ///
  /// In es, this message translates to:
  /// **'¡Todo hecho por hoy!'**
  String get widgetNoriTodoHecho;

  /// Widget de Nori: progreso de hoy. El core lo guarda con los marcadores {hechos} y {total} sin sustituir; el widget nativo pone las cifras.
  ///
  /// In es, this message translates to:
  /// **'{hechos} de {total} hoy'**
  String widgetNoriProgreso(String hechos, String total);

  /// Widget de Nori: progreso de hoy en el tamaño pequeño. Mismos marcadores que widgetNoriProgreso.
  ///
  /// In es, this message translates to:
  /// **'{hechos} de {total}'**
  String widgetNoriProgresoCorto(String hechos, String total);

  /// Widget de Nori: descripción para el lector de pantalla. El core lo guarda con {frase}, {hechos} y {total} sin sustituir; el widget nativo los rellena.
  ///
  /// In es, this message translates to:
  /// **'Nori, {frase}. {hechos} de {total} hoy. Toca para abrir Norday.'**
  String widgetNoriAccesible(String frase, String hechos, String total);

  /// Hoja que ofrece el widget de Nori: título
  ///
  /// In es, this message translates to:
  /// **'Nori en tu pantalla de inicio'**
  String get hojaWidgetTitulo;

  /// Hoja que ofrece el widget de Nori: explicación
  ///
  /// In es, this message translates to:
  /// **'Lleva a Nori a tu pantalla de inicio. Verás cómo está y cómo va tu día sin abrir la app.'**
  String get hojaWidgetTexto;

  /// Hoja del widget de Nori: indicación sobre la lista de tamaños
  ///
  /// In es, this message translates to:
  /// **'Elige el tamaño. Puedes poner más de uno.'**
  String get hojaWidgetSubtitulo;

  /// Hoja del widget de Nori: nombre del tamaño 2×1
  ///
  /// In es, this message translates to:
  /// **'Pequeño'**
  String get hojaWidgetTamanoPequeno;

  /// Hoja del widget de Nori: nombre del tamaño 2×2
  ///
  /// In es, this message translates to:
  /// **'Mediano'**
  String get hojaWidgetTamanoMediano;

  /// Hoja del widget de Nori: nombre del tamaño 4×2
  ///
  /// In es, this message translates to:
  /// **'Grande'**
  String get hojaWidgetTamanoGrande;

  /// Hoja del widget de Nori: nombre de un tamaño y su medida en casillas, p. ej. «Grande · 4×2»
  ///
  /// In es, this message translates to:
  /// **'{nombre} · {medida}'**
  String hojaWidgetNombreTamano(String nombre, String medida);

  /// Hoja del widget de Nori: qué enseña el tamaño pequeño
  ///
  /// In es, this message translates to:
  /// **'Nori y cuántos llevas hoy.'**
  String get hojaWidgetLineaPequeno;

  /// Hoja del widget de Nori: qué enseña el tamaño mediano
  ///
  /// In es, this message translates to:
  /// **'Nori grande y el anillo del día.'**
  String get hojaWidgetLineaMediano;

  /// Hoja del widget de Nori: qué enseña el tamaño grande, sin nombrar ningún dominio. Cada app puede poner el suyo con TextosApp.widgetGrande
  ///
  /// In es, this message translates to:
  /// **'Tu lista de hoy. Márcala sin abrir la app.'**
  String get hojaWidgetLineaGrande;

  /// Hoja del widget de Nori: etiqueta del tamaño grande, que se toca desde fuera de la app
  ///
  /// In es, this message translates to:
  /// **'Marca desde aquí'**
  String get hojaWidgetMarcaDesdeAqui;

  /// Hoja del widget de Nori: botón que pide al sistema anclar el tamaño elegido
  ///
  /// In es, this message translates to:
  /// **'Añadir a la pantalla de inicio'**
  String get hojaWidgetAnadirInicio;

  /// Hoja del widget de Nori: paso 1 de la instalación a mano
  ///
  /// In es, this message translates to:
  /// **'Mantén pulsado un hueco de tu pantalla de inicio'**
  String get hojaWidgetPaso1;

  /// Hoja del widget de Nori: paso 2 de la instalación a mano
  ///
  /// In es, this message translates to:
  /// **'Toca «Widgets» y busca Norday'**
  String get hojaWidgetPaso2;

  /// Hoja del widget de Nori: paso 3 de la instalación a mano
  ///
  /// In es, this message translates to:
  /// **'Arrastra a Nori donde quieras'**
  String get hojaWidgetPaso3;

  /// Hoja del widget de Nori: paso 3 a mano con el tamaño elegido, p. ej. 4×2
  ///
  /// In es, this message translates to:
  /// **'Arrastra el de {medida} donde quieras'**
  String hojaWidgetPaso3Tamano(String medida);

  /// Hoja del widget de Nori: botón que cierra tras los pasos
  ///
  /// In es, this message translates to:
  /// **'Entendido'**
  String get hojaWidgetEntendido;

  /// Hoja del widget de Nori: descartar la oferta
  ///
  /// In es, this message translates to:
  /// **'Ahora no'**
  String get hojaWidgetAhoraNo;

  /// Logro de Norday Habits: nombre
  ///
  /// In es, this message translates to:
  /// **'Tu primer hábito propio'**
  String get logroHabitosPrimerHabito;

  /// Logro de Norday Habits: nombre
  ///
  /// In es, this message translates to:
  /// **'Organizado desde el día 1'**
  String get logroHabitosPrimeraCategoria;

  /// Logro de Norday Habits: nombre
  ///
  /// In es, this message translates to:
  /// **'A la tercera'**
  String get logroHabitosRacha3;

  /// Logro de Norday Habits: nombre
  ///
  /// In es, this message translates to:
  /// **'Ya van siete'**
  String get logroHabitosRacha7;

  /// Logro de Norday Habits: nombre
  ///
  /// In es, this message translates to:
  /// **'Resiliencia'**
  String get logroHabitosRachaRecuperada;

  /// Logro de Norday Habits: nombre
  ///
  /// In es, this message translates to:
  /// **'Dos dígitos'**
  String get logroHabitosRacha10;

  /// Logro de Norday Habits: nombre
  ///
  /// In es, this message translates to:
  /// **'Quince firmes'**
  String get logroHabitosRacha15;

  /// Logro de Norday Habits: nombre
  ///
  /// In es, this message translates to:
  /// **'Veinte hechas'**
  String get logroHabitosRacha20;

  /// Logro de Norday Habits: nombre
  ///
  /// In es, this message translates to:
  /// **'Cuarto de cien'**
  String get logroHabitosRacha25;

  /// Logro de Norday Habits: nombre
  ///
  /// In es, this message translates to:
  /// **'Coge forma'**
  String get logroHabitosRacha30;

  /// Logro de Norday Habits: nombre
  ///
  /// In es, this message translates to:
  /// **'Paso a paso'**
  String get logroHabitosRacha35;

  /// Logro de Norday Habits: nombre
  ///
  /// In es, this message translates to:
  /// **'Cuarenta'**
  String get logroHabitosRacha40;

  /// Logro de Norday Habits: nombre
  ///
  /// In es, this message translates to:
  /// **'Constancia probada'**
  String get logroHabitosRacha45;

  /// Logro de Norday Habits: nombre
  ///
  /// In es, this message translates to:
  /// **'Medio centenar'**
  String get logroHabitosRacha50;

  /// Logro de Norday Habits: nombre
  ///
  /// In es, this message translates to:
  /// **'Sin mirar atrás'**
  String get logroHabitosRacha55;

  /// Logro de Norday Habits: nombre
  ///
  /// In es, this message translates to:
  /// **'Sesenta'**
  String get logroHabitosRacha60;

  /// Logro de Norday Habits: nombre
  ///
  /// In es, this message translates to:
  /// **'Rutina asentada'**
  String get logroHabitosRacha65;

  /// Logro de Norday Habits: nombre
  ///
  /// In es, this message translates to:
  /// **'Setenta'**
  String get logroHabitosRacha70;

  /// Logro de Norday Habits: nombre
  ///
  /// In es, this message translates to:
  /// **'Tres cuartos de cien'**
  String get logroHabitosRacha75;

  /// Logro de Norday Habits: nombre
  ///
  /// In es, this message translates to:
  /// **'Ochenta'**
  String get logroHabitosRacha80;

  /// Logro de Norday Habits: nombre
  ///
  /// In es, this message translates to:
  /// **'Recta final'**
  String get logroHabitosRacha85;

  /// Logro de Norday Habits: nombre
  ///
  /// In es, this message translates to:
  /// **'Casi cien'**
  String get logroHabitosRacha90;

  /// Logro de Norday Habits: nombre
  ///
  /// In es, this message translates to:
  /// **'Maestro de la constancia'**
  String get logroHabitosRacha100;

  /// Logro de Norday Habits: nombre
  ///
  /// In es, this message translates to:
  /// **'Ciento cincuenta'**
  String get logroHabitosRacha150;

  /// Logro de Norday Habits: nombre
  ///
  /// In es, this message translates to:
  /// **'Doscientas'**
  String get logroHabitosRacha200;

  /// Logro de Norday Habits: nombre
  ///
  /// In es, this message translates to:
  /// **'Doscientas cincuenta'**
  String get logroHabitosRacha250;

  /// Logro de Norday Habits: nombre
  ///
  /// In es, this message translates to:
  /// **'Trescientas'**
  String get logroHabitosRacha300;

  /// Logro de Norday Habits: nombre
  ///
  /// In es, this message translates to:
  /// **'Leyenda'**
  String get logroHabitosRacha365;

  /// Logro de Norday Habits: nombre
  ///
  /// In es, this message translates to:
  /// **'Coleccionista de hábitos'**
  String get logroHabitosHabitosActivos3;

  /// Logro de Norday Habits: nombre
  ///
  /// In es, this message translates to:
  /// **'Vida equilibrada'**
  String get logroHabitosHabitosActivos5;

  /// Logro de Norday Habits: nombre
  ///
  /// In es, this message translates to:
  /// **'Cien no es nada'**
  String get logroHabitosRegistros100;

  /// Logro de Norday Habits: nombre
  ///
  /// In es, this message translates to:
  /// **'Quinientos y contando'**
  String get logroHabitosRegistros500;

  /// Logro de Norday Habits: nombre
  ///
  /// In es, this message translates to:
  /// **'Mil pasos'**
  String get logroHabitosRegistros1000;

  /// Logro de Norday Habits: nombre
  ///
  /// In es, this message translates to:
  /// **'Explorador de categorías'**
  String get logroHabitosCategorias3;

  /// Logro de Norday Habits: nombre
  ///
  /// In es, this message translates to:
  /// **'Todoterreno'**
  String get logroHabitosCategorias5;

  /// Logro de Norday Habits: nombre
  ///
  /// In es, this message translates to:
  /// **'Historias que contar'**
  String get logroHabitosPrimeraNota;

  /// Logro de Norday Habits: nombre
  ///
  /// In es, this message translates to:
  /// **'Coge el paso'**
  String get logroHabitosRitmoBueno;

  /// Logro de Norday Habits: nombre
  ///
  /// In es, this message translates to:
  /// **'A buen paso'**
  String get logroHabitosRitmoFuerte;

  /// Logro de Norday Habits: nombre
  ///
  /// In es, this message translates to:
  /// **'Paso firme'**
  String get logroHabitosRitmoImparable;

  /// Logro de Norday Habits: nombre
  ///
  /// In es, this message translates to:
  /// **'Todo en marcha'**
  String get logroHabitosRitmoGeneralFuerte;

  /// Logro de Norday Habits: nombre
  ///
  /// In es, this message translates to:
  /// **'Todos a una'**
  String get logroHabitosRitmoTodos;

  /// Logro de Norday Habits: nombre
  ///
  /// In es, this message translates to:
  /// **'De vuelta'**
  String get logroHabitosRitmoVuelta;

  /// Logro de Norday Habits: descripción
  ///
  /// In es, this message translates to:
  /// **'Crea tu primer hábito personalizado'**
  String get logroDescHabitosPrimerHabito;

  /// Logro de Norday Habits: descripción
  ///
  /// In es, this message translates to:
  /// **'Crea tu primera categoría personalizada'**
  String get logroDescHabitosPrimeraCategoria;

  /// Logro de Norday Habits: descripción
  ///
  /// In es, this message translates to:
  /// **'Completa un mismo hábito 3 días'**
  String get logroDescHabitosRacha3;

  /// Logro de Norday Habits: descripción
  ///
  /// In es, this message translates to:
  /// **'Completa un mismo hábito 7 días'**
  String get logroDescHabitosRacha7;

  /// Logro de Norday Habits: descripción
  ///
  /// In es, this message translates to:
  /// **'Vuelve a un hábito después de unos días sin hacerlo'**
  String get logroDescHabitosRachaRecuperada;

  /// Logro de Norday Habits: descripción
  ///
  /// In es, this message translates to:
  /// **'Completa un mismo hábito 10 días'**
  String get logroDescHabitosRacha10;

  /// Logro de Norday Habits: descripción
  ///
  /// In es, this message translates to:
  /// **'Completa un mismo hábito 15 días'**
  String get logroDescHabitosRacha15;

  /// Logro de Norday Habits: descripción
  ///
  /// In es, this message translates to:
  /// **'Completa un mismo hábito 20 días'**
  String get logroDescHabitosRacha20;

  /// Logro de Norday Habits: descripción
  ///
  /// In es, this message translates to:
  /// **'Completa un mismo hábito 25 días'**
  String get logroDescHabitosRacha25;

  /// Logro de Norday Habits: descripción
  ///
  /// In es, this message translates to:
  /// **'Completa un mismo hábito 30 días'**
  String get logroDescHabitosRacha30;

  /// Logro de Norday Habits: descripción
  ///
  /// In es, this message translates to:
  /// **'Completa un mismo hábito 35 días'**
  String get logroDescHabitosRacha35;

  /// Logro de Norday Habits: descripción
  ///
  /// In es, this message translates to:
  /// **'Completa un mismo hábito 40 días'**
  String get logroDescHabitosRacha40;

  /// Logro de Norday Habits: descripción
  ///
  /// In es, this message translates to:
  /// **'Completa un mismo hábito 45 días'**
  String get logroDescHabitosRacha45;

  /// Logro de Norday Habits: descripción
  ///
  /// In es, this message translates to:
  /// **'Completa un mismo hábito 50 días'**
  String get logroDescHabitosRacha50;

  /// Logro de Norday Habits: descripción
  ///
  /// In es, this message translates to:
  /// **'Completa un mismo hábito 55 días'**
  String get logroDescHabitosRacha55;

  /// Logro de Norday Habits: descripción
  ///
  /// In es, this message translates to:
  /// **'Completa un mismo hábito 60 días'**
  String get logroDescHabitosRacha60;

  /// Logro de Norday Habits: descripción
  ///
  /// In es, this message translates to:
  /// **'Completa un mismo hábito 65 días'**
  String get logroDescHabitosRacha65;

  /// Logro de Norday Habits: descripción
  ///
  /// In es, this message translates to:
  /// **'Completa un mismo hábito 70 días'**
  String get logroDescHabitosRacha70;

  /// Logro de Norday Habits: descripción
  ///
  /// In es, this message translates to:
  /// **'Completa un mismo hábito 75 días'**
  String get logroDescHabitosRacha75;

  /// Logro de Norday Habits: descripción
  ///
  /// In es, this message translates to:
  /// **'Completa un mismo hábito 80 días'**
  String get logroDescHabitosRacha80;

  /// Logro de Norday Habits: descripción
  ///
  /// In es, this message translates to:
  /// **'Completa un mismo hábito 85 días'**
  String get logroDescHabitosRacha85;

  /// Logro de Norday Habits: descripción
  ///
  /// In es, this message translates to:
  /// **'Completa un mismo hábito 90 días'**
  String get logroDescHabitosRacha90;

  /// Logro de Norday Habits: descripción
  ///
  /// In es, this message translates to:
  /// **'Completa un mismo hábito 100 días'**
  String get logroDescHabitosRacha100;

  /// Logro de Norday Habits: descripción
  ///
  /// In es, this message translates to:
  /// **'Completa un mismo hábito 150 días'**
  String get logroDescHabitosRacha150;

  /// Logro de Norday Habits: descripción
  ///
  /// In es, this message translates to:
  /// **'Completa un mismo hábito 200 días'**
  String get logroDescHabitosRacha200;

  /// Logro de Norday Habits: descripción
  ///
  /// In es, this message translates to:
  /// **'Completa un mismo hábito 250 días'**
  String get logroDescHabitosRacha250;

  /// Logro de Norday Habits: descripción
  ///
  /// In es, this message translates to:
  /// **'Completa un mismo hábito 300 días'**
  String get logroDescHabitosRacha300;

  /// Logro de Norday Habits: descripción
  ///
  /// In es, this message translates to:
  /// **'Completa un mismo hábito 365 días'**
  String get logroDescHabitosRacha365;

  /// Logro de Norday Habits: descripción
  ///
  /// In es, this message translates to:
  /// **'Ten 3 hábitos activos a la vez'**
  String get logroDescHabitosHabitosActivos3;

  /// Logro de Norday Habits: descripción
  ///
  /// In es, this message translates to:
  /// **'Ten 5 hábitos activos a la vez'**
  String get logroDescHabitosHabitosActivos5;

  /// Logro de Norday Habits: descripción
  ///
  /// In es, this message translates to:
  /// **'Alcanza 100 registros completados en total'**
  String get logroDescHabitosRegistros100;

  /// Logro de Norday Habits: descripción
  ///
  /// In es, this message translates to:
  /// **'Alcanza 500 registros completados en total'**
  String get logroDescHabitosRegistros500;

  /// Logro de Norday Habits: descripción
  ///
  /// In es, this message translates to:
  /// **'Alcanza 1000 registros completados en total'**
  String get logroDescHabitosRegistros1000;

  /// Logro de Norday Habits: descripción
  ///
  /// In es, this message translates to:
  /// **'Usa 3 categorías distintas en tus hábitos'**
  String get logroDescHabitosCategorias3;

  /// Logro de Norday Habits: descripción
  ///
  /// In es, this message translates to:
  /// **'Usa 5 categorías distintas'**
  String get logroDescHabitosCategorias5;

  /// Logro de Norday Habits: descripción
  ///
  /// In es, this message translates to:
  /// **'Añade una nota a un registro'**
  String get logroDescHabitosPrimeraNota;

  /// Logro de Norday Habits: descripción
  ///
  /// In es, this message translates to:
  /// **'Lleva un hábito a «Buen ritmo»'**
  String get logroDescHabitosRitmoBueno;

  /// Logro de Norday Habits: descripción
  ///
  /// In es, this message translates to:
  /// **'Lleva un hábito a «Gran ritmo»'**
  String get logroDescHabitosRitmoFuerte;

  /// Logro de Norday Habits: descripción
  ///
  /// In es, this message translates to:
  /// **'Lleva un hábito a «Imparable»'**
  String get logroDescHabitosRitmoImparable;

  /// Logro de Norday Habits: descripción
  ///
  /// In es, this message translates to:
  /// **'Lleva tu ritmo general a «Gran ritmo»'**
  String get logroDescHabitosRitmoGeneralFuerte;

  /// Logro de Norday Habits: descripción
  ///
  /// In es, this message translates to:
  /// **'Ten tres hábitos o más, todos en «Buen ritmo» o por encima'**
  String get logroDescHabitosRitmoTodos;

  /// Logro de Norday Habits: descripción
  ///
  /// In es, this message translates to:
  /// **'Sube un hábito de «Retomando» a «Buen ritmo» en una semana'**
  String get logroDescHabitosRitmoVuelta;

  /// Logro de Norday Focus: nombre
  ///
  /// In es, this message translates to:
  /// **'Primer foco'**
  String get logroEnfoquePrimeraSesion;

  /// Logro de Norday Focus: nombre
  ///
  /// In es, this message translates to:
  /// **'Día de enfoque'**
  String get logroEnfoqueDia;

  /// Logro de Norday Focus: nombre
  ///
  /// In es, this message translates to:
  /// **'Minutos con destino'**
  String get logroEnfoqueConDestino;

  /// Logro de Norday Focus: nombre
  ///
  /// In es, this message translates to:
  /// **'Tres días'**
  String get logroEnfoqueDias3;

  /// Logro de Norday Focus: nombre
  ///
  /// In es, this message translates to:
  /// **'Una semana de foco'**
  String get logroEnfoqueDias7;

  /// Logro de Norday Focus: nombre
  ///
  /// In es, this message translates to:
  /// **'Un mes de foco'**
  String get logroEnfoqueDias30;

  /// Logro de Norday Focus: nombre
  ///
  /// In es, this message translates to:
  /// **'Cien días'**
  String get logroEnfoqueDias100;

  /// Logro de Norday Focus: nombre
  ///
  /// In es, this message translates to:
  /// **'Tres seguidos'**
  String get logroEnfoqueRacha3;

  /// Logro de Norday Focus: nombre
  ///
  /// In es, this message translates to:
  /// **'Siete seguidos'**
  String get logroEnfoqueRacha7;

  /// Logro de Norday Focus: nombre
  ///
  /// In es, this message translates to:
  /// **'Treinta seguidos'**
  String get logroEnfoqueRacha30;

  /// Logro de Norday Focus: nombre
  ///
  /// In es, this message translates to:
  /// **'Cinco horas'**
  String get logroEnfoqueHoras5;

  /// Logro de Norday Focus: nombre
  ///
  /// In es, this message translates to:
  /// **'Veinticinco horas'**
  String get logroEnfoqueHoras25;

  /// Logro de Norday Focus: nombre
  ///
  /// In es, this message translates to:
  /// **'Cien horas'**
  String get logroEnfoqueHoras100;

  /// Logro de Norday Focus: nombre
  ///
  /// In es, this message translates to:
  /// **'Quinientas horas'**
  String get logroEnfoqueHoras500;

  /// Logro de Norday Focus: nombre
  ///
  /// In es, this message translates to:
  /// **'Una hora seguida'**
  String get logroEnfoqueSesion60;

  /// Logro de Norday Focus: nombre
  ///
  /// In es, this message translates to:
  /// **'Maratón'**
  String get logroEnfoqueSesion120;

  /// Logro de Norday Focus: nombre
  ///
  /// In es, this message translates to:
  /// **'Cuatro seguidas'**
  String get logroEnfoqueCuatro;

  /// Logro de Norday Focus: nombre
  ///
  /// In es, this message translates to:
  /// **'Sin rendirse'**
  String get logroEnfoqueSinRendirse;

  /// Logro de Norday Focus: nombre
  ///
  /// In es, this message translates to:
  /// **'Al máximo'**
  String get logroEnfoqueTope;

  /// Logro de Norday Focus: nombre
  ///
  /// In es, this message translates to:
  /// **'A primera hora'**
  String get logroEnfoqueManana;

  /// Logro de Norday Focus: nombre
  ///
  /// In es, this message translates to:
  /// **'Turno de noche'**
  String get logroEnfoqueNoche;

  /// Logro de Norday Focus: descripción
  ///
  /// In es, this message translates to:
  /// **'Termina tu primera sesión de concentración'**
  String get logroDescEnfoquePrimeraSesion;

  /// Logro de Norday Focus: descripción
  ///
  /// In es, this message translates to:
  /// **'Llega a 50 minutos de concentración en un día'**
  String get logroDescEnfoqueDia;

  /// Logro de Norday Focus: descripción
  ///
  /// In es, this message translates to:
  /// **'Envía una sesión a un hábito de Norday Habits'**
  String get logroDescEnfoqueConDestino;

  /// Logro de Norday Focus: descripción
  ///
  /// In es, this message translates to:
  /// **'Concéntrate 3 días distintos'**
  String get logroDescEnfoqueDias3;

  /// Logro de Norday Focus: descripción
  ///
  /// In es, this message translates to:
  /// **'Concéntrate 7 días distintos'**
  String get logroDescEnfoqueDias7;

  /// Logro de Norday Focus: descripción
  ///
  /// In es, this message translates to:
  /// **'Concéntrate 30 días distintos'**
  String get logroDescEnfoqueDias30;

  /// Logro de Norday Focus: descripción
  ///
  /// In es, this message translates to:
  /// **'Concéntrate 100 días distintos'**
  String get logroDescEnfoqueDias100;

  /// Logro de Norday Focus: descripción
  ///
  /// In es, this message translates to:
  /// **'Concéntrate 3 días seguidos'**
  String get logroDescEnfoqueRacha3;

  /// Logro de Norday Focus: descripción
  ///
  /// In es, this message translates to:
  /// **'Concéntrate 7 días seguidos'**
  String get logroDescEnfoqueRacha7;

  /// Logro de Norday Focus: descripción
  ///
  /// In es, this message translates to:
  /// **'Concéntrate 30 días seguidos'**
  String get logroDescEnfoqueRacha30;

  /// Logro de Norday Focus: descripción
  ///
  /// In es, this message translates to:
  /// **'Suma 5 horas de concentración'**
  String get logroDescEnfoqueHoras5;

  /// Logro de Norday Focus: descripción
  ///
  /// In es, this message translates to:
  /// **'Suma 25 horas de concentración'**
  String get logroDescEnfoqueHoras25;

  /// Logro de Norday Focus: descripción
  ///
  /// In es, this message translates to:
  /// **'Suma 100 horas de concentración'**
  String get logroDescEnfoqueHoras100;

  /// Logro de Norday Focus: descripción
  ///
  /// In es, this message translates to:
  /// **'Suma 500 horas de concentración'**
  String get logroDescEnfoqueHoras500;

  /// Logro de Norday Focus: descripción
  ///
  /// In es, this message translates to:
  /// **'Completa una sesión de 60 minutos o más'**
  String get logroDescEnfoqueSesion60;

  /// Logro de Norday Focus: descripción
  ///
  /// In es, this message translates to:
  /// **'Completa una sesión de 120 minutos'**
  String get logroDescEnfoqueSesion120;

  /// Logro de Norday Focus: descripción
  ///
  /// In es, this message translates to:
  /// **'Completa 4 sesiones en un día'**
  String get logroDescEnfoqueCuatro;

  /// Logro de Norday Focus: descripción
  ///
  /// In es, this message translates to:
  /// **'Haz 10 sesiones seguidas sin perder ninguna'**
  String get logroDescEnfoqueSinRendirse;

  /// Logro de Norday Focus: descripción
  ///
  /// In es, this message translates to:
  /// **'Llega al tope de monedas de las sesiones en un día'**
  String get logroDescEnfoqueTope;

  /// Logro de Norday Focus: descripción
  ///
  /// In es, this message translates to:
  /// **'Empieza una sesión antes de las 8:00'**
  String get logroDescEnfoqueManana;

  /// Logro de Norday Focus: descripción
  ///
  /// In es, this message translates to:
  /// **'Empieza una sesión a las 22:00 o más tarde'**
  String get logroDescEnfoqueNoche;

  /// Etiqueta de un logro de Norday Habits
  ///
  /// In es, this message translates to:
  /// **'Habits'**
  String get logroOrigenHabits;

  /// Etiqueta de un logro de Norday Focus
  ///
  /// In es, this message translates to:
  /// **'Focus'**
  String get logroOrigenFocus;

  /// Etiqueta de un logro de Norday Conocimiento
  ///
  /// In es, this message translates to:
  /// **'Conocimiento'**
  String get logroOrigenConocimiento;

  /// Título del aviso de la primera vez que Nori estrena su cuarto, en la hoja de Nori
  ///
  /// In es, this message translates to:
  /// **'¡Nori estrena cuarto!'**
  String get cuartoAvisoTitulo;

  /// Texto del aviso del cuarto nuevo: explica Decorar y la tienda
  ///
  /// In es, this message translates to:
  /// **'Ya tiene lo básico para empezar. Con Decorar puedes cambiar cada pieza, como la cama o la ventana, y en la tienda hay cosas nuevas.'**
  String get cuartoAvisoTexto;

  /// Botón secundario de las tarjetas de novedad
  ///
  /// In es, this message translates to:
  /// **'Ahora no'**
  String get novedadAhoraNo;

  /// Botón del aviso del cuarto nuevo: cierra el aviso
  ///
  /// In es, this message translates to:
  /// **'¡A verlo!'**
  String get cuartoAvisoBoton;

  /// Etiqueta para el lector de pantalla del área de Nori en el cuarto: al tocarla sale la burbuja con su ánimo
  ///
  /// In es, this message translates to:
  /// **'Nori: cómo está'**
  String get cuartoTocarNori;

  /// Texto del error del cuarto de Nori cuando no cargan sus datos, encima de «Reintentar»
  ///
  /// In es, this message translates to:
  /// **'No se ha podido abrir el cuarto de Nori.'**
  String get cuartoError;

  /// Estado de un objeto: lo que está puesto
  ///
  /// In es, this message translates to:
  /// **'Equipado'**
  String get objetoEquipado;

  /// Estado de un objeto: lo que se prueba sin tenerlo
  ///
  /// In es, this message translates to:
  /// **'Probando'**
  String get objetoProbando;

  /// Estado de un objeto: lo que tienes sin ponerlo
  ///
  /// In es, this message translates to:
  /// **'Tuyo'**
  String get objetoTuyo;

  /// Cantidad de algo que se gasta: ×2
  ///
  /// In es, this message translates to:
  /// **'×{n}'**
  String objetoPor(int n);

  /// Estado de un objeto del que tienes varios
  ///
  /// In es, this message translates to:
  /// **'Tienes {n}'**
  String objetoTienes(int n);

  /// Estado de un objeto a la venta: el precio
  ///
  /// In es, this message translates to:
  /// **'{n, plural, =1{1 moneda} other{{n} monedas}}'**
  String objetoPrecio(int n);

  /// Estado de un objeto a la venta sin precio
  ///
  /// In es, this message translates to:
  /// **'Gratis'**
  String get objetoGratis;

  /// Estado de un objeto que no llega el saldo
  ///
  /// In es, this message translates to:
  /// **'{n, plural, =1{Te falta 1 moneda} other{Te faltan {n} monedas}}'**
  String objetoTeFaltan(int n);

  /// Texto del botón de precio apagado: lo que falta, junto al icono de monedas
  ///
  /// In es, this message translates to:
  /// **'Te faltan {n}'**
  String objetoTeFaltanCorto(int n);

  /// Lectura del botón de precio para TalkBack, con el precio ya dicho en palabras
  ///
  /// In es, this message translates to:
  /// **'Comprar por {precio}'**
  String objetoComprarPor(String precio);

  /// Lectura del botón de precio para TalkBack cuando es gratis
  ///
  /// In es, this message translates to:
  /// **'Conseguir gratis'**
  String get objetoConseguirGratis;

  /// El estado de un objeto de temporada, con su fecha límite
  ///
  /// In es, this message translates to:
  /// **'{texto} · hasta el {fecha}'**
  String objetoConFecha(String texto, String fecha);

  /// Estado de la tarjeta que quita lo que hay en el sitio
  ///
  /// In es, this message translates to:
  /// **'Nada'**
  String get objetoNada;

  /// Bienvenida: botón con contorno que abre el login de siempre
  ///
  /// In es, this message translates to:
  /// **'Entrar con mi correo'**
  String get bienvenidaEntrarCorreo;

  /// Bienvenida: enlace que entra como invitado
  ///
  /// In es, this message translates to:
  /// **'Empezar sin cuenta'**
  String get bienvenidaSinCuenta;

  /// Bienvenida: nota bajo «Empezar sin cuenta»
  ///
  /// In es, this message translates to:
  /// **'Podrás guardar a Nori cuando quieras'**
  String get bienvenidaSinCuentaNota;

  /// Lector de pantalla del aro del cronómetro (hacia arriba): minutos enteros que lleva la sesión
  ///
  /// In es, this message translates to:
  /// **'{minutos, plural, =1{Llevas 1 minuto} other{Llevas {minutos} minutos}}'**
  String aroHaciaArribaEtiqueta(int minutos);

  /// Nombre de la categoría de serie CAT_SALUD (el mismo que en Norday Habits)
  ///
  /// In es, this message translates to:
  /// **'Salud'**
  String get catSalud;

  /// Nombre de la categoría de serie CAT_DEPORTE (el mismo que en Norday Habits)
  ///
  /// In es, this message translates to:
  /// **'Deporte'**
  String get catDeporte;

  /// Nombre de la categoría de serie CAT_ALIMENTACION (el mismo que en Norday Habits)
  ///
  /// In es, this message translates to:
  /// **'Alimentación'**
  String get catAlimentacion;

  /// Nombre de la categoría de serie CAT_MENTE (el mismo que en Norday Habits)
  ///
  /// In es, this message translates to:
  /// **'Mente'**
  String get catMente;

  /// Nombre de la categoría de serie CAT_TRABAJO (el mismo que en Norday Habits)
  ///
  /// In es, this message translates to:
  /// **'Trabajo'**
  String get catTrabajo;

  /// Nombre de la categoría de serie CAT_ESTUDIO (el mismo que en Norday Habits)
  ///
  /// In es, this message translates to:
  /// **'Estudio'**
  String get catEstudio;

  /// Nombre de la categoría de serie CAT_FINANZAS (el mismo que en Norday Habits)
  ///
  /// In es, this message translates to:
  /// **'Finanzas'**
  String get catFinanzas;

  /// Nombre de la categoría de serie CAT_SOCIAL (el mismo que en Norday Habits)
  ///
  /// In es, this message translates to:
  /// **'Social'**
  String get catSocial;

  /// Nombre de la categoría de serie CAT_CREATIVIDAD (el mismo que en Norday Habits)
  ///
  /// In es, this message translates to:
  /// **'Creatividad'**
  String get catCreatividad;

  /// Nombre de la categoría de serie CAT_SUENO (el mismo que en Norday Habits)
  ///
  /// In es, this message translates to:
  /// **'Sueño'**
  String get catSueno;

  /// «¿Cómo nos conociste?» (D-132): la pregunta, la dice Nori
  ///
  /// In es, this message translates to:
  /// **'¿Cómo me has encontrado?'**
  String get comoNosConocisteTitulo;

  /// «¿Cómo nos conociste?» (D-132): la opción Instagram (código del backend en ComoNosConociste.opciones)
  ///
  /// In es, this message translates to:
  /// **'Instagram'**
  String get comoNosConocisteInstagram;

  /// «¿Cómo nos conociste?» (D-132): la opción Tiktok (código del backend en ComoNosConociste.opciones)
  ///
  /// In es, this message translates to:
  /// **'TikTok'**
  String get comoNosConocisteTiktok;

  /// «¿Cómo nos conociste?» (D-132): la opción Youtube (código del backend en ComoNosConociste.opciones)
  ///
  /// In es, this message translates to:
  /// **'YouTube'**
  String get comoNosConocisteYoutube;

  /// «¿Cómo nos conociste?» (D-132): la opción Threads (código del backend en ComoNosConociste.opciones)
  ///
  /// In es, this message translates to:
  /// **'Threads'**
  String get comoNosConocisteThreads;

  /// «¿Cómo nos conociste?» (D-132): la opción Pinterest (código del backend en ComoNosConociste.opciones)
  ///
  /// In es, this message translates to:
  /// **'Pinterest'**
  String get comoNosConocistePinterest;

  /// «¿Cómo nos conociste?» (D-132): la opción GooglePlay (código del backend en ComoNosConociste.opciones)
  ///
  /// In es, this message translates to:
  /// **'Buscando en Google Play'**
  String get comoNosConocisteGooglePlay;

  /// «¿Cómo nos conociste?» (D-132): la opción Recomendacion (código del backend en ComoNosConociste.opciones)
  ///
  /// In es, this message translates to:
  /// **'Me lo recomendó alguien'**
  String get comoNosConocisteRecomendacion;

  /// «¿Cómo nos conociste?» (D-132): la opción Linkedin (código del backend en ComoNosConociste.opciones)
  ///
  /// In es, this message translates to:
  /// **'LinkedIn'**
  String get comoNosConocisteLinkedin;

  /// «¿Cómo nos conociste?» (D-132): la opción Otro (código del backend en ComoNosConociste.opciones)
  ///
  /// In es, this message translates to:
  /// **'Otro'**
  String get comoNosConocisteOtro;

  /// «¿Cómo nos conociste?»: el enlace de abajo, que cierra sin elegir (se guarda como saltado)
  ///
  /// In es, this message translates to:
  /// **'Saltar'**
  String get comoNosConocisteSaltar;
}

class _NordayCoreLocalizationsDelegate
    extends LocalizationsDelegate<NordayCoreLocalizations> {
  const _NordayCoreLocalizationsDelegate();

  @override
  Future<NordayCoreLocalizations> load(Locale locale) {
    return SynchronousFuture<NordayCoreLocalizations>(
      lookupNordayCoreLocalizations(locale),
    );
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'es', 'pt'].contains(locale.languageCode);

  @override
  bool shouldReload(_NordayCoreLocalizationsDelegate old) => false;
}

NordayCoreLocalizations lookupNordayCoreLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return NordayCoreLocalizationsEn();
    case 'es':
      return NordayCoreLocalizationsEs();
    case 'pt':
      return NordayCoreLocalizationsPt();
  }

  throw FlutterError(
    'NordayCoreLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
