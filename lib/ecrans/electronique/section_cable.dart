import 'package:material_ui/material_ui.dart';

import '../../calculs/calculs.dart' as calculs;
import '../../composants/saisie_grandeur.dart';
import '../../donnees/acces_donnees.dart';
import '../../modeles/intervention.dart';
import '../../modeles/resultat_calcul.dart';
import '../page_calculateur.dart';

/// Module libre du projet.
class EcranSectionCable extends StatefulWidget {
  const EcranSectionCable({super.key});

  @override
  State<EcranSectionCable> createState() => _EcranSectionCableState();
}

class _EcranSectionCableState extends State<EcranSectionCable> {
  final _courant = SaisieGrandeur.uneUnite('A');
  final _longueur = SaisieGrandeur.uneUnite('m');
  final _tension = SaisieGrandeur.uneUnite('V');
  final _chute = SaisieGrandeur.uneUnite('%')..texte.text = '3';
  String _materiau = calculs.resistivites.keys.first;

  @override
  void dispose() {
    for (final saisie in [_courant, _longueur, _tension, _chute]) {
      saisie.dispose();
    }
    super.dispose();
  }

  ResultatCalcul _calculer() {
    final choix = calculs.choisirSection(
      courantA: _courant.valeur,
      longueurM: _longueur.valeur,
      tensionV: _tension.valeur,
      chuteMaxPourcent: _chute.valeur,
      materiau: _materiau,
    );
    final decimales = AccesDonnees.de(context).reglages.decimales;
    String ecrire(double v) => calculs.formaterNombre(v, decimales);

    final section = '${calculs.formaterCompact(choix.sectionNormalisee)} mm²';
    final chute =
        '${ecrire(choix.chuteVolts)} V, soit '
        '${ecrire(choix.chutePourcent)} %';
    return ResultatCalcul(
      libelle: 'Section à poser',
      valeur: section,
      lignes: [
        LigneResultat(
          'Minimum calculé',
          '${ecrire(choix.sectionCalculee)} mm²',
        ),
        LigneResultat('Chute de tension réelle', chute),
      ],
      resume:
          'Câble $_materiau ${_courant.texte.text} A, '
          '${_longueur.texte.text} m sous ${_tension.texte.text} V : '
          '$section, chute $chute',
    );
  }

  @override
  Widget build(BuildContext context) {
    return PageCalculateur(
      titre: 'Section de câble',
      domaine: domaineElectronique,
      formule: 'S = 2 × ρ × L × I / ΔU',
      calculer: _calculer,
      complement: () => const Text(
        'Vérifiez aussi que cette section supporte le courant sans échauffement, '
        'selon le mode de pose et la norme en vigueur.',
      ),
      champs: [
        ChampGrandeur(
          saisie: _tension,
          libelle: 'Tension d\'alimentation',
          exemple: '48',
        ),
        ChampGrandeur(saisie: _courant, libelle: 'Courant', exemple: '10'),
        ChampGrandeur(
          saisie: _longueur,
          libelle: 'Longueur du câble',
          exemple: '20',
          aide: 'Aller simple : le retour est déjà compté',
        ),
        ChampGrandeur(
          saisie: _chute,
          libelle: 'Chute de tension admise',
          exemple: '3',
        ),
        DropdownButtonFormField<String>(
          isExpanded: true,
          initialValue: _materiau,
          decoration: const InputDecoration(labelText: 'Matériau'),
          items: [
            for (final materiau in calculs.resistivites.keys)
              DropdownMenuItem(value: materiau, child: Text(materiau)),
          ],
          onChanged: (materiau) => _materiau = materiau!,
        ),
      ],
    );
  }
}
