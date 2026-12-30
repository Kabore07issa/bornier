import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../modeles/element_catalogue.dart';
import 'catalogue_service.dart';
import 'stockage.dart';

enum EtatCatalogue { vide, chargement, aJour, horsLigne, erreur }

/// Le catalogue en mémoire, son cache et les favoris.
class Catalogue extends ChangeNotifier {
  final Stockage _stockage;
  final http.Client _client;

  List<ElementCatalogue> _elements = [];
  Set<String> _favoris = {};
  EtatCatalogue _etat = EtatCatalogue.vide;
  DateTime? _derniereMiseAJour;
  String? _erreur;

  Catalogue(this._stockage, {http.Client? client})
    : _client = client ?? http.Client() {
    _lireCache();
  }

  List<ElementCatalogue> get elements => List.unmodifiable(_elements);
  EtatCatalogue get etat => _etat;
  DateTime? get derniereMiseAJour => _derniereMiseAJour;

  /// Message à afficher quand [etat] vaut [EtatCatalogue.erreur].
  String? get erreur => _erreur;

  bool estFavori(String id) => _favoris.contains(id);

  void _lireCache() {
    _favoris = _stockage.lireFavoris();
    _derniereMiseAJour = _stockage.lireDateCatalogue();
    final json = _stockage.lireCatalogue();
    try {
      _elements = json == null ? [] : lireElements(json);
    } on ErreurCatalogue {
      _elements = [];
    }
    _etat = _elements.isEmpty ? EtatCatalogue.vide : EtatCatalogue.horsLigne;
  }

  /// Relit le téléphone, après un effacement des données.
  void recharger() {
    _lireCache();
    notifyListeners();
  }

  /// Télécharge le catalogue. En cas d'échec, le cache reste intact et les
  /// éléments déjà connus restent affichés.
  Future<void> actualiser(String url) async {
    if (_etat == EtatCatalogue.chargement) return;
    _etat = EtatCatalogue.chargement;
    notifyListeners();
    try {
      final json = await telechargerCatalogue(url, _client);
      _elements = lireElements(json);
      final maintenant = DateTime.now();
      await _stockage.enregistrerCatalogue(json, maintenant);
      _derniereMiseAJour = maintenant;
      _erreur = null;
      _etat = EtatCatalogue.aJour;
    } on ErreurCatalogue catch (e) {
      _erreur = e.message;
      _etat = EtatCatalogue.erreur;
    }
    notifyListeners();
  }

  Future<void> basculerFavori(String id) {
    if (!_favoris.remove(id)) _favoris.add(id);
    notifyListeners();
    return _stockage.enregistrerFavoris(_favoris);
  }

  /// Éléments regroupés par catégorie, dans l'ordre de [categories].
  /// Une catégorie sans résultat n'apparaît pas.
  Map<String, List<ElementCatalogue>> parCategorie({
    String mot = '',
    bool favorisSeulement = false,
  }) {
    final retenus = _elements.where(
      (e) => e.contient(mot) && (!favorisSeulement || estFavori(e.id)),
    );
    return {
      for (final categorie in categories.keys)
        if (retenus.any((e) => e.categorie == categorie))
          categorie: [
            for (final e in retenus)
              if (e.categorie == categorie) e,
          ],
    };
  }
}
