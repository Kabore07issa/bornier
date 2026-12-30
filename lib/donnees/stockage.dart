import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../modeles/intervention.dart';

/// Seul endroit de l'application qui lit et écrit sur le téléphone.
class Stockage {
  final SharedPreferences _prefs;
  Stockage(this._prefs);

  static const _cleCarnet = 'carnet';
  static const _cleCarnetIllisible = 'carnet_illisible';
  static const _cleReglages = 'reglages';
  static const _cleFavoris = 'favoris';
  static const _cleCatalogue = 'catalogue';
  static const _cleDateCatalogue = 'catalogue_date';

  static Future<Stockage> ouvrir() async {
    return Stockage(await SharedPreferences.getInstance());
  }

  /// Un carnet abîmé ne doit pas empêcher l'application de démarrer : le texte
  /// d'origine est mis de côté et le carnet repart vide.
  List<Intervention> lireCarnet() {
    final texte = _prefs.getString(_cleCarnet);
    if (texte == null) return [];
    try {
      final liste = jsonDecode(texte) as List;
      return [for (final j in liste) Intervention.depuisJson(j)];
    } catch (_) {
      _prefs.setString(_cleCarnetIllisible, texte);
      return [];
    }
  }

  Future<void> enregistrerCarnet(List<Intervention> liste) {
    final json = [for (final intervention in liste) intervention.versJson()];
    return _prefs.setString(_cleCarnet, jsonEncode(json));
  }

  Map<String, dynamic> lireReglages() {
    try {
      return jsonDecode(_prefs.getString(_cleReglages) ?? '{}');
    } catch (_) {
      return {};
    }
  }

  Future<void> enregistrerReglages(Map<String, dynamic> reglages) {
    return _prefs.setString(_cleReglages, jsonEncode(reglages));
  }

  Set<String> lireFavoris() => {...?_prefs.getStringList(_cleFavoris)};

  Future<void> enregistrerFavoris(Set<String> ids) {
    return _prefs.setStringList(_cleFavoris, ids.toList());
  }

  /// Texte JSON du dernier catalogue téléchargé, ou null.
  String? lireCatalogue() => _prefs.getString(_cleCatalogue);

  DateTime? lireDateCatalogue() {
    return DateTime.tryParse(_prefs.getString(_cleDateCatalogue) ?? '');
  }

  Future<void> enregistrerCatalogue(String json, DateTime date) async {
    await _prefs.setString(_cleCatalogue, json);
    await _prefs.setString(_cleDateCatalogue, date.toIso8601String());
  }

  /// Efface le carnet, les favoris et le catalogue. Les réglages restent.
  Future<void> effacerDonnees() async {
    const cles = [
      _cleCarnet,
      _cleCarnetIllisible,
      _cleFavoris,
      _cleCatalogue,
      _cleDateCatalogue,
    ];
    for (final cle in cles) {
      await _prefs.remove(cle);
    }
  }
}
