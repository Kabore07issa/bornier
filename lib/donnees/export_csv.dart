import 'dart:convert';

import 'package:share_plus/share_plus.dart';

import '../calculs/formatage.dart';
import '../modeles/intervention.dart';

/// Le carnet au format CSV, séparé par des points-virgules comme l'attend
/// Excel en français.
String carnetVersCsv(List<Intervention> interventions) {
  final lignes = [
    [
      'Date',
      'Site',
      'Domaine',
      'Type',
      'Statut',
      'Durée (min)',
      'Description',
      'Matériel',
      'Calcul lié',
    ],
    for (final i in interventions)
      [
        formaterDate(i.date),
        i.site,
        i.domaine,
        i.type,
        i.statut,
        '${i.dureeMinutes}',
        i.description,
        i.materiel.join(', '),
        i.calculLie ?? '',
      ],
  ];
  return lignes.map((ligne) => ligne.map(_proteger).join(';')).join('\r\n');
}

/// Entoure de guillemets un texte qui contient un caractère spécial du CSV.
String _proteger(String texte) {
  if (!texte.contains(RegExp('[;"\r\n]'))) return texte;
  return '"${texte.replaceAll('"', '""')}"';
}

/// Ouvre la feuille de partage d'Android avec le carnet en pièce jointe.
Future<void> partagerCarnet(List<Intervention> interventions) async {
  // Ce premier caractère (BOM) indique à Excel que le fichier est en UTF-8.
  final contenu = utf8.encode('\uFEFF${carnetVersCsv(interventions)}');
  await SharePlus.instance.share(
    ShareParams(
      files: [XFile.fromData(contenu, mimeType: 'text/csv')],
      fileNameOverrides: ['carnet_bornier.csv'],
    ),
  );
}
