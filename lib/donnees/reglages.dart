import 'package:flutter/foundation.dart';

import 'configuration.dart';
import 'stockage.dart';

enum ChoixTheme {
  automatique('Automatique'),
  clair('Clair'),
  sombre('Sombre');

  final String libelle;
  const ChoixTheme(this.libelle);
}

/// Préférences de l'utilisateur, enregistrées à chaque changement.
class Reglages extends ChangeNotifier {
  final Stockage _stockage;
  ChoixTheme _theme;
  int _decimales;
  String _technicien;
  String _urlCatalogue;

  static const maxDecimales = 4;

  Reglages(Stockage stockage) : this._(stockage, stockage.lireReglages());

  Reglages._(this._stockage, Map<String, dynamic> j)
    : _theme =
          ChoixTheme.values.asNameMap()[j['theme']] ?? ChoixTheme.automatique,
      _decimales = j['decimales'] ?? 2,
      _technicien = j['technicien'] ?? '',
      _urlCatalogue = j['urlCatalogue'] ?? urlCatalogueParDefaut;

  ChoixTheme get theme => _theme;
  set theme(ChoixTheme valeur) => _modifier(() => _theme = valeur);

  /// Nombre de décimales affichées dans les résultats, de 0 à 4.
  int get decimales => _decimales;
  set decimales(int valeur) => _modifier(() => _decimales = valeur);

  String get technicien => _technicien;
  set technicien(String valeur) => _modifier(() => _technicien = valeur.trim());

  String get urlCatalogue => _urlCatalogue;
  set urlCatalogue(String valeur) {
    _modifier(() => _urlCatalogue = valeur.trim());
  }

  void _modifier(VoidCallback changement) {
    changement();
    notifyListeners();
    _stockage.enregistrerReglages({
      'theme': _theme.name,
      'decimales': _decimales,
      'technicien': _technicien,
      'urlCatalogue': _urlCatalogue,
    });
  }
}
