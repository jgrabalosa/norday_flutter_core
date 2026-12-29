import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:norday_flutter_core/services/sesion_concentracion.dart';

/// La máquina de estados pura: sin reloj ni plataforma, cada transición
/// recibe el monótono en milisegundos.
void main() {
  const seg = 1000;
  const min = 60 * seg;
  const inicio = 1000000; // monótono al empezar
  final inicioUtc = DateTime.utc(2026, 11, 15, 9);

  SesionConcentracion corriendo({
    Duration objetivo = const Duration(minutes: 25),
    ReglasSesion reglas = const ReglasSesion(),
  }) => SesionConcentracion.preparar(
    duracionObjetivo: objetivo,
    reglas: reglas,
  ).empezar(monoMs: inicio, ahoraUtc: inicioUtc);

  group('preparar y empezar', () {
    test('preparada no tiene inicio y genera un UUID v4', () {
      final s = SesionConcentracion.preparar(
        duracionObjetivo: const Duration(minutes: 25),
      );
      expect(s.estado, EstadoSesion.preparada);
      expect(s.inicioMonoMs, isNull);
      expect(s.inicioUtc, isNull);
      expect(
        s.clave,
        matches(
          RegExp(
            r'^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$',
          ),
        ),
      );
      final otra = SesionConcentracion.preparar(
        duracionObjetivo: const Duration(minutes: 25),
      );
      expect(otra.clave, isNot(s.clave));
    });

    test('una duración no positiva no se acepta', () {
      expect(
        () => SesionConcentracion.preparar(duracionObjetivo: Duration.zero),
        throwsArgumentError,
      );
    });

    test('datosApp que no pasa por JSON no se acepta', () {
      expect(
        () => SesionConcentracion.preparar(
          duracionObjetivo: const Duration(minutes: 25),
          datosApp: {'x': DateTime(2026)},
        ),
        throwsArgumentError,
      );
    });

    test('empezar fija el inicio y pasa a corriendo; dos veces, lanza', () {
      final s = corriendo();
      expect(s.estado, EstadoSesion.corriendo);
      expect(s.inicioMonoMs, inicio);
      expect(s.inicioUtc, inicioUtc);
      expect(
        () => s.empezar(monoMs: inicio, ahoraUtc: inicioUtc),
        throwsStateError,
      );
    });
  });

  group('fin por tiempo', () {
    test('un milisegundo antes de la meta sigue corriendo', () {
      final s = corriendo().actualizar(inicio + 25 * min - 1);
      expect(s.estado, EstadoSesion.corriendo);
      expect(
        s.restante(inicio + 25 * min - 1),
        const Duration(milliseconds: 1),
      );
    });

    test('en la meta, completada con el fin en la meta y sus minutos', () {
      final s = corriendo().actualizar(inicio + 25 * min);
      expect(s.estado, EstadoSesion.completada);
      expect(s.finMonoMs, inicio + 25 * min);
      expect(s.minutos, 25);
    });

    test('detectada tarde, el fin sigue siendo la meta', () {
      final s = corriendo().actualizar(inicio + 90 * min);
      expect(s.estado, EstadoSesion.completada);
      expect(s.duracion, const Duration(minutes: 25));
      expect(s.minutos, 25);
    });
  });

  group('gracia', () {
    test('salir pasa a enGracia desde ese instante', () {
      final s = corriendo().salir(inicio + 5 * min);
      expect(s.estado, EstadoSesion.enGracia);
      expect(s.salidaMonoMs, inicio + 5 * min);
      expect(s.finGraciaMonoMs, inicio + 5 * min + 10 * seg);
    });

    test('volver justo a los 10 s todavía vale', () {
      final s = corriendo()
          .salir(inicio + 5 * min)
          .volver(inicio + 5 * min + 10 * seg);
      expect(s.estado, EstadoSesion.corriendo);
      expect(s.salidaMonoMs, isNull);
    });

    test('volver un milisegundo después de la gracia: perdida por salida', () {
      final s = corriendo()
          .salir(inicio + 5 * min)
          .volver(inicio + 5 * min + 10 * seg + 1);
      expect(s.estado, EstadoSesion.perdida);
      expect(s.motivoPerdida, MotivoPerdida.salida);
      expect(s.finMonoMs, inicio + 5 * min);
      expect(s.minutos, 0);
    });

    test('la gracia vence sola, sin volver', () {
      final enGracia = corriendo().salir(inicio + 5 * min);
      expect(
        enGracia.actualizar(inicio + 5 * min + 10 * seg).estado,
        EstadoSesion.enGracia,
      );
      expect(
        enGracia.actualizar(inicio + 5 * min + 10 * seg + 1).estado,
        EstadoSesion.perdida,
      );
    });

    test('si la meta llega dentro de la gracia, completada', () {
      final s = corriendo()
          .salir(inicio + 25 * min - 5 * seg)
          .actualizar(inicio + 25 * min + 30 * seg);
      expect(s.estado, EstadoSesion.completada);
      expect(s.finMonoMs, inicio + 25 * min);
      expect(s.minutos, 25);
    });

    test('si la meta llega después de la gracia, cuenta hasta la salida', () {
      final s = corriendo()
          .salir(inicio + 25 * min - 11 * seg)
          .actualizar(inicio + 25 * min);
      expect(s.estado, EstadoSesion.terminada);
      expect(s.minutos, 24);
    });

    test('con el mínimo hecho, no volver la da por terminada en la salida '
        '(D-155)', () {
      final s = corriendo()
          .salir(inicio + 12 * min + 30 * seg)
          .volver(inicio + 40 * min);
      expect(s.estado, EstadoSesion.terminada);
      expect(s.acabadaAlSalir, isTrue);
      expect(s.motivoPerdida, isNull);
      expect(s.salidaMonoMs, isNull);
      expect(s.finMonoMs, inicio + 12 * min + 30 * seg);
      expect(s.minutos, 12);
    });

    test('el borde de los 10 minutos se mide en la salida, no al vencer la '
        'gracia', () {
      final justo = corriendo()
          .salir(inicio + 10 * min)
          .actualizar(inicio + 11 * min);
      expect(justo.estado, EstadoSesion.terminada);
      expect(justo.minutos, 10);

      // A 9:59,999 no llega, aunque la gracia venza pasados los 10.
      final casi = corriendo()
          .salir(inicio + 10 * min - 1)
          .actualizar(inicio + 11 * min);
      expect(casi.estado, EstadoSesion.perdida);
      expect(casi.motivoPerdida, MotivoPerdida.salida);
      expect(casi.acabadaAlSalir, isFalse);
      expect(casi.minutos, 0);
    });

    test('contaraSiNoVuelve lo dice en la gracia, y solo en ella', () {
      expect(corriendo().salir(inicio + 9 * min).contaraSiNoVuelve, isFalse);
      expect(corriendo().salir(inicio + 10 * min).contaraSiNoVuelve, isTrue);
      expect(corriendo().contaraSiNoVuelve, isFalse);
      expect(
        corriendo().terminar(inicio + 15 * min).contaraSiNoVuelve,
        isFalse,
      );
    });

    test('terminar a mano no es acabar al salir', () {
      final s = corriendo().terminar(inicio + 15 * min);
      expect(s.estado, EstadoSesion.terminada);
      expect(s.acabadaAlSalir, isFalse);
    });

    test('con el proceso muerto entre las dos consultas, la marca vale como '
        'salida', () {
      final s = corriendo()
          .marcarSalidaPendiente(inicio + 20 * min)
          .recomponer(
            monoMs: inicio + 50 * min,
            ahoraUtc: inicioUtc.add(const Duration(minutes: 50)),
          );
      expect(s.estado, EstadoSesion.terminada);
      expect(s.acabadaAlSalir, isTrue);
      expect(s.minutos, 20);
    });

    test('acabadaAlSalir se guarda y vuelve; sin la clave, falso', () {
      final s = corriendo()
          .salir(inicio + 15 * min)
          .actualizar(inicio + min * 20);
      final json = s.toJson();
      expect(SesionConcentracion.fromJson(json), s);
      expect(SesionConcentracion.fromJson(json)!.acabadaAlSalir, isTrue);
      final vieja = SesionConcentracion.fromJson(
        {...json}..remove('acabadaAlSalir'),
      )!;
      expect(vieja.estado, EstadoSesion.terminada);
      expect(vieja.acabadaAlSalir, isFalse);
      // En otro estado no cuadra: ilegible.
      final perdida = corriendo()
          .salir(inicio + min)
          .actualizar(inicio + 5 * min);
      expect(
        SesionConcentracion.fromJson({
          ...perdida.toJson(),
          'acabadaAlSalir': true,
        }),
        isNull,
      );
    });

    test('salir dos veces no mueve el inicio de la gracia', () {
      final s = corriendo()
          .salir(inicio + 5 * min)
          .salir(inicio + 5 * min + 5 * seg);
      expect(s.salidaMonoMs, inicio + 5 * min);
    });

    test('una gracia configurada a 3 s', () {
      final s = corriendo(
        reglas: const ReglasSesion(gracia: Duration(seconds: 3)),
      ).salir(inicio + min);
      expect(s.volver(inicio + min + 3 * seg).estado, EstadoSesion.corriendo);
      expect(s.volver(inicio + min + 3 * seg + 1).estado, EstadoSesion.perdida);
    });
  });

  group('terminar antes', () {
    test('a 9:59 se descarta, sin minutos y sin castigo', () {
      final s = corriendo().terminar(inicio + 10 * min - seg);
      expect(s.estado, EstadoSesion.descartada);
      expect(s.minutos, 0);
      expect(s.motivoPerdida, isNull);
    });

    test('a 9:59.999 también se descarta', () {
      expect(
        corriendo().terminar(inicio + 10 * min - 1).estado,
        EstadoSesion.descartada,
      );
    });

    test('a 10:00 cuenta con 10 minutos', () {
      final s = corriendo().terminar(inicio + 10 * min);
      expect(s.estado, EstadoSesion.terminada);
      expect(s.minutos, 10);
    });

    test('los minutos se redondean hacia abajo', () {
      final s = corriendo().terminar(inicio + 17 * min + 59 * seg);
      expect(s.estado, EstadoSesion.terminada);
      expect(s.minutos, 17);
      expect(s.duracion, const Duration(minutes: 17, seconds: 59));
    });

    test('un mínimo configurado a 1 minuto', () {
      final s = corriendo(
        reglas: const ReglasSesion(minimoParaContar: Duration(minutes: 1)),
      );
      expect(s.terminar(inicio + min).estado, EstadoSesion.terminada);
      expect(s.terminar(inicio + min - 1).estado, EstadoSesion.descartada);
    });

    test('pasada la meta, terminar da completada', () {
      expect(
        corriendo().terminar(inicio + 26 * min).estado,
        EstadoSesion.completada,
      );
    });

    test('terminar desde la gracia (dentro) cuenta igual', () {
      final s = corriendo()
          .salir(inicio + 12 * min)
          .terminar(inicio + 12 * min + 2 * seg);
      expect(s.estado, EstadoSesion.terminada);
      expect(s.minutos, 12);
    });
  });

  group('rendirse', () {
    test('perdida por rendición aunque lleve el mínimo', () {
      final s = corriendo().rendirse(inicio + 20 * min);
      expect(s.estado, EstadoSesion.perdida);
      expect(s.motivoPerdida, MotivoPerdida.rendicion);
      expect(s.minutos, 0);
      expect(s.duracion, const Duration(minutes: 20));
    });

    test('pasada la meta, sigue completada', () {
      expect(
        corriendo().rendirse(inicio + 25 * min).estado,
        EstadoSesion.completada,
      );
    });

    test('desde la gracia, también perdida por rendición', () {
      final s = corriendo().salir(inicio + min).rendirse(inicio + min + seg);
      expect(s.motivoPerdida, MotivoPerdida.rendicion);
    });
  });

  group('los estados finales no cambian', () {
    final finales = {
      'completada': corriendo().actualizar(inicio + 25 * min),
      'terminada': corriendo().terminar(inicio + 15 * min),
      'descartada': corriendo().terminar(inicio + min),
      'perdida': corriendo().rendirse(inicio + min),
    };
    finales.forEach((nombre, s) {
      test(nombre, () {
        final m = inicio + 200 * min;
        expect(s.estado.esFinal, isTrue);
        expect(s.salir(m), same(s));
        expect(s.volver(m), same(s));
        expect(s.actualizar(m), same(s));
        expect(s.terminar(m), same(s));
        expect(s.rendirse(m), same(s));
        expect(s.recomponer(monoMs: 0, ahoraUtc: inicioUtc), same(s));
        expect(s.restante(m), Duration.zero);
      });
    });
  });

  group('alargar', () {
    const max = Duration(minutes: 120);
    const cinco = Duration(minutes: 5);

    test('suma al objetivo, conserva todo lo demás y no toca la original', () {
      final s = corriendo();
      final l = s.alargar(cinco, maximo: max);
      expect(l.duracionObjetivo, const Duration(minutes: 30));
      expect(l.clave, s.clave);
      expect(l.estado, EstadoSesion.corriendo);
      expect(l.inicioMonoMs, s.inicioMonoMs);
      expect(l.metaMonoMs, inicio + 30 * min);
      expect(s.duracionObjetivo, const Duration(minutes: 25));
    });

    test('a los 23 de 25, +5 deja 30 y quedan 7', () {
      final l = corriendo().alargar(cinco, maximo: max);
      expect(l.restante(inicio + 23 * min), const Duration(minutes: 7));
      // La meta vieja ya no completa.
      expect(l.actualizar(inicio + 25 * min).estado, EstadoSesion.corriendo);
      expect(l.actualizar(inicio + 30 * min).estado, EstadoSesion.completada);
    });

    test('dos veces seguidas suma 10', () {
      final l = corriendo()
          .alargar(cinco, maximo: max)
          .alargar(cinco, maximo: max);
      expect(l.duracionObjetivo, const Duration(minutes: 35));
    });

    test('en la gracia vale y sigue en gracia', () {
      final s = corriendo().salir(inicio + 5 * min);
      final l = s.alargar(cinco, maximo: max);
      expect(l.estado, EstadoSesion.enGracia);
      expect(l.salidaMonoMs, s.salidaMonoMs);
      expect(l.duracionObjetivo, const Duration(minutes: 30));
    });

    test('hasta el máximo exacto vale; pasarse lanza ArgumentError', () {
      final s = corriendo(objetivo: const Duration(minutes: 115));
      expect(
        s.alargar(cinco, maximo: max).duracionObjetivo,
        const Duration(minutes: 120),
      );
      expect(
        () => s.alargar(const Duration(minutes: 6), maximo: max),
        throwsArgumentError,
      );
    });

    test('una extra que no es positiva lanza ArgumentError', () {
      expect(
        () => corriendo().alargar(Duration.zero, maximo: max),
        throwsArgumentError,
      );
      expect(
        () => corriendo().alargar(const Duration(minutes: -5), maximo: max),
        throwsArgumentError,
      );
    });

    test('preparada o final lanza StateError', () {
      final preparada = SesionConcentracion.preparar(
        duracionObjetivo: const Duration(minutes: 25),
      );
      final estados = [
        preparada,
        corriendo().actualizar(inicio + 25 * min),
        corriendo().terminar(inicio + 15 * min),
        corriendo().terminar(inicio + min),
        corriendo().rendirse(inicio + min),
      ];
      for (final s in estados) {
        expect(
          () => s.alargar(cinco, maximo: max),
          throwsStateError,
          reason: '${s.estado}',
        );
      }
    });

    test('guardada y releída conserva el objetivo nuevo', () {
      final l = corriendo().alargar(cinco, maximo: max);
      final vuelta = SesionConcentracion.fromJson(
        jsonDecode(jsonEncode(l.toJson())) as Map<String, Object?>,
      )!;
      expect(vuelta.duracionObjetivo, const Duration(minutes: 30));
      expect(vuelta, l);
      final r = vuelta.recomponer(
        monoMs: inicio + 23 * min,
        ahoraUtc: inicioUtc.add(const Duration(minutes: 23)),
      );
      expect(r.estado, EstadoSesion.corriendo);
      expect(r.restante(inicio + 23 * min), const Duration(minutes: 7));
    });
  });

  group('reinicio y recomposición', () {
    test('monótono por debajo del inicio: perdida por reinicio', () {
      final s = corriendo().actualizar(5 * seg);
      expect(s.estado, EstadoSesion.perdida);
      expect(s.motivoPerdida, MotivoPerdida.reinicio);
      expect(s.minutos, 0);
    });

    test('recomponer en el mismo arranque sigue donde iba', () {
      final s = corriendo().recomponer(
        monoMs: inicio + 3 * min,
        ahoraUtc: inicioUtc.add(const Duration(minutes: 3)),
      );
      expect(s.estado, EstadoSesion.corriendo);
      expect(s.restante(inicio + 3 * min), const Duration(minutes: 22));
    });

    test('recomponer pasada la meta: completada', () {
      final s = corriendo().recomponer(
        monoMs: inicio + 40 * min,
        ahoraUtc: inicioUtc.add(const Duration(minutes: 40)),
      );
      expect(s.estado, EstadoSesion.completada);
    });

    test('recomponer con el monótono por debajo: reinicio', () {
      final s = corriendo().recomponer(
        monoMs: 30 * seg,
        ahoraUtc: inicioUtc.add(const Duration(minutes: 3)),
      );
      expect(s.motivoPerdida, MotivoPerdida.reinicio);
    });

    test('reinicio antiguo: el monótono ya ha pasado el inicio, pero el '
        'arranque del móvil no es el mismo', () {
      // Se reinició y el monótono volvió a pasar el inicio: sin mirar el
      // arranque, parecería que lleva 2 minutos.
      final s = corriendo().recomponer(
        monoMs: inicio + 2 * min,
        ahoraUtc: inicioUtc.add(const Duration(hours: 3)),
      );
      expect(s.estado, EstadoSesion.perdida);
      expect(s.motivoPerdida, MotivoPerdida.reinicio);
    });

    test('un ajuste de hora dentro de la tolerancia no es un reinicio', () {
      final s = corriendo().recomponer(
        monoMs: inicio + 3 * min,
        ahoraUtc: inicioUtc.add(const Duration(minutes: 3, seconds: 290)),
      );
      expect(s.estado, EstadoSesion.corriendo);
    });

    test('recomponer en gracia vencida: perdida por salida', () {
      final s = corriendo()
          .salir(inicio + min)
          .recomponer(
            monoMs: inicio + min + 30 * seg,
            ahoraUtc: inicioUtc.add(const Duration(minutes: 1, seconds: 30)),
          );
      expect(s.motivoPerdida, MotivoPerdida.salida);
    });

    test('recomponer en gracia viva la deja en gracia', () {
      final s = corriendo()
          .salir(inicio + min)
          .recomponer(
            monoMs: inicio + min + 4 * seg,
            ahoraUtc: inicioUtc.add(const Duration(minutes: 1, seconds: 4)),
          );
      expect(s.estado, EstadoSesion.enGracia);
    });
  });

  group('salida pendiente (entre las dos consultas de pantalla)', () {
    test('marcar no cambia el estado y salir la consume', () {
      final marcada = corriendo().marcarSalidaPendiente(inicio + min);
      expect(marcada.estado, EstadoSesion.corriendo);
      expect(marcada.salidaPendienteMonoMs, inicio + min);
      final fuera = marcada.salir(inicio + min);
      expect(fuera.estado, EstadoSesion.enGracia);
      expect(fuera.salidaPendienteMonoMs, isNull);
    });

    test('quitar la marca la borra; volver también', () {
      final marcada = corriendo().marcarSalidaPendiente(inicio + min);
      expect(marcada.quitarSalidaPendiente().salidaPendienteMonoMs, isNull);
      expect(marcada.volver(inicio + min + seg).salidaPendienteMonoMs, isNull);
    });

    test('solo se marca una sesión corriendo', () {
      final enGracia = corriendo().salir(inicio + min);
      expect(enGracia.marcarSalidaPendiente(inicio + 2 * min), same(enGracia));
    });

    test('recomponer con marca y la gracia vencida: perdida por salida', () {
      final s = corriendo()
          .marcarSalidaPendiente(inicio + min)
          .recomponer(
            monoMs: inicio + 30 * min,
            ahoraUtc: inicioUtc.add(const Duration(minutes: 30)),
          );
      expect(s.estado, EstadoSesion.perdida);
      expect(s.motivoPerdida, MotivoPerdida.salida);
      expect(s.finMonoMs, inicio + min);
    });

    test(
      'recomponer con marca dentro de la gracia: en gracia desde la marca',
      () {
        final s = corriendo()
            .marcarSalidaPendiente(inicio + min)
            .recomponer(
              monoMs: inicio + min + 3 * seg,
              ahoraUtc: inicioUtc.add(const Duration(minutes: 1, seconds: 3)),
            );
        expect(s.estado, EstadoSesion.enGracia);
        expect(s.salidaMonoMs, inicio + min);
      },
    );
  });

  group('JSON', () {
    final datos = <String, Object?>{'tipo': 'x', 'id': 7};
    final base = SesionConcentracion.preparar(
      duracionObjetivo: const Duration(minutes: 45),
      reglas: const ReglasSesion(
        gracia: Duration(seconds: 8),
        minimoParaContar: Duration(minutes: 5),
      ),
      datosApp: datos,
    );
    final enCurso = base.empezar(monoMs: inicio, ahoraUtc: inicioUtc);
    final casos = {
      'preparada': base,
      'corriendo': enCurso,
      'enGracia': enCurso.salir(inicio + min),
      'corriendo con marca': enCurso.marcarSalidaPendiente(inicio + min),
      'completada': enCurso.actualizar(inicio + 45 * min),
      'terminada': enCurso.terminar(inicio + 6 * min),
      'descartada': enCurso.terminar(inicio + min),
      'perdida': enCurso.rendirse(inicio + min),
    };
    casos.forEach((nombre, s) {
      test('ida y vuelta: $nombre', () {
        final texto = jsonEncode(s.toJson());
        final vuelta = SesionConcentracion.fromJson(
          (jsonDecode(texto) as Map).cast<String, Object?>(),
        );
        expect(vuelta, s);
        expect(vuelta!.datosApp, datos);
        expect(vuelta.reglas, s.reglas);
      });
    });

    test('lo que está fuera de rango o no cuadra con el estado da null', () {
      Map<String, Object?> con(
        SesionConcentracion base,
        Map<String, Object?> cambios,
      ) => {...base.toJson(), ...cambios};
      final completada = enCurso.actualizar(inicio + 45 * min);
      final perdida = enCurso.rendirse(inicio + min);
      final enGracia = enCurso.salir(inicio + min);
      final rotos = <String, Map<String, Object?>>{
        'objetivo cero': con(enCurso, {'objetivoMs': 0}),
        'gracia negativa': con(enCurso, {'graciaMs': -1}),
        'mínimo negativo': con(enCurso, {'minimoMs': -1}),
        'tolerancia negativa': con(enCurso, {'toleranciaArranqueMs': -1}),
        'clave vacía': con(enCurso, {'clave': ''}),
        'final sin fin': con(completada, {'finMonoMs': null}),
        'fin antes del inicio': con(completada, {'finMonoMs': inicio - 1}),
        'perdida sin motivo': con(perdida, {'motivoPerdida': null}),
        'completada con motivo': con(completada, {'motivoPerdida': 'salida'}),
        'gracia con salida antes del inicio': con(enGracia, {
          'salidaMonoMs': inicio - 1,
        }),
        'corriendo con salida': con(enCurso, {'salidaMonoMs': inicio + 1}),
        'corriendo con fin': con(enCurso, {'finMonoMs': inicio + 1}),
        'preparada con inicio': con(base, {'inicioMonoMs': inicio}),
        'monótono negativo': con(enCurso, {'inicioMonoMs': -5}),
      };
      rotos.forEach((nombre, json) {
        expect(SesionConcentracion.fromJson(json), isNull, reason: nombre);
      });
    });

    test('la versión del formato es la 1', () {
      expect(SesionConcentracion.versionFormato, 1);
      expect(enCurso.toJson()['version'], 1);
      final sinVersion = {...enCurso.toJson()}..remove('version');
      expect(SesionConcentracion.fromJson(sinVersion), isNull);
    });

    test('lo que no se entiende da null', () {
      expect(SesionConcentracion.fromJson({}), isNull);
      expect(
        SesionConcentracion.fromJson({...enCurso.toJson(), 'version': 99}),
        isNull,
      );
      expect(
        SesionConcentracion.fromJson({...enCurso.toJson(), 'estado': 'otro'}),
        isNull,
      );
      expect(
        SesionConcentracion.fromJson({
          ...enCurso.toJson(),
          'inicioMonoMs': null,
        }),
        isNull,
      );
    });
  });

  test('transcurrido no baja de cero ni pasa de la meta', () {
    final s = corriendo();
    expect(s.transcurrido(inicio + 30 * min), const Duration(minutes: 25));
    expect(s.transcurrido(inicio - 1), Duration.zero);
  });

  group('cronómetro', () {
    SesionConcentracion cronometro() => SesionConcentracion.prepararCronometro()
        .empezar(monoMs: inicio, ahoraUtc: inicioUtc);

    Map<String, Object?> ida(SesionConcentracion s) =>
        (jsonDecode(jsonEncode(s.toJson())) as Map).cast<String, Object?>();

    test('prepararCronometro: modo y tope', () {
      final s = SesionConcentracion.prepararCronometro();
      expect(s.estado, EstadoSesion.preparada);
      expect(s.modo, ModoSesion.cronometro);
      expect(s.duracionObjetivo, SesionConcentracion.topeCronometro);
      expect(SesionConcentracion.topeCronometro, const Duration(minutes: 120));
      expect(
        SesionConcentracion.preparar(
          duracionObjetivo: const Duration(minutes: 25),
        ).modo,
        ModoSesion.cuentaAtras,
      );
    });

    test('cuenta hacia arriba y empezar conserva el modo', () {
      final s = cronometro();
      expect(s.modo, ModoSesion.cronometro);
      expect(s.transcurrido(inicio + 7 * min), const Duration(minutes: 7));
      expect(s.restante(inicio + 7 * min), const Duration(minutes: 113));
    });

    test('terminar: por debajo del mínimo descarta, desde él cuenta', () {
      final corto = cronometro().terminar(inicio + 9 * min + 59 * seg);
      expect(corto.estado, EstadoSesion.descartada);
      expect(corto.minutos, 0);

      final justo = cronometro().terminar(inicio + 10 * min);
      expect(justo.estado, EstadoSesion.terminada);
      expect(justo.minutos, 10);

      final largo = cronometro().terminar(inicio + 47 * min + 30 * seg);
      expect(largo.estado, EstadoSesion.terminada);
      expect(largo.minutos, 47);
    });

    test('el tope la completa sola, también detectado tarde', () {
      final s = cronometro().actualizar(inicio + 120 * min);
      expect(s.estado, EstadoSesion.completada);
      expect(s.finMonoMs, inicio + 120 * min);
      expect(s.minutos, 120);

      final tarde = cronometro().actualizar(inicio + 200 * min);
      expect(tarde.estado, EstadoSesion.completada);
      expect(
        tarde.transcurrido(inicio + 200 * min),
        const Duration(minutes: 120),
      );
    });

    test('la gracia es la de siempre', () {
      final fuera = cronometro().salir(inicio + 30 * min);
      final a = fuera.volver(inicio + 30 * min + 10 * seg);
      expect(a.estado, EstadoSesion.corriendo);
      expect(a.modo, ModoSesion.cronometro);

      final tarde = fuera.actualizar(inicio + 30 * min + 10 * seg + 1);
      expect(tarde.estado, EstadoSesion.terminada);
      expect(tarde.acabadaAlSalir, isTrue);
      expect(tarde.minutos, 30);

      final corta = cronometro().salir(inicio + 9 * min);
      expect(corta.actualizar(inicio + 10 * min).estado, EstadoSesion.perdida);
    });

    test('no se alarga', () {
      expect(
        () => cronometro().alargar(
          const Duration(minutes: 5),
          maximo: const Duration(minutes: 240),
        ),
        throwsStateError,
      );
    });

    test('JSON: ida y vuelta conserva el modo', () {
      final casos = {
        'corriendo': cronometro(),
        'enGracia': cronometro().salir(inicio + 30 * min),
        'terminada': cronometro().terminar(inicio + 20 * min),
        'completada': cronometro().actualizar(inicio + 120 * min),
      };
      casos.forEach((nombre, s) {
        final vuelta = SesionConcentracion.fromJson(ida(s));
        expect(vuelta, s, reason: nombre);
        expect(vuelta!.modo, ModoSesion.cronometro, reason: nombre);
      });
    });

    test('JSON: el nombre del modo, el que falta y el que no se conoce', () {
      expect(cronometro().toJson()['modo'], 'cronometro');
      expect(corriendo().toJson()['modo'], 'cuentaAtras');

      final sinModo = {...corriendo().toJson()}..remove('modo');
      expect(
        SesionConcentracion.fromJson(sinModo)!.modo,
        ModoSesion.cuentaAtras,
      );

      expect(
        SesionConcentracion.fromJson({
          ...cronometro().toJson(),
          'modo': 'otro',
        }),
        isNull,
      );
    });

    test('recomponer sigue corriendo en cronómetro', () {
      final s = cronometro().recomponer(
        monoMs: inicio + 40 * min,
        ahoraUtc: inicioUtc.add(const Duration(minutes: 40)),
      );
      expect(s.estado, EstadoSesion.corriendo);
      expect(s.modo, ModoSesion.cronometro);
      expect(s.transcurrido(inicio + 40 * min), const Duration(minutes: 40));
    });
  });

  // «Mi música» de Norday Focus (D-163): salir con permiso.
  group('el margen para salir', () {
    const seg = 1000;
    SesionConcentracion conMargen() =>
        corriendo().darMargen(inicio + 5 * min, const Duration(minutes: 2));

    test('fuera, la gracia dura hasta el final del margen', () {
      final fuera = conMargen().salir(inicio + 5 * min + 3 * seg);
      expect(fuera.estado, EstadoSesion.enGracia);
      expect(fuera.finGraciaMonoMs, inicio + 7 * min);
      expect(fuera.actualizar(inicio + 7 * min).estado, EstadoSesion.enGracia);
      final tarde = fuera.actualizar(inicio + 7 * min + 1);
      expect(tarde.estado, EstadoSesion.perdida);
      expect(tarde.motivoPerdida, MotivoPerdida.salida);
    });

    test('saliendo al final del margen quedan los 10 segundos de siempre', () {
      final fuera = conMargen().salir(inicio + 7 * min - 1 * seg);
      expect(fuera.finGraciaMonoMs, inicio + 7 * min + 9 * seg);
    });

    test('volver lo gasta: la siguiente salida es la de siempre', () {
      final vuelta = conMargen()
          .salir(inicio + 5 * min + 3 * seg)
          .volver(inicio + 5 * min + 40 * seg);
      expect(vuelta.estado, EstadoSesion.corriendo);
      expect(vuelta.margenHastaMonoMs, isNull);
      final otra = vuelta.salir(inicio + 5 * min + 50 * seg);
      expect(otra.finGraciaMonoMs, inicio + 6 * min);
    });

    test('bloquear el móvil fuera, con margen, no la para: sigue contando', () {
      final fuera = conMargen().salir(inicio + 5 * min + 3 * seg);
      final bloqueada = fuera.bloquearFuera(inicio + 6 * min);
      expect(bloqueada.estado, EstadoSesion.corriendo);
      // Lo que quede de margen sigue valiendo si desbloquea enseguida.
      expect(bloqueada.margenHastaMonoMs, inicio + 7 * min);
      // Y si nos enteramos tarde, porque el móvil dormía, también.
      expect(
        fuera.bloquearFuera(inicio + 20 * min).estado,
        EstadoSesion.corriendo,
      );
      expect(
        fuera.bloquearFuera(inicio + 26 * min).estado,
        EstadoSesion.completada,
      );
    });

    test('sin margen, bloquear fuera no cambia nada', () {
      final fuera = corriendo().salir(inicio + 5 * min);
      expect(fuera.bloquearFuera(inicio + 5 * min + 2 * seg), same(fuera));
    });

    test('solo corriendo, y va y vuelve del JSON; sin él, como siempre', () {
      final acabada = corriendo().terminar(inicio + 12 * min);
      expect(
        acabada.darMargen(inicio + 13 * min, const Duration(minutes: 2)),
        same(acabada),
      );
      final fuera = conMargen().salir(inicio + 5 * min + 3 * seg);
      final vuelta = SesionConcentracion.fromJson(
        (jsonDecode(jsonEncode(fuera.toJson())) as Map).cast<String, Object?>(),
      );
      expect(vuelta, fuera);
      expect(vuelta!.finGraciaMonoMs, inicio + 7 * min);
      expect(corriendo().toJson().containsKey('margenHastaMonoMs'), isFalse);
    });

    test('alargar lo conserva', () {
      final s = conMargen().alargar(
        const Duration(minutes: 5),
        maximo: const Duration(minutes: 120),
      );
      expect(s.margenHastaMonoMs, inicio + 7 * min);
    });
  });
}
