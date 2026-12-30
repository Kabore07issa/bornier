/// Une ligne de détail sous le résultat principal.
class LigneResultat {
  final String libelle, valeur;
  const LigneResultat(this.libelle, this.valeur);
}

/// Conclusion d'un calcul, par exemple « Liaison possible ».
class Verdict {
  final String texte;
  final bool favorable;
  const Verdict(this.texte, {required this.favorable});
}

/// Ce qu'un calculateur affiche, et ce qu'il transmet au carnet.
class ResultatCalcul {
  final String libelle, valeur;
  final List<LigneResultat> lignes;
  final Verdict? verdict;

  /// Texte placé dans le champ `calculLie` de l'intervention.
  final String resume;

  const ResultatCalcul({
    required this.libelle,
    required this.valeur,
    required this.resume,
    this.lignes = const [],
    this.verdict,
  });
}
