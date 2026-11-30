import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:norday_flutter_core/theme/comidas.dart';

/// T-079a: las seis comidas de Nori y su icono.
void main() {
  particulasTest();
  test('son seis, en el orden de la hoja', () {
    expect(codigosComida, [
      'COMIDA_BASICA',
      'COMIDA_AGUA_FRESCA',
      'COMIDA_CHOCOLATE',
      'COMIDA_TURRON',
      'COMIDA_AGUA_GAS',
      'COMIDA_MIEL',
    ]);
  });

  test('esComida: las seis; un consumible COMIDA_ nuevo; no un escudo ni un '
      'código sin forma', () {
    for (final c in codigosComida) {
      expect(
        esComida({'codigo': c, 'categoria': 'Consumible'}),
        isTrue,
        reason: c,
      );
    }
    expect(
      esComida({'codigo': 'COMIDA_NUEVA', 'categoria': 'Consumible'}),
      isTrue,
    );
    expect(
      esComida({'codigo': 'ESCUDO_RACHA', 'categoria': 'Protección'}),
      isFalse,
    );
    expect(esComida({'codigo': 'COMIDA_X', 'categoria': 'Fondo'}), isFalse);
    expect(esComida({'categoria': 'Consumible'}), isFalse);
  });

  test('iconoComida: uno distinto por comida, y la manzana para lo que no se '
      'conoce', () {
    expect(iconoComida('COMIDA_BASICA'), LucideIcons.cherry);
    expect(iconoComida('COMIDA_AGUA_FRESCA'), LucideIcons.droplet);
    expect(iconoComida('COMIDA_CHOCOLATE'), LucideIcons.coffee);
    expect(iconoComida('COMIDA_TURRON'), LucideIcons.candy);
    expect(iconoComida('COMIDA_AGUA_GAS'), LucideIcons.glassWater);
    expect(iconoComida('COMIDA_MIEL'), LucideIcons.flower);
    expect(iconoComida('COMIDA_NUEVA'), LucideIcons.apple);
    final iconos = {for (final c in codigosComida) iconoComida(c)};
    expect(iconos, hasLength(6));
  });
}

/// T-079b: la partícula de cada comida, según el código de la respuesta.
void particulasTest() {
  test('particulaDe: una por comida; una desconocida y null, ninguna', () {
    expect(particulaDe('COMIDA_AGUA_FRESCA'), ParticulaComida.gotas);
    expect(particulaDe('COMIDA_BASICA'), ParticulaComida.semillas);
    expect(particulaDe('COMIDA_CHOCOLATE'), ParticulaComida.vapor);
    expect(particulaDe('COMIDA_TURRON'), ParticulaComida.migas);
    expect(particulaDe('COMIDA_AGUA_GAS'), ParticulaComida.burbujas);
    expect(particulaDe('COMIDA_MIEL'), ParticulaComida.corazones);
    expect(particulaDe('COMIDA_NUEVA'), isNull);
    expect(particulaDe(null), isNull);
  });
}
