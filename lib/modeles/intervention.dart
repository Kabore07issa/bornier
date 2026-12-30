const String domaineElectronique = 'Électronique';
const String domaineReseaux = 'Réseaux';
const String domaineTelecoms = 'Télécoms';
const List<String> domaines = [
  domaineElectronique,
  domaineReseaux,
  domaineTelecoms,
];

const List<String> typesIntervention = [
  'Installation',
  'Maintenance',
  'Dépannage',
  'Mesure',
];

const String statutTerminee = 'Terminée';
const List<String> statuts = ['Planifiée', 'En cours', statutTerminee];

/// Une ligne du carnet d'interventions.
class Intervention {
  final String id;
  final DateTime date;
  final String site, domaine, type, description, statut;
  final int dureeMinutes;
  final List<String> materiel;
  final String? calculLie;

  Intervention({
    required this.id,
    required this.date,
    required this.site,
    required this.domaine,
    required this.type,
    required this.description,
    required this.statut,
    required this.dureeMinutes,
    this.materiel = const [],
    this.calculLie,
  });

  Map<String, dynamic> versJson() => {
    'id': id,
    'date': date.toIso8601String(),
    'site': site,
    'domaine': domaine,
    'type': type,
    'description': description,
    'statut': statut,
    'dureeMinutes': dureeMinutes,
    'materiel': materiel,
    'calculLie': calculLie,
  };

  factory Intervention.depuisJson(Map<String, dynamic> j) => Intervention(
    id: j['id'],
    date: DateTime.parse(j['date']),
    site: j['site'],
    domaine: j['domaine'],
    type: j['type'],
    description: j['description'],
    statut: j['statut'],
    dureeMinutes: j['dureeMinutes'],
    materiel: List<String>.from(j['materiel'] ?? []),
    calculLie: j['calculLie'],
  );

  /// Vrai si [mot] apparaît dans un des textes de l'intervention.
  bool contient(String mot) {
    final textes = [site, type, description, calculLie ?? '', ...materiel];
    return textes.join(' ').toLowerCase().contains(mot.trim().toLowerCase());
  }
}
