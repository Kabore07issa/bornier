import 'package:material_ui/material_ui.dart';

import '../calculs/formatage.dart';
import '../donnees/acces_donnees.dart';
import '../donnees/catalogue.dart';

/// Dit clairement d'où viennent les données affichées : téléchargement en
/// cours, à jour, enregistrées sur le téléphone, ou échec.
class EtatDuCatalogue extends StatelessWidget {
  final Catalogue catalogue;
  const EtatDuCatalogue({super.key, required this.catalogue});

  @override
  Widget build(BuildContext context) {
    final couleurs = Theme.of(context).colorScheme;
    final enErreur = catalogue.etat == EtatCatalogue.erreur;
    if (catalogue.etat == EtatCatalogue.vide) return const SizedBox.shrink();
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: enErreur ? couleurs.errorContainer : couleurs.secondaryContainer,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        children: [
          _icone(),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              _message(),
              style: TextStyle(
                color: enErreur
                    ? couleurs.onErrorContainer
                    : couleurs.onSecondaryContainer,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _icone() => switch (catalogue.etat) {
    EtatCatalogue.chargement => const SizedBox.square(
      dimension: 20,
      child: CircularProgressIndicator(strokeWidth: 2.5),
    ),
    EtatCatalogue.aJour => const Icon(Icons.cloud_done_outlined),
    EtatCatalogue.erreur => const Icon(Icons.error_outline),
    _ => const Icon(Icons.cloud_off_outlined),
  };

  String _message() {
    final date = catalogue.derniereMiseAJour;
    final le = date == null ? '' : ' du ${formaterDateHeure(date)}';
    return switch (catalogue.etat) {
      EtatCatalogue.chargement => 'Téléchargement du catalogue en cours…',
      EtatCatalogue.aJour => 'Données à jour, version$le.',
      EtatCatalogue.erreur when catalogue.elements.isNotEmpty =>
        '${catalogue.erreur} Affichage des données$le.',
      EtatCatalogue.erreur => catalogue.erreur!,
      _ => 'Données hors ligne$le. Tirez vers le bas pour actualiser.',
    };
  }
}

/// Signale en temps réel que le téléphone n'a plus de réseau.
class BandeauHorsLigne extends StatelessWidget {
  const BandeauHorsLigne({super.key});

  @override
  Widget build(BuildContext context) {
    final couleurs = Theme.of(context).colorScheme;
    return ValueListenableBuilder(
      valueListenable: AccesDonnees.de(context).connexion,
      builder: (_, connecte, _) {
        if (connecte) return const SizedBox.shrink();
        return Container(
          width: double.infinity,
          color: couleurs.inverseSurface,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Text(
            'Hors connexion : les outils et le carnet restent disponibles.',
            style: TextStyle(color: couleurs.onInverseSurface),
          ),
        );
      },
    );
  }
}
