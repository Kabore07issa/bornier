import 'package:flutter/foundation.dart';

import '../modeles/intervention.dart';
import 'stockage.dart';

/// Le carnet d'interventions. Chaque changement est enregistré sur le
/// téléphone, puis signalé aux écrans par [notifyListeners].
class Carnet extends ChangeNotifier {
  final Stockage _stockage;
  List<Intervention> _interventions;

  Carnet(this._stockage) : _interventions = _trier(_stockage.lireCarnet());

  /// De la plus récente à la plus ancienne.
  List<Intervention> get interventions => List.unmodifiable(_interventions);

  static String nouvelIdentifiant() {
    return DateTime.now().microsecondsSinceEpoch.toString();
  }

  /// Le jour d'abord, puis l'identifiant : deux interventions du même jour
  /// restent dans l'ordre où elles ont été créées.
  static List<Intervention> _trier(Iterable<Intervention> liste) {
    return liste.toList()..sort((a, b) {
      final parDate = b.date.compareTo(a.date);
      return parDate != 0 ? parDate : b.id.compareTo(a.id);
    });
  }

  Intervention? trouver(String id) {
    return _interventions.where((i) => i.id == id).firstOrNull;
  }

  /// Ajoute l'intervention, ou remplace celle qui porte le même identifiant.
  Future<void> enregistrer(Intervention intervention) {
    return enregistrerPlusieurs([intervention]);
  }

  Future<void> enregistrerPlusieurs(List<Intervention> nouvelles) {
    final ids = {for (final i in nouvelles) i.id};
    final autres = _interventions.where((i) => !ids.contains(i.id));
    return _remplacer([...autres, ...nouvelles]);
  }

  Future<void> supprimer(String id) {
    return _remplacer(_interventions.where((i) => i.id != id));
  }

  /// Relit le téléphone, après un effacement des données.
  void recharger() {
    _interventions = _trier(_stockage.lireCarnet());
    notifyListeners();
  }

  Future<void> _remplacer(Iterable<Intervention> liste) {
    _interventions = _trier(liste);
    notifyListeners();
    return _stockage.enregistrerCarnet(_interventions);
  }

  List<Intervention> filtrer({
    String? domaine,
    String? statut,
    String mot = '',
  }) {
    return [
      for (final i in _interventions)
        if ((domaine == null || i.domaine == domaine) &&
            (statut == null || i.statut == statut) &&
            i.contient(mot))
          i,
    ];
  }
}
