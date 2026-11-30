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
