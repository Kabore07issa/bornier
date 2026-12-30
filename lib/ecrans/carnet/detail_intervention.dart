import 'package:material_ui/material_ui.dart';

import '../../calculs/formatage.dart';
import '../../composants/cadre_page.dart';
import '../../donnees/acces_donnees.dart';
import '../../modeles/intervention.dart';
import '../../theme/couleurs.dart';
import 'formulaire_intervention.dart';

/// Toutes les informations d'une intervention. L'écran reçoit l'identifiant
/// et relit le carnet : il reste juste après une modification.
class EcranDetailIntervention extends StatelessWidget {
  final String id;
  const EcranDetailIntervention({super.key, required this.id});

  Future<void> _supprimer(BuildContext context, Intervention i) async {
    final carnet = AccesDonnees.de(context).carnet;
    final messages = ScaffoldMessenger.of(context);
    final confirme = await confirmer(
      context,
      titre: 'Supprimer cette intervention ?',
      texte: '« ${i.site} » du ${formaterDate(i.date)} sera retirée du carnet.',
      action: 'Supprimer',
    );
    if (!confirme || !context.mounted) return;
    Navigator.pop(context);
    await carnet.supprimer(i.id);
    messages.showSnackBar(
      SnackBar(
        content: const Text('Intervention supprimée'),
        duration: const Duration(seconds: 6),
        // Sans cette ligne, un message avec un bouton resterait affiché.
        persist: false,
        action: SnackBarAction(
          label: 'Annuler',
          onPressed: () => carnet.enregistrer(i),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final carnet = AccesDonnees.de(context).carnet;
    return ListenableBuilder(
      listenable: carnet,
      builder: (context, _) {
        final intervention = carnet.trouver(id);
        // Vrai un court instant, pendant le retour après une suppression.
        if (intervention == null) return const Scaffold();
        return Scaffold(
          appBar: AppBar(
            title: const Text('Intervention'),
            actions: [
              IconButton(
                icon: const Icon(Icons.edit_outlined),
                tooltip: 'Modifier',
                onPressed: () =>
                    ouvrirFormulaire(context, intervention: intervention),
              ),
              IconButton(
                icon: const Icon(Icons.delete_outline),
                tooltip: 'Supprimer',
                onPressed: () => _supprimer(context, intervention),
              ),
            ],
          ),
          body: CadrePage(child: _Contenu(intervention)),
        );
      },
    );
  }
}

class _Contenu extends StatelessWidget {
  final Intervention i;
  const _Contenu(this.i);

  @override
  Widget build(BuildContext context) {
    final textes = Theme.of(context).textTheme;
    final couleur = CouleursBornier.de(context).domaine(i.domaine);
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
      children: [
        Text(i.site, style: textes.headlineMedium),
        const SizedBox(height: 4),
        Text(
          '${i.type} en ${i.domaine.toLowerCase()}',
          style: textes.bodyLarge?.copyWith(
            color: couleur,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 20),
        LigneFiche('Date', formaterDate(i.date)),
        LigneFiche('Statut', i.statut),
        LigneFiche('Durée', formaterMinutes(i.dureeMinutes)),
        const SizedBox(height: 24),
        _titre(textes, 'Description'),
        Text(i.description, style: textes.bodyLarge),
        if (i.calculLie != null) ...[
          const SizedBox(height: 24),
          _titre(textes, 'Calcul lié'),
          _CalculLie(i.calculLie!),
        ],
        const SizedBox(height: 24),
        _titre(textes, 'Matériel utilisé'),
        if (i.materiel.isEmpty)
          Text('Aucun matériel noté.', style: textes.bodyLarge)
        else
          for (final materiel in i.materiel)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Text(materiel, style: textes.bodyLarge),
            ),
      ],
    );
  }

  Widget _titre(TextTheme textes, String texte) => Padding(
    padding: const EdgeInsets.only(bottom: 6),
    child: Text(texte, style: textes.titleMedium),
  );
}

class _CalculLie extends StatelessWidget {
  final String texte;
  const _CalculLie(this.texte);

  @override
  Widget build(BuildContext context) {
    final couleurs = CouleursBornier.de(context);
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: couleurs.ecran,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        texte,
        style: TextStyle(
          color: couleurs.chiffres,
          fontSize: 16,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}

/// Une ligne « libellé, valeur » dans une fiche.
class LigneFiche extends StatelessWidget {
  final String libelle, valeur;
  const LigneFiche(this.libelle, this.valeur, {super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 11),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: theme.colorScheme.outlineVariant),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Text(
              libelle,
              style: theme.textTheme.bodyLarge?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Flexible(
            child: Text(
              valeur,
              textAlign: TextAlign.end,
              style: theme.textTheme.bodyLarge?.copyWith(
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
