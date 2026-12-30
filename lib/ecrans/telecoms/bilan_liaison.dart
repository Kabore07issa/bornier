import 'package:material_ui/material_ui.dart';

import '../../calculs/calculs.dart' as calculs;
import '../../composants/saisie_grandeur.dart';
import '../../donnees/acces_donnees.dart';
import '../../modeles/intervention.dart';
import '../../modeles/resultat_calcul.dart';
import '../page_calculateur.dart';

class EcranBilanLiaison extends StatefulWidget {
  const EcranBilanLiaison({super.key});

  @override
  State<EcranBilanLiaison> createState() => _EcranBilanLiaisonState();
}

class _EcranBilanLiaisonState extends State<EcranBilanLiaison> {
  final _ptx = SaisieGrandeur.uneUnite('dBm');
  final _gtx = SaisieGrandeur.uneUnite('dBi');
  final _grx = SaisieGrandeur.uneUnite('dBi');
  final _distance = SaisieGrandeur.uneUnite('km');
  final _frequence = SaisieGrandeur(const {'MHz': 1, 'GHz': 1000});
  final _pertes = SaisieGrandeur.uneUnite('dB');
  final _sensibilite = SaisieGrandeur.uneUnite('dBm');

  @override
  void dispose() {
    for (final saisie in [
      _ptx,
      _gtx,
      _grx,
      _distance,
      _frequence,
      _pertes,
      _sensibilite,
    ]) {
      saisie.dispose();
    }
    super.dispose();
  }

  ResultatCalcul _calculer() {
    final bilan = calculs.bilanLiaison(
      ptxDbm: _ptx.valeur,
      gtxDbi: _gtx.valeur,
      grxDbi: _grx.valeur,
      dKm: _distance.valeur,
      fMhz: _frequence.valeur,
      pertesDb: _pertes.valeur,
      sensibiliteDbm: _sensibilite.valeur,
    );
    final decimales = AccesDonnees.de(context).reglages.decimales;
    String ecrire(double v) => calculs.formaterNombre(v, decimales);

    final marge = '${ecrire(bilan.marge)} dB';
    final verdict = bilan.liaisonOk ? 'Liaison possible' : 'Liaison impossible';
    return ResultatCalcul(
      libelle: 'Marge de la liaison',
      valeur: marge,
      verdict: Verdict(verdict, favorable: bilan.liaisonOk),
      lignes: [
        LigneResultat(
          'Affaiblissement en espace libre',
          '${ecrire(bilan.fspl)} dB',
        ),
        LigneResultat('Puissance reçue', '${ecrire(bilan.puissanceRecue)} dBm'),
      ],
      resume:
          'Liaison ${_distance.texte.text} km à '
          '${_frequence.texte.text} ${_frequence.unite} : '
          'marge $marge, ${verdict.toLowerCase()}',
    );
  }

  @override
  Widget build(BuildContext context) {
    return PageCalculateur(
      titre: 'Bilan de liaison radio',
      domaine: domaineTelecoms,
      formule: 'Prx = Ptx + Gtx + Grx − FSPL − pertes',
      calculer: _calculer,
      champs: [
        ChampGrandeur(
          saisie: _ptx,
          libelle: 'Puissance d\'émission',
          exemple: '20',
          bornes: Bornes.toutes,
        ),
        ChampGrandeur(
          saisie: _gtx,
          libelle: 'Gain de l\'antenne d\'émission',
          exemple: '12',
          bornes: Bornes.toutes,
        ),
        ChampGrandeur(
          saisie: _grx,
          libelle: 'Gain de l\'antenne de réception',
          exemple: '12',
          bornes: Bornes.toutes,
        ),
        ..._champsTrajet(),
      ],
    );
  }

  List<Widget> _champsTrajet() {
    return [
      ChampGrandeur(saisie: _distance, libelle: 'Distance', exemple: '10'),
      ChampGrandeur(saisie: _frequence, libelle: 'Fréquence', exemple: '2400'),
      ChampGrandeur(
        saisie: _pertes,
        libelle: 'Pertes diverses',
        exemple: '3',
        aide: 'Câbles, connecteurs, obstacles',
        bornes: Bornes.positifOuNul,
      ),
      ChampGrandeur(
        saisie: _sensibilite,
        libelle: 'Sensibilité du récepteur',
        exemple: '-85',
        aide: 'Valeur négative, sur la fiche du récepteur',
        bornes: Bornes.toutes,
      ),
    ];
  }
}
