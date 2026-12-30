import 'package:material_ui/material_ui.dart';

import '../../calculs/calculs.dart' as calculs;
import '../../composants/saisie_grandeur.dart';
import '../../donnees/acces_donnees.dart';
import '../../modeles/intervention.dart';
import '../../modeles/resultat_calcul.dart';
import '../page_calculateur.dart';

class EcranDiviseurTension extends StatefulWidget {
  const EcranDiviseurTension({super.key});

  @override
  State<EcranDiviseurTension> createState() => _EcranDiviseurTensionState();
}

class _EcranDiviseurTensionState extends State<EcranDiviseurTension> {
  final _ve = SaisieGrandeur.uneUnite('V');
  final _r1 = SaisieGrandeur(unitesResistance, unite: 'kΩ');
  final _r2 = SaisieGrandeur(unitesResistance, unite: 'kΩ');

  @override
  void dispose() {
    for (final saisie in [_ve, _r1, _r2]) {
      saisie.dispose();
    }
    super.dispose();
  }

  ResultatCalcul _calculer() {
    final vs = calculs.diviseurTension(_ve.valeur, _r1.valeur, _r2.valeur);
    final decimales = AccesDonnees.de(context).reglages.decimales;
    final valeur = calculs.formaterAvecPrefixe(vs, 'V', decimales);
    final ve = calculs.formaterAvecPrefixe(_ve.valeur, 'V', decimales);
    final r1 = calculs.formaterOhms(_r1.valeur);
    final r2 = calculs.formaterOhms(_r2.valeur);
    return ResultatCalcul(
      libelle: 'Tension de sortie Vs',
      valeur: valeur,
      resume: 'Diviseur Ve = $ve, R1 = $r1, R2 = $r2 : Vs = $valeur',
    );
  }

  @override
  Widget build(BuildContext context) {
    return PageCalculateur(
      titre: 'Diviseur de tension',
      domaine: domaineElectronique,
      formule: 'Vs = Ve × R2 / (R1 + R2)',
      calculer: _calculer,
      champs: [
        ChampGrandeur(
          saisie: _ve,
          libelle: 'Tension d\'entrée Ve',
          exemple: '5',
        ),
        ChampGrandeur(
          saisie: _r1,
          libelle: 'Résistance R1',
          exemple: '10',
          aide: 'Côté alimentation',
          bornes: Bornes.positifOuNul,
        ),
        ChampGrandeur(
          saisie: _r2,
          libelle: 'Résistance R2',
          exemple: '20',
          aide: 'Côté masse, aux bornes de la sortie',
          bornes: Bornes.positifOuNul,
        ),
      ],
    );
  }
}
