/// Module libre : section d'un câble d'alimentation selon la chute de tension.
library;

/// Résistivités en Ω·mm²/m, majorées pour un câble chaud en service.
const Map<String, double> resistivites = {'Cuivre': 0.0225, 'Aluminium': 0.036};

/// Sections normalisées du commerce, en mm².
const List<double> sectionsNormalisees = [
  0.5,
  0.75,
  1,
  1.5,
  2.5,
  4,
  6,
  10,
  16,
  25,
  35,
  50,
  70,
  95,
  120,
];

class ChoixCable {
  final double sectionCalculee, sectionNormalisee;
  final double chuteVolts, chutePourcent;
  ChoixCable(
    this.sectionCalculee,
    this.sectionNormalisee,
    this.chuteVolts,
    this.chutePourcent,
  );
}

/// Chute de tension en volts sur une ligne à deux conducteurs.
/// ΔU = 2 x rho x L x I / S : le courant parcourt l'aller et le retour.
double chuteTension({
  required double courantA,
  required double longueurM,
  required double sectionMm2,
  required double resistivite,
}) {
  if (sectionMm2 <= 0) {
    throw ArgumentError('La section doit être supérieure à 0 mm².');
  }
  return 2 * resistivite * longueurM * courantA / sectionMm2;
}

/// Plus petite section normalisée qui respecte la chute de tension admise.
/// Lève [ArgumentError] si une entrée est invalide ou si aucune section du
/// tableau ne convient.
ChoixCable choisirSection({
  required double courantA,
  required double longueurM,
  required double tensionV,
  required double chuteMaxPourcent,
  required String materiau,
}) {
  final resistivite = resistivites[materiau];
  if (resistivite == null) {
    throw ArgumentError('Matériau inconnu : $materiau.');
  }
  if (courantA <= 0 || longueurM <= 0 || tensionV <= 0) {
    throw ArgumentError(
      'Le courant, la longueur et la tension doivent être supérieurs à 0.',
    );
  }
  if (chuteMaxPourcent <= 0 || chuteMaxPourcent >= 100) {
    throw ArgumentError('La chute admise doit être entre 0 et 100 %.');
  }
  final chuteMaxVolts = tensionV * chuteMaxPourcent / 100;
  final calculee = 2 * resistivite * longueurM * courantA / chuteMaxVolts;
  final normalisee = _sectionSuperieure(calculee);
  final chute = chuteTension(
    courantA: courantA,
    longueurM: longueurM,
    sectionMm2: normalisee,
    resistivite: resistivite,
  );
  return ChoixCable(calculee, normalisee, chute, chute / tensionV * 100);
}

/// La petite tolérance évite qu'un 10,000000000000002 dû aux arrondis du calcul
/// fasse passer inutilement à la section suivante.
double _sectionSuperieure(double calculee) {
  for (final section in sectionsNormalisees) {
    if (section >= calculee - 1e-9) return section;
  }
  throw ArgumentError(
    'Il faudrait plus de ${sectionsNormalisees.last.toStringAsFixed(0)} mm² : '
    'raccourcissez la ligne ou augmentez la tension.',
  );
}
