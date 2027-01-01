// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'norday_core_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class NordayCoreLocalizationsEs extends NordayCoreLocalizations {
  NordayCoreLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get hojaNada => 'Nada';

  @override
  String get hojaMasEnTienda => 'Más en la tienda';

  @override
  String get hojaComprarComida => 'Comprar comida';

  @override
  String get hojaComprar => 'Comprar';

  @override
  String get hojaTienda => 'Tienda';

  @override
  String get hojaSinComida => 'No te queda comida. Hay más en la tienda.';

  @override
  String get hojaComida => 'Comida';

  @override
  String get hojaComprarMas => 'Comprar más';

  @override
  String get hojaEnUso => 'En uso';

  @override
  String get hojaLoTienes => 'Lo tienes';

  @override
  String get hojaNuevo => 'Nuevo';

  @override
  String get hojaDejar => 'Dejar';

  @override
  String get hojaComprarPoner => 'Comprar y poner';

  @override
  String hojaPrecio(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n monedas',
      one: '1 moneda',
    );
    return '$_temp0';
  }

  @override
  String hojaTienes(int n) {
    return 'Tienes $n';
  }

  @override
  String hojaPruebaPrecio(String nombre, int precio) {
    String _temp0 = intl.Intl.pluralLogic(
      precio,
      locale: localeName,
      other: '$precio monedas',
      one: '1 moneda',
    );
    return '$nombre · $_temp0';
  }

  @override
  String hojaPruebaQuedarian(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Te quedarían $n monedas',
      one: 'Te quedaría 1 moneda',
    );
    return '$_temp0';
  }

  @override
  String get casillaAlfombra => 'Alfombra';

  @override
  String get casillaPlanta => 'Planta';

  @override
  String get casillaLamparaLeer => 'Lámpara de leer';

  @override
  String get casillaCama => 'Cama';

  @override
  String get casillaMesilla => 'Mesilla';

  @override
  String get casillaDespertador => 'Despertador';

  @override
  String get casillaLibreria => 'Librería';

  @override
  String get casillaSillon => 'Sillón';

  @override
  String get casillaLamparaTecho => 'Lámpara de techo';

  @override
  String get casillaVentana => 'Ventana';

  @override
  String get casillaCortina => 'Cortina';

  @override
  String get casillaPared => 'Pared';

  @override
  String get casillaSuelo => 'Suelo';

  @override
  String get casillaTecho => 'Techo';

  @override
  String get casaProbando => 'Probando';

  @override
  String get prodFondoAtardecer => 'Atardecer';

  @override
  String get prodFondoLluvia => 'Lluvia';

  @override
  String get prodDescFondoAtardecer =>
      'El cielo se tiñe de naranja detrás de la casa.';

  @override
  String get prodDescFondoLluvia => 'Llueve fuera; dentro, Nori está a gusto.';

  @override
  String get prodObjetoAlfombraRedonda => 'Alfombra redonda';

  @override
  String get prodDescObjetoAlfombraRedonda =>
      'Redonda y mullida: el primer regalo de la casa.';

  @override
  String get prodObjetoCojinGrande => 'Cojín grande';

  @override
  String get prodDescObjetoCojinGrande => 'Para hundirse en él toda la tarde.';

  @override
  String get prodObjetoEsteraHojas => 'Estera de hojas';

  @override
  String get prodDescObjetoEsteraHojas => 'Tejida con hojas; huele a campo.';

  @override
  String get prodObjetoMonstera => 'Monstera en maceta';

  @override
  String get prodDescObjetoMonstera =>
      'Hojas grandes con agujeros. Nori la riega.';

  @override
  String get prodObjetoBonsai => 'Bonsái';

  @override
  String get prodDescObjetoBonsai => 'Un árbol pequeño que pide paciencia.';

  @override
  String get prodObjetoGirasol => 'Girasol en maceta';

  @override
  String get prodDescObjetoGirasol => 'Siempre mira hacia la luz, como Nori.';

  @override
  String get prodObjetoLamparaPie => 'Lámpara de pie';

  @override
  String get prodDescObjetoLamparaPie => 'Luz cálida para leer junto a Nori.';

  @override
  String get prodObjetoPilaLibros => 'Pila de libros';

  @override
  String get prodDescObjetoPilaLibros =>
      'Los que Nori ha leído y los que leerá.';

  @override
  String get prodObjetoFarolillo => 'Farolillo';

  @override
  String get prodDescObjetoFarolillo =>
      'Una lucecita de papel para las noches.';

  @override
  String get prodObjetoBanderines => 'Banderines';

  @override
  String get prodDescObjetoBanderines =>
      'De colores, para que cada día parezca fiesta.';

  @override
  String get prodObjetoLucesInvierno => 'Luces de invierno';

  @override
  String get prodDescObjetoLucesInvierno =>
      'Una guirnalda de luces para los días cortos.';

  @override
  String get casaComer => 'Comer';

  @override
  String get casaCompartir => 'Compartir';

  @override
  String get casaVestir => 'Vestir';

  @override
  String get casaNecesitaMesilla => 'Necesita una mesilla';

  @override
  String get casaIrAMesilla => 'Ir a Mesilla';

  @override
  String get casaDecorar => 'Decorar';

  @override
  String get momentoVerHabitos => 'Ver mis hábitos';

  @override
  String get momentoLuego => 'Luego';

  @override
  String get momentoSinHabitos =>
      'Hoy no tienes hábitos. Nori descansa contigo.';

  @override
  String get momentoCieloSinEmpezar =>
      'Nori mira el cielo: tu constelación de hoy aún está a oscuras.';

  @override
  String momentoCieloMedias(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Nori ha contado las estrellas de tu constelación: ¡faltan $n!',
      one: 'Nori ha contado las estrellas de tu constelación: ¡falta una!',
    );
    return '$_temp0';
  }

  @override
  String get momentoCieloCompleta =>
      '¡Constelación completa! Nori no para de mirarla.';

  @override
  String get momentoCiudadSinEmpezar =>
      'Nori espera en la ventana: la ciudad aún está apagada.';

  @override
  String momentoCiudadMedias(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Nori ha visto encenderse otra ventana. ¡Faltan $n!',
      one: 'Nori ha visto encenderse otra ventana. ¡Falta una!',
    );
    return '$_temp0';
  }

  @override
  String get momentoCiudadCompleta =>
      '¡Toda la ciudad encendida! Nori está que no cabe en sí.';

  @override
  String get momentoRamoSinEmpezar =>
      'Nori ha dejado el jarrón listo para el ramo de hoy.';

  @override
  String momentoRamoMedias(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Nori ha puesto otra flor en el ramo. ¡Faltan $n!',
      one: 'Nori ha puesto otra flor en el ramo. ¡Falta una!',
    );
    return '$_temp0';
  }

  @override
  String get momentoRamoCompleta =>
      '¡Ramo completo! Nori lo ha puesto en la ventana.';

  @override
  String get appTitulo => 'Norday';

  @override
  String get idioma => 'Idioma';

  @override
  String get zonaHoraria => 'Zona horaria';

  @override
  String get preferencias => 'Preferencias';

  @override
  String get idiomaEs => 'Español';

  @override
  String get idiomaEn => 'Inglés';

  @override
  String get idiomaPt => 'Portugués';

  @override
  String get guardar => 'Guardar';

  @override
  String get cancelar => 'Cancelar';

  @override
  String get menuCerrarSesionTitulo => '¿Cerrar sesión?';

  @override
  String get menuCerrarSesionAccion => 'Cerrar sesión';

  @override
  String get zonaDetectada => 'Detectada de tu dispositivo';

  @override
  String get logroBienvenido => 'Bienvenido/a';

  @override
  String get logroLoginGoogle => 'Conectado con Google';

  @override
  String get logroPrimerosPasos => 'Primeros pasos';

  @override
  String get logroInteraccionResena => 'Tu opinión cuenta';

  @override
  String get logroIdentidadProfundidad => 'Bajo las estrellas';

  @override
  String get logroIdentidadNeotokyoPlus => 'Luces de neón';

  @override
  String get logroIdentidadDulce => 'Con cariño';

  @override
  String get logroMascotaCria => 'Ha salido del cascarón';

  @override
  String get logroMascotaAdulto => 'Nori ha crecido';

  @override
  String get prodEscudoRacha => 'Escudo de racha';

  @override
  String get prodComidaBasica => 'Bayas del bosque';

  @override
  String get prodComidaAguaFresca => 'Agua fresca';

  @override
  String get prodComidaChocolate => 'Chocolate caliente';

  @override
  String get prodComidaTurron => 'Turrón';

  @override
  String get prodComidaAguaGas => 'Agua con gas';

  @override
  String get prodComidaMiel => 'Miel de flor';

  @override
  String get fraseComidaAguaFresca => '¡Fresquita! Mis hojas lo agradecen.';

  @override
  String get fraseComidaBasica => 'Bayas del bosque… saben a paseo.';

  @override
  String get fraseComidaChocolate => 'Calentito por dentro, como una manta.';

  @override
  String get fraseComidaTurron => '¡Turrón! Ya huele a Navidad.';

  @override
  String get fraseComidaAguaGas => '¡Burbujas! Creo que… ¡hip!';

  @override
  String get fraseComidaMiel => 'Miel de flor… qué dulce eres conmigo.';

  @override
  String get estadoComidaHipo => 'Con hipo';

  @override
  String get estadoComidaMimoso => 'Mimoso';

  @override
  String comerProbadas(int n, int total) {
    return '$n de $total probadas';
  }

  @override
  String comerHoyDe(int n, int max) {
    return 'Hoy: $n de $max';
  }

  @override
  String get comerHoyPuede => 'Hoy puede comer';

  @override
  String comerQuedan(int n) {
    return '$n más';
  }

  @override
  String get comerHoyListo => 'Por hoy ya ha comido';

  @override
  String get comerLibro => 'El libro de comidas';

  @override
  String get pistaCuarto =>
      'Este es el cuarto de Nori. Con estos botones le das de comer, lo vistes y decoras su cuarto.';

  @override
  String get pistaPrimeraComida =>
      '¡Su primera comida! Cada comida nueva queda en su libro de comidas.';

  @override
  String get preferenciasSubtitulo => 'Idioma y zona horaria';

  @override
  String get sonido => 'Sonido';

  @override
  String get avisosApp => 'Avisos de Norday';

  @override
  String get avisosAppAyuda =>
      'Como mucho dos a la semana: cuando llevas días sin pasar o una semana se queda a medias. Tus recordatorios no cambian.';

  @override
  String get avisosAppErrorGuardar =>
      'No se ha podido guardar el cambio. Prueba de nuevo.';

  @override
  String get cambiarZona => 'Cambiar zona horaria';

  @override
  String get buscarZona => 'Buscar zona';

  @override
  String get sinResultados => 'Sin resultados';

  @override
  String get preferenciasGuardadas => 'Preferencias actualizadas';

  @override
  String get comunCerrar => 'Cerrar';

  @override
  String get comunContinuar => 'Continuar';

  @override
  String get mascotaTitulo => 'Nori';

  @override
  String get mascotaFaseHuevo => 'Huevo';

  @override
  String get mascotaFaseCria => 'Cría';

  @override
  String get mascotaFaseAdulto => 'Adulto';

  @override
  String get mascotaPonleNombre => 'Ponle nombre';

  @override
  String get mascotaHintNombre => 'El nombre de tu Nori';

  @override
  String get mascotaErrorNombre =>
      'No se ha podido guardar el nombre. Inténtalo de nuevo.';

  @override
  String get mascotaAlimentar => 'Alimentar';

  @override
  String get mascotaCompartir => 'Compartir a Nori';

  @override
  String get mascotaErrorAlimentar =>
      'No se ha podido dar de comer a Nori. Inténtalo de nuevo.';

  @override
  String mascotaLleno(int n) {
    return '¡Nori está lleno! Hoy ya ha comido $n veces y no le cabe ni una baya más. Mañana, más.';
  }

  @override
  String get cuartoBarraMostrarNivel => 'Mostrar nivel';

  @override
  String get cuartoBarraOcultarNivel => 'Ocultar nivel';

  @override
  String get cuartoBarraNori => 'Nori';

  @override
  String mascotaNivel(int n) {
    return 'Nivel $n';
  }

  @override
  String mascotaXp(int actual, int total) {
    return '$actual/$total XP';
  }

  @override
  String mascotaContexto(String fase, int nivel, String animo) {
    return '$fase · Nivel $nivel · $animo';
  }

  @override
  String get mascotaAnimoHuevo => 'a punto de romper el cascarón';

  @override
  String get mascotaAnimoFeliz => 'a gusto contigo';

  @override
  String get mascotaAnimoAtencion => 'echando una cabezada';

  @override
  String get mascotaAnimoTriste => 'te espera';

  @override
  String get mascotaAnimoTranquila => 'sin novedad';

  @override
  String get mascotaAnimoExultante => 'radiante';

  @override
  String mascotaSubidaNivel(int n) {
    return '¡Nivel $n!';
  }

  @override
  String get plantillaBeberAgua => 'Beber agua';

  @override
  String detLogrosDe(int n, int total) {
    return '$n de $total logros';
  }

  @override
  String get perfilTitulo => 'Mi cuenta';

  @override
  String get perfilAvatarSemantica => 'Tu Nori';

  @override
  String get perfilActualizado => 'Perfil actualizado ✅';

  @override
  String get perfilErrorGuardar =>
      'No se ha podido guardar el perfil. Inténtalo de nuevo.';

  @override
  String get perfilPassActualizada => 'Contraseña actualizada ✅';

  @override
  String get perfilErrorPass =>
      'No se ha podido cambiar la contraseña. Revisa los datos e inténtalo de nuevo.';

  @override
  String get perfilErrorCorreo =>
      'No se ha podido cambiar el correo. Revisa la contraseña, o puede que ese correo ya tenga cuenta.';

  @override
  String get verContrasena => 'Ver la contraseña';

  @override
  String get ocultarContrasena => 'Ocultar la contraseña';

  @override
  String valEstrellas(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n estrellas',
      one: '1 estrella',
    );
    return '$_temp0';
  }

  @override
  String get perfilErrorEliminar =>
      'No se ha podido eliminar la cuenta. Inténtalo de nuevo.';

  @override
  String get perfilEliminarTitulo => '¿Eliminar tu cuenta?';

  @override
  String get perfilEliminarCuerpo =>
      'Se borrarán para siempre tu cuenta de Norday y todo lo que guarda en cada una de sus apps: tu progreso, tus logros y tus monedas.\n\nEsta acción no se puede deshacer.';

  @override
  String get perfilUltimaConfirmacion => 'Última confirmación';

  @override
  String get perfilUltimaConfirmacionCuerpo =>
      '¿Seguro que quieres borrarla? Tu cuenta y todos tus datos se eliminarán de forma definitiva.';

  @override
  String get perfilNoVolver => 'No, volver';

  @override
  String get perfilSiEliminar => 'Sí, eliminar mi cuenta';

  @override
  String get perfilLabelNombre => 'Nombre';

  @override
  String get perfilLabelUsuario => 'Nombre de usuario';

  @override
  String get perfilLabelEmail => 'Correo';

  @override
  String get perfilNombreVacio => 'El nombre no puede estar vacío';

  @override
  String get perfilUsuarioVacio => 'El nombre de usuario no puede estar vacío';

  @override
  String get perfilEmailVacio => 'El correo no puede estar vacío';

  @override
  String get perfilEmailInvalido => 'Introduce un correo válido';

  @override
  String get perfilGestionadoGoogle => 'Gestionado por tu cuenta de Google';

  @override
  String get perfilGuardarCambios => 'Guardar cambios';

  @override
  String get perfilPassActual => 'Contraseña actual';

  @override
  String get perfilPassNueva => 'Nueva contraseña';

  @override
  String get perfilPassActualVacia => 'Introduce tu contraseña actual';

  @override
  String get perfilPassNuevaVacia => 'Introduce la nueva contraseña';

  @override
  String get perfilMinimo8 => 'Mínimo 8 caracteres';

  @override
  String get perfilCambiarPass => 'Cambiar contraseña';

  @override
  String get perfilZonaPeligro => 'Zona de peligro';

  @override
  String get perfilEliminarCuenta => 'Eliminar mi cuenta';

  @override
  String get perfilPoliticaPrivacidad => 'Política de privacidad';

  @override
  String get perfilPrivacidadNoAbre => 'No se ha podido abrir el navegador.';

  @override
  String get loginTagline => 'Un poco cada día, a tu manera';

  @override
  String get loginIniciarSesion => 'Iniciar sesión';

  @override
  String get loginRegistrarse => 'Registrarse';

  @override
  String get loginCrearCuenta => 'Crear cuenta';

  @override
  String get loginContinuarGoogle => 'Continuar con Google';

  @override
  String get loginO => 'o';

  @override
  String get loginLabelContrasena => 'Contraseña';

  @override
  String get loginOlvidasteContrasena => '¿Olvidaste tu contraseña?';

  @override
  String get loginError =>
      'No se ha podido completar. Revisa tus datos e inténtalo de nuevo.';

  @override
  String get loginCancelado =>
      'No se completó el inicio de sesión. Inténtalo de nuevo.';

  @override
  String get guardaTitulo => 'Guarda a Nori';

  @override
  String get guardaTexto =>
      'Ahora Nori y tus hábitos solo están en este móvil. Entra con Google y quedan guardados en tu cuenta: si cambias de móvil o borras la app, siguen ahí.';

  @override
  String get guardaConGoogle => 'Guardar con Google';

  @override
  String get guardaConCorreo => 'Prefiero usar mi correo';

  @override
  String get guardaGuardar => 'Guardar';

  @override
  String get guardaMasTarde => 'Más tarde';

  @override
  String get guardaAvisoGuardada => 'Nori está a salvo en tu cuenta';

  @override
  String get guardaCorreoOcupadoTitulo => 'Ese correo ya tiene cuenta';

  @override
  String get guardaCorreoOcupadoTexto =>
      'Entra en ella y lo que has hecho aquí sin cuenta se pasa a tu cuenta.';

  @override
  String get guardaUsarOtro => 'Usar otro correo';

  @override
  String get guardaEntrarYTraer => 'Entrar y traer lo de aquí';

  @override
  String get guardaJuntarGoogleNota => '¿Creaste esa cuenta con Google?';

  @override
  String get guardaJuntarConGoogle => 'Continuar con Google';

  @override
  String get recTitulo => 'Recuperar contraseña';

  @override
  String get recIntro =>
      'Escribe el correo de tu cuenta y te enviaremos un código para restablecer la contraseña.';

  @override
  String get recCodigoEnviado =>
      'Revisa tu correo. Si esa dirección tiene cuenta, te hemos enviado un código de 6 dígitos (caduca en 15 minutos).';

  @override
  String get recLabelCodigo => 'Código de 6 dígitos';

  @override
  String get recEscribeEmail => 'Escribe tu correo';

  @override
  String get recRellenaCampos => 'Rellena el código y la nueva contraseña';

  @override
  String get recBotonEnviar => 'Enviar código';

  @override
  String get recBotonRestablecer => 'Restablecer contraseña';

  @override
  String get recReenviar => 'Reenviar código';

  @override
  String get recRestablecida =>
      'Contraseña restablecida ✅ Ya puedes iniciar sesión';

  @override
  String get recErrorEnviar =>
      'No se ha podido enviar el código. Inténtalo de nuevo.';

  @override
  String get recError =>
      'No se ha podido restablecer la contraseña. Revisa el código e inténtalo de nuevo.';

  @override
  String get navHoy => 'Hoy';

  @override
  String get dashCompletados => 'COMPLETADOS';

  @override
  String get puntos => 'monedas';

  @override
  String monedasGanadas(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '+$n monedas',
      one: '+1 moneda',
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
      other: '+$monedas monedas · +$xp XP',
      one: '+1 moneda · +$xp XP',
    );
    return '$_temp0';
  }

  @override
  String get tiendaTitulo => 'Tienda';

  @override
  String get tiendaCatalogo => 'Catálogo';

  @override
  String get tiendaComprar => 'Comprar';

  @override
  String get tiendaEquipar => 'Equipar';

  @override
  String get tiendaEquipado => 'Equipado';

  @override
  String tiendaPrecio(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n monedas',
      one: '1 moneda',
    );
    return '$_temp0';
  }

  @override
  String tiendaPrecioConCantidad(int precio, int n) {
    String _temp0 = intl.Intl.pluralLogic(
      precio,
      locale: localeName,
      other: '$precio monedas',
      one: '1 moneda',
    );
    return '$_temp0 · tienes $n';
  }

  @override
  String tiendaTeFaltan(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Te faltan $n monedas',
      one: 'Te falta 1 moneda',
    );
    return '$_temp0';
  }

  @override
  String get tiendaError =>
      'No se ha podido completar la operación. Inténtalo de nuevo.';

  @override
  String get tiendaPreviewNavHabitos => 'Hábitos';

  @override
  String get tiendaPreviewNavPerfil => 'Perfil';

  @override
  String get tiendaPreviewNavNori => 'Nori';

  @override
  String get tiendaPreviewNavMenu => 'Menú';

  @override
  String get tiendaPreviewHabito2 => 'Meditar 5 min';

  @override
  String get logrosTitulo => 'Logros';

  @override
  String logrosPorcentaje(int n) {
    return '$n%';
  }

  @override
  String logrosPuntos(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '+$n monedas',
      one: '+1 moneda',
    );
    return '$_temp0';
  }

  @override
  String get logrosNoriPrimero =>
      'Aquí irán tus logros. ¡El primero llega pronto!';

  @override
  String logrosNoriLlevas(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Llevas $n logros.',
      one: 'Llevas 1 logro.',
    );
    return '$_temp0';
  }

  @override
  String logrosNoriTeFaltan(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '¡Te faltan $n para el siguiente!',
      one: '¡Te falta 1 para el siguiente!',
    );
    return '$_temp0';
  }

  @override
  String get logrosNoriSigue => '¡Vamos a por más!';

  @override
  String get logrosSeccionConseguido => 'Conseguido';

  @override
  String get logrosGrupoSemana => 'Esta semana';

  @override
  String get logrosGrupoMes => 'Este mes';

  @override
  String get logrosGrupoAntes => 'Antes';

  @override
  String logrosVerAnteriores(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Ver $n logros más antiguos',
      one: 'Ver 1 logro más antiguo',
    );
    return '$_temp0';
  }

  @override
  String logrosMetalYResto(String metal, String resto) {
    return '$metal · $resto';
  }

  @override
  String get logrosHoy => 'Hoy';

  @override
  String get logrosAyer => 'Ayer';

  @override
  String logrosFechaCategoria(String fecha, String categoria) {
    return '$fecha · $categoria';
  }

  @override
  String get logrosSeccionPorConseguir => 'Por conseguir';

  @override
  String get logrosSeccionSeries => 'Tus series';

  @override
  String get logrosSerieDiasHabito => 'Días con un mismo hábito';

  @override
  String get logrosSerieRegistros => 'Registros';

  @override
  String get logrosSerieHabitosActivos => 'Hábitos activos';

  @override
  String get logrosSerieCategorias => 'Categorías';

  @override
  String get logrosSerieRitmo => 'Ritmo de un hábito';

  @override
  String get logrosSerieEnfoqueDias => 'Días con Focus';

  @override
  String get logrosSerieEnfoqueSeguidos => 'Días seguidos con Focus';

  @override
  String get logrosSerieEnfoqueHoras => 'Horas de Focus';

  @override
  String get logrosSerieEnfoqueSesion => 'Sesión más larga (min)';

  @override
  String get logrosSerieConoMemoria => 'Retos recordados tras 7 días';

  @override
  String get logrosSerieConoAciertos => 'Retos acertados';

  @override
  String get logrosSerieConoRacha => 'Racha de curiosidad';

  @override
  String get logrosSerieConoDias => 'Días leyendo o repasando';

  @override
  String get logrosSerieConoPildoras => 'Píldoras leídas';

  @override
  String get logrosSerieConoRutas => 'Colecciones completas';

  @override
  String get medallaBronce => 'bronce';

  @override
  String get medallaPlata => 'plata';

  @override
  String get medallaOro => 'oro';

  @override
  String get medallaDiamante => 'diamante';

  @override
  String get medallaConArticuloBronce => 'el bronce';

  @override
  String get medallaConArticuloPlata => 'la plata';

  @override
  String get medallaConArticuloOro => 'el oro';

  @override
  String get medallaConArticuloDiamante => 'el diamante';

  @override
  String logrosTeFaltanSiguiente(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Te faltan $n para el siguiente',
      one: 'Te falta 1 para el siguiente',
    );
    return '$_temp0';
  }

  @override
  String logrosTeFaltanMedalla(int n, String medalla) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Te faltan $n para $medalla',
      one: 'Te falta 1 para $medalla',
    );
    return '$_temp0';
  }

  @override
  String logrosSiguienteEs(String nombre, String medalla) {
    return 'Siguiente: $nombre, $medalla';
  }

  @override
  String get logrosSerieCompleta => 'Serie completa';

  @override
  String get valTitulo => 'Valoración';

  @override
  String get valEditar => 'Editar valoración';

  @override
  String get valComoTeSentiste => '¿Cómo te sentiste?';

  @override
  String get valHintNota => 'Añade una nota (opcional)';

  @override
  String get celLogroDesbloqueado => '¡Logro desbloqueado!';

  @override
  String get celGenial => '¡Genial!';

  @override
  String get celVerLogros => 'Ver mis logros';

  @override
  String get logroDescPrimerosPasos => 'Completa tu primer hábito';

  @override
  String get logroDescBienvenido => 'Personaliza tu perfil de usuario';

  @override
  String get logroDescLoginGoogle => 'Inicia sesión usando tu cuenta de Google';

  @override
  String get logroDescInteraccionResena =>
      'Interactúa con la valoración de la app en Google Play';

  @override
  String get logroDescIdentidadProfundidad =>
      'Consigue la identidad Profundidad';

  @override
  String get logroDescIdentidadNeotokyoPlus =>
      'Consigue la identidad Neotokyo+';

  @override
  String get logroDescIdentidadDulce => 'Consigue la identidad Dulce';

  @override
  String get logroDescMascotaCria => 'Nori pasa de huevo a cría';

  @override
  String get logroDescMascotaAdulto => 'Nori pasa de cría a adulto';

  @override
  String get prodDescEscudoRacha =>
      'Protege tu racha durante 1 día si olvidas completar tu hábito';

  @override
  String get prodDescTemaProfundidad =>
      'Un viaje espacial entre constelaciones, estrellas fugaces y cohetes';

  @override
  String get prodDescTemaNeotokyoPlus =>
      'Neón sobre negro, ángulos cortados y letra técnica';

  @override
  String get prodDescTemaDulce =>
      'Rosa suave, formas de píldora y un guiño manuscrito';

  @override
  String get prodDescComidaBasica =>
      'Bayas del bosque para Nori: alimentan y dan experiencia.';

  @override
  String get prodDescComidaAguaFresca =>
      'Agua fresca para Nori: alimenta y da experiencia.';

  @override
  String get prodDescComidaChocolate =>
      'Chocolate caliente para Nori: alimenta y da experiencia.';

  @override
  String get prodDescComidaTurron =>
      'Turrón para Nori: alimenta y da experiencia.';

  @override
  String get prodDescComidaAguaGas =>
      'Agua con gas para Nori: alimenta y da experiencia.';

  @override
  String get prodDescComidaMiel =>
      'Miel de flor para Nori: alimenta y da experiencia.';

  @override
  String get prodPrendaGorroLana => 'Gorro de lana';

  @override
  String get prodPrendaBufanda => 'Bufanda de rayas';

  @override
  String get prodPrendaGorroNoel => 'Gorro de Papá Noel';

  @override
  String get prodPrendaTrajeNoel => 'Traje de Papá Noel';

  @override
  String get prodDescPrendaGorroLana =>
      'Para las mañanas frías. El brote sigue asomando.';

  @override
  String get prodDescPrendaBufanda => 'Calentita, a rayas y con flecos.';

  @override
  String get prodDescPrendaGorroNoel => 'Con borla. Tapa el brote.';

  @override
  String get prodDescPrendaTrajeNoel =>
      'Rojo, con cinturón y hebilla dorada. Se ve desde que Nori es cría.';

  @override
  String get coleccionInvierno => 'Invierno';

  @override
  String get coleccionNavidad => 'Navidad';

  @override
  String get coleccionBasica => 'Básica';

  @override
  String get coleccionBrote => 'Brote';

  @override
  String get mascotaSitioCabeza => 'Cabeza';

  @override
  String get mascotaSitioFase => 'Fase';

  @override
  String get mascotaSitioCuerpo => 'Cuerpo';

  @override
  String get vestidorTitulo => 'Vestidor';

  @override
  String get vestidorNada => 'Nada';

  @override
  String vestidorSeVeraCuando(String fase) {
    return 'Se verá cuando Nori sea $fase';
  }

  @override
  String get tiendaSeccionNori => 'Nori';

  @override
  String tiendaHastaEl(String fecha) {
    return 'Hasta el $fecha';
  }

  @override
  String get tiendaGratis => 'Gratis';

  @override
  String get tiendaTuyo => 'Tuyo';

  @override
  String get tiendaCompraRechazada =>
      'No se ha podido comprar. Hemos puesto la tienda al día.';

  @override
  String get aparienciaTitulo => 'Apariencia';

  @override
  String get aparienciaExplicacion =>
      'Elige cómo se ve tu Norday: los colores, las letras y el mundo de Nori.';

  @override
  String get aparienciaVerTienda => 'Ver más identidades en la tienda';

  @override
  String get tiendaProbar => 'Probar';

  @override
  String get tiendaPestanaNori => 'Nori';

  @override
  String get tiendaPestanaCasa => 'Casa';

  @override
  String get tiendaPestanaIdentidades => 'Identidades';

  @override
  String get tiendaPestanaComida => 'Comida y pausas';

  @override
  String get tiendaPestanaComidaSola => 'Comida';

  @override
  String get tiendaTemporadaNovedades => 'Temporada y novedades';

  @override
  String get tiendaTemporada => 'Temporada';

  @override
  String get tiendaDesplegar => 'desplegar';

  @override
  String get tiendaPlegar => 'plegar';

  @override
  String get tiendaNuevo => 'Nuevo';

  @override
  String get tiendaInsigniaTemporada => 'Temporada';

  @override
  String get tiendaPestanaVacia => 'Aquí no hay nada a la venta ahora mismo.';

  @override
  String tiendaColeccionTuyas(int tuyas, int total) {
    return '$tuyas de $total tuyas';
  }

  @override
  String get tiendaColeccionEntera => 'tuya entera';

  @override
  String tiendaVerTodas(int n) {
    return 'Ver las $n';
  }

  @override
  String get tiendaFiltroTodas => 'Todas';

  @override
  String get tiendaPonermeloAhora => 'Ponérmelo ahora';

  @override
  String get tiendaSeguirMirando => 'Seguir mirando';

  @override
  String get logroCatInicio => 'Inicio';

  @override
  String get logroCatConstancia => 'Constancia';

  @override
  String get logroCatVolumen => 'Volumen';

  @override
  String get logroCatVariedad => 'Variedad';

  @override
  String get logroCatExploracion => 'Exploración';

  @override
  String get logroCatIdentidad => 'Identidad';

  @override
  String get logroCatMascota => 'Nori';

  @override
  String get logroCatRitmo => 'Ritmo';

  @override
  String get logroCatMemoria => 'Memoria';

  @override
  String get nivelFacil => 'Fácil';

  @override
  String get nivelMedio => 'Medio';

  @override
  String get nivelDificil => 'Difícil';

  @override
  String logrosSubtitulo(String descripcion, String categoria, String nivel) {
    return '$descripcion\n$categoria · $nivel';
  }

  @override
  String get errorSinConexion =>
      'Sin conexión. Comprueba tu red e inténtalo de nuevo.';

  @override
  String get errorTimeout =>
      'La conexión ha tardado demasiado. Inténtalo de nuevo.';

  @override
  String get errorServidor =>
      'El servidor no responde bien ahora mismo. Inténtalo en unos minutos.';

  @override
  String get errorSesionCaducada =>
      'Tu sesión ha caducado. Vuelve a iniciar sesión.';

  @override
  String get errorRespuesta =>
      'El servidor ha respondido algo que no esperábamos. Inténtalo de nuevo.';

  @override
  String get errorGenerico =>
      'No se ha podido completar la operación. Inténtalo de nuevo.';

  @override
  String get loginCredenciales => 'Correo o contraseña incorrectos.';

  @override
  String get identidadTitulo => 'Elige tu identidad';

  @override
  String get identidadSubtitulo =>
      'Así se verá tu app. Desliza para ver las tres; las demás se compran luego en la tienda.';

  @override
  String get identidadElegir => 'Elegir esta';

  @override
  String get identidadYaTengoCuenta => 'Ya tengo cuenta';

  @override
  String get perfilInvitadoTexto =>
      'Ahora Nori y tus hábitos solo están en este móvil. Guárdalos en tu cuenta para no perderlos.';

  @override
  String get perfilInvitadoGuardar => 'Guardar mi cuenta';

  @override
  String get perfilInvitadoBorrar => 'Borrar mis datos';

  @override
  String get perfilInvitadoBorrarTitulo => '¿Borrar tus datos?';

  @override
  String get perfilInvitadoBorrarCuerpo =>
      'Se borrarán Nori, tus hábitos y todo lo que has hecho. Como aún no tienes cuenta, no se podrán recuperar.';

  @override
  String get perfilInvitadoSiBorrar => 'Sí, borrar mis datos';

  @override
  String get identidadErrorGenerico => 'No se ha podido guardar tu elección.';

  @override
  String get identidadErrorCatalogo =>
      'No se han podido cargar las identidades.';

  @override
  String get reintentar => 'Reintentar';

  @override
  String get tiendaAyudaEtiqueta => 'Ayuda sobre la tienda';

  @override
  String get tiendaAyuda =>
      'Gasta aquí tus monedas: comida para Nori, identidades, ropa y más.';

  @override
  String get tiendaPista =>
      'Aquí gastas tus monedas. La comida le da experiencia a Nori.';

  @override
  String get ayudaSaberMas => 'Saber más →';

  @override
  String get logroRecetario3 => 'Paladar curioso';

  @override
  String get logroDescRecetario3 => 'Prueba 3 comidas distintas';

  @override
  String get logroRecetarioCompleto => 'Recetario completo';

  @override
  String get logroDescRecetarioCompleto => 'Prueba todas las comidas de Nori';

  @override
  String get recuerdoComidaAguaFresca =>
      'El agua fresca sabe a mañana de lluvia.';

  @override
  String get recuerdoComidaBasica =>
      'Las bayas del bosque saben a paseo largo.';

  @override
  String get recuerdoComidaChocolate =>
      'El chocolate caliente sabe a manta y ventana empañada.';

  @override
  String get recuerdoComidaTurron => 'El turrón sabe a mesa llena y risas.';

  @override
  String get recuerdoComidaAguaGas =>
      'El agua con gas hace cosquillas por dentro. ¡Hip!';

  @override
  String get recuerdoComidaMiel =>
      'La miel de flor sabe a tarde de sol en el jardín.';

  @override
  String get recetarioTitulo => 'El libro de comidas de Nori';

  @override
  String recetarioProgreso(int n, int total) {
    return '$n de $total';
  }

  @override
  String recetarioEntrada(int n, int total) {
    return 'El recetario de Nori · $n de $total';
  }

  @override
  String recetarioProbo(String fecha) {
    return 'La probó el $fecha';
  }

  @override
  String recetarioVeces(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Se la ha comido $n veces',
      one: 'Se la ha comido 1 vez',
    );
    return '$_temp0';
  }

  @override
  String get recetarioVacioTitulo => 'Aún no hay comidas';

  @override
  String get recetarioVacioTexto =>
      'Cuando Nori pruebe una comida, aparecerá aquí.';

  @override
  String get recetarioSinProbar => '???';

  @override
  String get recetarioPistaTienda => 'En la tienda';

  @override
  String get recetarioPistaTemporada => 'Vuelve en su temporada';

  @override
  String get recetarioNuevo => '¡Nuevo en el libro de comidas!';

  @override
  String get constelacionPolar => 'Estrella Polar';

  @override
  String get constelacionPunteros => 'Los Punteros';

  @override
  String get constelacionCinturon => 'Cinturón de Orión';

  @override
  String get constelacionCruzSur => 'Cruz del Sur';

  @override
  String get constelacionCasiopea => 'Casiopea';

  @override
  String get constelacionLira => 'Lira';

  @override
  String get constelacionOsaMayor => 'Osa Mayor';

  @override
  String get constelacionOrion => 'Orión';

  @override
  String get ramoUnaRosa => 'Una rosa';

  @override
  String get ramoDetalle => 'Un mimo';

  @override
  String get ramoRamillete => 'Un ramillete';

  @override
  String get ramoCampo => 'Flores para ti';

  @override
  String get ramoPrimavera => 'Un ramo que sonríe';

  @override
  String get ramoJardin => 'Jardín en flor';

  @override
  String get ramoFiesta => 'Ramo de ensueño';

  @override
  String get ramoGrande => 'El ramo más bonito';

  @override
  String get letreroLuna => 'La luna';

  @override
  String get letreroTaza => 'La taza';

  @override
  String get letreroGato => 'El gato';

  @override
  String get letreroRamen => 'El ramen';

  @override
  String get letreroTorii => 'El torii';

  @override
  String get letreroOla => 'La ola';

  @override
  String get letreroKoi => 'El koi';

  @override
  String get letreroNori => 'Nori';

  @override
  String indicadorNivel(int n) {
    return 'Nivel $n de 5';
  }

  @override
  String get actualizacionTitulo => 'Hay una versión nueva';

  @override
  String get actualizacionTexto =>
      'Para seguir usando Norday, actualiza la app. Tu progreso se queda tal cual.';

  @override
  String get actualizacionBoton => 'Actualizar ahora';

  @override
  String get avisoActualizacionTexto => 'Hay una versión nueva lista.';

  @override
  String get avisoActualizacionReiniciar => 'Reiniciar';

  @override
  String get versionRecomendadaTitulo => 'Hay una versión nueva';

  @override
  String get versionRecomendadaTexto =>
      'Trae mejoras para ti y para Nori. Se actualiza en un momento desde Google Play.';

  @override
  String get versionRecomendadaActualizar => 'Actualizar';

  @override
  String get versionRecomendadaAhoraNo => 'Ahora no';

  @override
  String sesionAvisoSalir(int segundos) {
    return 'Si sales más de $segundos segundos, se acaba la sesión';
  }

  @override
  String get sesionAvisoGraciaTitulo => 'Vuelve a tu sesión';

  @override
  String sesionAvisoGraciaCuerpo(int segundos) {
    return 'Si no vuelves en $segundos s, la pierdes.';
  }

  @override
  String sesionAvisoGraciaCuerpoCuenta(int segundos) {
    return 'Si no vuelves en $segundos s, se acaba aquí. Lo hecho cuenta.';
  }

  @override
  String get sesionAvisoFinTitulo => 'Sesión completada';

  @override
  String get sesionAvisoFinCuerpo =>
      'Has llegado al final. Entra para ver el resultado.';

  @override
  String aroCuentaAtrasEtiqueta(int minutos) {
    String _temp0 = intl.Intl.pluralLogic(
      minutos,
      locale: localeName,
      other: 'Quedan $minutos minutos',
      one: 'Queda 1 minuto',
      zero: 'Tiempo cumplido',
    );
    return '$_temp0';
  }

  @override
  String noriLleva(String prendas) {
    return 'Lleva: $prendas';
  }

  @override
  String get widgetNoriEmpieza => 'Empieza cuando quieras';

  @override
  String get widgetNoriSinSesion => 'Abre Norday y conoce a Nori';

  @override
  String get widgetNoriTodoHecho => '¡Todo hecho por hoy!';

  @override
  String widgetNoriProgreso(String hechos, String total) {
    return '$hechos de $total hoy';
  }

  @override
  String widgetNoriProgresoCorto(String hechos, String total) {
    return '$hechos de $total';
  }

  @override
  String widgetNoriAccesible(String frase, String hechos, String total) {
    return 'Nori, $frase. $hechos de $total hoy. Toca para abrir Norday.';
  }

  @override
  String get hojaWidgetTitulo => 'Nori en tu pantalla de inicio';

  @override
  String get hojaWidgetTexto =>
      'Lleva a Nori a tu pantalla de inicio. Verás cómo está y cómo va tu día sin abrir la app.';

  @override
  String get hojaWidgetSubtitulo => 'Elige el tamaño. Puedes poner más de uno.';

  @override
  String get hojaWidgetTamanoPequeno => 'Pequeño';

  @override
  String get hojaWidgetTamanoMediano => 'Mediano';

  @override
  String get hojaWidgetTamanoGrande => 'Grande';

  @override
  String hojaWidgetNombreTamano(String nombre, String medida) {
    return '$nombre · $medida';
  }

  @override
  String get hojaWidgetLineaPequeno => 'Nori y cuántos llevas hoy.';

  @override
  String get hojaWidgetLineaMediano => 'Nori grande y el anillo del día.';

  @override
  String get hojaWidgetLineaGrande =>
      'Tu lista de hoy. Márcala sin abrir la app.';

  @override
  String get hojaWidgetMarcaDesdeAqui => 'Marca desde aquí';

  @override
  String get hojaWidgetAnadirInicio => 'Añadir a la pantalla de inicio';

  @override
  String get hojaWidgetPaso1 =>
      'Mantén pulsado un hueco de tu pantalla de inicio';

  @override
  String get hojaWidgetPaso2 => 'Toca «Widgets» y busca Norday';

  @override
  String get hojaWidgetPaso3 => 'Arrastra a Nori donde quieras';

  @override
  String hojaWidgetPaso3Tamano(String medida) {
    return 'Arrastra el de $medida donde quieras';
  }

  @override
  String get hojaWidgetEntendido => 'Entendido';

  @override
  String get hojaWidgetAhoraNo => 'Ahora no';

  @override
  String get logroHabitosPrimerHabito => 'Tu primer hábito propio';

  @override
  String get logroHabitosPrimeraCategoria => 'Organizado desde el día 1';

  @override
  String get logroHabitosRacha3 => 'A la tercera';

  @override
  String get logroHabitosRacha7 => 'Ya van siete';

  @override
  String get logroHabitosRachaRecuperada => 'Resiliencia';

  @override
  String get logroHabitosRacha10 => 'Dos dígitos';

  @override
  String get logroHabitosRacha15 => 'Quince firmes';

  @override
  String get logroHabitosRacha20 => 'Veinte hechas';

  @override
  String get logroHabitosRacha25 => 'Cuarto de cien';

  @override
  String get logroHabitosRacha30 => 'Coge forma';

  @override
  String get logroHabitosRacha35 => 'Paso a paso';

  @override
  String get logroHabitosRacha40 => 'Cuarenta';

  @override
  String get logroHabitosRacha45 => 'Constancia probada';

  @override
  String get logroHabitosRacha50 => 'Medio centenar';

  @override
  String get logroHabitosRacha55 => 'Sin mirar atrás';

  @override
  String get logroHabitosRacha60 => 'Sesenta';

  @override
  String get logroHabitosRacha65 => 'Rutina asentada';

  @override
  String get logroHabitosRacha70 => 'Setenta';

  @override
  String get logroHabitosRacha75 => 'Tres cuartos de cien';

  @override
  String get logroHabitosRacha80 => 'Ochenta';

  @override
  String get logroHabitosRacha85 => 'Recta final';

  @override
  String get logroHabitosRacha90 => 'Casi cien';

  @override
  String get logroHabitosRacha100 => 'Maestro de la constancia';

  @override
  String get logroHabitosRacha150 => 'Ciento cincuenta';

  @override
  String get logroHabitosRacha200 => 'Doscientas';

  @override
  String get logroHabitosRacha250 => 'Doscientas cincuenta';

  @override
  String get logroHabitosRacha300 => 'Trescientas';

  @override
  String get logroHabitosRacha365 => 'Leyenda';

  @override
  String get logroHabitosHabitosActivos3 => 'Coleccionista de hábitos';

  @override
  String get logroHabitosHabitosActivos5 => 'Vida equilibrada';

  @override
  String get logroHabitosRegistros100 => 'Cien no es nada';

  @override
  String get logroHabitosRegistros500 => 'Quinientos y contando';

  @override
  String get logroHabitosRegistros1000 => 'Mil pasos';

  @override
  String get logroHabitosCategorias3 => 'Explorador de categorías';

  @override
  String get logroHabitosCategorias5 => 'Todoterreno';

  @override
  String get logroHabitosPrimeraNota => 'Historias que contar';

  @override
  String get logroHabitosRitmoBueno => 'Coge el paso';

  @override
  String get logroHabitosRitmoFuerte => 'A buen paso';

  @override
  String get logroHabitosRitmoImparable => 'Paso firme';

  @override
  String get logroHabitosRitmoGeneralFuerte => 'Todo en marcha';

  @override
  String get logroHabitosRitmoTodos => 'Todos a una';

  @override
  String get logroHabitosRitmoVuelta => 'De vuelta';

  @override
  String get logroDescHabitosPrimerHabito =>
      'Crea tu primer hábito personalizado';

  @override
  String get logroDescHabitosPrimeraCategoria =>
      'Crea tu primera categoría personalizada';

  @override
  String get logroDescHabitosRacha3 => 'Completa un mismo hábito 3 días';

  @override
  String get logroDescHabitosRacha7 => 'Completa un mismo hábito 7 días';

  @override
  String get logroDescHabitosRachaRecuperada =>
      'Vuelve a un hábito después de unos días sin hacerlo';

  @override
  String get logroDescHabitosRacha10 => 'Completa un mismo hábito 10 días';

  @override
  String get logroDescHabitosRacha15 => 'Completa un mismo hábito 15 días';

  @override
  String get logroDescHabitosRacha20 => 'Completa un mismo hábito 20 días';

  @override
  String get logroDescHabitosRacha25 => 'Completa un mismo hábito 25 días';

  @override
  String get logroDescHabitosRacha30 => 'Completa un mismo hábito 30 días';

  @override
  String get logroDescHabitosRacha35 => 'Completa un mismo hábito 35 días';

  @override
  String get logroDescHabitosRacha40 => 'Completa un mismo hábito 40 días';

  @override
  String get logroDescHabitosRacha45 => 'Completa un mismo hábito 45 días';

  @override
  String get logroDescHabitosRacha50 => 'Completa un mismo hábito 50 días';

  @override
  String get logroDescHabitosRacha55 => 'Completa un mismo hábito 55 días';

  @override
  String get logroDescHabitosRacha60 => 'Completa un mismo hábito 60 días';

  @override
  String get logroDescHabitosRacha65 => 'Completa un mismo hábito 65 días';

  @override
  String get logroDescHabitosRacha70 => 'Completa un mismo hábito 70 días';

  @override
  String get logroDescHabitosRacha75 => 'Completa un mismo hábito 75 días';

  @override
  String get logroDescHabitosRacha80 => 'Completa un mismo hábito 80 días';

  @override
  String get logroDescHabitosRacha85 => 'Completa un mismo hábito 85 días';

  @override
  String get logroDescHabitosRacha90 => 'Completa un mismo hábito 90 días';

  @override
  String get logroDescHabitosRacha100 => 'Completa un mismo hábito 100 días';

  @override
  String get logroDescHabitosRacha150 => 'Completa un mismo hábito 150 días';

  @override
  String get logroDescHabitosRacha200 => 'Completa un mismo hábito 200 días';

  @override
  String get logroDescHabitosRacha250 => 'Completa un mismo hábito 250 días';

  @override
  String get logroDescHabitosRacha300 => 'Completa un mismo hábito 300 días';

  @override
  String get logroDescHabitosRacha365 => 'Completa un mismo hábito 365 días';

  @override
  String get logroDescHabitosHabitosActivos3 =>
      'Ten 3 hábitos activos a la vez';

  @override
  String get logroDescHabitosHabitosActivos5 =>
      'Ten 5 hábitos activos a la vez';

  @override
  String get logroDescHabitosRegistros100 =>
      'Alcanza 100 registros completados en total';

  @override
  String get logroDescHabitosRegistros500 =>
      'Alcanza 500 registros completados en total';

  @override
  String get logroDescHabitosRegistros1000 =>
      'Alcanza 1000 registros completados en total';

  @override
  String get logroDescHabitosCategorias3 =>
      'Usa 3 categorías distintas en tus hábitos';

  @override
  String get logroDescHabitosCategorias5 => 'Usa 5 categorías distintas';

  @override
  String get logroDescHabitosPrimeraNota => 'Añade una nota a un registro';

  @override
  String get logroDescHabitosRitmoBueno => 'Lleva un hábito a «Buen ritmo»';

  @override
  String get logroDescHabitosRitmoFuerte => 'Lleva un hábito a «Gran ritmo»';

  @override
  String get logroDescHabitosRitmoImparable => 'Lleva un hábito a «Imparable»';

  @override
  String get logroDescHabitosRitmoGeneralFuerte =>
      'Lleva tu ritmo general a «Gran ritmo»';

  @override
  String get logroDescHabitosRitmoTodos =>
      'Ten tres hábitos o más, todos en «Buen ritmo» o por encima';

  @override
  String get logroDescHabitosRitmoVuelta =>
      'Sube un hábito de «Retomando» a «Buen ritmo» en una semana';

  @override
  String get logroEnfoquePrimeraSesion => 'Primer foco';

  @override
  String get logroEnfoqueDia => 'Día de enfoque';

  @override
  String get logroEnfoqueConDestino => 'Minutos con destino';

  @override
  String get logroEnfoqueDias3 => 'Tres días';

  @override
  String get logroEnfoqueDias7 => 'Una semana de foco';

  @override
  String get logroEnfoqueDias30 => 'Un mes de foco';

  @override
  String get logroEnfoqueDias100 => 'Cien días';

  @override
  String get logroEnfoqueRacha3 => 'Tres seguidos';

  @override
  String get logroEnfoqueRacha7 => 'Siete seguidos';

  @override
  String get logroEnfoqueRacha30 => 'Treinta seguidos';

  @override
  String get logroEnfoqueHoras5 => 'Cinco horas';

  @override
  String get logroEnfoqueHoras25 => 'Veinticinco horas';

  @override
  String get logroEnfoqueHoras100 => 'Cien horas';

  @override
  String get logroEnfoqueHoras500 => 'Quinientas horas';

  @override
  String get logroEnfoqueSesion60 => 'Una hora seguida';

  @override
  String get logroEnfoqueSesion120 => 'Maratón';

  @override
  String get logroEnfoqueCuatro => 'Cuatro seguidas';

  @override
  String get logroEnfoqueSinRendirse => 'Sin rendirse';

  @override
  String get logroEnfoqueTope => 'Al máximo';

  @override
  String get logroEnfoqueManana => 'A primera hora';

  @override
  String get logroEnfoqueNoche => 'Turno de noche';

  @override
  String get logroDescEnfoquePrimeraSesion =>
      'Termina tu primera sesión de concentración';

  @override
  String get logroDescEnfoqueDia =>
      'Llega a 50 minutos de concentración en un día';

  @override
  String get logroDescEnfoqueConDestino =>
      'Envía una sesión a un hábito de Norday Habits';

  @override
  String get logroDescEnfoqueDias3 => 'Concéntrate 3 días distintos';

  @override
  String get logroDescEnfoqueDias7 => 'Concéntrate 7 días distintos';

  @override
  String get logroDescEnfoqueDias30 => 'Concéntrate 30 días distintos';

  @override
  String get logroDescEnfoqueDias100 => 'Concéntrate 100 días distintos';

  @override
  String get logroDescEnfoqueRacha3 => 'Concéntrate 3 días seguidos';

  @override
  String get logroDescEnfoqueRacha7 => 'Concéntrate 7 días seguidos';

  @override
  String get logroDescEnfoqueRacha30 => 'Concéntrate 30 días seguidos';

  @override
  String get logroDescEnfoqueHoras5 => 'Suma 5 horas de concentración';

  @override
  String get logroDescEnfoqueHoras25 => 'Suma 25 horas de concentración';

  @override
  String get logroDescEnfoqueHoras100 => 'Suma 100 horas de concentración';

  @override
  String get logroDescEnfoqueHoras500 => 'Suma 500 horas de concentración';

  @override
  String get logroDescEnfoqueSesion60 =>
      'Completa una sesión de 60 minutos o más';

  @override
  String get logroDescEnfoqueSesion120 => 'Completa una sesión de 120 minutos';

  @override
  String get logroDescEnfoqueCuatro => 'Completa 4 sesiones en un día';

  @override
  String get logroDescEnfoqueSinRendirse =>
      'Haz 10 sesiones seguidas sin perder ninguna';

  @override
  String get logroDescEnfoqueTope =>
      'Llega al tope de monedas de las sesiones en un día';

  @override
  String get logroDescEnfoqueManana => 'Empieza una sesión antes de las 8:00';

  @override
  String get logroDescEnfoqueNoche =>
      'Empieza una sesión a las 22:00 o más tarde';

  @override
  String get logroOrigenHabits => 'Habits';

  @override
  String get logroOrigenFocus => 'Focus';

  @override
  String get logroOrigenConocimiento => 'Conocimiento';

  @override
  String get cuartoAvisoTitulo => '¡Nori estrena cuarto!';

  @override
  String get cuartoAvisoTexto =>
      'Ya tiene lo básico para empezar. Con Decorar puedes cambiar cada pieza, como la cama o la ventana, y en la tienda hay cosas nuevas.';

  @override
  String get novedadAhoraNo => 'Ahora no';

  @override
  String get cuartoAvisoBoton => '¡A verlo!';

  @override
  String get cuartoTocarNori => 'Nori: cómo está';

  @override
  String get cuartoError => 'No se ha podido abrir el cuarto de Nori.';

  @override
  String get objetoEquipado => 'Equipado';

  @override
  String get objetoProbando => 'Probando';

  @override
  String get objetoTuyo => 'Tuyo';

  @override
  String objetoPor(int n) {
    return '×$n';
  }

  @override
  String objetoTienes(int n) {
    return 'Tienes $n';
  }

  @override
  String objetoPrecio(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n monedas',
      one: '1 moneda',
    );
    return '$_temp0';
  }

  @override
  String get objetoGratis => 'Gratis';

  @override
  String objetoTeFaltan(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Te faltan $n monedas',
      one: 'Te falta 1 moneda',
    );
    return '$_temp0';
  }

  @override
  String objetoTeFaltanCorto(int n) {
    return 'Te faltan $n';
  }

  @override
  String objetoComprarPor(String precio) {
    return 'Comprar por $precio';
  }

  @override
  String get objetoConseguirGratis => 'Conseguir gratis';

  @override
  String objetoConFecha(String texto, String fecha) {
    return '$texto · hasta el $fecha';
  }

  @override
  String get objetoNada => 'Nada';

  @override
  String get bienvenidaEntrarCorreo => 'Entrar con mi correo';

  @override
  String get bienvenidaSinCuenta => 'Empezar sin cuenta';

  @override
  String get bienvenidaSinCuentaNota => 'Podrás guardar a Nori cuando quieras';

  @override
  String aroHaciaArribaEtiqueta(int minutos) {
    String _temp0 = intl.Intl.pluralLogic(
      minutos,
      locale: localeName,
      other: 'Llevas $minutos minutos',
      one: 'Llevas 1 minuto',
    );
    return '$_temp0';
  }

  @override
  String get catSalud => 'Salud';

  @override
  String get catDeporte => 'Deporte';

  @override
  String get catAlimentacion => 'Alimentación';

  @override
  String get catMente => 'Mente';

  @override
  String get catTrabajo => 'Trabajo';

  @override
  String get catEstudio => 'Estudio';

  @override
  String get catFinanzas => 'Finanzas';

  @override
  String get catSocial => 'Social';

  @override
  String get catCreatividad => 'Creatividad';

  @override
  String get catSueno => 'Sueño';

  @override
  String get comoNosConocisteTitulo => '¿Cómo me has encontrado?';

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
  String get comoNosConocisteGooglePlay => 'Buscando en Google Play';

  @override
  String get comoNosConocisteRecomendacion => 'Me lo recomendó alguien';

  @override
  String get comoNosConocisteLinkedin => 'LinkedIn';

  @override
  String get comoNosConocisteOtro => 'Otro';

  @override
  String get comoNosConocisteSaltar => 'Saltar';
}
