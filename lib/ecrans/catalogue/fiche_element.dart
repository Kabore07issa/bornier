import 'package:material_ui/material_ui.dart';

import '../../calculs/formatage.dart';
import '../../composants/cadre_page.dart';
import '../../donnees/acces_donnees.dart';
import '../../donnees/catalogue.dart';
import '../../modeles/element_catalogue.dart';
import '../../theme/couleurs.dart';
import '../carnet/detail_intervention.dart';

/// Toutes les caractéristiques d'un matériel.
class EcranFiche extends StatelessWidget {
  final ElementCatalogue element;
  const EcranFiche({super.key, required this.element});

  @override
  Widget build(BuildContext context) {
    final catalogue = AccesDonnees.de(context).catalogue;
    final textes = Theme.of(context).textTheme;
    final prix = element.prixIndicatifFcfa;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Fiche matériel'),
        actions: [
          ListenableBuilder(
            listenable: catalogue,
            builder: (_, _) =>
                BoutonFavori(element: element, catalogue: catalogue),
          ),
        ],
      ),
      body: CadrePage(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
          children: [
            if (element.photo != null) _Photo(element.photo!),
            Text(element.nom, style: textes.headlineMedium),
            const SizedBox(height: 4),
            Text(
              categories[element.categorie]!,
              style: textes.bodyLarge?.copyWith(
                fontWeight: FontWeight.w500,
                color: CouleursBornier.de(context)
                    .domaine(domaineDeCategorie(element.categorie)),
              ),
            ),
            const SizedBox(height: 16),
            Text(element.description, style: textes.bodyLarge),
            const SizedBox(height: 24),
            Text('Caractéristiques', style: textes.titleMedium),
            for (final MapEntry(:key, :value)
                in element.caracteristiques.entries)
              LigneFiche(_lisible(key), value),
            if (prix != null)
              LigneFiche('Prix indicatif', '${formaterEntier(prix)} FCFA'),
          ],
        ),
      ),
    );
  }

  /// « debit_max » devient « Débit max ».
  String _lisible(String cle) {
    final mots = cle.replaceAll('_', ' ').replaceFirst('debit', 'débit');
    return mots.isEmpty ? mots : mots[0].toUpperCase() + mots.substring(1);
  }
}

class _Photo extends StatelessWidget {
  final String adresse;
  const _Photo(this.adresse);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(6),
        child: Image.network(
          adresse,
          height: 220,
          fit: BoxFit.cover,
          semanticLabel: 'Photo du matériel',
          errorBuilder: (_, _, _) => const SizedBox(
            height: 60,
            child: Center(child: Text('Photo disponible avec Internet')),
          ),
        ),
      ),
    );
  }
}

class BoutonFavori extends StatelessWidget {
  final ElementCatalogue element;
  final Catalogue catalogue;
  const BoutonFavori({
    super.key,
    required this.element,
    required this.catalogue,
  });

  @override
  Widget build(BuildContext context) {
    final favori = catalogue.estFavori(element.id);
    return IconButton(
      isSelected: favori,
      icon: const Icon(Icons.star_outline),
      selectedIcon: const Icon(Icons.star),
      tooltip: favori ? 'Retirer des favoris' : 'Ajouter aux favoris',
      onPressed: () => catalogue.basculerFavori(element.id),
    );
  }
}
