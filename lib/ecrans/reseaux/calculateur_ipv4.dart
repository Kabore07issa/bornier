import 'package:material_ui/material_ui.dart';

import '../../calculs/calculs.dart';
import '../../modeles/intervention.dart';
import '../../modeles/resultat_calcul.dart';
import '../page_calculateur.dart';
import 'champs_ipv4.dart';

class EcranIPv4 extends StatefulWidget {
  const EcranIPv4({super.key});

  @override
  State<EcranIPv4> createState() => _EcranIPv4State();
}

class _EcranIPv4State extends State<EcranIPv4> {
  final _adresse = TextEditingController();
  int _prefixe = 24;
  late ReseauIPv4 _reseau;

  @override
  void dispose() {
    _adresse.dispose();
    super.dispose();
  }

  ResultatCalcul _calculer() {
    final r = _reseau = calculerReseau(_adresse.text, _prefixe);
    final aDesHotes = r.hotes > 0;
    return ResultatCalcul(
      libelle: 'Adresse du réseau',
      valeur: r.reseau,
      lignes: [
        LigneResultat('Masque', r.masque),
        LigneResultat('Diffusion', r.diffusion),
        LigneResultat('Première adresse', aDesHotes ? r.premiere : 'Aucune'),
        LigneResultat('Dernière adresse', aDesHotes ? r.derniere : 'Aucune'),
        LigneResultat('Nombre d\'hôtes', formaterEntier(r.hotes)),
      ],
      resume: 'IPv4 ${r.adresse}/${r.prefixe} : réseau ${r.reseau}',
    );
  }

  @override
  Widget build(BuildContext context) {
    return PageCalculateur(
      titre: 'Calculateur IPv4',
      domaine: domaineReseaux,
      formule: 'Hôtes = 2^(32 − préfixe) − 2',
      calculer: _calculer,
      complement: () =>
          BandeBits(adresse: _reseau.adresse, prefixe: _reseau.prefixe),
      champs: [
        ChampAdresse(
          controleur: _adresse,
          libelle: 'Adresse IPv4',
          exemple: '192.168.10.77',
        ),
        ChampPrefixe(prefixe: _prefixe, surChoix: (p) => _prefixe = p),
      ],
    );
  }
}
