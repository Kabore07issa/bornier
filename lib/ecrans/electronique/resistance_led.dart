import 'package:material_ui/material_ui.dart';

import '../../calculs/calculs.dart' as calculs;
import '../../composants/saisie_grandeur.dart';
import '../../donnees/acces_donnees.dart';
import '../../modeles/intervention.dart';
import '../../modeles/resultat_calcul.dart';
import '../page_calculateur.dart';

class EcranResistanceLed extends StatefulWidget {
  const EcranResistanceLed({super.key});

  @override
  State<EcranResistanceLed> createState() => _EcranResistanceLedState();
}

class _EcranResistanceLedState extends State<EcranResistanceLed> {
  final _vcc = SaisieGrandeur.uneUnite('V');
  final _vf = SaisieGrandeur.uneUnite('V');
  final _iMa = SaisieGrandeur.uneUnite('mA');

  @override
  void dispose() {
    for (final saisie in [_vcc, _vf, _iMa]) {
      saisie.dispose();
    }
    super.dispose();
  }

  ResultatCalcul _calculer() {
    final (vcc, vf, iMa) = (_vcc.valeur, _vf.valeur, _iMa.valeur);
    final decimales = AccesDonnees.de(context).reglages.decimales;
    final r = calculs.formaterAvecPrefixe(
      calculs.resistanceLed(vcc, vf, iMa),
      'Ω',
      decimales,
    );
    final p = calculs.formaterAvecPrefixe(
      calculs.puissanceResistanceLed(vcc, vf, iMa),
      'W',
      decimales,
    );
    return ResultatCalcul(
      libelle: 'Résistance série',
      valeur: r,
      lignes: [LigneResultat('Puissance dissipée', p)],
      resume:
          'LED ${_vf.texte.text} V, ${_iMa.texte.text} mA '
          'sous ${_vcc.texte.text} V : R = $r, P = $p',
    );
  }

  @override
  Widget build(BuildContext context) {
    return PageCalculateur(
      titre: 'Résistance série d\'une LED',
      domaine: domaineElectronique,
      formule: 'R = (Vcc − Vf) / I',
      calculer: _calculer,
      champs: [
        ChampGrandeur(
          saisie: _vcc,
          libelle: 'Tension d\'alimentation Vcc',
          exemple: '5',
        ),
        ChampGrandeur(
          saisie: _vf,
          libelle: 'Tension directe de la LED Vf',
          exemple: '2',
          aide: 'Environ 2 V pour une LED rouge, 3 V pour une bleue',
        ),
        ChampGrandeur(saisie: _iMa, libelle: 'Courant voulu', exemple: '20'),
      ],
    );
  }
}
