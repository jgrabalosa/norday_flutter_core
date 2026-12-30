/// Motor compartido del ecosistema Norday.
///
/// Todo lo genérico y reutilizable: red, sesión, temas y tokens de diseño,
/// gamificación, mascota, onboarding y preferencias. Nada de aquí sabe de
/// hábitos, lecciones ni de ningún otro dominio — eso lo pone cada app.
library;

export 'navegacion.dart';
export 'orientacion.dart';
export 'version_core.dart';

// ── Servicios ────────────────────────────────────────────
export 'services/api_service_core.dart';
export 'services/api_error.dart';
export 'services/analytics_service.dart';
export 'services/aviso_actualizacion.dart';
export 'services/celebracion_service.dart';
export 'services/sonido_service.dart';
export 'services/idioma_service.dart';
export 'services/zona_service.dart';
export 'services/notificaciones_service.dart';
export 'services/origen_instalacion_service.dart';
export 'services/como_nos_conociste.dart';
export 'services/valoracion_play.dart';
export 'services/recorrido_service.dart';
export 'services/version_minima_service.dart';
export 'services/sesion_concentracion.dart';
export 'services/sesion_invitado.dart';
export 'services/motor_sesion.dart';
export 'services/widget_nori.dart';
export 'services/novedades_nori.dart';
export 'services/fuente_logros.dart';

// ── Textos ───────────────────────────────────────────────
export 'l10n/norday_core_localizations.dart';
export 'l10n/catalogos_core.dart';
export 'l10n/mensajes_error.dart';
export 'l10n/mensajes_mascota.dart';
export 'l10n/textos_app.dart';

// ── Tema ─────────────────────────────────────────────────
export 'theme/app_theme.dart';
export 'theme/identidad_paleta.dart';
export 'theme/identidades_paleta.dart';
export 'theme/paleta_cuarto.dart';
export 'theme/progreso_dia.dart';
export 'widgets/avatar_usuario.dart';
export 'widgets/aviso_error.dart';
export 'theme/equipamiento.dart';
export 'theme/casa_nori.dart';
export 'theme/cuarto_nori_estado.dart';
export 'theme/exterior_cuarto.dart'
    show
        EstadoExterior,
        solDelDia,
        estadoExterior,
        antelacionAmanecer,
        duracionAmanecerTrasSalida,
        retrasoNocheTrasPuesta,
        minutoFijoAmanecer,
        minutoFijoTarde,
        minutoFijoNoche;
export 'services/reloj_exterior.dart' show RelojExterior;
export 'theme/prendas.dart';
export 'theme/medallas.dart';
export 'theme/comidas.dart';
export 'theme/estado_comida.dart';
export 'theme/mascota_assets.dart';
export 'theme/mascota_refresh.dart';
export 'theme/tono_error.dart';

// ── Modelos ──────────────────────────────────────────────
export 'models/usuario.dart';
export 'models/logros_progreso.dart';
export 'models/cuarto_nori.dart';
export 'models/forma_pieza.dart';
export 'models/geometria_cuarto.dart';

// ── Widgets ──────────────────────────────────────────────
export 'widgets/anillo_identidad.dart';
export 'widgets/anillo_progreso.dart';
export 'widgets/animacion_puntos.dart';
export 'widgets/aro_cuenta_atras.dart';
export 'widgets/ayuda_campo.dart';
export 'widgets/boton_google.dart';
export 'widgets/barra_navegacion.dart';
export 'widgets/burbuja_contexto.dart';
export 'widgets/medalla_logro.dart';
export 'widgets/campo_identidad.dart';
export 'widgets/celebracion_nivel.dart';
export 'widgets/check_circular.dart';
export 'widgets/cierre_del_dia.dart' hide cambiosCierreDelDia, veloCierreDelDia;
export 'widgets/ramo_dulce.dart';
export 'widgets/cuarto_en_pequeno.dart' show CuartoEnPequeno;
export 'widgets/cuarto_nori.dart' show CuartoNori, ordenCapasCuarto;
export 'widgets/depuracion_cuarto.dart' show DepuracionCuarto;
export 'widgets/guarda_a_nori.dart';
export 'widgets/hoja_nori.dart';
export 'widgets/objeto/boton_precio.dart';
export 'widgets/objeto/dibujo_objeto.dart';
export 'widgets/objeto/icono_moneda.dart';
export 'widgets/objeto/cabecera_coleccion.dart';
export 'widgets/objeto/titulo_plegable.dart';
export 'widgets/objeto/insignia_tienda.dart';
export 'widgets/objeto/linea_ganado.dart';
export 'widgets/objeto/pastilla_saldo.dart';
export 'widgets/objeto/pestanas_botones.dart';
export 'widgets/objeto/pestanas_objeto.dart';
export 'widgets/objeto/tarjeta_objeto.dart';
export 'widgets/ramo_del_dia.dart';
export 'widgets/letrero_del_dia.dart';
export 'widgets/constelacion_del_dia.dart' show ConstelacionDelDia;
export 'widgets/letreros.dart' show nombreLetrero;
export 'widgets/coach_mark.dart';
export 'widgets/titulo_con_firma.dart';
export 'widgets/estrella_valoracion.dart';
export 'widgets/figura_del_dia.dart';
export 'widgets/fondo_identidad.dart';
export 'widgets/grano_papel.dart';
export 'widgets/halo_identidad.dart';
export 'widgets/indicador_nivel.dart';
export 'widgets/lapiz.dart';
export 'widgets/logo_google.dart';
export 'widgets/imagen_mascota.dart';
export 'widgets/mascota_animada_viva.dart';
export 'widgets/mini_mascota.dart';
export 'widgets/nori_marca.dart';
export 'widgets/hoja_widget_nori.dart';
export 'widgets/fila_cuenta.dart';
export 'widgets/selector_preferencias.dart';
export 'widgets/skeleton.dart';
export 'widgets/splash_generico.dart';
export 'widgets/superficie_identidad.dart';
export 'widgets/panel_menu_norday.dart';
export 'widgets/confirmar_cerrar_sesion.dart';
export 'widgets/apartado_desplegable.dart';
export 'widgets/opcion_elegible.dart';
export 'widgets/estado_error.dart';
export 'widgets/estado_vacio.dart';
export 'widgets/preparacion_tarjeta_nori.dart';
export 'widgets/precarga_cuarto.dart' show precargarCuarto;
export 'widgets/tarjeta_nori.dart';
export 'widgets/barra_progreso.dart';
export 'widgets/tarjeta_novedad.dart';
export 'widgets/tarjeta_version_recomendada.dart';
export 'widgets/terrario_identidad.dart';
export 'widgets/valoracion_sheet.dart';
export 'widgets/wordmark_identidad.dart';
// `preview_identidad_tienda.dart` NO se exporta a propósito: declara una
// `ChipIdentidad` que colisiona con la de `identidad_ui.dart` de
// habitos_app_mobile, y seis pantallas del móvil importan las dos cosas en el
// mismo fichero. Exportarlo rompe la compilación del móvil. Dentro del core se
// usa por import relativo desde Tienda y Elección de identidad.

// ── Mundos (en pruebas, D-152) ───────────────────────────
export 'mundo/galaxia_arte.dart' show ArteGalaxia;
export 'mundo/galaxia_cuentas.dart'
    show
        DatosGalaxia,
        FiguraGalaxia,
        maximoPiezasGalaxia,
        piezasPorConstelacion;
export 'mundo/vista_galaxia.dart';

// ── Pantallas ────────────────────────────────────────────
export 'screens/eleccion_identidad_screen.dart';
export 'screens/bienvenida_screen.dart';
export 'screens/como_nos_conociste_screen.dart';
export 'screens/login_screen.dart';
export 'screens/recuperacion_screen.dart';
export 'screens/tienda_screen.dart';
export 'screens/mascota_screen.dart';
export 'screens/logros_screen.dart';
export 'screens/apariencia_screen.dart';
export 'screens/perfil_screen.dart';
export 'screens/actualizacion_obligatoria_screen.dart';
