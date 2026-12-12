import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:norday_flutter_core/l10n/norday_core_localizations.dart';
import 'package:norday_flutter_core/l10n/norday_core_localizations_es.dart';
import 'package:norday_flutter_core/models/estado_objeto.dart';
import 'package:norday_flutter_core/theme/app_theme.dart';
import 'package:norday_flutter_core/theme/identidades_paleta.dart';

void main() {
  final NordayCoreLocalizations l = NordayCoreLocalizationsEs();

  setUpAll(() => initializeDateFormatting('es'));

  const t = TokensContextuales(
    primary: Color(0xFF111111),
    success: Color(0xFF222222),
    streak: Color(0xFF333333),
    points: Color(0xFF444444),
    bg: Color(0xFF555555),
    surface: Color(0xFF666666),
    surface2: Color(0xFF777777),
    text: Color(0xFF888888),
    textMuted: Color(0xFF999999),
    successText: Color(0xFFAAAAAA),
    pointsText: Color(0xFFBBBBBB),
  );

  String texto(EstadoObjeto e) => e.texto(l, 'es');

  group('EstadoObjeto.de', () {
    test('probando gana a equipado y a tuyo', () {
      final e = EstadoObjeto.de(
        precio: 10,
        saldo: 0,
        tuyo: true,
        equipado: true,
        probando: true,
      );
      expect(e.tipo, TipoEstadoObjeto.probando);
    });

    test('equipado gana a tuyo', () {
      final e = EstadoObjeto.de(
        precio: 10,
        saldo: 0,
        tuyo: true,
        equipado: true,
      );
      expect(e.tipo, TipoEstadoObjeto.equipado);
    });

    test('tuyo gana a la venta, con su cantidad', () {
      final e = EstadoObjeto.de(
        precio: 10,
        saldo: 100,
        tuyo: true,
        cantidad: 3,
      );
      expect(e.tipo, TipoEstadoObjeto.tuyo);
      expect(e.cantidad, 3);
    });

    test('precio 350 con saldo 100: te faltan 250', () {
      final e = EstadoObjeto.de(precio: 350, saldo: 100);
      expect(e.tipo, TipoEstadoObjeto.teFaltan);
      expect(e.faltan, 250);
    });

    test('precio 350 con saldo 400: a la venta', () {
      final e = EstadoObjeto.de(precio: 350, saldo: 400);
      expect(e.tipo, TipoEstadoObjeto.aLaVenta);
      expect(e.precio, 350);
    });

    test('precio 0: gratis aunque el saldo sea 0', () {
      final e = EstadoObjeto.de(precio: 0, saldo: 0);
      expect(e.tipo, TipoEstadoObjeto.aLaVenta);
      expect(texto(e), l.objetoGratis);
    });
  });

  group('textos', () {
    test('cada estado, de NordayCoreLocalizations', () {
      expect(texto(const EstadoObjeto(TipoEstadoObjeto.nada)), l.objetoNada);
      expect(
        texto(const EstadoObjeto(TipoEstadoObjeto.equipado)),
        l.objetoEquipado,
      );
      expect(
        texto(const EstadoObjeto(TipoEstadoObjeto.probando)),
        l.objetoProbando,
      );
      expect(texto(const EstadoObjeto(TipoEstadoObjeto.tuyo)), l.objetoTuyo);
      expect(
        texto(const EstadoObjeto(TipoEstadoObjeto.tuyo, cantidad: 3)),
        l.objetoPor(3),
      );
      expect(
        texto(const EstadoObjeto(TipoEstadoObjeto.aLaVenta, precio: 350)),
        l.objetoPrecio(350),
      );
      expect(
        texto(const EstadoObjeto(TipoEstadoObjeto.aLaVenta, precio: 1)),
        l.objetoPrecio(1),
      );
      expect(
        texto(const EstadoObjeto(TipoEstadoObjeto.teFaltan, faltan: 1)),
        l.objetoTeFaltan(1),
      );
    });

    test('las palabras de Quim, en es', () {
      expect(l.objetoEquipado, 'Equipado');
      expect(l.objetoTuyo, 'Tuyo');
      expect(l.objetoProbando, 'Probando');
      expect(
        texto(const EstadoObjeto(TipoEstadoObjeto.tuyo, cantidad: 3)),
        '×3',
      );
      expect(
        texto(const EstadoObjeto(TipoEstadoObjeto.tuyo, cantidad: 1)),
        '×1',
      );
      expect(texto(const EstadoObjeto(TipoEstadoObjeto.tuyo)), 'Tuyo');
      expect(
        const EstadoObjeto(
          TipoEstadoObjeto.tuyo,
          cantidad: 3,
        ).textoLector(l, 'es'),
        'Tienes 3',
      );
      expect(
        const EstadoObjeto(TipoEstadoObjeto.tuyo).textoLector(l, 'es'),
        'Tuyo',
      );
      for (final c in ['es', 'en', 'pt']) {
        expect(lookupNordayCoreLocalizations(Locale(c)).objetoPor(2), '×2');
      }
      expect(
        texto(const EstadoObjeto(TipoEstadoObjeto.aLaVenta, precio: 1)),
        '1 moneda',
      );
      expect(
        texto(const EstadoObjeto(TipoEstadoObjeto.teFaltan, faltan: 1)),
        'Te falta 1 moneda',
      );
    });

    test('con hasta: «Gratis · hasta el 7 ene»', () {
      final e = EstadoObjeto(
        TipoEstadoObjeto.aLaVenta,
        hasta: DateTime(2027, 1, 7),
      );
      expect(texto(e), 'Gratis · hasta el 7 ene');
      expect(texto(e), l.objetoConFecha(l.objetoGratis, '7 ene'));
    });

    test('textoCorto no lleva la fecha; texto sí', () {
      final e = EstadoObjeto(
        TipoEstadoObjeto.teFaltan,
        precio: 400,
        faltan: 160,
        hasta: DateTime(2026, 12, 30),
      );
      expect(e.textoCorto(l, 'es'), isNot(contains('hasta el')));
      expect(e.textoCorto(l, 'es'), l.objetoTeFaltan(160));
      expect(e.texto(l, 'es'), contains('hasta el'));
      expect(e.textoLector(l, 'es'), contains('hasta el'));
    });

    test('hasta no cuenta fuera de aLaVenta y teFaltan', () {
      final e = EstadoObjeto(
        TipoEstadoObjeto.equipado,
        hasta: DateTime(2027, 1, 7),
      );
      expect(texto(e), l.objetoEquipado);
    });
  });

  group('colores', () {
    test('equipado y probando, successText', () {
      expect(
        const EstadoObjeto(TipoEstadoObjeto.equipado).color(t),
        t.successText,
      );
      expect(
        const EstadoObjeto(TipoEstadoObjeto.probando).color(t),
        t.successText,
      );
    });

    test('equipado y probando llegan a 4,5:1 en las tres identidades', () {
      double contraste(Color a, Color b) {
        final la = a.computeLuminance();
        final lb = b.computeLuminance();
        final claro = la > lb ? la : lb;
        final oscuro = la > lb ? lb : la;
        return (claro + 0.05) / (oscuro + 0.05);
      }

      for (final identidad in catalogoIdentidades.values) {
        final tk = identidad.tokens;
        for (final tipo in [
          TipoEstadoObjeto.equipado,
          TipoEstadoObjeto.probando,
        ]) {
          final c = EstadoObjeto(tipo).color(tk);
          expect(c, tk.successText, reason: '${identidad.codigo} $tipo');
          for (final fondo in [tk.surface, tk.bg, tk.surface2]) {
            expect(
              contraste(c, fondo),
              greaterThanOrEqualTo(4.5),
              reason: '${identidad.codigo} $tipo',
            );
          }
        }
      }
    });

    test('a la venta, pointsText; gratis, successText', () {
      expect(
        const EstadoObjeto(TipoEstadoObjeto.aLaVenta, precio: 5).color(t),
        t.pointsText,
      );
      expect(
        const EstadoObjeto(TipoEstadoObjeto.aLaVenta).color(t),
        t.successText,
      );
    });

    test('tuyo, teFaltan y nada, textMuted', () {
      for (final tipo in [
        TipoEstadoObjeto.tuyo,
        TipoEstadoObjeto.teFaltan,
        TipoEstadoObjeto.nada,
      ]) {
        expect(EstadoObjeto(tipo).color(t), t.textMuted);
      }
    });
  });

  group('marcas', () {
    test('destacado y filoDiscontinuo', () {
      for (final tipo in TipoEstadoObjeto.values) {
        final e = EstadoObjeto(tipo);
        expect(
          e.destacado,
          tipo == TipoEstadoObjeto.equipado ||
              tipo == TipoEstadoObjeto.probando,
        );
        expect(e.filoDiscontinuo, tipo == TipoEstadoObjeto.probando);
      }
    });

    test('conMoneda', () {
      expect(
        const EstadoObjeto(TipoEstadoObjeto.aLaVenta, precio: 5).conMoneda,
        isTrue,
      );
      expect(const EstadoObjeto(TipoEstadoObjeto.aLaVenta).conMoneda, isFalse);
      expect(
        const EstadoObjeto(TipoEstadoObjeto.teFaltan, faltan: 2).conMoneda,
        isTrue,
      );
      expect(const EstadoObjeto(TipoEstadoObjeto.tuyo).conMoneda, isFalse);
      expect(const EstadoObjeto(TipoEstadoObjeto.equipado).conMoneda, isFalse);
    });
  });
}
