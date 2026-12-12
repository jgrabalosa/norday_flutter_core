import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:flutter/foundation.dart';

/// Motor: los eventos que tiene cualquier app del ecosistema — entrar y
/// darse de alta. Lo que se mide del dominio (hábitos, lecciones...) lo
/// registra cada app con su propio servicio encima de [analytics].
///
/// Medir nunca puede romper lo que se mide: ningún método de aquí lanza. Si
/// Firebase falla —sin inicializar, sin red, un fallo de plataforma— el evento
/// se pierde y queda una línea en el log. Así quien llama puede hacer `await`
/// dentro de su propio `try` sin que un fallo de Analytics se confunda con un
/// fallo de la acción.
class AnalyticsCore {
  /// Acceder a esto directamente SÍ puede lanzar. Quien lo use fuera de esta
  /// clase tiene que capturar por su cuenta, igual que hacen los métodos de
  /// abajo.
  static final FirebaseAnalytics analytics = FirebaseAnalytics.instance;

  /// Lo que de verdad manda un evento a Firebase. Sustituible en tests, donde
  /// Firebase no está inicializado.
  @visibleForTesting
  static Future<void> Function(String nombre, Map<String, Object> parametros)
  enviarEvento = _enviarAFirebase;

  static Future<void> _enviarAFirebase(
    String nombre,
    Map<String, Object> parametros,
  ) => analytics.logEvent(name: nombre, parameters: parametros);

  /// Se abrió la nota de un [AyudaCampo]. [id] identifica la ayuda, en
  /// minúsculas y con guiones bajos (`tienda`, `coleccion`...).
  static Future<void> ayudaAbierta(String id) async {
    try {
      await enviarEvento('ayuda_abierta', {'ayuda': id});
    } catch (e) {
      debugPrint('Analytics: no se registró ayuda_abierta: $e');
    }
  }

  /// Salió una pista de la primera vez (la de la tienda, etc.). [id]
  /// identifica la pista, en minúsculas y con guiones bajos (`tienda`).
  static Future<void> pistaVista(String id) async {
    try {
      await enviarEvento('pista_vista', {'pista': id});
    } catch (e) {
      debugPrint('Analytics: no se registró pista_vista: $e');
    }
  }

  /// Se abrió la hoja que ofrece el widget de Nori. [origen] lo pone la app
  /// (`menu`, `cierre_dia`, `semana`...).
  static Future<void> widgetOfrecido(String origen) async {
    try {
      await enviarEvento('widget_ofrecido', {'origen': origen});
    } catch (e) {
      debugPrint('Analytics: no se registró widget_ofrecido: $e');
    }
  }

  /// Se pulsó «Añadir a la pantalla de inicio» en la hoja del widget. [tamano]
  /// (`pequeno`, `mediano`, `grande`) viaja si la hoja ofrecía tamaños.
  static Future<void> widgetAnadirPulsado(
    String origen, {
    String? tamano,
  }) async {
    try {
      await enviarEvento('widget_anadir_pulsado', {
        'origen': origen,
        'tamano': ?tamano,
      });
    } catch (e) {
      debugPrint('Analytics: no se registró widget_anadir_pulsado: $e');
    }
  }

  /// Se pulsó «Ahora no» en la hoja del widget.
  static Future<void> widgetAhoraNo(String origen) async {
    try {
      await enviarEvento('widget_ahora_no', {'origen': origen});
    } catch (e) {
      debugPrint('Analytics: no se registró widget_ahora_no: $e');
    }
  }

  /// Nori apuntó una comida nueva en su recetario (T-108b). [codigo] es el de
  /// la comida.
  static Future<void> recetarioNueva(String codigo) async {
    try {
      await enviarEvento('recetario_nueva', {'comida': codigo});
    } catch (e) {
      debugPrint('Analytics: no se registró recetario_nueva: $e');
    }
  }

  /// Se abrió la pantalla del recetario de Nori (T-108b).
  static Future<void> recetarioAbierto() async {
    try {
      await enviarEvento('recetario_abierto', {});
    } catch (e) {
      debugPrint('Analytics: no se registró recetario_abierto: $e');
    }
  }

  /// Un paso del aviso de versión nueva ([AvisoActualizacion]): [paso] es
  /// `ofrecida`, `aceptada`, `rechazada`, `descargada` o `reiniciada`.
  static Future<void> avisoActualizacion(String paso) async {
    try {
      await enviarEvento('aviso_actualizacion', {'paso': paso});
    } catch (e) {
      debugPrint('Analytics: no se registró aviso_actualizacion: $e');
    }
  }

  /// Un paso de la tarjeta de versión recomendada: [paso] es `ofrecida`,
  /// `actualizar` o `ahora_no`.
  static Future<void> versionRecomendada(String paso) async {
    try {
      await enviarEvento('version_recomendada', {'paso': paso});
    } catch (e) {
      debugPrint('Analytics: no se registró version_recomendada: $e');
    }
  }

  /// Fija el id de usuario en Firebase. Sustituible en tests.
  @visibleForTesting
  static Future<void> Function(String id) fijarUsuario = _fijarEnFirebase;

  static Future<void> _fijarEnFirebase(String id) =>
      analytics.setUserId(id: id);

  /// Fija el id sin dejar que un fallo suyo pierda el evento que sigue.
  static Future<void> _fijar(int usuarioId) async {
    try {
      await fijarUsuario(usuarioId.toString());
    } catch (e) {
      debugPrint('Analytics: no se fijó el id de usuario: $e');
    }
  }

  /// Alta completada. [metodo]: `correo` o `google`. [desdeInvitado]: la
  /// cuenta es la de un invitado que la guardó (`desde_invitado` va como
  /// `si`/`no`: Firebase no admite booleanos).
  static Future<void> registro(
    int usuarioId, {
    String metodo = 'correo',
    bool desdeInvitado = false,
  }) async {
    try {
      await _fijar(usuarioId);
      await enviarEvento('registro_completado', {
        'metodo': metodo,
        'desde_invitado': desdeInvitado ? 'si' : 'no',
      });
    } catch (e) {
      debugPrint('Analytics: no se registró registro_completado: $e');
    }
  }

  /// Se creó una cuenta de invitado en este móvil.
  static Future<void> invitadoCreado(int usuarioId) async {
    try {
      await _fijar(usuarioId);
      await enviarEvento('invitado_creado', {});
    } catch (e) {
      debugPrint('Analytics: no se registró invitado_creado: $e');
    }
  }

  /// Se abrió la bienvenida (primera pantalla sin sesión). Sin usuario.
  static Future<void> bienvenidaVista() async {
    try {
      await enviarEvento('bienvenida_vista', {});
    } catch (e) {
      debugPrint('Analytics: no se registró bienvenida_vista: $e');
    }
  }

  /// Se tocó una salida de la bienvenida. [opcion]: `google`, `correo` o
  /// `invitado`. Sin usuario.
  static Future<void> bienvenidaOpcion(String opcion) async {
    try {
      await enviarEvento('bienvenida_opcion', {'opcion': opcion});
    } catch (e) {
      debugPrint('Analytics: no se registró bienvenida_opcion: $e');
    }
  }

  /// Se abrió la hoja «Guarda a Nori». [origen] lo pone quien la abre
  /// (`primer_dia`, `huevo`, `menu`, `perfil`...).
  static Future<void> muroVisto(String origen) async {
    try {
      await enviarEvento('muro_visto', {'origen': origen});
    } catch (e) {
      debugPrint('Analytics: no se registró muro_visto: $e');
    }
  }

  /// El invitado guardó su cuenta desde la hoja. [metodo]: `google` o `correo`.
  static Future<void> muroAceptado(String origen, String metodo) async {
    try {
      await enviarEvento('muro_aceptado', {'origen': origen, 'metodo': metodo});
    } catch (e) {
      debugPrint('Analytics: no se registró muro_aceptado: $e');
    }
  }

  /// El invitado cerró la hoja con «Más tarde» (o deslizando, o atrás).
  static Future<void> muroMasTarde(String origen) async {
    try {
      await enviarEvento('muro_mas_tarde', {'origen': origen});
    } catch (e) {
      debugPrint('Analytics: no se registró muro_mas_tarde: $e');
    }
  }

  /// Entrada en una cuenta. [metodo]: `correo`, `google` o `invitado`.
  static Future<void> login(int usuarioId, {String metodo = 'correo'}) async {
    try {
      await _fijar(usuarioId);
      await enviarEvento('login', {'metodo': metodo});
    } catch (e) {
      debugPrint('Analytics: no se registró login: $e');
    }
  }
}
