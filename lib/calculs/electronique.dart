import 'dart:math';

/// Valeur lue sur une résistance.
class Resistance {
  final double ohms;
  final double tolerance;
  Resistance(this.ohms, this.tolerance);
}

/// Le rang dans la liste donne à la fois le chiffre (0 à 9) et la puissance
/// de 10 du multiplicateur.
const List<String> couleursChiffres = [
  'noir',
  'marron',
  'rouge',
  'orange',
  'jaune',
  'vert',
  'bleu',
  'violet',
  'gris',
  'blanc',
];

const List<String> couleursMultiplicateurs = [
  ...couleursChiffres,
  'or',
  'argent',
];

const Map<String, double> tolerances = {
  'marron': 1,
  'rouge': 2,
  'vert': 0.5,
  'bleu': 0.25,
  'violet': 0.1,
  'gris': 0.05,
  'or': 5,
  'argent': 10,
};

/// 4 bandes : [chiffre1, chiffre2, multiplicateur, tolerance]
/// 5 bandes : [chiffre1, chiffre2, chiffre3, multiplicateur, tolerance]
/// Lève [ArgumentError] si le nombre de bandes ou une couleur est invalide.
Resistance decoderResistance(List<String> bandes) {
  if (bandes.length != 4 && bandes.length != 5) {
    throw ArgumentError('Une résistance a 4 ou 5 bandes.');
  }
  final nombreChiffres = bandes.length - 2;
  var valeur = 0;
  for (final couleur in bandes.take(nombreChiffres)) {
    valeur = valeur * 10 + _chiffre(couleur);
  }
  final ohms = _appliquerMultiplicateur(valeur, bandes[nombreChiffres]);
  final tolerance = tolerances[bandes.last];
  if (tolerance == null) {
    throw ArgumentError('« ${bandes.last} » n\'indique pas une tolérance.');
  }
  return Resistance(ohms, tolerance);
}

int _chiffre(String couleur) {
  final rang = couleursChiffres.indexOf(couleur);
  if (rang == -1) {
    throw ArgumentError('« $couleur » n\'indique pas un chiffre.');
  }
  return rang;
}

/// On divise pour l'or et l'argent : 56 / 10 donne 5.6, alors que 56 * 0.1
/// donne 5.6000000000000005.
double _appliquerMultiplicateur(int valeur, String couleur) {
  if (couleur == 'or') return valeur / 10;
  if (couleur == 'argent') return valeur / 100;
  final rang = couleursChiffres.indexOf(couleur);
  if (rang == -1) {
    throw ArgumentError('« $couleur » n\'indique pas un multiplicateur.');
  }
  return valeur * pow(10, rang).toDouble();
}

/// Exemples : 4700 -> "4.7 kΩ", 22000 -> "22 kΩ", 56 -> "56 Ω".
String formaterOhms(double ohms) {
  if (ohms >= 1e6) return '${_sansZerosInutiles(ohms / 1e6)} MΩ';
  if (ohms >= 1e3) return '${_sansZerosInutiles(ohms / 1e3)} kΩ';
  return '${_sansZerosInutiles(ohms)} Ω';
}

String _sansZerosInutiles(double valeur) {
  return valeur.toStringAsFixed(3).replaceFirst(RegExp(r'\.?0+$'), '');
}

/// U = R x I
double tension(double r, double i) => r * i;

/// I = U / R
double courant(double u, double r) {
  if (r == 0) throw ArgumentError('La résistance ne peut pas être nulle.');
  return u / r;
}

/// R = U / I
double resistance(double u, double i) {
  if (i == 0) throw ArgumentError('Le courant ne peut pas être nul.');
  return u / i;
}

/// P = U x I
double puissance(double u, double i) => u * i;

/// Vs = Ve x R2 / (R1 + R2)
double diviseurTension(double ve, double r1, double r2) {
  if (r1 + r2 == 0) {
    throw ArgumentError('R1 et R2 ne peuvent pas être nulles toutes les deux.');
  }
  return ve * r2 / (r1 + r2);
}

/// R = (Vcc - Vf) / I, en ohms, avec I donné en mA.
double resistanceLed(double vcc, double vf, double iMa) {
  if (iMa <= 0) {
    throw ArgumentError('Le courant de la LED doit être supérieur à 0 mA.');
  }
  if (vcc <= vf) {
    throw ArgumentError(
      'La tension d\'alimentation doit dépasser la tension directe de la LED.',
    );
  }
  return (vcc - vf) / (iMa / 1000);
}

/// Puissance dissipée par la résistance série d'une LED, en watts.
double puissanceResistanceLed(double vcc, double vf, double iMa) {
  return puissance(vcc - vf, iMa / 1000);
}

/// tau = R x C, en secondes.
double constanteTempsRC(double r, double c) {
  _verifierComposantsRC(r, c);
  return r * c;
}

/// fc = 1 / (2 pi R C), en hertz.
double frequenceCoupureRC(double r, double c) {
  _verifierComposantsRC(r, c);
  return 1 / (2 * pi * r * c);
}

void _verifierComposantsRC(double r, double c) {
  if (r <= 0 || c <= 0) {
    throw ArgumentError('R et C doivent être supérieurs à 0.');
  }
}
