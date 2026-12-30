import 'package:material_ui/material_ui.dart';

import '../../calculs/calculs.dart' as calculs;
import '../../composants/saisie_grandeur.dart';
import '../../donnees/acces_donnees.dart';
import '../../modeles/intervention.dart';
import '../../modeles/resultat_calcul.dart';
import '../page_calculateur.dart';

class EcranDureeTransfert extends StatefulWidget {
  const EcranDureeTransfert({super.key});

  @override
  State<EcranDureeTransfert> createState() => _EcranDureeTransfertState();
}

class _EcranDureeTransfertState extends State<EcranDureeTransfert> {
  final _taille = SaisieGrandeur.uneUnite('Mo');
  final _debit = SaisieGrandeur.uneUnite('Mbit/s');

  @override
  void dispose() {
    _taille.dispose();
    _debit.dispose();
    super.dispose();
  }

  ResultatCalcul _calculer() {
    final secondes = calculs.dureeTransfert(_taille.valeur, _debit.valeur);
    final decimales = AccesDonnees.de(context).reglages.decimales;
    final valeur = '${calculs.formaterNombre(secondes, decimales)} s';
    final duree = calculs.formaterDuree(secondes);
    return ResultatCalcul(
      libelle: 'Durée en secondes',
      valeur: valeur,
      lignes: [LigneResultat('Soit', duree)],
      resume:
          'Transfert de ${_taille.texte.text} Mo à '
          '${_debit.texte.text} Mbit/s : $duree',
    );
  }

  @override
  Widget build(BuildContext context) {
    return PageCalculateur(
      titre: 'Durée de transfert',
      domaine: domaineTelecoms,
      formule: 'Durée = taille × 8 / débit (1 octet = 8 bits)',
      calculer: _calculer,
      champs: [
        ChampGrandeur(
          saisie: _taille,
          libelle: 'Taille du fichier',
          exemple: '100',
        ),
        ChampGrandeur(
          saisie: _debit,
          libelle: 'Débit',
          exemple: '20',
          aide: 'Débit réel mesuré, pas le débit annoncé',
        ),
      ],
    );
  }
}
