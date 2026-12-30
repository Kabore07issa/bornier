import 'package:material_ui/material_ui.dart';

import '../../composants/cadre_page.dart';
import '../../composants/etat_catalogue.dart';
import '../../composants/menu_lateral.dart';
import '../../donnees/acces_donnees.dart';
import '../../donnees/catalogue.dart';
import '../../modeles/element_catalogue.dart';
import '../../theme/couleurs.dart';
import 'fiche_element.dart';

class EcranCatalogue extends StatefulWidget {
  const EcranCatalogue({super.key});

  @override
  State<EcranCatalogue> createState() => _EcranCatalogueState();
}

class _EcranCatalogueState extends State<EcranCatalogue> {
  final _recherche = TextEditingController();
  bool _favorisSeulement = false;

  @override
  void dispose() {
    _recherche.dispose();
    super.dispose();
  }

  Future<void> _actualiser() {
    final donnees = AccesDonnees.de(context);
    return donnees.catalogue.actualiser(donnees.reglages.urlCatalogue);
  }

  @override
  Widget build(BuildContext context) {
    final catalogue = AccesDonnees.de(context).catalogue;
    return ListenableBuilder(
      listenable: catalogue,
      builder: (context, _) {
        final enCours = catalogue.etat == EtatCatalogue.chargement;
        return Scaffold(
          appBar: AppBar(
            title: const Text('Catalogue'),
            actions: [
              IconButton(
                icon: const Icon(Icons.refresh),
                tooltip: 'Actualiser le catalogue',
                onPressed: enCours ? null : _actualiser,
              ),
            ],
          ),
          drawer: const MenuLateral(zoneActive: Zone.catalogue),
          body: CadrePage(
            child: RefreshIndicator(
              onRefresh: _actualiser,
              child: _liste(catalogue),
            ),
          ),
        );
      },
    );
  }

  Widget _liste(Catalogue catalogue) {
    final groupes = catalogue.parCategorie(
      mot: _recherche.text,
      favorisSeulement: _favorisSeulement,
    );
    // Une seule liste : l'en-tête, puis chaque titre suivi de ses éléments.
    final lignes = <Widget>[
      EtatDuCatalogue(catalogue: catalogue),
      if (catalogue.elements.isNotEmpty) _filtres(),
      for (final MapEntry(key: categorie, value: elements)
          in groupes.entries) ...[
        _TitreCategorie(categorie: categorie, nombre: elements.length),
        for (final element in elements)
          _LigneElement(element: element, catalogue: catalogue),
      ],
      if (groupes.isEmpty && catalogue.etat != EtatCatalogue.chargement)
        _aucunElement(catalogue),
    ];
    return ListView.builder(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
      itemCount: lignes.length,
      itemBuilder: (_, rang) => lignes[rang],
    );
  }

  Widget _filtres() {
    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextField(
            controller: _recherche,
            onChanged: (_) => setState(() {}),
            decoration: const InputDecoration(
              labelText: 'Rechercher un matériel',
              prefixIcon: Icon(Icons.search),
            ),
          ),
          const SizedBox(height: 8),
          FilterChip(
            avatar: const Icon(Icons.star_outline),
            showCheckmark: false,
            label: const Text('Favoris seulement'),
            selected: _favorisSeulement,
            onSelected: (v) => setState(() => _favorisSeulement = v),
          ),
        ],
      ),
    );
  }

  Widget _aucunElement(Catalogue catalogue) {
    if (catalogue.elements.isEmpty) {
      return MessageVide(
        icone: Icons.cloud_download_outlined,
        titre: 'Catalogue vide',
        texte:
            'Connectez-vous à Internet pour le télécharger une première fois. '
            'Il restera ensuite consultable hors connexion.',
        actions: [
          FilledButton(
            onPressed: _actualiser,
            child: const Text('Télécharger le catalogue'),
          ),
        ],
      );
    }
    return MessageVide(
      icone: Icons.search_off,
      titre: 'Aucun résultat',
      texte: _favorisSeulement
          ? 'Touchez l\'étoile d\'un matériel pour l\'ajouter aux favoris.'
          : 'Aucun matériel ne correspond à cette recherche.',
      actions: [
        OutlinedButton(
          onPressed: () => setState(() {
            _recherche.clear();
            _favorisSeulement = false;
          }),
          child: const Text('Tout afficher'),
        ),
      ],
    );
  }
}

class _TitreCategorie extends StatelessWidget {
  final String categorie;
  final int nombre;
  const _TitreCategorie({required this.categorie, required this.nombre});

  @override
  Widget build(BuildContext context) {
    final couleurs = CouleursBornier.de(context);
    return Padding(
      padding: const EdgeInsets.only(top: 24, bottom: 4),
      child: Text(
        '${categories[categorie]} ($nombre)',
        style: Theme.of(context).textTheme.titleLarge
            ?.copyWith(color: couleurs.domaine(domaineDeCategorie(categorie))),
      ),
    );
  }
}

class _LigneElement extends StatelessWidget {
  final ElementCatalogue element;
  final Catalogue catalogue;
  const _LigneElement({required this.element, required this.catalogue});

  @override
  Widget build(BuildContext context) {
    final bordure = Theme.of(context).colorScheme.outlineVariant;
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: bordure)),
      ),
      child: ListTile(
        contentPadding: EdgeInsets.zero,
        title: Text(element.nom),
        subtitle: Text(
          element.description,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        trailing: BoutonFavori(element: element, catalogue: catalogue),
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute<void>(builder: (_) => EcranFiche(element: element)),
        ),
      ),
    );
  }
}
