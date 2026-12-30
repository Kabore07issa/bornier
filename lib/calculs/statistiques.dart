import '../modeles/intervention.dart';

/// Chiffres affichés sur l'écran de statistiques du carnet.
class StatistiquesCarnet {
  final int total, terminees, dureeTotaleMinutes;
  final Map<String, int> parDomaine;
  StatistiquesCarnet({
    required this.total,
    required this.terminees,
    required this.dureeTotaleMinutes,
    required this.parDomaine,
  });

  double get pourcentageTerminees => total == 0 ? 0 : terminees * 100 / total;
}

StatistiquesCarnet calculerStatistiques(List<Intervention> interventions) {
  final parDomaine = {for (final domaine in domaines) domaine: 0};
  var duree = 0;
  var terminees = 0;
  for (final intervention in interventions) {
    parDomaine.update(intervention.domaine, (n) => n + 1, ifAbsent: () => 1);
    duree += intervention.dureeMinutes;
    if (intervention.statut == statutTerminee) terminees++;
  }
  return StatistiquesCarnet(
    total: interventions.length,
    terminees: terminees,
    dureeTotaleMinutes: duree,
    parDomaine: parDomaine,
  );
}
