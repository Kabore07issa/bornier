import 'package:material_ui/material_ui.dart';

import '../../calculs/calculs.dart' as calculs;
import '../../composants/saisie_grandeur.dart';
import '../../donnees/acces_donnees.dart';
import '../../modeles/intervention.dart';
import '../../modeles/resultat_calcul.dart';
import '../page_calculateur.dart';

/// La grandeur à trouver ; les deux autres sont à saisir.
enum _Inconnue {
  courant('I'),
  tension('U'),
  resistance('R');

  final String symbole;
  const _Inconnue(this.symbole);
}

class EcranLoiOhm extends StatefulWidget {
  const EcranLoiOhm({super.key});

  @override
  State<EcranLoiOhm> createState() => _EcranLoiOhmState();
}

class _EcranLoiOhmState extends State<EcranLoiOhm> {
  final _u = SaisieGrandeur.uneUnite('V');
  final _i = SaisieGrandeur(unitesCourant);
  final _r = SaisieGrandeur(unitesResistance);
  _Inconnue _inconnue = _Inconnue.courant;

  @override
  void dispose() {
    for (final saisie in [_u, _i, _r]) {
      saisie.dispose();
    }
    super.dispose();
  }

  ResultatCalcul _calculer() {
    final (u, i, r) = switch (_inconnue) {
      _Inconnue.courant => (
        _u.valeur,
        calculs.courant(_u.valeur, _r.valeur),
        _r.valeur,
      ),
      _Inconnue.tension => (
        calculs.tension(_r.valeur, _i.valeur),
        _i.valeur,
        _r.valeur,
      ),
      _Inconnue.resistance => (
        _u.valeur,
        _i.valeur,
        calculs.resistance(_u.valeur, _i.valeur),
      ),
    };
    return _presenter(u, i, r);
  }

  ResultatCalcul _presenter(double u, double i, double r) {
    final decimales = AccesDonnees.de(context).reglages.decimales;
    String ecrire(double v, String unite) =>
        calculs.formaterAvecPrefixe(v, unite, decimales);

    final textes = {
      _Inconnue.tension: ('Tension U', ecrire(u, 'V')),
      _Inconnue.courant: ('Courant I', ecrire(i, 'A')),
      _Inconnue.resistance: ('Résistance R', ecrire(r, 'Ω')),
    };
    final (libelle, valeur) = textes.remove(_inconnue)!;
    final p = ecrire(calculs.puissance(u, i), 'W');
    final donnees = [
      for (final MapEntry(:key, :value) in textes.entries)
        '${key.symbole} = ${value.$2}',
    ].join(', ');
    return ResultatCalcul(
      libelle: libelle,
      valeur: valeur,
      lignes: [LigneResultat('Puissance P', p)],
      resume:
          'Loi d\'Ohm $donnees : ${_inconnue.symbole} = $valeur, '
          'P = $p',
    );
  }

  @override
  Widget build(BuildContext context) {
    return PageCalculateur(
      titre: 'Loi d\'Ohm et puissance',
      domaine: domaineElectronique,
      formule: 'U = R × I et P = U × I',
      calculer: _calculer,
      champs: [
        SegmentedButton<_Inconnue>(
          showSelectedIcon: false,
          segments: [
            for (final inconnue in _Inconnue.values)
              ButtonSegment(
                value: inconnue,
                label: Text('Trouver ${inconnue.symbole}'),
              ),
          ],
          selected: {_inconnue},
          onSelectionChanged: (choix) => setState(() {
            _inconnue = choix.first;
          }),
        ),
        if (_inconnue != _Inconnue.tension)
          ChampGrandeur(saisie: _u, libelle: 'Tension U', exemple: '12'),
        if (_inconnue != _Inconnue.courant)
          ChampGrandeur(saisie: _i, libelle: 'Courant I', exemple: '25'),
        if (_inconnue != _Inconnue.resistance)
          ChampGrandeur(saisie: _r, libelle: 'Résistance R', exemple: '470'),
      ],
    );
  }
}
