// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'norday_core_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Portuguese (`pt`).
class NordayCoreLocalizationsPt extends NordayCoreLocalizations {
  NordayCoreLocalizationsPt([String locale = 'pt']) : super(locale);

  @override
  String get hojaNada => 'Nada';

  @override
  String get hojaMasEnTienda => 'Mais na loja';

  @override
  String get hojaComprarComida => 'Comprar comida';

  @override
  String get hojaComprar => 'Comprar';

  @override
  String get hojaTienda => 'Loja';

  @override
  String get hojaSinComida => 'Já não tens comida. Há mais na loja.';

  @override
  String get hojaComida => 'Comida';

  @override
  String get hojaComprarMas => 'Comprar mais';

  @override
  String get hojaEnUso => 'Em uso';

  @override
  String get hojaLoTienes => 'Já tens';

  @override
  String get hojaNuevo => 'Novo';

  @override
  String get hojaDejar => 'Deixar';

  @override
  String get hojaComprarPoner => 'Comprar e pôr';

  @override
  String hojaPrecio(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n moedas',
      one: '1 moeda',
    );
    return '$_temp0';
  }

  @override
  String hojaTienes(int n) {
    return 'Tens $n';
  }

  @override
  String hojaPruebaPrecio(String nombre, int precio) {
    String _temp0 = intl.Intl.pluralLogic(
      precio,
      locale: localeName,
      other: '$precio moedas',
      one: '1 moeda',
    );
    return '$nombre · $_temp0';
  }

  @override
  String hojaPruebaQuedarian(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Ficarias com $n moedas',
      one: 'Ficarias com 1 moeda',
    );
    return '$_temp0';
  }

  @override
  String get casillaAlfombra => 'Tapete';

  @override
  String get casillaPlanta => 'Planta';

  @override
  String get casillaLamparaLeer => 'Candeeiro de leitura';

  @override
  String get casillaCama => 'Cama';

  @override
  String get casillaMesilla => 'Mesa de cabeceira';

  @override
  String get casillaDespertador => 'Despertador';

  @override
  String get casillaLibreria => 'Estante';

  @override
  String get casillaSillon => 'Poltrona';

  @override
  String get casillaLamparaTecho => 'Candeeiro de teto';

  @override
  String get casillaVentana => 'Janela';

  @override
  String get casillaCortina => 'Cortina';

  @override
  String get casillaPared => 'Parede';

  @override
  String get casillaSuelo => 'Chão';

  @override
  String get casillaTecho => 'Teto';

  @override
  String get casaProbando => 'A experimentar';

  @override
  String get prodFondoAtardecer => 'Pôr do sol';

  @override
  String get prodFondoLluvia => 'Chuva';

  @override
  String get prodDescFondoAtardecer =>
      'O céu fica cor de laranja atrás da casa.';

  @override
  String get prodDescFondoLluvia =>
      'Chove lá fora; cá dentro, Nori está confortável.';

  @override
  String get prodObjetoAlfombraRedonda => 'Tapete redondo';

  @override
  String get prodDescObjetoAlfombraRedonda =>
      'Redondo e fofo: o primeiro presente da casa.';

  @override
  String get prodObjetoCojinGrande => 'Almofada grande';

  @override
  String get prodDescObjetoCojinGrande => 'Para afundar nela a tarde toda.';

  @override
  String get prodObjetoEsteraHojas => 'Esteira de folhas';

  @override
  String get prodDescObjetoEsteraHojas => 'Tecida com folhas; cheira a campo.';

  @override
  String get prodObjetoMonstera => 'Monstera em vaso';

  @override
  String get prodDescObjetoMonstera =>
      'Folhas grandes com buracos. O Nori rega-a.';

  @override
  String get prodObjetoBonsai => 'Bonsai';

  @override
  String get prodDescObjetoBonsai => 'Uma árvore pequena que pede paciência.';

  @override
  String get prodObjetoGirasol => 'Girassol em vaso';

  @override
  String get prodDescObjetoGirasol => 'Sempre virado para a luz, como o Nori.';

  @override
  String get prodObjetoLamparaPie => 'Candeeiro de pé';

  @override
  String get prodDescObjetoLamparaPie => 'Luz quente para ler junto ao Nori.';

  @override
  String get prodObjetoPilaLibros => 'Pilha de livros';

  @override
  String get prodDescObjetoPilaLibros =>
      'Os que o Nori já leu e os que vai ler.';

  @override
  String get prodObjetoFarolillo => 'Lanterna de papel';

  @override
  String get prodDescObjetoFarolillo => 'Uma luzinha de papel para as noites.';

  @override
  String get prodObjetoBanderines => 'Bandeirinhas';

  @override
  String get prodDescObjetoBanderines =>
      'Coloridas, para que cada dia pareça festa.';

  @override
  String get prodObjetoLucesInvierno => 'Luzes de inverno';

  @override
  String get prodDescObjetoLucesInvierno =>
      'Um fio de luzes para os dias curtos.';

  @override
  String get casaComer => 'Comer';

  @override
  String get casaCompartir => 'Partilhar';

  @override
  String get casaVestir => 'Vestir';

  @override
  String get casaNecesitaMesilla => 'Precisa de uma mesa de cabeceira';

  @override
  String get casaIrAMesilla => 'Ir para Mesa de cabeceira';

  @override
  String get casaDecorar => 'Decorar';

  @override
  String get momentoVerHabitos => 'Ver os meus hábitos';

  @override
  String get momentoLuego => 'Depois';

  @override
  String get momentoSinHabitos =>
      'Hoje não tens hábitos. O Nori descansa contigo.';

  @override
  String get momentoCieloSinEmpezar =>
      'O Nori olha para o céu: a tua constelação de hoje ainda está às escuras.';

  @override
  String momentoCieloMedias(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'O Nori contou as estrelas da tua constelação: faltam $n!',
      one: 'O Nori contou as estrelas da tua constelação: falta uma!',
    );
    return '$_temp0';
  }

  @override
  String get momentoCieloCompleta =>
      'Constelação completa! O Nori não para de olhar para ela.';

  @override
  String get momentoCiudadSinEmpezar =>
      'O Nori espera à janela: a cidade ainda está apagada.';

  @override
  String momentoCiudadMedias(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'O Nori viu acender-se outra janela. Faltam $n!',
      one: 'O Nori viu acender-se outra janela. Falta uma!',
    );
    return '$_temp0';
  }

  @override
  String get momentoCiudadCompleta =>
      'A cidade inteira acesa! O Nori não cabe em si de contente.';

  @override
  String get momentoRamoSinEmpezar =>
      'O Nori deixou a jarra pronta para o ramo de hoje.';

  @override
  String momentoRamoMedias(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'O Nori pôs mais uma flor no ramo. Faltam $n!',
      one: 'O Nori pôs mais uma flor no ramo. Falta uma!',
    );
    return '$_temp0';
  }

  @override
  String get momentoRamoCompleta => 'Ramo completo! O Nori pô-lo à janela.';

  @override
  String get appTitulo => 'Norday';

  @override
  String get idioma => 'Idioma';

  @override
  String get zonaHoraria => 'Fuso horário';

  @override
  String get preferencias => 'Preferências';

  @override
  String get idiomaEs => 'Espanhol';

  @override
  String get idiomaEn => 'Inglês';

  @override
  String get idiomaPt => 'Português';

  @override
  String get guardar => 'Guardar';

  @override
  String get cancelar => 'Cancelar';

  @override
  String get menuCerrarSesionTitulo => 'Terminar sessão?';

  @override
  String get menuCerrarSesionAccion => 'Terminar sessão';

  @override
  String get zonaDetectada => 'Detetado do teu dispositivo';

  @override
  String get logroBienvenido => 'Bem-vindo/a';

  @override
  String get logroLoginGoogle => 'Ligado com Google';

  @override
  String get logroPrimerosPasos => 'Primeiros passos';

  @override
  String get logroInteraccionResena => 'A tua opinião conta';

  @override
  String get logroIdentidadProfundidad => 'Sob as estrelas';

  @override
  String get logroIdentidadNeotokyoPlus => 'Luzes de néon';

  @override
  String get logroIdentidadDulce => 'Com carinho';

  @override
  String get logroMascotaCria => 'Saiu da casca';

  @override
  String get logroMascotaAdulto => 'O Nori cresceu';

  @override
  String get prodEscudoRacha => 'Escudo de sequência';

  @override
  String get prodComidaBasica => 'Bagas do bosque';

  @override
  String get prodComidaAguaFresca => 'Água fresca';

  @override
  String get prodComidaChocolate => 'Chocolate quente';

  @override
  String get prodComidaTurron => 'Torrão';

  @override
  String get prodComidaAguaGas => 'Água com gás';

  @override
  String get prodComidaMiel => 'Mel de flor';

  @override
  String get fraseComidaAguaFresca => 'Fresquinha! As minhas folhas agradecem.';

  @override
  String get fraseComidaBasica => 'Bagas do bosque… sabem a passeio.';

  @override
  String get fraseComidaChocolate => 'Quentinho por dentro, como uma manta.';

  @override
  String get fraseComidaTurron => 'Torrão! Já cheira a Natal.';

  @override
  String get fraseComidaAguaGas => 'Bolhas! Acho que… hic!';

  @override
  String get fraseComidaMiel => 'Mel de flor… és tão doce comigo.';

  @override
  String get estadoComidaHipo => 'Com soluços';

  @override
  String get estadoComidaMimoso => 'Mimoso';

  @override
  String comerProbadas(int n, int total) {
    return '$n de $total provadas';
  }

  @override
  String comerHoyDe(int n, int max) {
    return 'Hoje: $n de $max';
  }

  @override
  String get comerHoyPuede => 'Hoje pode comer';

  @override
  String comerQuedan(int n) {
    return 'mais $n';
  }

  @override
  String get comerHoyListo => 'Por hoje já comeu';

  @override
  String get comerLibro => 'O livro de comidas';

  @override
  String get pistaCuarto =>
      'Este é o quarto do Nori. Com estes botões dás-lhe de comer, veste-lo e decoras o quarto dele.';

  @override
  String get pistaPrimeraComida =>
      'A primeira refeição dele! Cada comida nova fica no livro de comidas.';

  @override
  String get preferenciasSubtitulo => 'Idioma e fuso horário';

  @override
  String get sonido => 'Som';

  @override
  String get avisosApp => 'Avisos da Norday';

  @override
  String get avisosAppAyuda =>
      'No máximo dois por semana: quando passas dias sem aparecer ou uma semana fica a meio. Os teus lembretes não mudam.';

  @override
  String get avisosAppErrorGuardar =>
      'Não foi possível guardar a alteração. Tenta de novo.';

  @override
  String get cambiarZona => 'Alterar fuso horário';

  @override
  String get buscarZona => 'Procurar fuso';

  @override
  String get sinResultados => 'Sem resultados';

  @override
  String get preferenciasGuardadas => 'Preferências atualizadas';

  @override
  String get comunCerrar => 'Fechar';

  @override
  String get comunContinuar => 'Continuar';

  @override
  String get mascotaTitulo => 'Mascote';

  @override
  String get mascotaFaseHuevo => 'Ovo';

  @override
  String get mascotaFaseCria => 'Cria';

  @override
  String get mascotaFaseAdulto => 'Adulto';

  @override
  String get mascotaPonleNombre => 'Dá-lhe um nome';

  @override
  String get mascotaHintNombre => 'Nome do teu bicho';

  @override
  String get mascotaErrorNombre =>
      'Não foi possível guardar o nome. Tenta novamente.';

  @override
  String get mascotaAlimentar => 'Alimentar';

  @override
  String get mascotaCompartir => 'Partilhar o Nori';

  @override
  String get mascotaErrorAlimentar =>
      'Não foi possível alimentar o teu bicho. Tenta novamente.';

  @override
  String mascotaLleno(int n) {
    return 'O Nori está cheio! Hoje já comeu $n vezes e não lhe cabe nem mais uma baga. Amanhã há mais!';
  }

  @override
  String get cuartoBarraMostrarNivel => 'Mostrar nível';

  @override
  String get cuartoBarraOcultarNivel => 'Ocultar nível';

  @override
  String get cuartoBarraNori => 'Nori';

  @override
  String mascotaNivel(int n) {
    return 'Nível $n';
  }

  @override
  String mascotaXp(int actual, int total) {
    return '$actual/$total XP';
  }

  @override
  String mascotaContexto(String fase, int nivel, String animo) {
    return '$fase · Nível $nivel · $animo';
  }

  @override
  String get mascotaAnimoHuevo => 'prestes a sair do ovo';

  @override
  String get mascotaAnimoFeliz => 'à vontade contigo';

  @override
  String get mascotaAnimoAtencion => 'a dormitar';

  @override
  String get mascotaAnimoTriste => 'à tua espera';

  @override
  String get mascotaAnimoTranquila => 'sem novidades';

  @override
  String get mascotaAnimoExultante => 'radiante';

  @override
  String mascotaSubidaNivel(int n) {
    return 'Nível $n!';
  }

  @override
  String get plantillaBeberAgua => 'Beber água';

  @override
  String detLogrosDe(int n, int total) {
    return '$n de $total conquistas';
  }

  @override
  String get perfilTitulo => 'A minha conta';

  @override
  String get perfilAvatarSemantica => 'O teu Nori';

  @override
  String get perfilActualizado => 'Perfil atualizado ✅';

  @override
  String get perfilErrorGuardar =>
      'Não foi possível guardar o perfil. Tenta novamente.';

  @override
  String get perfilPassActualizada => 'Palavra-passe atualizada ✅';

  @override
  String get perfilErrorPass =>
      'Não foi possível alterar a palavra-passe. Verifica os dados e tenta novamente.';

  @override
  String get perfilErrorCorreo =>
      'Não foi possível alterar o email. Verifica a palavra-passe, ou esse email já pode ter conta.';

  @override
  String get verContrasena => 'Mostrar a palavra-passe';

  @override
  String get ocultarContrasena => 'Ocultar a palavra-passe';

  @override
  String valEstrellas(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n estrelas',
      one: '1 estrela',
    );
    return '$_temp0';
  }

  @override
  String get perfilErrorEliminar =>
      'Não foi possível eliminar a conta. Tenta novamente.';

  @override
  String get perfilEliminarTitulo => 'Eliminar a tua conta?';

  @override
  String get perfilEliminarCuerpo =>
      'A tua conta Norday e tudo o que guarda em cada uma das suas apps serão apagados para sempre: o teu progresso, conquistas e moedas.\n\nEsta ação não pode ser anulada.';

  @override
  String get perfilUltimaConfirmacion => 'Última confirmação';

  @override
  String get perfilUltimaConfirmacionCuerpo =>
      'Tens a certeza absoluta? A tua conta e todos os teus dados serão eliminados definitivamente.';

  @override
  String get perfilNoVolver => 'Não, voltar';

  @override
  String get perfilSiEliminar => 'Sim, eliminar a minha conta';

  @override
  String get perfilLabelNombre => 'Nome';

  @override
  String get perfilLabelUsuario => 'Nome de utilizador';

  @override
  String get perfilLabelEmail => 'Email';

  @override
  String get perfilNombreVacio => 'O nome não pode estar vazio';

  @override
  String get perfilUsuarioVacio => 'O nome de utilizador não pode estar vazio';

  @override
  String get perfilEmailVacio => 'O email não pode estar vazio';

  @override
  String get perfilEmailInvalido => 'Introduz um email válido';

  @override
  String get perfilGestionadoGoogle => 'Gerido pela tua conta Google';

  @override
  String get perfilGuardarCambios => 'Guardar alterações';

  @override
  String get perfilPassActual => 'Palavra-passe atual';

  @override
  String get perfilPassNueva => 'Nova palavra-passe';

  @override
  String get perfilPassActualVacia => 'Introduz a tua palavra-passe atual';

  @override
  String get perfilPassNuevaVacia => 'Introduz a nova palavra-passe';

  @override
  String get perfilMinimo8 => 'Mínimo 8 caracteres';

  @override
  String get perfilCambiarPass => 'Alterar palavra-passe';

  @override
  String get perfilZonaPeligro => 'Zona de perigo';

  @override
  String get perfilEliminarCuenta => 'Eliminar a minha conta';

  @override
  String get perfilPoliticaPrivacidad => 'Política de privacidade';

  @override
  String get perfilPrivacidadNoAbre => 'Não foi possível abrir o navegador.';

  @override
  String get loginTagline => 'Um pouco todos os dias, à tua maneira';

  @override
  String get loginIniciarSesion => 'Entrar';

  @override
  String get loginRegistrarse => 'Criar conta';

  @override
  String get loginCrearCuenta => 'Criar conta';

  @override
  String get loginContinuarGoogle => 'Continuar com o Google';

  @override
  String get loginO => 'ou';

  @override
  String get loginLabelContrasena => 'Palavra-passe';

  @override
  String get loginOlvidasteContrasena => 'Esqueceste-te da palavra-passe?';

  @override
  String get loginError =>
      'Não foi possível concluir. Confirma os teus dados e tenta de novo.';

  @override
  String get loginCancelado =>
      'O início de sessão não foi concluído. Tenta de novo.';

  @override
  String get guardaTitulo => 'Guarda o Nori';

  @override
  String get guardaTexto =>
      'Neste momento o Nori e os teus hábitos estão só neste telemóvel. Entra com o Google e ficam guardados na tua conta: se mudares de telemóvel ou apagares a app, continuam lá.';

  @override
  String get guardaConGoogle => 'Guardar com o Google';

  @override
  String get guardaConCorreo => 'Prefiro usar o meu email';

  @override
  String get guardaGuardar => 'Guardar';

  @override
  String get guardaMasTarde => 'Mais tarde';

  @override
  String get guardaAvisoGuardada => 'O Nori está a salvo na tua conta';

  @override
  String get guardaCorreoOcupadoTitulo => 'Esse email já tem conta';

  @override
  String get guardaCorreoOcupadoTexto =>
      'Entra nela e o que fizeste aqui sem conta passa para a tua conta.';

  @override
  String get guardaUsarOtro => 'Usar outro email';

  @override
  String get guardaEntrarYTraer => 'Entrar e trazer o que está aqui';

  @override
  String get guardaJuntarGoogleNota => 'Criaste essa conta com o Google?';

  @override
  String get guardaJuntarConGoogle => 'Continuar com o Google';

  @override
  String get recTitulo => 'Recuperar palavra-passe';

  @override
  String get recIntro =>
      'Escreve o e-mail da tua conta e enviaremos um código para redefinires a palavra-passe.';

  @override
  String get recCodigoEnviado =>
      'Confirma o teu e-mail. Se o endereço estiver registado, enviamos um código de 6 dígitos (expira em 15 minutos).';

  @override
  String get recLabelCodigo => 'Código de 6 dígitos';

  @override
  String get recEscribeEmail => 'Escreve o teu e-mail';

  @override
  String get recRellenaCampos => 'Preenche o código e a nova palavra-passe';

  @override
  String get recBotonEnviar => 'Enviar código';

  @override
  String get recBotonRestablecer => 'Redefinir palavra-passe';

  @override
  String get recReenviar => 'Reenviar código';

  @override
  String get recRestablecida => 'Palavra-passe redefinida ✅ Já podes entrar';

  @override
  String get recErrorEnviar =>
      'Não foi possível enviar o código. Tenta de novo.';

  @override
  String get recError =>
      'Não foi possível redefinir a palavra-passe. Confirma o código e tenta de novo.';

  @override
  String get navHoy => 'Hoje';

  @override
  String get dashCompletados => 'CONCLUÍDOS';

  @override
  String get puntos => 'moedas';

  @override
  String monedasGanadas(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '+$n moedas',
      one: '+1 moeda',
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
      other: '+$monedas moedas · +$xp XP',
      one: '+1 moeda · +$xp XP',
    );
    return '$_temp0';
  }

  @override
  String get tiendaTitulo => 'Loja';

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
      other: '$n moedas',
      one: '1 moeda',
    );
    return '$_temp0';
  }

  @override
  String tiendaPrecioConCantidad(int precio, int n) {
    String _temp0 = intl.Intl.pluralLogic(
      precio,
      locale: localeName,
      other: '$precio moedas',
      one: '1 moeda',
    );
    return '$_temp0 · tens $n';
  }

  @override
  String tiendaTeFaltan(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Faltam-te $n moedas',
      one: 'Falta-te 1 moeda',
    );
    return '$_temp0';
  }

  @override
  String get tiendaError =>
      'Não foi possível concluir a operação. Tenta de novo.';

  @override
  String get tiendaPreviewNavHabitos => 'Hábitos';

  @override
  String get tiendaPreviewNavPerfil => 'Perfil';

  @override
  String get tiendaPreviewNavNori => 'Nori';

  @override
  String get tiendaPreviewNavMenu => 'Menu';

  @override
  String get tiendaPreviewHabito2 => 'Meditar 5 min';

  @override
  String get logrosTitulo => 'Conquistas';

  @override
  String logrosPorcentaje(int n) {
    return '$n%';
  }

  @override
  String logrosPuntos(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '+$n moedas',
      one: '+1 moeda',
    );
    return '$_temp0';
  }

  @override
  String get logrosNoriPrimero =>
      'Aqui vão ficar as tuas conquistas. A primeira está quase!';

  @override
  String logrosNoriLlevas(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Já tens $n conquistas.',
      one: 'Já tens 1 conquista.',
    );
    return '$_temp0';
  }

  @override
  String logrosNoriTeFaltan(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Faltam $n para a próxima!',
      one: 'Falta 1 para a próxima!',
    );
    return '$_temp0';
  }

  @override
  String get logrosNoriSigue => 'Vamos por mais!';

  @override
  String get logrosSeccionConseguido => 'Conquistado';

  @override
  String get logrosGrupoSemana => 'Esta semana';

  @override
  String get logrosGrupoMes => 'Este mês';

  @override
  String get logrosGrupoAntes => 'Antes';

  @override
  String logrosVerAnteriores(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Ver $n conquistas mais antigas',
      one: 'Ver 1 conquista mais antiga',
    );
    return '$_temp0';
  }

  @override
  String logrosMetalYResto(String metal, String resto) {
    return '$metal · $resto';
  }

  @override
  String get logrosHoy => 'Hoje';

  @override
  String get logrosAyer => 'Ontem';

  @override
  String logrosFechaCategoria(String fecha, String categoria) {
    return '$fecha · $categoria';
  }

  @override
  String get logrosSeccionPorConseguir => 'Por conquistar';

  @override
  String get logrosSeccionSeries => 'As tuas séries';

  @override
  String get logrosSerieDiasHabito => 'Dias com um mesmo hábito';

  @override
  String get logrosSerieRegistros => 'Registos';

  @override
  String get logrosSerieHabitosActivos => 'Hábitos ativos';

  @override
  String get logrosSerieCategorias => 'Categorias';

  @override
  String get logrosSerieRitmo => 'Ritmo de um hábito';

  @override
  String get logrosSerieEnfoqueDias => 'Dias com Focus';

  @override
  String get logrosSerieEnfoqueSeguidos => 'Dias seguidos com Focus';

  @override
  String get logrosSerieEnfoqueHoras => 'Horas de Focus';

  @override
  String get logrosSerieEnfoqueSesion => 'Sessão mais longa (min)';

  @override
  String get logrosSerieConoMemoria => 'Desafios recordados após 7 dias';

  @override
  String get logrosSerieConoAciertos => 'Desafios acertados';

  @override
  String get logrosSerieConoRacha => 'Sequência de curiosidade';

  @override
  String get logrosSerieConoDias => 'Dias a ler ou a rever';

  @override
  String get logrosSerieConoPildoras => 'Pílulas lidas';

  @override
  String get logrosSerieConoRutas => 'Coleções completas';

  @override
  String get medallaBronce => 'bronze';

  @override
  String get medallaPlata => 'prata';

  @override
  String get medallaOro => 'ouro';

  @override
  String get medallaDiamante => 'diamante';

  @override
  String get medallaConArticuloBronce => 'o bronze';

  @override
  String get medallaConArticuloPlata => 'a prata';

  @override
  String get medallaConArticuloOro => 'o ouro';

  @override
  String get medallaConArticuloDiamante => 'o diamante';

  @override
  String logrosTeFaltanSiguiente(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Faltam $n para o próximo',
      one: 'Falta 1 para o próximo',
    );
    return '$_temp0';
  }

  @override
  String logrosTeFaltanMedalla(int n, String medalla) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Faltam $n para $medalla',
      one: 'Falta 1 para $medalla',
    );
    return '$_temp0';
  }

  @override
  String logrosSiguienteEs(String nombre, String medalla) {
    return 'Próximo: $nombre, $medalla';
  }

  @override
  String get logrosSerieCompleta => 'Série completa';

  @override
  String get valTitulo => 'Avaliação';

  @override
  String get valEditar => 'Editar avaliação';

  @override
  String get valComoTeSentiste => 'Como te sentiste?';

  @override
  String get valHintNota => 'Adiciona uma nota (opcional)';

  @override
  String get celLogroDesbloqueado => 'Conquista desbloqueada!';

  @override
  String get celGenial => 'Fantástico!';

  @override
  String get celVerLogros => 'Ver as minhas conquistas';

  @override
  String get logroDescPrimerosPasos => 'Conclui o teu primeiro hábito';

  @override
  String get logroDescBienvenido => 'Personaliza o teu perfil de utilizador';

  @override
  String get logroDescLoginGoogle => 'Entra com a tua conta Google';

  @override
  String get logroDescInteraccionResena =>
      'Interage com a avaliação da aplicação no Google Play';

  @override
  String get logroDescIdentidadProfundidad => 'Obtém a identidade Profundidad';

  @override
  String get logroDescIdentidadNeotokyoPlus => 'Obtém a identidade Neotokyo+';

  @override
  String get logroDescIdentidadDulce => 'Obtém a identidade Dulce';

  @override
  String get logroDescMascotaCria => 'A tua mascote passa de ovo a cria';

  @override
  String get logroDescMascotaAdulto => 'A tua mascote passa de cria a adulto';

  @override
  String get prodDescEscudoRacha =>
      'Protege a tua sequência durante 1 dia se te esqueceres de concluir o teu hábito';

  @override
  String get prodDescTemaProfundidad =>
      'Uma viagem espacial entre constelações, estrelas cadentes e foguetões';

  @override
  String get prodDescTemaNeotokyoPlus =>
      'Néon sobre preto, ângulos cortados e letra técnica';

  @override
  String get prodDescTemaDulce =>
      'Rosa suave, formas de pílula e um toque manuscrito';

  @override
  String get prodDescComidaBasica =>
      'Bagas do bosque para o Nori: alimentam e dão experiência.';

  @override
  String get prodDescComidaAguaFresca =>
      'Água fresca para o Nori: alimenta e dá experiência.';

  @override
  String get prodDescComidaChocolate =>
      'Chocolate quente para o Nori: alimenta e dá experiência.';

  @override
  String get prodDescComidaTurron =>
      'Torrão para o Nori: alimenta e dá experiência.';

  @override
  String get prodDescComidaAguaGas =>
      'Água com gás para o Nori: alimenta e dá experiência.';

  @override
  String get prodDescComidaMiel =>
      'Mel de flor para o Nori: alimenta e dá experiência.';

  @override
  String get prodPrendaGorroLana => 'Gorro de lã';

  @override
  String get prodPrendaBufanda => 'Cachecol às riscas';

  @override
  String get prodPrendaGorroNoel => 'Gorro de Pai Natal';

  @override
  String get prodPrendaTrajeNoel => 'Fato de Pai Natal';

  @override
  String get prodDescPrendaGorroLana =>
      'Para as manhãs frias. O rebento continua a espreitar.';

  @override
  String get prodDescPrendaBufanda => 'Quentinho, às riscas e com franjas.';

  @override
  String get prodDescPrendaGorroNoel => 'Com pompom. Tapa o rebento.';

  @override
  String get prodDescPrendaTrajeNoel =>
      'Vermelho, com cinto e fivela dourada. Vê-se a partir de cria.';

  @override
  String get coleccionInvierno => 'Inverno';

  @override
  String get coleccionNavidad => 'Natal';

  @override
  String get coleccionBasica => 'Básica';

  @override
  String get coleccionBrote => 'Rebento';

  @override
  String get mascotaSitioCabeza => 'Cabeça';

  @override
  String get mascotaSitioFase => 'Fase';

  @override
  String get mascotaSitioCuerpo => 'Corpo';

  @override
  String get vestidorTitulo => 'Roupeiro';

  @override
  String get vestidorNada => 'Nada';

  @override
  String vestidorSeVeraCuando(String fase) {
    return 'Vê-se a partir de $fase';
  }

  @override
  String get tiendaSeccionNori => 'Nori';

  @override
  String tiendaHastaEl(String fecha) {
    return 'Até $fecha';
  }

  @override
  String get tiendaGratis => 'Grátis';

  @override
  String get tiendaTuyo => 'Teu';

  @override
  String get tiendaCompraRechazada =>
      'Não foi possível comprar. Atualizámos a loja.';

  @override
  String get aparienciaTitulo => 'Aparência';

  @override
  String get aparienciaExplicacion =>
      'Escolhe como o teu Norday se vê: as cores, as letras e o mundo do Nori.';

  @override
  String get aparienciaVerTienda => 'Ver mais identidades na loja';

  @override
  String get tiendaProbar => 'Experimentar';

  @override
  String get tiendaPestanaNori => 'Nori';

  @override
  String get tiendaPestanaCasa => 'Casa';

  @override
  String get tiendaPestanaIdentidades => 'Identidades';

  @override
  String get tiendaPestanaComida => 'Comida e pausas';

  @override
  String get tiendaPestanaComidaSola => 'Comida';

  @override
  String get tiendaTemporadaNovedades => 'Temporada e novidades';

  @override
  String get tiendaTemporada => 'Temporada';

  @override
  String get tiendaDesplegar => 'expandir';

  @override
  String get tiendaPlegar => 'recolher';

  @override
  String get tiendaNuevo => 'Novo';

  @override
  String get tiendaInsigniaTemporada => 'Sazonal';

  @override
  String get tiendaPestanaVacia => 'Aqui não há nada à venda neste momento.';

  @override
  String tiendaColeccionTuyas(int tuyas, int total) {
    return '$tuyas de $total tuas';
  }

  @override
  String get tiendaColeccionEntera => 'toda tua';

  @override
  String tiendaVerTodas(int n) {
    return 'Ver as $n';
  }

  @override
  String get tiendaFiltroTodas => 'Todas';

  @override
  String get tiendaPonermeloAhora => 'Pôr agora';

  @override
  String get tiendaSeguirMirando => 'Continuar a ver';

  @override
  String get logroCatInicio => 'Início';

  @override
  String get logroCatConstancia => 'Constância';

  @override
  String get logroCatVolumen => 'Volume';

  @override
  String get logroCatVariedad => 'Variedade';

  @override
  String get logroCatExploracion => 'Exploração';

  @override
  String get logroCatIdentidad => 'Identidade';

  @override
  String get logroCatMascota => 'Mascote';

  @override
  String get logroCatRitmo => 'Ritmo';

  @override
  String get logroCatMemoria => 'Memória';

  @override
  String get nivelFacil => 'Fácil';

  @override
  String get nivelMedio => 'Médio';

  @override
  String get nivelDificil => 'Difícil';

  @override
  String logrosSubtitulo(String descripcion, String categoria, String nivel) {
    return '$descripcion\n$categoria · $nivel';
  }

  @override
  String get errorSinConexion =>
      'Sem ligação. Verifica a tua rede e tenta de novo.';

  @override
  String get errorTimeout => 'A ligação demorou demasiado. Tenta de novo.';

  @override
  String get errorServidor =>
      'O servidor não está a responder bem agora. Tenta dentro de alguns minutos.';

  @override
  String get errorSesionCaducada => 'A tua sessão expirou. Entra novamente.';

  @override
  String get errorRespuesta =>
      'O servidor respondeu de forma inesperada. Tenta de novo.';

  @override
  String get errorGenerico =>
      'Não foi possível concluir a operação. Tenta de novo.';

  @override
  String get loginCredenciales => 'E-mail ou palavra-passe incorretos.';

  @override
  String get identidadTitulo => 'Escolhe a tua identidade';

  @override
  String get identidadSubtitulo =>
      'É assim que a tua aplicação vai ficar. Desliza para veres as três; as restantes compram-se depois na loja.';

  @override
  String get identidadElegir => 'Escolher esta';

  @override
  String get identidadYaTengoCuenta => 'Já tenho conta';

  @override
  String get perfilInvitadoTexto =>
      'Neste momento, o Nori e os teus hábitos só estão neste telemóvel. Guarda-os na tua conta para não os perderes.';

  @override
  String get perfilInvitadoGuardar => 'Guardar a minha conta';

  @override
  String get perfilInvitadoBorrar => 'Apagar os meus dados';

  @override
  String get perfilInvitadoBorrarTitulo => 'Apagar os teus dados?';

  @override
  String get perfilInvitadoBorrarCuerpo =>
      'Vão ser apagados o Nori, os teus hábitos e tudo o que fizeste. Como ainda não tens conta, não poderão ser recuperados.';

  @override
  String get perfilInvitadoSiBorrar => 'Sim, apagar os meus dados';

  @override
  String get identidadErrorGenerico =>
      'Não foi possível guardar a tua escolha.';

  @override
  String get identidadErrorCatalogo =>
      'Não foi possível carregar as identidades.';

  @override
  String get reintentar => 'Tentar novamente';

  @override
  String get tiendaAyudaEtiqueta => 'Ajuda sobre a loja';

  @override
  String get tiendaAyuda =>
      'Gasta aqui as tuas moedas: comida para o Nori, identidades, roupa e mais.';

  @override
  String get tiendaPista =>
      'Aqui gastas as tuas moedas. A comida dá experiência ao Nori.';

  @override
  String get ayudaSaberMas => 'Saber mais →';

  @override
  String get logroRecetario3 => 'Paladar curioso';

  @override
  String get logroDescRecetario3 => 'Experimenta 3 comidas diferentes';

  @override
  String get logroRecetarioCompleto => 'Livro de receitas completo';

  @override
  String get logroDescRecetarioCompleto =>
      'Experimenta todas as comidas do Nori';

  @override
  String get recuerdoComidaAguaFresca => 'A água fresca sabe a manhã de chuva.';

  @override
  String get recuerdoComidaBasica =>
      'As bagas do bosque sabem a passeio longo.';

  @override
  String get recuerdoComidaChocolate =>
      'O chocolate quente sabe a manta e janela embaciada.';

  @override
  String get recuerdoComidaTurron => 'O torrão sabe a mesa cheia e risadas.';

  @override
  String get recuerdoComidaAguaGas =>
      'A água com gás faz cócegas por dentro. Hic!';

  @override
  String get recuerdoComidaMiel =>
      'O mel de flor sabe a tarde de sol no jardim.';

  @override
  String get recetarioTitulo => 'O livro de comidas da Nori';

  @override
  String recetarioProgreso(int n, int total) {
    return '$n de $total';
  }

  @override
  String recetarioEntrada(int n, int total) {
    return 'O livro de receitas do Nori · $n de $total';
  }

  @override
  String recetarioProbo(String fecha) {
    return 'O Nori provou a $fecha';
  }

  @override
  String recetarioVeces(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'O Nori já a comeu $n vezes',
      one: 'O Nori já a comeu 1 vez',
    );
    return '$_temp0';
  }

  @override
  String get recetarioVacioTitulo => 'Ainda não há comidas';

  @override
  String get recetarioVacioTexto =>
      'Quando o Nori provar uma comida, aparece aqui.';

  @override
  String get recetarioSinProbar => '???';

  @override
  String get recetarioPistaTienda => 'Na loja';

  @override
  String get recetarioPistaTemporada => 'Volta na sua época';

  @override
  String get recetarioNuevo => 'Novo no livro de comidas!';

  @override
  String get constelacionPolar => 'Estrela Polar';

  @override
  String get constelacionPunteros => 'As Guardas';

  @override
  String get constelacionCinturon => 'Cintura de Oríon';

  @override
  String get constelacionCruzSur => 'Cruzeiro do Sul';

  @override
  String get constelacionCasiopea => 'Cassiopeia';

  @override
  String get constelacionLira => 'Lira';

  @override
  String get constelacionOsaMayor => 'Ursa Maior';

  @override
  String get constelacionOrion => 'Oríon';

  @override
  String get ramoUnaRosa => 'Uma rosa';

  @override
  String get ramoDetalle => 'Um mimo';

  @override
  String get ramoRamillete => 'Um raminho';

  @override
  String get ramoCampo => 'Flores para ti';

  @override
  String get ramoPrimavera => 'Um ramo sorridente';

  @override
  String get ramoJardin => 'Jardim em flor';

  @override
  String get ramoFiesta => 'Ramo de sonho';

  @override
  String get ramoGrande => 'O ramo mais bonito';

  @override
  String get letreroLuna => 'A lua';

  @override
  String get letreroTaza => 'A chávena';

  @override
  String get letreroGato => 'O gato';

  @override
  String get letreroRamen => 'O ramen';

  @override
  String get letreroTorii => 'O torii';

  @override
  String get letreroOla => 'A onda';

  @override
  String get letreroKoi => 'O koi';

  @override
  String get letreroNori => 'Nori';

  @override
  String indicadorNivel(int n) {
    return 'Nível $n de 5';
  }

  @override
  String get actualizacionTitulo => 'Há uma versão nova';

  @override
  String get actualizacionTexto =>
      'Para continuares a usar o Norday, atualiza a app. O teu progresso fica tal como está.';

  @override
  String get actualizacionBoton => 'Atualizar agora';

  @override
  String get avisoActualizacionTexto => 'Há uma versão nova pronta.';

  @override
  String get avisoActualizacionReiniciar => 'Reiniciar';

  @override
  String get versionRecomendadaTitulo => 'Há uma versão nova';

  @override
  String get versionRecomendadaTexto =>
      'Traz melhorias para ti e para o Nori. Atualiza-se num instante a partir do Google Play.';

  @override
  String get versionRecomendadaActualizar => 'Atualizar';

  @override
  String get versionRecomendadaAhoraNo => 'Agora não';

  @override
  String sesionAvisoSalir(int segundos) {
    return 'Se saíres por mais de $segundos segundos, a sessão acaba';
  }

  @override
  String get sesionAvisoGraciaTitulo => 'Volta à tua sessão';

  @override
  String sesionAvisoGraciaCuerpo(int segundos) {
    return 'Se não voltares em $segundos s, perdes a sessão.';
  }

  @override
  String sesionAvisoGraciaCuerpoCuenta(int segundos) {
    return 'Se não voltares em $segundos s, acaba aqui. O que fizeste conta.';
  }

  @override
  String get sesionAvisoFinTitulo => 'Sessão concluída';

  @override
  String get sesionAvisoFinCuerpo =>
      'Chegaste ao fim. Abre a app para ver o resultado.';

  @override
  String aroCuentaAtrasEtiqueta(int minutos) {
    String _temp0 = intl.Intl.pluralLogic(
      minutos,
      locale: localeName,
      other: 'Faltam $minutos minutos',
      one: 'Falta 1 minuto',
      zero: 'Tempo cumprido',
    );
    return '$_temp0';
  }

  @override
  String noriLleva(String prendas) {
    return 'Veste: $prendas';
  }

  @override
  String get widgetNoriEmpieza => 'Começa quando quiseres';

  @override
  String get widgetNoriSinSesion => 'Abre o Norday e conhece o Nori';

  @override
  String get widgetNoriTodoHecho => 'Tudo feito por hoje!';

  @override
  String widgetNoriProgreso(String hechos, String total) {
    return '$hechos de $total hoje';
  }

  @override
  String widgetNoriProgresoCorto(String hechos, String total) {
    return '$hechos de $total';
  }

  @override
  String widgetNoriAccesible(String frase, String hechos, String total) {
    return 'Nori, $frase. $hechos de $total hoje. Toca para abrir o Norday.';
  }

  @override
  String get hojaWidgetTitulo => 'O Nori no teu ecrã inicial';

  @override
  String get hojaWidgetTexto =>
      'Leva o Nori para o teu ecrã inicial. Vais ver como ele está e como vai o teu dia sem abrir a app.';

  @override
  String get hojaWidgetSubtitulo =>
      'Escolhe o tamanho. Podes pôr mais do que um.';

  @override
  String get hojaWidgetTamanoPequeno => 'Pequeno';

  @override
  String get hojaWidgetTamanoMediano => 'Médio';

  @override
  String get hojaWidgetTamanoGrande => 'Grande';

  @override
  String hojaWidgetNombreTamano(String nombre, String medida) {
    return '$nombre · $medida';
  }

  @override
  String get hojaWidgetLineaPequeno => 'O Nori e quantos fizeste hoje.';

  @override
  String get hojaWidgetLineaMediano => 'O Nori grande e o anel do dia.';

  @override
  String get hojaWidgetLineaGrande =>
      'A tua lista de hoje. Marca-a sem abrir a app.';

  @override
  String get hojaWidgetMarcaDesdeAqui => 'Marca daqui';

  @override
  String get hojaWidgetAnadirInicio => 'Adicionar ao ecrã inicial';

  @override
  String get hojaWidgetPaso1 =>
      'Mantém premido um espaço vazio do teu ecrã inicial';

  @override
  String get hojaWidgetPaso2 => 'Toca em «Widgets» e procura o Norday';

  @override
  String get hojaWidgetPaso3 => 'Arrasta o Nori para onde quiseres';

  @override
  String hojaWidgetPaso3Tamano(String medida) {
    return 'Arrasta o de $medida para onde quiseres';
  }

  @override
  String get hojaWidgetEntendido => 'Entendi';

  @override
  String get hojaWidgetAhoraNo => 'Agora não';

  @override
  String get logroHabitosPrimerHabito => 'O teu primeiro hábito';

  @override
  String get logroHabitosPrimeraCategoria => 'Organizado desde o dia 1';

  @override
  String get logroHabitosRacha3 => 'À terceira';

  @override
  String get logroHabitosRacha7 => 'Já vão sete';

  @override
  String get logroHabitosRachaRecuperada => 'Resiliência';

  @override
  String get logroHabitosRacha10 => 'Dois dígitos';

  @override
  String get logroHabitosRacha15 => 'Quinze firmes';

  @override
  String get logroHabitosRacha20 => 'Vinte feitas';

  @override
  String get logroHabitosRacha25 => 'Um quarto de cem';

  @override
  String get logroHabitosRacha30 => 'Ganha forma';

  @override
  String get logroHabitosRacha35 => 'Passo a passo';

  @override
  String get logroHabitosRacha40 => 'Quarenta';

  @override
  String get logroHabitosRacha45 => 'Constância comprovada';

  @override
  String get logroHabitosRacha50 => 'Meia centena';

  @override
  String get logroHabitosRacha55 => 'Sem olhar para trás';

  @override
  String get logroHabitosRacha60 => 'Sessenta';

  @override
  String get logroHabitosRacha65 => 'Rotina assente';

  @override
  String get logroHabitosRacha70 => 'Setenta';

  @override
  String get logroHabitosRacha75 => 'Três quartos de cem';

  @override
  String get logroHabitosRacha80 => 'Oitenta';

  @override
  String get logroHabitosRacha85 => 'Reta final';

  @override
  String get logroHabitosRacha90 => 'Quase cem';

  @override
  String get logroHabitosRacha100 => 'Mestre da constância';

  @override
  String get logroHabitosRacha150 => 'Cento e cinquenta';

  @override
  String get logroHabitosRacha200 => 'Duzentas';

  @override
  String get logroHabitosRacha250 => 'Duzentas e cinquenta';

  @override
  String get logroHabitosRacha300 => 'Trezentas';

  @override
  String get logroHabitosRacha365 => 'Lenda';

  @override
  String get logroHabitosHabitosActivos3 => 'Colecionador de hábitos';

  @override
  String get logroHabitosHabitosActivos5 => 'Vida equilibrada';

  @override
  String get logroHabitosRegistros100 => 'Cem não é nada';

  @override
  String get logroHabitosRegistros500 => 'Quinhentos e a contar';

  @override
  String get logroHabitosRegistros1000 => 'Mil passos';

  @override
  String get logroHabitosCategorias3 => 'Explorador de categorias';

  @override
  String get logroHabitosCategorias5 => 'Todo-o-terreno';

  @override
  String get logroHabitosPrimeraNota => 'Histórias para contar';

  @override
  String get logroHabitosRitmoBueno => 'Apanha o passo';

  @override
  String get logroHabitosRitmoFuerte => 'A bom passo';

  @override
  String get logroHabitosRitmoImparable => 'Passo firme';

  @override
  String get logroHabitosRitmoGeneralFuerte => 'Tudo em marcha';

  @override
  String get logroHabitosRitmoTodos => 'Todos a uma';

  @override
  String get logroHabitosRitmoVuelta => 'De volta';

  @override
  String get logroDescHabitosPrimerHabito =>
      'Cria o teu primeiro hábito personalizado';

  @override
  String get logroDescHabitosPrimeraCategoria =>
      'Cria a tua primeira categoria personalizada';

  @override
  String get logroDescHabitosRacha3 => 'Completa o mesmo hábito em 3 dias';

  @override
  String get logroDescHabitosRacha7 => 'Completa o mesmo hábito em 7 dias';

  @override
  String get logroDescHabitosRachaRecuperada =>
      'Volta a um hábito depois de uns dias sem o fazer';

  @override
  String get logroDescHabitosRacha10 => 'Completa o mesmo hábito em 10 dias';

  @override
  String get logroDescHabitosRacha15 => 'Completa o mesmo hábito em 15 dias';

  @override
  String get logroDescHabitosRacha20 => 'Completa o mesmo hábito em 20 dias';

  @override
  String get logroDescHabitosRacha25 => 'Completa o mesmo hábito em 25 dias';

  @override
  String get logroDescHabitosRacha30 => 'Completa o mesmo hábito em 30 dias';

  @override
  String get logroDescHabitosRacha35 => 'Completa o mesmo hábito em 35 dias';

  @override
  String get logroDescHabitosRacha40 => 'Completa o mesmo hábito em 40 dias';

  @override
  String get logroDescHabitosRacha45 => 'Completa o mesmo hábito em 45 dias';

  @override
  String get logroDescHabitosRacha50 => 'Completa o mesmo hábito em 50 dias';

  @override
  String get logroDescHabitosRacha55 => 'Completa o mesmo hábito em 55 dias';

  @override
  String get logroDescHabitosRacha60 => 'Completa o mesmo hábito em 60 dias';

  @override
  String get logroDescHabitosRacha65 => 'Completa o mesmo hábito em 65 dias';

  @override
  String get logroDescHabitosRacha70 => 'Completa o mesmo hábito em 70 dias';

  @override
  String get logroDescHabitosRacha75 => 'Completa o mesmo hábito em 75 dias';

  @override
  String get logroDescHabitosRacha80 => 'Completa o mesmo hábito em 80 dias';

  @override
  String get logroDescHabitosRacha85 => 'Completa o mesmo hábito em 85 dias';

  @override
  String get logroDescHabitosRacha90 => 'Completa o mesmo hábito em 90 dias';

  @override
  String get logroDescHabitosRacha100 => 'Completa o mesmo hábito em 100 dias';

  @override
  String get logroDescHabitosRacha150 => 'Completa o mesmo hábito em 150 dias';

  @override
  String get logroDescHabitosRacha200 => 'Completa o mesmo hábito em 200 dias';

  @override
  String get logroDescHabitosRacha250 => 'Completa o mesmo hábito em 250 dias';

  @override
  String get logroDescHabitosRacha300 => 'Completa o mesmo hábito em 300 dias';

  @override
  String get logroDescHabitosRacha365 => 'Completa o mesmo hábito em 365 dias';

  @override
  String get logroDescHabitosHabitosActivos3 =>
      'Tenha 3 hábitos ativos ao mesmo tempo';

  @override
  String get logroDescHabitosHabitosActivos5 =>
      'Tenha 5 hábitos ativos ao mesmo tempo';

  @override
  String get logroDescHabitosRegistros100 =>
      'Alcança 100 registos concluídos no total';

  @override
  String get logroDescHabitosRegistros500 =>
      'Alcança 500 registos concluídos no total';

  @override
  String get logroDescHabitosRegistros1000 =>
      'Alcança 1000 registos concluídos no total';

  @override
  String get logroDescHabitosCategorias3 =>
      'Usa 3 categorias diferentes nos teus hábitos';

  @override
  String get logroDescHabitosCategorias5 => 'Usa 5 categorias diferentes';

  @override
  String get logroDescHabitosPrimeraNota => 'Adiciona uma nota a um registo';

  @override
  String get logroDescHabitosRitmoBueno => 'Leva um hábito a «Bom ritmo»';

  @override
  String get logroDescHabitosRitmoFuerte => 'Leva um hábito a «Grande ritmo»';

  @override
  String get logroDescHabitosRitmoImparable => 'Leva um hábito a «Imparável»';

  @override
  String get logroDescHabitosRitmoGeneralFuerte =>
      'Leva o teu ritmo geral a «Grande ritmo»';

  @override
  String get logroDescHabitosRitmoTodos =>
      'Tem três hábitos ou mais, todos em «Bom ritmo» ou acima';

  @override
  String get logroDescHabitosRitmoVuelta =>
      'Sobe um hábito de «A retomar» a «Bom ritmo» numa semana';

  @override
  String get logroEnfoquePrimeraSesion => 'Primeiro foco';

  @override
  String get logroEnfoqueDia => 'Dia de foco';

  @override
  String get logroEnfoqueConDestino => 'Minutos com destino';

  @override
  String get logroEnfoqueDias3 => 'Três dias';

  @override
  String get logroEnfoqueDias7 => 'Uma semana de foco';

  @override
  String get logroEnfoqueDias30 => 'Um mês de foco';

  @override
  String get logroEnfoqueDias100 => 'Cem dias';

  @override
  String get logroEnfoqueRacha3 => 'Três seguidos';

  @override
  String get logroEnfoqueRacha7 => 'Sete seguidos';

  @override
  String get logroEnfoqueRacha30 => 'Trinta seguidos';

  @override
  String get logroEnfoqueHoras5 => 'Cinco horas';

  @override
  String get logroEnfoqueHoras25 => 'Vinte e cinco horas';

  @override
  String get logroEnfoqueHoras100 => 'Cem horas';

  @override
  String get logroEnfoqueHoras500 => 'Quinhentas horas';

  @override
  String get logroEnfoqueSesion60 => 'Uma hora seguida';

  @override
  String get logroEnfoqueSesion120 => 'Maratona';

  @override
  String get logroEnfoqueCuatro => 'Quatro seguidas';

  @override
  String get logroEnfoqueSinRendirse => 'Sem desistir';

  @override
  String get logroEnfoqueTope => 'No máximo';

  @override
  String get logroEnfoqueManana => 'Logo de manhã';

  @override
  String get logroEnfoqueNoche => 'Turno da noite';

  @override
  String get logroDescEnfoquePrimeraSesion =>
      'Termina a tua primeira sessão de concentração';

  @override
  String get logroDescEnfoqueDia =>
      'Chega a 50 minutos de concentração num dia';

  @override
  String get logroDescEnfoqueConDestino =>
      'Envia uma sessão para um hábito do Norday Habits';

  @override
  String get logroDescEnfoqueDias3 => 'Concentra-te em 3 dias diferentes';

  @override
  String get logroDescEnfoqueDias7 => 'Concentra-te em 7 dias diferentes';

  @override
  String get logroDescEnfoqueDias30 => 'Concentra-te em 30 dias diferentes';

  @override
  String get logroDescEnfoqueDias100 => 'Concentra-te em 100 dias diferentes';

  @override
  String get logroDescEnfoqueRacha3 => 'Concentra-te 3 dias seguidos';

  @override
  String get logroDescEnfoqueRacha7 => 'Concentra-te 7 dias seguidos';

  @override
  String get logroDescEnfoqueRacha30 => 'Concentra-te 30 dias seguidos';

  @override
  String get logroDescEnfoqueHoras5 => 'Soma 5 horas de concentração';

  @override
  String get logroDescEnfoqueHoras25 => 'Soma 25 horas de concentração';

  @override
  String get logroDescEnfoqueHoras100 => 'Soma 100 horas de concentração';

  @override
  String get logroDescEnfoqueHoras500 => 'Soma 500 horas de concentração';

  @override
  String get logroDescEnfoqueSesion60 =>
      'Completa uma sessão de 60 minutos ou mais';

  @override
  String get logroDescEnfoqueSesion120 => 'Completa uma sessão de 120 minutos';

  @override
  String get logroDescEnfoqueCuatro => 'Completa 4 sessões num dia';

  @override
  String get logroDescEnfoqueSinRendirse =>
      'Faz 10 sessões seguidas sem perder nenhuma';

  @override
  String get logroDescEnfoqueTope =>
      'Chega ao limite diário de moedas das sessões';

  @override
  String get logroDescEnfoqueManana => 'Começa uma sessão antes das 8:00';

  @override
  String get logroDescEnfoqueNoche =>
      'Começa uma sessão às 22:00 ou mais tarde';

  @override
  String get logroOrigenHabits => 'Habits';

  @override
  String get logroOrigenFocus => 'Focus';

  @override
  String get logroOrigenConocimiento => 'Conhecimiento';

  @override
  String get cuartoAvisoTitulo => 'O Nori tem um quarto novo!';

  @override
  String get cuartoAvisoTexto =>
      'Já tem o básico para começar. Em Decorar podes mudar cada peça, como a cama ou a janela, e na loja há coisas novas.';

  @override
  String get novedadAhoraNo => 'Agora não';

  @override
  String get cuartoAvisoBoton => 'Vamos ver!';

  @override
  String get cuartoTocarNori => 'Nori: como está';

  @override
  String get cuartoError => 'Não foi possível abrir o quarto do Nori.';

  @override
  String get objetoEquipado => 'Equipado';

  @override
  String get objetoProbando => 'A experimentar';

  @override
  String get objetoTuyo => 'Teu';

  @override
  String objetoPor(int n) {
    return '×$n';
  }

  @override
  String objetoTienes(int n) {
    return 'Tens $n';
  }

  @override
  String objetoPrecio(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n moedas',
      one: '1 moeda',
    );
    return '$_temp0';
  }

  @override
  String get objetoGratis => 'Grátis';

  @override
  String objetoTeFaltan(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Faltam $n moedas',
      one: 'Falta 1 moeda',
    );
    return '$_temp0';
  }

  @override
  String objetoTeFaltanCorto(int n) {
    return 'Faltam $n';
  }

  @override
  String objetoComprarPor(String precio) {
    return 'Comprar por $precio';
  }

  @override
  String get objetoConseguirGratis => 'Obter grátis';

  @override
  String objetoConFecha(String texto, String fecha) {
    return '$texto · até $fecha';
  }

  @override
  String get objetoNada => 'Nada';

  @override
  String get bienvenidaEntrarCorreo => 'Entrar com o meu email';

  @override
  String get bienvenidaSinCuenta => 'Começar sem conta';

  @override
  String get bienvenidaSinCuentaNota => 'Podes guardar o Nori quando quiseres';

  @override
  String aroHaciaArribaEtiqueta(int minutos) {
    String _temp0 = intl.Intl.pluralLogic(
      minutos,
      locale: localeName,
      other: 'Levas $minutos minutos',
      one: 'Levas 1 minuto',
    );
    return '$_temp0';
  }

  @override
  String get catSalud => 'Saúde';

  @override
  String get catDeporte => 'Desporto';

  @override
  String get catAlimentacion => 'Alimentação';

  @override
  String get catMente => 'Mente';

  @override
  String get catTrabajo => 'Trabalho';

  @override
  String get catEstudio => 'Estudo';

  @override
  String get catFinanzas => 'Finanças';

  @override
  String get catSocial => 'Social';

  @override
  String get catCreatividad => 'Criatividade';

  @override
  String get catSueno => 'Sono';

  @override
  String get comoNosConocisteTitulo => 'Como é que me encontraste?';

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
  String get comoNosConocisteGooglePlay => 'A pesquisar no Google Play';

  @override
  String get comoNosConocisteRecomendacion => 'Alguém mo recomendou';

  @override
  String get comoNosConocisteLinkedin => 'LinkedIn';

  @override
  String get comoNosConocisteOtro => 'Outro';

  @override
  String get comoNosConocisteSaltar => 'Saltar';
}
