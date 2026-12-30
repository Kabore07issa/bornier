import 'package:material_ui/material_ui.dart';

import '../../calculs/calculs.dart';
import '../../modeles/intervention.dart';
import '../../modeles/resultat_calcul.dart';
import '../page_calculateur.dart';
import 'champs_ipv4.dart';

class EcranDecoupage extends StatefulWidget {
  const EcranDecoupage({super.key});

  @override
  State<EcranDecoupage> createState() => _EcranDecoupageState();
}

class _EcranDecoupageState extends State<EcranDecoupage> {
  static const _nombres = [1, 2, 4, 8, 16, 32, 64, 128, 256];

  final _adresse = TextEditingController();
  int _prefixe = 24;
  int _nombre = 4;
  List<ReseauIPv4> _sousReseaux = [];

  @override
  void dispose() {
    _adresse.dispose();
    super.dispose();
  }

  ResultatCalcul _calculer() {
    _sousReseaux = decouperReseau(_adresse.text, _prefixe, _nombre);
    final premier = _sousReseaux.first;
    final pluriel = _nombre > 1 ? 's' : '';
    return ResultatCalcul(
      libelle: 'Découpage obtenu',
      valeur: '$_nombre réseau${_nombre > 1 ? 'x' : ''} /${premier.prefixe}',
      lignes: [
        LigneResultat('Masque commun', premier.masque),
        LigneResultat('Hôtes par réseau', formaterEntier(premier.hotes)),
      ],
      resume:
          'Découpage ${_adresse.text.trim()}/$_prefixe en $_nombre : '
          '/${premier.prefixe}, ${premier.hotes} hôte$pluriel par réseau',
    );
  }

  @override
  Widget build(BuildContext context) {
    return PageCalculateur(
      titre: 'Découpage en sous-réseaux',
      domaine: domaineReseaux,
      formule: 'Doubler le nombre de réseaux ajoute 1 au préfixe',
      calculer: _calculer,
      complement: () => Column(
        children: [
          for (final (rang, reseau) in _sousReseaux.indexed)
            _LigneReseau(numero: rang + 1, reseau: reseau),
        ],
      ),
      champs: [
        ChampAdresse(
          controleur: _adresse,
          libelle: 'Réseau à découper',
          exemple: '192.168.1.0',
        ),
        ChampPrefixe(prefixe: _prefixe, surChoix: (p) => _prefixe = p),
        DropdownButtonFormField<int>(
          isExpanded: true,
          initialValue: _nombre,
          decoration: const InputDecoration(
            labelText: 'Nombre de sous-réseaux',
          ),
          items: [
            for (final n in _nombres)
              DropdownMenuItem(value: n, child: Text('$n')),
          ],
          onChanged: (n) => _nombre = n!,
        ),
      ],
    );
  }
}

class _LigneReseau extends StatelessWidget {
  final int numero;
  final ReseauIPv4 reseau;
  const _LigneReseau({required this.numero, required this.reseau});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: theme.colorScheme.outlineVariant),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 40,
            child: Text('$numero', style: theme.textTheme.titleMedium),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${reseau.reseau}/${reseau.prefixe}',
                  style: theme.textTheme.titleMedium,
                ),
                Text('Hôtes de ${reseau.premiere} à ${reseau.derniere}'),
                Text('Diffusion ${reseau.diffusion}'),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
