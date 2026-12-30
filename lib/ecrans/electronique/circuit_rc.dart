import 'package:material_ui/material_ui.dart';

import '../../calculs/calculs.dart' as calculs;
import '../../composants/saisie_grandeur.dart';
import '../../donnees/acces_donnees.dart';
import '../../modeles/intervention.dart';
import '../../modeles/resultat_calcul.dart';
import '../page_calculateur.dart';

class EcranCircuitRC extends StatefulWidget {
  const EcranCircuitRC({super.key});

  @override
  State<EcranCircuitRC> createState() => _EcranCircuitRCState();
}

class _EcranCircuitRCState extends State<EcranCircuitRC> {
  final _r = SaisieGrandeur(unitesResistance, unite: 'kΩ');
  final _c = SaisieGrandeur(unitesCapacite, unite: 'nF');

  @override
  void dispose() {
    _r.dispose();
    _c.dispose();
    super.dispose();
  }

  ResultatCalcul _calculer() {
    final decimales = AccesDonnees.de(context).reglages.decimales;
    final tau = calculs.formaterAvecPrefixe(
      calculs.constanteTempsRC(_r.valeur, _c.valeur),
      's',
      decimales,
    );
    final fc = calculs.formaterAvecPrefixe(
      calculs.frequenceCoupureRC(_r.valeur, _c.valeur),
      'Hz',
      decimales,
    );
    return ResultatCalcul(
      libelle: 'Constante de temps τ',
      valeur: tau,
      lignes: [LigneResultat('Fréquence de coupure fc', fc)],
      resume:
          'RC ${calculs.formaterOhms(_r.valeur)}, '
          '${_c.texte.text} ${_c.unite} : τ = $tau, fc = $fc',
    );
  }

  @override
  Widget build(BuildContext context) {
    return PageCalculateur(
      titre: 'Circuit RC',
      domaine: domaineElectronique,
      formule: 'τ = R × C et fc = 1 / (2π × R × C)',
      calculer: _calculer,
      champs: [
        ChampGrandeur(saisie: _r, libelle: 'Résistance R', exemple: '10'),
        ChampGrandeur(saisie: _c, libelle: 'Condensateur C', exemple: '100'),
      ],
    );
  }
}
