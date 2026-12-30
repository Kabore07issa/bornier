/// Catégories du fichier JSON et titre affiché pour chacune.
const Map<String, String> categories = {
  'composant': 'Composants',
  'reseau': 'Réseau',
  'telecom': 'Télécom',
};

/// Un équipement ou un composant du catalogue.
class ElementCatalogue {
  final String id, nom, categorie, description;
  final Map<String, String> caracteristiques;
  final int? prixIndicatifFcfa;

  /// Adresse de la photo, pour les relevés de terrain.
  final String? photo;

  ElementCatalogue({
    required this.id,
    required this.nom,
    required this.categorie,
    required this.description,
    this.caracteristiques = const {},
    this.prixIndicatifFcfa,
    this.photo,
  });

  /// Lève [FormatException] si un champ obligatoire manque ou si la catégorie
  /// n'est pas autorisée.
  factory ElementCatalogue.depuisJson(Map<String, dynamic> j) {
    if (j
        case {
          'id': final String id,
          'nom': final String nom,
          'categorie': final String categorie,
        }
        when categories.containsKey(categorie)) {
      final details = j['caracteristiques'] as Map<String, dynamic>? ?? {};
      return ElementCatalogue(
        id: id,
        nom: nom,
        categorie: categorie,
        description: j['description'] as String? ?? '',
        caracteristiques: details.map((cle, v) => MapEntry(cle, '$v')),
        prixIndicatifFcfa: (j['prix_indicatif_fcfa'] as num?)?.round(),
        photo: j['photo'] as String?,
      );
    }
    throw FormatException('Élément de catalogue incomplet : $j');
  }

  /// Vrai si [mot] apparaît dans le nom, la description ou une caractéristique.
  bool contient(String mot) {
    final textes = [nom, description, ...caracteristiques.values];
    return textes.join(' ').toLowerCase().contains(mot.trim().toLowerCase());
  }
}
