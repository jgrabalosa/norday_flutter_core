// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'norday_core_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class NordayCoreLocalizationsEn extends NordayCoreLocalizations {
  NordayCoreLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get hojaNada => 'None';

  @override
  String get hojaMasEnTienda => 'More in the shop';

  @override
  String get hojaComprarComida => 'Buy food';

  @override
  String get hojaComprar => 'Buy';

  @override
  String get hojaTienda => 'Shop';

  @override
  String get hojaSinComida => 'You\'re out of food. There\'s more in the shop.';

  @override
  String get hojaComida => 'Food';

  @override
  String get hojaComprarMas => 'Buy more';

  @override
  String get hojaEnUso => 'In use';

  @override
  String get hojaLoTienes => 'You have it';

  @override
  String get hojaNuevo => 'New';

  @override
  String get hojaDejar => 'Leave it';

  @override
  String get hojaComprarPoner => 'Buy and put on';

  @override
  String hojaPrecio(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n coins',
      one: '1 coin',
    );
    return '$_temp0';
  }

  @override
  String hojaTienes(int n) {
    return 'You have $n';
  }

  @override
  String hojaPruebaPrecio(String nombre, int precio) {
    String _temp0 = intl.Intl.pluralLogic(
      precio,
      locale: localeName,
      other: '$precio coins',
      one: '1 coin',
    );
    return '$nombre · $_temp0';
  }

  @override
  String hojaPruebaQuedarian(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'You would have $n coins left',
      one: 'You would have 1 coin left',
    );
    return '$_temp0';
  }

  @override
  String get casillaAlfombra => 'Rug';

  @override
  String get casillaPlanta => 'Plant';

  @override
  String get casillaLamparaLeer => 'Reading lamp';

  @override
  String get casillaCama => 'Bed';

  @override
  String get casillaMesilla => 'Nightstand';

  @override
  String get casillaDespertador => 'Alarm clock';

  @override
  String get casillaLibreria => 'Bookcase';

  @override
  String get casillaSillon => 'Armchair';

  @override
  String get casillaLamparaTecho => 'Ceiling lamp';

  @override
  String get casillaVentana => 'Window';

  @override
  String get casillaCortina => 'Curtain';

  @override
  String get casillaPared => 'Wall';

  @override
  String get casillaSuelo => 'Floor';

  @override
  String get casillaTecho => 'Ceiling';

  @override
  String get casaProbando => 'Trying on';

  @override
  String get prodFondoAtardecer => 'Sunset';

  @override
  String get prodFondoLluvia => 'Rain';

  @override
  String get prodDescFondoAtardecer => 'The sky turns orange behind the house.';

  @override
  String get prodDescFondoLluvia =>
      'It\'s raining outside; inside, Nori is cosy.';

  @override
  String get prodObjetoAlfombraRedonda => 'Round rug';

  @override
  String get prodDescObjetoAlfombraRedonda =>
      'Round and fluffy: the first gift for the house.';

  @override
  String get prodObjetoCojinGrande => 'Big cushion';

  @override
  String get prodDescObjetoCojinGrande =>
      'Perfect for sinking into all afternoon.';

  @override
  String get prodObjetoEsteraHojas => 'Leaf mat';

  @override
  String get prodDescObjetoEsteraHojas =>
      'Woven from leaves; it smells of the countryside.';

  @override
  String get prodObjetoMonstera => 'Potted monstera';

  @override
  String get prodDescObjetoMonstera => 'Big leaves with holes. Nori waters it.';

  @override
  String get prodObjetoBonsai => 'Bonsai';

  @override
  String get prodDescObjetoBonsai => 'A little tree that asks for patience.';

  @override
  String get prodObjetoGirasol => 'Potted sunflower';

  @override
  String get prodDescObjetoGirasol => 'Always facing the light, like Nori.';

  @override
  String get prodObjetoLamparaPie => 'Floor lamp';

  @override
  String get prodDescObjetoLamparaPie => 'Warm light for reading next to Nori.';

  @override
  String get prodObjetoPilaLibros => 'Stack of books';

  @override
  String get prodDescObjetoPilaLibros =>
      'The ones Nori has read and the ones he will.';

  @override
  String get prodObjetoFarolillo => 'Paper lantern';

  @override
  String get prodDescObjetoFarolillo => 'A little paper light for the nights.';

  @override
  String get prodObjetoBanderines => 'Bunting';

  @override
  String get prodDescObjetoBanderines =>
      'Colourful, so every day feels like a party.';

  @override
  String get prodObjetoLucesInvierno => 'Winter lights';

  @override
  String get prodDescObjetoLucesInvierno =>
      'A string of lights for the short days.';

  @override
  String get casaComer => 'Feed';

  @override
  String get casaCompartir => 'Share';

  @override
  String get casaVestir => 'Dress';

  @override
  String get casaNecesitaMesilla => 'Needs a bedside table';

  @override
  String get casaIrAMesilla => 'Go to Bedside table';

  @override
  String get casaDecorar => 'Decorate';

  @override
  String get momentoVerHabitos => 'See my habits';

  @override
  String get momentoLuego => 'Later';

  @override
  String get momentoSinHabitos => 'No habits today. Nori is resting with you.';

  @override
  String get momentoCieloSinEmpezar =>
      'Nori is gazing at the sky: today\'s constellation is still dark.';

  @override
  String momentoCieloMedias(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Nori has counted the stars in your constellation: $n to go!',
      one: 'Nori has counted the stars in your constellation: just one to go!',
    );
    return '$_temp0';
  }

  @override
  String get momentoCieloCompleta =>
      'Constellation complete! Nori can\'t stop looking at it.';

  @override
  String get momentoCiudadSinEmpezar =>
      'Nori is waiting at the window: the city is still dark.';

  @override
  String momentoCiudadMedias(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Nori saw another window light up. $n to go!',
      one: 'Nori saw another window light up. Just one to go!',
    );
    return '$_temp0';
  }

  @override
  String get momentoCiudadCompleta =>
      'The whole city is lit up! Nori is over the moon.';

  @override
  String get momentoRamoSinEmpezar =>
      'Nori has the vase ready for today\'s bouquet.';

  @override
  String momentoRamoMedias(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Nori has added another flower to the bouquet. $n to go!',
      one: 'Nori has added another flower to the bouquet. Just one to go!',
    );
    return '$_temp0';
  }

  @override
  String get momentoRamoCompleta =>
      'Bouquet complete! Nori has put it in the window.';

  @override
  String get appTitulo => 'Norday';

  @override
  String get idioma => 'Language';

  @override
  String get zonaHoraria => 'Time zone';

  @override
  String get preferencias => 'Preferences';

  @override
  String get idiomaEs => 'Spanish';

  @override
  String get idiomaEn => 'English';

  @override
  String get idiomaPt => 'Portuguese';

  @override
  String get guardar => 'Save';

  @override
  String get cancelar => 'Cancel';

  @override
  String get menuCerrarSesionTitulo => 'Log out?';

  @override
  String get menuCerrarSesionAccion => 'Log out';

  @override
  String get zonaDetectada => 'Detected from your device';

  @override
  String get logroBienvenido => 'Welcome';

  @override
  String get logroLoginGoogle => 'Connected with Google';

  @override
  String get logroPrimerosPasos => 'First steps';

  @override
  String get logroInteraccionResena => 'Your opinion counts';

  @override
  String get logroIdentidadProfundidad => 'Under the stars';

  @override
  String get logroIdentidadNeotokyoPlus => 'Neon lights';

  @override
  String get logroIdentidadDulce => 'With love';

  @override
  String get logroMascotaCria => 'Out of the shell';

  @override
  String get logroMascotaAdulto => 'Nori has grown up';

  @override
  String get prodEscudoRacha => 'Streak shield';

  @override
  String get prodComidaBasica => 'Forest berries';

  @override
  String get prodComidaAguaFresca => 'Fresh water';

  @override
  String get prodComidaChocolate => 'Hot chocolate';

  @override
  String get prodComidaTurron => 'Turrón';

  @override
  String get prodComidaAguaGas => 'Sparkling water';

  @override
  String get prodComidaMiel => 'Blossom honey';

  @override
  String get fraseComidaAguaFresca => 'So fresh! My leaves say thank you.';

  @override
  String get fraseComidaBasica =>
      'Forest berries… they taste like a walk in the woods.';

  @override
  String get fraseComidaChocolate => 'Warm inside, like a blanket.';

  @override
  String get fraseComidaTurron => 'Turrón! It already smells like Christmas.';

  @override
  String get fraseComidaAguaGas => 'Bubbles! I think… hic!';

  @override
  String get fraseComidaMiel => 'Blossom honey… you are so sweet to me.';

  @override
  String get estadoComidaHipo => 'Has the hiccups';

  @override
  String get estadoComidaMimoso => 'Cuddly';

  @override
  String comerProbadas(int n, int total) {
    return '$n of $total tried';
  }

  @override
  String comerHoyDe(int n, int max) {
    return 'Today: $n of $max';
  }

  @override
  String get comerHoyPuede => 'Today he can eat';

  @override
  String comerQuedan(int n) {
    return '$n more';
  }

  @override
  String get comerHoyListo => 'He\'s eaten enough for today';

  @override
  String get comerLibro => 'The food book';

  @override
  String get pistaCuarto =>
      'This is Nori\'s room. Use these buttons to feed him, dress him and decorate his room.';

  @override
  String get pistaPrimeraComida =>
      'His first meal! Every new food goes into his food book.';

  @override
  String get preferenciasSubtitulo => 'Language and time zone';

  @override
  String get sonido => 'Sound';

  @override
  String get avisosApp => 'Norday notices';

  @override
  String get avisosAppAyuda =>
      'At most two a week: when you haven\'t dropped by in days or a week is left half done. Your reminders don\'t change.';

  @override
  String get avisosAppErrorGuardar => 'Couldn\'t save the change. Try again.';

  @override
  String get cambiarZona => 'Change time zone';

  @override
  String get buscarZona => 'Search zone';

  @override
  String get sinResultados => 'No results';

  @override
  String get preferenciasGuardadas => 'Preferences updated';

  @override
  String get comunCerrar => 'Close';

  @override
  String get comunContinuar => 'Continue';

  @override
  String get mascotaTitulo => 'Pet';

  @override
  String get mascotaFaseHuevo => 'Egg';

  @override
  String get mascotaFaseCria => 'Hatchling';

  @override
  String get mascotaFaseAdulto => 'Adult';

  @override
  String get mascotaPonleNombre => 'Give him a name';

  @override
  String get mascotaHintNombre => 'Your pet\'s name';

  @override
  String get mascotaErrorNombre => 'Couldn\'t save the name. Please try again.';

  @override
  String get mascotaAlimentar => 'Feed';

  @override
  String get mascotaCompartir => 'Share Nori';

  @override
  String get mascotaErrorAlimentar =>
      'Couldn\'t feed your pet. Please try again.';

  @override
  String mascotaLleno(int n) {
    return 'Nori\'s full! He\'s eaten $n times today and can\'t fit in another berry. More tomorrow!';
  }

  @override
  String get cuartoBarraMostrarNivel => 'Show level';

  @override
  String get cuartoBarraOcultarNivel => 'Hide level';

  @override
  String get cuartoBarraNori => 'Nori';

  @override
  String mascotaNivel(int n) {
    return 'Level $n';
  }

  @override
  String mascotaXp(int actual, int total) {
    return '$actual/$total XP';
  }

  @override
  String mascotaContexto(String fase, int nivel, String animo) {
    return '$fase · Level $nivel · $animo';
  }

  @override
  String get mascotaAnimoHuevo => 'about to hatch';

  @override
  String get mascotaAnimoFeliz => 'happy with you';

  @override
  String get mascotaAnimoAtencion => 'taking a nap';

  @override
  String get mascotaAnimoTriste => 'waiting for you';

  @override
  String get mascotaAnimoTranquila => 'nothing new';

  @override
  String get mascotaAnimoExultante => 'beaming';

  @override
  String mascotaSubidaNivel(int n) {
    return 'Level $n!';
  }

  @override
  String get plantillaBeberAgua => 'Drink water';

  @override
  String detLogrosDe(int n, int total) {
    return '$n of $total achievements';
  }

  @override
  String get perfilTitulo => 'My account';

  @override
  String get perfilAvatarSemantica => 'Your Nori';

  @override
  String get perfilActualizado => 'Profile updated ✅';

  @override
  String get perfilErrorGuardar =>
      'Couldn\'t save your profile. Please try again.';

  @override
  String get perfilPassActualizada => 'Password updated ✅';

  @override
  String get perfilErrorPass =>
      'Couldn\'t change your password. Check the details and try again.';

  @override
  String get perfilErrorCorreo =>
      'The email couldn\'t be changed. Check your password, or that email may already have an account.';

  @override
  String get verContrasena => 'Show password';

  @override
  String get ocultarContrasena => 'Hide password';

  @override
  String valEstrellas(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n stars',
      one: '1 star',
    );
    return '$_temp0';
  }

  @override
  String get perfilErrorEliminar =>
      'Couldn\'t delete your account. Please try again.';

  @override
  String get perfilEliminarTitulo => 'Delete your account?';

  @override
  String get perfilEliminarCuerpo =>
      'Your Norday account and everything it holds in each of its apps will be gone for good: your progress, achievements and coins.\n\nThis can\'t be undone.';

  @override
  String get perfilUltimaConfirmacion => 'Last confirmation';

  @override
  String get perfilUltimaConfirmacionCuerpo =>
      'Are you absolutely sure? Your account and all your data will be permanently deleted.';

  @override
  String get perfilNoVolver => 'No, go back';

  @override
  String get perfilSiEliminar => 'Yes, delete my account';

  @override
  String get perfilLabelNombre => 'Name';

  @override
  String get perfilLabelUsuario => 'Username';

  @override
  String get perfilLabelEmail => 'Email';

  @override
  String get perfilNombreVacio => 'Name can\'t be empty';

  @override
  String get perfilUsuarioVacio => 'Username can\'t be empty';

  @override
  String get perfilEmailVacio => 'Email can\'t be empty';

  @override
  String get perfilEmailInvalido => 'Enter a valid email';

  @override
  String get perfilGestionadoGoogle => 'Managed by your Google account';

  @override
  String get perfilGuardarCambios => 'Save changes';

  @override
  String get perfilPassActual => 'Current password';

  @override
  String get perfilPassNueva => 'New password';

  @override
  String get perfilPassActualVacia => 'Enter your current password';

  @override
  String get perfilPassNuevaVacia => 'Enter the new password';

  @override
  String get perfilMinimo8 => 'At least 8 characters';

  @override
  String get perfilCambiarPass => 'Change password';

  @override
  String get perfilZonaPeligro => 'Danger zone';

  @override
  String get perfilEliminarCuenta => 'Delete my account';

  @override
  String get perfilPoliticaPrivacidad => 'Privacy policy';

  @override
  String get perfilPrivacidadNoAbre => 'Couldn\'t open the browser.';

  @override
  String get loginTagline => 'A little every day, your way';

  @override
  String get loginIniciarSesion => 'Log in';

  @override
  String get loginRegistrarse => 'Sign up';

  @override
  String get loginCrearCuenta => 'Create account';

  @override
  String get loginContinuarGoogle => 'Continue with Google';

  @override
  String get loginO => 'or';

  @override
  String get loginLabelContrasena => 'Password';

  @override
  String get loginOlvidasteContrasena => 'Forgot your password?';

  @override
  String get loginError =>
      'Something went wrong. Check your details and try again.';

  @override
  String get loginCancelado => 'Sign-in wasn\'t completed. Please try again.';

  @override
  String get guardaTitulo => 'Keep Nori safe';

  @override
  String get guardaTexto =>
      'Right now Nori and your habits are only on this phone. Sign in with Google and they are saved to your account: if you switch phones or delete the app, they are still there.';

  @override
  String get guardaConGoogle => 'Save with Google';

  @override
  String get guardaConCorreo => 'I prefer to use my email';

  @override
  String get guardaGuardar => 'Save';

  @override
  String get guardaMasTarde => 'Later';

  @override
  String get guardaAvisoGuardada => 'Nori is safe in your account';

  @override
  String get guardaCorreoOcupadoTitulo => 'That email already has an account';

  @override
  String get guardaCorreoOcupadoTexto =>
      'Sign in to it and what you\'ve done here without an account moves to your account.';

  @override
  String get guardaUsarOtro => 'Use another email';

  @override
  String get guardaEntrarYTraer => 'Sign in and bring what\'s here';

  @override
  String get guardaJuntarGoogleNota =>
      'Did you create that account with Google?';

  @override
  String get guardaJuntarConGoogle => 'Continue with Google';

  @override
  String get recTitulo => 'Reset password';

  @override
  String get recIntro =>
      'Enter your account email and we\'ll send you a code to reset your password.';

  @override
  String get recCodigoEnviado =>
      'Check your inbox. If the email is registered, we\'ve sent you a 6-digit code (it expires in 15 minutes).';

  @override
  String get recLabelCodigo => '6-digit code';

  @override
  String get recEscribeEmail => 'Enter your email';

  @override
  String get recRellenaCampos => 'Fill in the code and the new password';

  @override
  String get recBotonEnviar => 'Send code';

  @override
  String get recBotonRestablecer => 'Reset password';

  @override
  String get recReenviar => 'Resend code';

  @override
  String get recRestablecida => 'Password reset ✅ You can log in now';

  @override
  String get recErrorEnviar => 'The code couldn\'t be sent. Please try again.';

  @override
  String get recError =>
      'The password couldn\'t be reset. Check the code and try again.';

  @override
  String get navHoy => 'Today';

  @override
  String get dashCompletados => 'COMPLETED';

  @override
  String get puntos => 'coins';

  @override
  String monedasGanadas(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '+$n coins',
      one: '+1 coin',
    );
    return '$_temp0';
  }

  @override
  String ganadoMonedas(int monedas) {
    return '+$monedas';
  }

  @override
  String ganadoXp(int xp) {
    return '· +$xp XP';
  }

  @override
  String ganadoPremio(int monedas, int xp) {
    String _temp0 = intl.Intl.pluralLogic(
      monedas,
      locale: localeName,
      other: '+$monedas coins · +$xp XP',
      one: '+1 coin · +$xp XP',
    );
    return '$_temp0';
  }

  @override
  String get tiendaTitulo => 'Shop';

  @override
  String get tiendaCatalogo => 'Catalogue';

  @override
  String get tiendaComprar => 'Buy';

  @override
  String get tiendaEquipar => 'Equip';

  @override
  String get tiendaEquipado => 'Equipped';

  @override
  String tiendaPrecio(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n coins',
      one: '1 coin',
    );
    return '$_temp0';
  }

  @override
  String tiendaPrecioConCantidad(int precio, int n) {
    String _temp0 = intl.Intl.pluralLogic(
      precio,
      locale: localeName,
      other: '$precio coins',
      one: '1 coin',
    );
    return '$_temp0 · you have $n';
  }

  @override
  String tiendaTeFaltan(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'You need $n more coins',
      one: 'You need 1 more coin',
    );
    return '$_temp0';
  }

  @override
  String get tiendaError => 'Something went wrong. Please try again.';

  @override
  String get tiendaPreviewNavHabitos => 'Habits';

  @override
  String get tiendaPreviewNavPerfil => 'Profile';

  @override
  String get tiendaPreviewNavNori => 'Nori';

  @override
  String get tiendaPreviewNavMenu => 'Menu';

  @override
  String get tiendaPreviewHabito2 => 'Meditate 5 min';

  @override
  String get logrosTitulo => 'Achievements';

  @override
  String logrosPorcentaje(int n) {
    return '$n%';
  }

  @override
  String logrosPuntos(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '+$n coins',
      one: '+1 coin',
    );
    return '$_temp0';
  }

  @override
  String get logrosNoriPrimero =>
      'Your achievements will go here. The first one is coming soon!';

  @override
  String logrosNoriLlevas(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'You have $n achievements.',
      one: 'You have 1 achievement.',
    );
    return '$_temp0';
  }

  @override
  String logrosNoriTeFaltan(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Just $n more for the next one!',
      one: 'Just 1 more for the next one!',
    );
    return '$_temp0';
  }

  @override
  String get logrosNoriSigue => 'Let\'s go for more!';

  @override
  String get logrosSeccionConseguido => 'Earned';

  @override
  String get logrosGrupoSemana => 'This week';

  @override
  String get logrosGrupoMes => 'This month';

  @override
  String get logrosGrupoAntes => 'Earlier';

  @override
  String logrosVerAnteriores(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Show $n older achievements',
      one: 'Show 1 older achievement',
    );
    return '$_temp0';
  }

  @override
  String logrosMetalYResto(String metal, String resto) {
    return '$metal · $resto';
  }

  @override
  String get logrosHoy => 'Today';

  @override
  String get logrosAyer => 'Yesterday';

  @override
  String logrosFechaCategoria(String fecha, String categoria) {
    return '$fecha · $categoria';
  }

  @override
  String get logrosSeccionPorConseguir => 'Still to earn';

  @override
  String get logrosSeccionSeries => 'Your series';

  @override
  String get logrosSerieDiasHabito => 'Days on one habit';

  @override
  String get logrosSerieRegistros => 'Check-ins';

  @override
  String get logrosSerieHabitosActivos => 'Active habits';

  @override
  String get logrosSerieCategorias => 'Categories';

  @override
  String get logrosSerieRitmo => 'A habit\'s rhythm';

  @override
  String get logrosSerieEnfoqueDias => 'Days with Focus';

  @override
  String get logrosSerieEnfoqueSeguidos => 'Focus days in a row';

  @override
  String get logrosSerieEnfoqueHoras => 'Focus hours';

  @override
  String get logrosSerieEnfoqueSesion => 'Longest session (min)';

  @override
  String get logrosSerieConoMemoria => 'Challenges remembered after 7 days';

  @override
  String get logrosSerieConoAciertos => 'Challenges answered right';

  @override
  String get logrosSerieConoRacha => 'Curiosity streak';

  @override
  String get logrosSerieConoDias => 'Days reading or reviewing';

  @override
  String get logrosSerieConoPildoras => 'Pills read';

  @override
  String get logrosSerieConoRutas => 'Collections completed';

  @override
  String get medallaBronce => 'bronze';

  @override
  String get medallaPlata => 'silver';

  @override
  String get medallaOro => 'gold';

  @override
  String get medallaDiamante => 'diamond';

  @override
  String get medallaConArticuloBronce => 'bronze';

  @override
  String get medallaConArticuloPlata => 'silver';

  @override
  String get medallaConArticuloOro => 'gold';

  @override
  String get medallaConArticuloDiamante => 'diamond';

  @override
  String logrosTeFaltanSiguiente(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n more for the next one',
      one: '1 more for the next one',
    );
    return '$_temp0';
  }

  @override
  String logrosTeFaltanMedalla(int n, String medalla) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n more for $medalla',
      one: '1 more for $medalla',
    );
    return '$_temp0';
  }

  @override
  String logrosSiguienteEs(String nombre, String medalla) {
    return 'Next: $nombre, $medalla';
  }

  @override
  String get logrosSerieCompleta => 'Series complete';

  @override
  String get valTitulo => 'Rating';

  @override
  String get valEditar => 'Edit rating';

  @override
  String get valComoTeSentiste => 'How did it feel?';

  @override
  String get valHintNota => 'Add a note (optional)';

  @override
  String get celLogroDesbloqueado => 'Achievement unlocked!';

  @override
  String get celGenial => 'Awesome!';

  @override
  String get celVerLogros => 'See my achievements';

  @override
  String get logroDescPrimerosPasos => 'Complete your first habit';

  @override
  String get logroDescBienvenido => 'Customize your user profile';

  @override
  String get logroDescLoginGoogle => 'Log in with your Google account';

  @override
  String get logroDescInteraccionResena =>
      'Interact with the app\'s rating on Google Play';

  @override
  String get logroDescIdentidadProfundidad => 'Get the Profundidad identity';

  @override
  String get logroDescIdentidadNeotokyoPlus => 'Get the Neotokyo+ identity';

  @override
  String get logroDescIdentidadDulce => 'Get the Dulce identity';

  @override
  String get logroDescMascotaCria => 'Your pet grows from egg to hatchling';

  @override
  String get logroDescMascotaAdulto => 'Your pet grows from hatchling to adult';

  @override
  String get prodDescEscudoRacha =>
      'Protects your streak for 1 day if you forget to complete your habit';

  @override
  String get prodDescTemaProfundidad =>
      'A space voyage among constellations, shooting stars and rockets';

  @override
  String get prodDescTemaNeotokyoPlus =>
      'Neon on black, cut corners and technical type';

  @override
  String get prodDescTemaDulce =>
      'Soft pink, pill shapes and a handwritten touch';

  @override
  String get prodDescComidaBasica =>
      'Forest berries for Nori: they feed him and give experience.';

  @override
  String get prodDescComidaAguaFresca =>
      'Fresh water for Nori: it feeds him and gives experience.';

  @override
  String get prodDescComidaChocolate =>
      'Hot chocolate for Nori: it feeds him and gives experience.';

  @override
  String get prodDescComidaTurron =>
      'Turrón for Nori: it feeds him and gives experience.';

  @override
  String get prodDescComidaAguaGas =>
      'Sparkling water for Nori: it feeds him and gives experience.';

  @override
  String get prodDescComidaMiel =>
      'Blossom honey for Nori: it feeds him and gives experience.';

  @override
  String get prodPrendaGorroLana => 'Wool hat';

  @override
  String get prodPrendaBufanda => 'Striped scarf';

  @override
  String get prodPrendaGorroNoel => 'Santa hat';

  @override
  String get prodPrendaTrajeNoel => 'Santa suit';

  @override
  String get prodDescPrendaGorroLana =>
      'For cold mornings. The sprout still peeks out.';

  @override
  String get prodDescPrendaBufanda => 'Warm, striped and fringed.';

  @override
  String get prodDescPrendaGorroNoel => 'With a pompom. It hides the sprout.';

  @override
  String get prodDescPrendaTrajeNoel =>
      'Red, with a belt and a gold buckle. Shows from the hatchling stage.';

  @override
  String get coleccionInvierno => 'Winter';

  @override
  String get coleccionNavidad => 'Christmas';

  @override
  String get coleccionBasica => 'Basic';

  @override
  String get coleccionBrote => 'Sprout';

  @override
  String get mascotaSitioCabeza => 'Head';

  @override
  String get mascotaSitioFase => 'Stage';

  @override
  String get mascotaSitioCuerpo => 'Body';

  @override
  String get vestidorTitulo => 'Wardrobe';

  @override
  String get vestidorNada => 'Nothing';

  @override
  String vestidorSeVeraCuando(String fase) {
    return 'Shows from the $fase stage';
  }

  @override
  String get tiendaSeccionNori => 'Nori';

  @override
  String tiendaHastaEl(String fecha) {
    return 'Until $fecha';
  }

  @override
  String get tiendaGratis => 'Free';

  @override
  String get tiendaTuyo => 'Yours';

  @override
  String get tiendaCompraRechazada =>
      'Couldn\'t buy it. We\'ve refreshed the shop.';

  @override
  String get aparienciaTitulo => 'Appearance';

  @override
  String get aparienciaExplicacion =>
      'Choose how your Norday looks: its colours, its fonts and Nori\'s world.';

  @override
  String get aparienciaVerTienda => 'See more identities in the shop';

  @override
  String get tiendaProbar => 'Try on';

  @override
  String get tiendaPestanaNori => 'Nori';

  @override
  String get tiendaPestanaCasa => 'Home';

  @override
  String get tiendaPestanaIdentidades => 'Identities';

  @override
  String get tiendaPestanaComida => 'Food & breaks';

  @override
  String get tiendaPestanaComidaSola => 'Food';

  @override
  String get tiendaTemporadaNovedades => 'Season & new';

  @override
  String get tiendaTemporada => 'Season';

  @override
  String get tiendaDesplegar => 'expand';

  @override
  String get tiendaPlegar => 'collapse';

  @override
  String get tiendaNuevo => 'New';

  @override
  String get tiendaInsigniaTemporada => 'Seasonal';

  @override
  String get tiendaPestanaVacia => 'Nothing for sale here right now.';

  @override
  String tiendaColeccionTuyas(int tuyas, int total) {
    return '$tuyas of $total yours';
  }

  @override
  String get tiendaColeccionEntera => 'all yours';

  @override
  String tiendaVerTodas(int n) {
    return 'See all $n';
  }

  @override
  String get tiendaFiltroTodas => 'All';

  @override
  String get tiendaPonermeloAhora => 'Put it on now';

  @override
  String get tiendaSeguirMirando => 'Keep looking';

  @override
  String get logroCatInicio => 'Getting started';

  @override
  String get logroCatConstancia => 'Consistency';

  @override
  String get logroCatVolumen => 'Volume';

  @override
  String get logroCatVariedad => 'Variety';

  @override
  String get logroCatExploracion => 'Exploration';

  @override
  String get logroCatIdentidad => 'Identity';

  @override
  String get logroCatMascota => 'Pet';

  @override
  String get logroCatRitmo => 'Pace';

  @override
  String get logroCatMemoria => 'Memory';

  @override
  String get nivelFacil => 'Easy';

  @override
  String get nivelMedio => 'Medium';

  @override
  String get nivelDificil => 'Hard';

  @override
  String logrosSubtitulo(String descripcion, String categoria, String nivel) {
    return '$descripcion\n$categoria · $nivel';
  }

  @override
  String get errorSinConexion =>
      'No connection. Check your network and try again.';

  @override
  String get errorTimeout => 'The connection took too long. Please try again.';

  @override
  String get errorServidor =>
      'The server isn\'t responding properly right now. Try again in a few minutes.';

  @override
  String get errorSesionCaducada =>
      'Your session has expired. Please sign in again.';

  @override
  String get errorRespuesta =>
      'The server returned something unexpected. Please try again.';

  @override
  String get errorGenerico => 'Something went wrong. Please try again.';

  @override
  String get loginCredenciales => 'Incorrect email or password.';

  @override
  String get identidadTitulo => 'Choose your identity';

  @override
  String get identidadSubtitulo =>
      'This is how your app will look. Swipe to see all three; the rest are available in the shop.';

  @override
  String get identidadElegir => 'Choose this one';

  @override
  String get identidadYaTengoCuenta => 'I already have an account';

  @override
  String get perfilInvitadoTexto =>
      'Right now Nori and your habits are only on this phone. Save them to your account so you don\'t lose them.';

  @override
  String get perfilInvitadoGuardar => 'Save my account';

  @override
  String get perfilInvitadoBorrar => 'Delete my data';

  @override
  String get perfilInvitadoBorrarTitulo => 'Delete your data?';

  @override
  String get perfilInvitadoBorrarCuerpo =>
      'Nori, your habits and everything you\'ve done will be deleted. Since you don\'t have an account yet, they can\'t be recovered.';

  @override
  String get perfilInvitadoSiBorrar => 'Yes, delete my data';

  @override
  String get identidadErrorGenerico => 'Your choice could not be saved.';

  @override
  String get identidadErrorCatalogo => 'The identities could not be loaded.';

  @override
  String get reintentar => 'Retry';

  @override
  String get tiendaAyudaEtiqueta => 'Help about the shop';

  @override
  String get tiendaAyuda =>
      'Spend your coins here: food for Nori, identities, clothes and more.';

  @override
  String get tiendaPista =>
      'You spend your coins here. Food gives Nori experience.';

  @override
  String get ayudaSaberMas => 'Learn more →';

  @override
  String get logroRecetario3 => 'Curious palate';

  @override
  String get logroDescRecetario3 => 'Try 3 different foods';

  @override
  String get logroRecetarioCompleto => 'Recipe book complete';

  @override
  String get logroDescRecetarioCompleto => 'Try every food Nori has';

  @override
  String get recuerdoComidaAguaFresca =>
      'Fresh water tastes like a rainy morning.';

  @override
  String get recuerdoComidaBasica => 'Forest berries taste like a long walk.';

  @override
  String get recuerdoComidaChocolate =>
      'Hot chocolate tastes like a blanket and a steamed-up window.';

  @override
  String get recuerdoComidaTurron =>
      'Nougat tastes like a full table and laughter.';

  @override
  String get recuerdoComidaAguaGas => 'Sparkling water tickles me inside. Hic!';

  @override
  String get recuerdoComidaMiel =>
      'Blossom honey tastes like a sunny afternoon in the garden.';

  @override
  String get recetarioTitulo => 'Nori\'s food book';

  @override
  String recetarioProgreso(int n, int total) {
    return '$n of $total';
  }

  @override
  String recetarioEntrada(int n, int total) {
    return 'Nori\'s recipe book · $n of $total';
  }

  @override
  String recetarioProbo(String fecha) {
    return 'He first tried it on $fecha';
  }

  @override
  String recetarioVeces(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'He has eaten it $n times',
      one: 'He has eaten it 1 time',
    );
    return '$_temp0';
  }

  @override
  String get recetarioVacioTitulo => 'No foods yet';

  @override
  String get recetarioVacioTexto =>
      'When Nori tries a food, it will show up here.';

  @override
  String get recetarioSinProbar => '???';

  @override
  String get recetarioPistaTienda => 'In the shop';

  @override
  String get recetarioPistaTemporada => 'Back in its season';

  @override
  String get recetarioNuevo => 'New in the food book!';

  @override
  String get constelacionPolar => 'North Star';

  @override
  String get constelacionPunteros => 'The Pointers';

  @override
  String get constelacionCinturon => 'Orion\'s Belt';

  @override
  String get constelacionCruzSur => 'Southern Cross';

  @override
  String get constelacionCasiopea => 'Cassiopeia';

  @override
  String get constelacionLira => 'Lyra';

  @override
  String get constelacionOsaMayor => 'Big Dipper';

  @override
  String get constelacionOrion => 'Orion';

  @override
  String get ramoUnaRosa => 'A rose';

  @override
  String get ramoDetalle => 'A little treat';

  @override
  String get ramoRamillete => 'A posy';

  @override
  String get ramoCampo => 'Flowers for you';

  @override
  String get ramoPrimavera => 'A smiling bouquet';

  @override
  String get ramoJardin => 'Garden in bloom';

  @override
  String get ramoFiesta => 'Dreamy bouquet';

  @override
  String get ramoGrande => 'The loveliest bouquet';

  @override
  String get letreroLuna => 'The moon';

  @override
  String get letreroTaza => 'The cup';

  @override
  String get letreroGato => 'The cat';

  @override
  String get letreroRamen => 'The ramen';

  @override
  String get letreroTorii => 'The torii';

  @override
  String get letreroOla => 'The wave';

  @override
  String get letreroKoi => 'The koi';

  @override
  String get letreroNori => 'Nori';

  @override
  String indicadorNivel(int n) {
    return 'Level $n of 5';
  }

  @override
  String get actualizacionTitulo => 'A new version is ready';

  @override
  String get actualizacionTexto =>
      'To keep using Norday, update the app. Your progress stays just as it is.';

  @override
  String get actualizacionBoton => 'Update now';

  @override
  String get avisoActualizacionTexto => 'A new version is ready.';

  @override
  String get avisoActualizacionReiniciar => 'Restart';

  @override
  String get versionRecomendadaTitulo => 'There\'s a new version';

  @override
  String get versionRecomendadaTexto =>
      'It brings improvements for you and Nori. It updates in a moment from Google Play.';

  @override
  String get versionRecomendadaActualizar => 'Update';

  @override
  String get versionRecomendadaAhoraNo => 'Not now';

  @override
  String sesionAvisoSalir(int segundos) {
    return 'If you leave for more than $segundos seconds, the session ends';
  }

  @override
  String get sesionAvisoGraciaTitulo => 'Come back to your session';

  @override
  String sesionAvisoGraciaCuerpo(int segundos) {
    return 'If you\'re not back in $segundos s, you\'ll lose it.';
  }

  @override
  String sesionAvisoGraciaCuerpoCuenta(int segundos) {
    return 'If you\'re not back in $segundos s, it ends here. What you\'ve done counts.';
  }

  @override
  String get sesionAvisoFinTitulo => 'Session complete';

  @override
  String get sesionAvisoFinCuerpo =>
      'You made it to the end. Open the app to see the result.';

  @override
  String aroCuentaAtrasEtiqueta(int minutos) {
    String _temp0 = intl.Intl.pluralLogic(
      minutos,
      locale: localeName,
      other: '$minutos minutes left',
      one: '1 minute left',
      zero: 'Time\'s up',
    );
    return '$_temp0';
  }

  @override
  String noriLleva(String prendas) {
    return 'Wearing: $prendas';
  }

  @override
  String get widgetNoriEmpieza => 'Start whenever you like';

  @override
  String get widgetNoriSinSesion => 'Open Norday and meet Nori';

  @override
  String get widgetNoriTodoHecho => 'All done for today!';

  @override
  String widgetNoriProgreso(String hechos, String total) {
    return '$hechos of $total today';
  }

  @override
  String widgetNoriProgresoCorto(String hechos, String total) {
    return '$hechos of $total';
  }

  @override
  String widgetNoriAccesible(String frase, String hechos, String total) {
    return 'Nori, $frase. $hechos of $total today. Tap to open Norday.';
  }

  @override
  String get hojaWidgetTitulo => 'Nori on your home screen';

  @override
  String get hojaWidgetTexto =>
      'Bring Nori to your home screen. You\'ll see how he\'s doing and how your day is going without opening the app.';

  @override
  String get hojaWidgetSubtitulo => 'Pick a size. You can add more than one.';

  @override
  String get hojaWidgetTamanoPequeno => 'Small';

  @override
  String get hojaWidgetTamanoMediano => 'Medium';

  @override
  String get hojaWidgetTamanoGrande => 'Large';

  @override
  String hojaWidgetNombreTamano(String nombre, String medida) {
    return '$nombre · $medida';
  }

  @override
  String get hojaWidgetLineaPequeno => 'Nori and how many you\'ve done today.';

  @override
  String get hojaWidgetLineaMediano => 'Big Nori and the day\'s ring.';

  @override
  String get hojaWidgetLineaGrande =>
      'Your list for today. Check it off without opening the app.';

  @override
  String get hojaWidgetMarcaDesdeAqui => 'Check off from here';

  @override
  String get hojaWidgetAnadirInicio => 'Add to home screen';

  @override
  String get hojaWidgetPaso1 =>
      'Press and hold an empty spot on your home screen';

  @override
  String get hojaWidgetPaso2 => 'Tap “Widgets” and look for Norday';

  @override
  String get hojaWidgetPaso3 => 'Drag Nori wherever you like';

  @override
  String hojaWidgetPaso3Tamano(String medida) {
    return 'Drag the $medida one wherever you like';
  }

  @override
  String get hojaWidgetEntendido => 'Got it';

  @override
  String get hojaWidgetAhoraNo => 'Not now';

  @override
  String get logroHabitosPrimerHabito => 'Your first own habit';

  @override
  String get logroHabitosPrimeraCategoria => 'Organised from day one';

  @override
  String get logroHabitosRacha3 => 'Third time\'s the charm';

  @override
  String get logroHabitosRacha7 => 'Seven already';

  @override
  String get logroHabitosRachaRecuperada => 'Resilience';

  @override
  String get logroHabitosRacha10 => 'Double digits';

  @override
  String get logroHabitosRacha15 => 'Fifteen strong';

  @override
  String get logroHabitosRacha20 => 'Twenty done';

  @override
  String get logroHabitosRacha25 => 'A quarter of a hundred';

  @override
  String get logroHabitosRacha30 => 'Taking shape';

  @override
  String get logroHabitosRacha35 => 'Step by step';

  @override
  String get logroHabitosRacha40 => 'Forty';

  @override
  String get logroHabitosRacha45 => 'Proven consistency';

  @override
  String get logroHabitosRacha50 => 'Half a hundred';

  @override
  String get logroHabitosRacha55 => 'No looking back';

  @override
  String get logroHabitosRacha60 => 'Sixty';

  @override
  String get logroHabitosRacha65 => 'Settled routine';

  @override
  String get logroHabitosRacha70 => 'Seventy';

  @override
  String get logroHabitosRacha75 => 'Three quarters of a hundred';

  @override
  String get logroHabitosRacha80 => 'Eighty';

  @override
  String get logroHabitosRacha85 => 'Home stretch';

  @override
  String get logroHabitosRacha90 => 'Almost a hundred';

  @override
  String get logroHabitosRacha100 => 'Master of consistency';

  @override
  String get logroHabitosRacha150 => 'A hundred and fifty';

  @override
  String get logroHabitosRacha200 => 'Two hundred';

  @override
  String get logroHabitosRacha250 => 'Two hundred and fifty';

  @override
  String get logroHabitosRacha300 => 'Three hundred';

  @override
  String get logroHabitosRacha365 => 'Legend';

  @override
  String get logroHabitosHabitosActivos3 => 'Habit collector';

  @override
  String get logroHabitosHabitosActivos5 => 'Balanced life';

  @override
  String get logroHabitosRegistros100 => 'A hundred is nothing';

  @override
  String get logroHabitosRegistros500 => 'Five hundred and counting';

  @override
  String get logroHabitosRegistros1000 => 'A thousand steps';

  @override
  String get logroHabitosCategorias3 => 'Category explorer';

  @override
  String get logroHabitosCategorias5 => 'All-rounder';

  @override
  String get logroHabitosPrimeraNota => 'Stories to tell';

  @override
  String get logroHabitosRitmoBueno => 'Find your stride';

  @override
  String get logroHabitosRitmoFuerte => 'Good stride';

  @override
  String get logroHabitosRitmoImparable => 'Steady stride';

  @override
  String get logroHabitosRitmoGeneralFuerte => 'All in motion';

  @override
  String get logroHabitosRitmoTodos => 'All together';

  @override
  String get logroHabitosRitmoVuelta => 'Back on track';

  @override
  String get logroDescHabitosPrimerHabito => 'Create your first custom habit';

  @override
  String get logroDescHabitosPrimeraCategoria =>
      'Create your first custom category';

  @override
  String get logroDescHabitosRacha3 => 'Complete the same habit on 3 days';

  @override
  String get logroDescHabitosRacha7 => 'Complete the same habit on 7 days';

  @override
  String get logroDescHabitosRachaRecuperada =>
      'Come back to a habit after a few days away';

  @override
  String get logroDescHabitosRacha10 => 'Complete the same habit on 10 days';

  @override
  String get logroDescHabitosRacha15 => 'Complete the same habit on 15 days';

  @override
  String get logroDescHabitosRacha20 => 'Complete the same habit on 20 days';

  @override
  String get logroDescHabitosRacha25 => 'Complete the same habit on 25 days';

  @override
  String get logroDescHabitosRacha30 => 'Complete the same habit on 30 days';

  @override
  String get logroDescHabitosRacha35 => 'Complete the same habit on 35 days';

  @override
  String get logroDescHabitosRacha40 => 'Complete the same habit on 40 days';

  @override
  String get logroDescHabitosRacha45 => 'Complete the same habit on 45 days';

  @override
  String get logroDescHabitosRacha50 => 'Complete the same habit on 50 days';

  @override
  String get logroDescHabitosRacha55 => 'Complete the same habit on 55 days';

  @override
  String get logroDescHabitosRacha60 => 'Complete the same habit on 60 days';

  @override
  String get logroDescHabitosRacha65 => 'Complete the same habit on 65 days';

  @override
  String get logroDescHabitosRacha70 => 'Complete the same habit on 70 days';

  @override
  String get logroDescHabitosRacha75 => 'Complete the same habit on 75 days';

  @override
  String get logroDescHabitosRacha80 => 'Complete the same habit on 80 days';

  @override
  String get logroDescHabitosRacha85 => 'Complete the same habit on 85 days';

  @override
  String get logroDescHabitosRacha90 => 'Complete the same habit on 90 days';

  @override
  String get logroDescHabitosRacha100 => 'Complete the same habit on 100 days';

  @override
  String get logroDescHabitosRacha150 => 'Complete the same habit on 150 days';

  @override
  String get logroDescHabitosRacha200 => 'Complete the same habit on 200 days';

  @override
  String get logroDescHabitosRacha250 => 'Complete the same habit on 250 days';

  @override
  String get logroDescHabitosRacha300 => 'Complete the same habit on 300 days';

  @override
  String get logroDescHabitosRacha365 => 'Complete the same habit on 365 days';

  @override
  String get logroDescHabitosHabitosActivos3 => 'Keep 3 habits active at once';

  @override
  String get logroDescHabitosHabitosActivos5 => 'Keep 5 habits active at once';

  @override
  String get logroDescHabitosRegistros100 =>
      'Reach 100 completed entries in total';

  @override
  String get logroDescHabitosRegistros500 =>
      'Reach 500 completed entries in total';

  @override
  String get logroDescHabitosRegistros1000 =>
      'Reach 1,000 completed entries in total';

  @override
  String get logroDescHabitosCategorias3 =>
      'Use 3 different categories across your habits';

  @override
  String get logroDescHabitosCategorias5 => 'Use 5 different categories';

  @override
  String get logroDescHabitosPrimeraNota => 'Add a note to an entry';

  @override
  String get logroDescHabitosRitmoBueno => 'Bring a habit to “Good pace”';

  @override
  String get logroDescHabitosRitmoFuerte => 'Bring a habit to “Great pace”';

  @override
  String get logroDescHabitosRitmoImparable => 'Bring a habit to “Unstoppable”';

  @override
  String get logroDescHabitosRitmoGeneralFuerte =>
      'Bring your overall pace to “Great pace”';

  @override
  String get logroDescHabitosRitmoTodos =>
      'Have three or more habits, all at “Good pace” or above';

  @override
  String get logroDescHabitosRitmoVuelta =>
      'Lift a habit from “Getting back” to “Good pace” in a week';

  @override
  String get logroEnfoquePrimeraSesion => 'First focus';

  @override
  String get logroEnfoqueDia => 'Focus day';

  @override
  String get logroEnfoqueConDestino => 'Minutes with a goal';

  @override
  String get logroEnfoqueDias3 => 'Three days';

  @override
  String get logroEnfoqueDias7 => 'A week of focus';

  @override
  String get logroEnfoqueDias30 => 'A month of focus';

  @override
  String get logroEnfoqueDias100 => 'A hundred days';

  @override
  String get logroEnfoqueRacha3 => 'Three in a row';

  @override
  String get logroEnfoqueRacha7 => 'Seven in a row';

  @override
  String get logroEnfoqueRacha30 => 'Thirty in a row';

  @override
  String get logroEnfoqueHoras5 => 'Five hours';

  @override
  String get logroEnfoqueHoras25 => 'Twenty-five hours';

  @override
  String get logroEnfoqueHoras100 => 'A hundred hours';

  @override
  String get logroEnfoqueHoras500 => 'Five hundred hours';

  @override
  String get logroEnfoqueSesion60 => 'A full hour';

  @override
  String get logroEnfoqueSesion120 => 'Marathon';

  @override
  String get logroEnfoqueCuatro => 'Four of a kind';

  @override
  String get logroEnfoqueSinRendirse => 'Never give up';

  @override
  String get logroEnfoqueTope => 'Maxed out';

  @override
  String get logroEnfoqueManana => 'Early bird';

  @override
  String get logroEnfoqueNoche => 'Night shift';

  @override
  String get logroDescEnfoquePrimeraSesion => 'Finish your first focus session';

  @override
  String get logroDescEnfoqueDia => 'Reach 50 minutes of focus in a day';

  @override
  String get logroDescEnfoqueConDestino =>
      'Send a session to a habit in Norday Habits';

  @override
  String get logroDescEnfoqueDias3 => 'Focus on 3 different days';

  @override
  String get logroDescEnfoqueDias7 => 'Focus on 7 different days';

  @override
  String get logroDescEnfoqueDias30 => 'Focus on 30 different days';

  @override
  String get logroDescEnfoqueDias100 => 'Focus on 100 different days';

  @override
  String get logroDescEnfoqueRacha3 => 'Focus 3 days in a row';

  @override
  String get logroDescEnfoqueRacha7 => 'Focus 7 days in a row';

  @override
  String get logroDescEnfoqueRacha30 => 'Focus 30 days in a row';

  @override
  String get logroDescEnfoqueHoras5 => 'Reach 5 hours of focus';

  @override
  String get logroDescEnfoqueHoras25 => 'Reach 25 hours of focus';

  @override
  String get logroDescEnfoqueHoras100 => 'Reach 100 hours of focus';

  @override
  String get logroDescEnfoqueHoras500 => 'Reach 500 hours of focus';

  @override
  String get logroDescEnfoqueSesion60 =>
      'Complete a session of 60 minutes or more';

  @override
  String get logroDescEnfoqueSesion120 => 'Complete a 120-minute session';

  @override
  String get logroDescEnfoqueCuatro => 'Complete 4 sessions in a day';

  @override
  String get logroDescEnfoqueSinRendirse =>
      'Do 10 sessions in a row without losing any';

  @override
  String get logroDescEnfoqueTope => 'Reach the daily coin limit from sessions';

  @override
  String get logroDescEnfoqueManana => 'Start a session before 8:00';

  @override
  String get logroDescEnfoqueNoche => 'Start a session at 22:00 or later';

  @override
  String get logroOrigenHabits => 'Habits';

  @override
  String get logroOrigenFocus => 'Focus';

  @override
  String get logroOrigenConocimiento => 'Knowledge';

  @override
  String get cuartoAvisoTitulo => 'Nori has a new room!';

  @override
  String get cuartoAvisoTexto =>
      'It has the basics to get started. With Decorate you can change each piece, like the bed or the window, and there\'s new stuff in the shop.';

  @override
  String get novedadAhoraNo => 'Not now';

  @override
  String get cuartoAvisoBoton => 'Let\'s see!';

  @override
  String get cuartoTocarNori => 'Nori: how it\'s doing';

  @override
  String get cuartoError => 'Nori\'s room couldn\'t be opened.';

  @override
  String get objetoEquipado => 'Equipped';

  @override
  String get objetoProbando => 'Trying on';

  @override
  String get objetoTuyo => 'Yours';

  @override
  String objetoPor(int n) {
    return '×$n';
  }

  @override
  String objetoTienes(int n) {
    return 'You have $n';
  }

  @override
  String objetoPrecio(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n coins',
      one: '1 coin',
    );
    return '$_temp0';
  }

  @override
  String get objetoGratis => 'Free';

  @override
  String objetoTeFaltan(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n more coins needed',
      one: '1 more coin needed',
    );
    return '$_temp0';
  }

  @override
  String objetoTeFaltanCorto(int n) {
    return '$n more';
  }

  @override
  String objetoComprarPor(String precio) {
    return 'Buy for $precio';
  }

  @override
  String get objetoConseguirGratis => 'Get it free';

  @override
  String objetoConFecha(String texto, String fecha) {
    return '$texto · until $fecha';
  }

  @override
  String get objetoNada => 'None';

  @override
  String get bienvenidaEntrarCorreo => 'Sign in with my email';

  @override
  String get bienvenidaSinCuenta => 'Start without an account';

  @override
  String get bienvenidaSinCuentaNota => 'You can save Nori whenever you want';

  @override
  String aroHaciaArribaEtiqueta(int minutos) {
    String _temp0 = intl.Intl.pluralLogic(
      minutos,
      locale: localeName,
      other: '$minutos minutes so far',
      one: '1 minute so far',
    );
    return '$_temp0';
  }

  @override
  String get catSalud => 'Health';

  @override
  String get catDeporte => 'Exercise';

  @override
  String get catAlimentacion => 'Nutrition';

  @override
  String get catMente => 'Mind';

  @override
  String get catTrabajo => 'Work';

  @override
  String get catEstudio => 'Study';

  @override
  String get catFinanzas => 'Finances';

  @override
  String get catSocial => 'Social';

  @override
  String get catCreatividad => 'Creativity';

  @override
  String get catSueno => 'Sleep';

  @override
  String get comoNosConocisteTitulo => 'How did you find me?';

  @override
  String get comoNosConocisteInstagram => 'Instagram';

  @override
  String get comoNosConocisteTiktok => 'TikTok';

  @override
  String get comoNosConocisteYoutube => 'YouTube';

  @override
  String get comoNosConocisteThreads => 'Threads';

  @override
  String get comoNosConocistePinterest => 'Pinterest';

  @override
  String get comoNosConocisteGooglePlay => 'Searching on Google Play';

  @override
  String get comoNosConocisteRecomendacion => 'Someone recommended it to me';

  @override
  String get comoNosConocisteLinkedin => 'LinkedIn';

  @override
  String get comoNosConocisteOtro => 'Other';

  @override
  String get comoNosConocisteSaltar => 'Skip';
}
