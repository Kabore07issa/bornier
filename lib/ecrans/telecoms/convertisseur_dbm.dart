import 'package:material_ui/material_ui.dart';

import '../../calculs/calculs.dart';
import '../../composants/saisie_grandeur.dart';
import '../../donnees/acces_donnees.dart';
import '../../modeles/intervention.dart';
import '../../modeles/resultat_calcul.dart';
import '../page_calculateur.dart';

class EcranConvertisseurDbm extends StatefulWidget {
  const EcranConvertisseurDbm({super.key});

  @override
  State<EcranConvertisseurDbm> createState() => _EcranConvertisseurDbmState();
}

class _EcranConvertisseurDbmState extends State<EcranConvertisseurDbm> {
  final _dbm = SaisieGrandeur.uneUnite('dBm');
  final _mw = SaisieGrandeur.uneUnite('mW');
  bool _depuisDbm = true;

  @override
  void dispose() {
    _dbm.dispose();
    _mw.dispose();
    super.dispose();
  }

  ResultatCalcul _calculer() {
    final dbm = _depuisDbm ? _dbm.valeur : mwVersDbm(_mw.valeur);
    final mw = _depuisDbm ? dbmVersMw(_dbm.valeur) : _mw.valeur;
    final decimales = AccesDonnees.de(context).reglages.decimales;
    final texteDbm = '${formaterNombre(dbm, decimales)} dBm';
    final texteMw = '${formaterNombre(mw, decimales)} mW';
    final (depart, arrivee) = _depuisDbm
        ? (texteDbm, texteMw)
        : (texteMw, texteDbm);
    final adapte = formaterAvecPrefixe(mw / 1000, 'W', decimales);
    return ResultatCalcul(
      libelle: _depuisDbm ? 'Puissance en mW' : 'Puissance en dBm',
      valeur: arrivee,
      lignes: [
        // Inutile de répéter un résultat déjà bien lisible en mW.
        if (adapte != texteMw) LigneResultat('Avec le préfixe adapté', adapte),
      ],
      resume: 'Puissance $depart = $arrivee',
    );
  }

  @override
  Widget build(BuildContext context) {
    return PageCalculateur(
      titre: 'Convertisseur dBm et mW',
      domaine: domaineTelecoms,
      formule: 'mW = 10^(dBm / 10)',
      calculer: _calculer,
      champs: [
        SegmentedButton<bool>(
          showSelectedIcon: false,
          segments: const [
            ButtonSegment(value: true, label: Text('dBm vers mW')),
            ButtonSegment(value: false, label: Text('mW vers dBm')),
          ],
          selected: {_depuisDbm},
          onSelectionChanged: (choix) => setState(() {
            _depuisDbm = choix.first;
          }),
        ),
        if (_depuisDbm)
          ChampGrandeur(
            key: const ValueKey('dbm'),
            saisie: _dbm,
            libelle: 'Puissance',
            exemple: '20',
            bornes: Bornes.toutes,
          )
        else
          ChampGrandeur(
            key: const ValueKey('mw'),
            saisie: _mw,
            libelle: 'Puissance',
            exemple: '100',
          ),
      ],
    );
  }
}
