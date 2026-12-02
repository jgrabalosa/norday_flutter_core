import 'norday_core_localizations.dart';

/// La frase con la que Nori reacciona a cada comida (T-079b), o `null` si esa
/// comida no tiene frase. Son provisionales: hasta los textos de marketing.
String? fraseDeComida(NordayCoreLocalizations l, String? codigo) =>
    switch (codigo) {
      'COMIDA_AGUA_FRESCA' => l.fraseComidaAguaFresca,
      'COMIDA_BASICA' => l.fraseComidaBasica,
      'COMIDA_CHOCOLATE' => l.fraseComidaChocolate,
      'COMIDA_TURRON' => l.fraseComidaTurron,
      'COMIDA_AGUA_GAS' => l.fraseComidaAguaGas,
      'COMIDA_MIEL' => l.fraseComidaMiel,
      _ => null,
    };

/// La frase de recuerdo con la que Nori apunta una comida en su recetario
/// (T-108b), o `null` si no se conoce. No es la frase de reacción. Provisionales.
String? recuerdoDeComida(NordayCoreLocalizations l, String? codigo) =>
    switch (codigo) {
      'COMIDA_AGUA_FRESCA' => l.recuerdoComidaAguaFresca,
      'COMIDA_BASICA' => l.recuerdoComidaBasica,
      'COMIDA_CHOCOLATE' => l.recuerdoComidaChocolate,
      'COMIDA_TURRON' => l.recuerdoComidaTurron,
      'COMIDA_AGUA_GAS' => l.recuerdoComidaAguaGas,
      'COMIDA_MIEL' => l.recuerdoComidaMiel,
      _ => null,
    };
