import 'package:material_ui/material_ui.dart';

import '../../composants/cadre_page.dart';
import '../../composants/menu_lateral.dart';
import '../../donnees/acces_donnees.dart';
import '../../donnees/exemples.dart';
import '../../donnees/export_csv.dart';
import '../../modeles/intervention.dart';
import 'carte_intervention.dart';
import 'formulaire_intervention.dart';
import 'statistiques_carnet.dart';

class EcranCarnet extends StatefulWidget {
  const EcranCarnet({super.key});

  @override
  State<EcranCarnet> createState() => _EcranCarnetState();
}

class _EcranCarnetState extends State<EcranCarnet> {
  final _recherche = TextEditingController();
  String? _domaine;
  String? _statut;

  @override
  void dispose() {
    _recherche.dispose();
    super.dispose();
  }

  void _toutAfficher() {
    setState(() {
      _recherche.clear();
      _domaine = null;
      _statut = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final carnet = AccesDonnees.de(context).carnet;
    return ListenableBuilder(
      listenable: carnet,
      builder: (context, _) {
        final vide = carnet.interventions.isEmpty;
        return Scaffold(
          appBar: AppBar(
            title: const Text('Carnet'),
            actions: [if (!vide) ..._actions(carnet.interventions)],
          ),
          drawer: const MenuLateral(zoneActive: Zone.carnet),
          floatingActionButton: FloatingActionButton.extended(
            icon: const Icon(Icons.add),
            label: const Text('Intervention'),
            onPressed: () => ouvrirFormulaire(context),
          ),
          body: CadrePage(child: vide ? _carnetVide() : _liste()),
        );
      },
    );
  }

  List<Widget> _actions(List<Intervention> interventions) {
    return [
      IconButton(
        icon: const Icon(Icons.bar_chart),
        tooltip: 'Voir les statistiques',
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute<void>(builder: (_) => const EcranStatistiques()),
        ),
      ),
      IconButton(
        icon: const Icon(Icons.share_outlined),
        tooltip: 'Partager le carnet en CSV',
        onPressed: () => partagerCarnet(interventions),
      ),
    ];
  }

  Widget _carnetVide() {
    return ListView(
      children: [
        MessageVide(
          icone: Icons.assignment_outlined,
          titre: 'Aucune intervention',
          texte:
              'Notez votre prochaine intervention ici, ou enregistrez un '
              'calcul depuis un outil.',
          actions: [
            OutlinedButton(
              onPressed: () async {
                final carnet = AccesDonnees.de(context).carnet;
                carnet.enregistrerPlusieurs(await chargerExemples());
              },
              child: const Text('Charger trois exemples'),
            ),
          ],
        ),
      ],
    );
  }

  Widget _liste() {
    final trouvees = AccesDonnees.de(context).carnet
        .filtrer(domaine: _domaine, statut: _statut, mot: _recherche.text);
    return ListView.builder(
      // La marge basse évite que le bouton d'ajout masque la dernière carte.
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
      itemCount: trouvees.isEmpty ? 2 : trouvees.length + 1,
      itemBuilder: (_, rang) {
        if (rang == 0) return _filtres();
        if (trouvees.isEmpty) return _aucunResultat();
        return CarteIntervention(intervention: trouvees[rang - 1]);
      },
    );
  }

  Widget _filtres() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextField(
            controller: _recherche,
            onChanged: (_) => setState(() {}),
            decoration: const InputDecoration(
              labelText: 'Rechercher un mot',
              prefixIcon: Icon(Icons.search),
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: [
              for (final domaine in domaines)
                FilterChip(
                  label: Text(domaine),
                  selected: _domaine == domaine,
                  onSelected: (choisi) =>
                      setState(() => _domaine = choisi ? domaine : null),
                ),
              for (final statut in statuts)
                FilterChip(
                  avatar: Icon(iconeStatut(statut)),
                  showCheckmark: false,
                  label: Text(statut),
                  selected: _statut == statut,
                  onSelected: (choisi) =>
                      setState(() => _statut = choisi ? statut : null),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _aucunResultat() {
    return MessageVide(
      icone: Icons.search_off,
      titre: 'Aucun résultat',
      texte: 'Aucune intervention ne correspond à cette recherche.',
      actions: [
        OutlinedButton(
          onPressed: _toutAfficher,
          child: const Text('Tout afficher'),
        ),
      ],
    );
  }
}
