import 'package:material_ui/material_ui.dart';

import '../calculs/formatage.dart';
import '../composants/cadre_page.dart';
import '../composants/menu_lateral.dart';
import '../donnees/acces_donnees.dart';
import '../donnees/configuration.dart';
import '../donnees/reglages.dart';

class EcranReglages extends StatelessWidget {
  const EcranReglages({super.key});

  Future<void> _effacer(BuildContext context) async {
    final donnees = AccesDonnees.de(context);
    final messages = ScaffoldMessenger.of(context);
    final confirme = await confirmer(
      context,
      titre: 'Effacer toutes les données ?',
      texte:
          'Le carnet, les favoris et le catalogue enregistré seront supprimés '
          'de ce téléphone. Cette action est définitive.',
      action: 'Tout effacer',
    );
    if (!confirme) return;
    await donnees.stockage.effacerDonnees();
    donnees.carnet.recharger();
    donnees.catalogue.recharger();
    messages.showSnackBar(const SnackBar(content: Text('Données effacées')));
  }

  @override
  Widget build(BuildContext context) {
    final reglages = AccesDonnees.de(context).reglages;
    return Scaffold(
      appBar: AppBar(title: const Text('Réglages')),
      drawer: const MenuLateral(zoneActive: Zone.reglages),
      body: CadrePage(
        child: ListenableBuilder(
          listenable: reglages,
          builder: (context, _) => ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
            children: [
              _ChampTechnicien(reglages),
              const SizedBox(height: 28),
              ..._affichage(context, reglages),
              const SizedBox(height: 28),
              _ChampUrl(reglages),
              const SizedBox(height: 28),
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  foregroundColor: Theme.of(context).colorScheme.error,
                ),
                icon: const Icon(Icons.delete_outline),
                label: const Text('Effacer les données'),
                onPressed: () => _effacer(context),
              ),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _affichage(BuildContext context, Reglages reglages) {
    final titre = Theme.of(context).textTheme.titleMedium;
    final apercu = formaterNombre(3.14159265, reglages.decimales);
    return [
      Text('Thème', style: titre),
      const SizedBox(height: 8),
      SizedBox(
        width: double.infinity,
        child: SegmentedButton<ChoixTheme>(
          showSelectedIcon: false,
          segments: [
            for (final choix in ChoixTheme.values)
              ButtonSegment(value: choix, label: Text(choix.libelle)),
          ],
          selected: {reglages.theme},
          onSelectionChanged: (choix) => reglages.theme = choix.first,
        ),
      ),
      const SizedBox(height: 28),
      Text('Décimales affichées : ${reglages.decimales}', style: titre),
      Slider(
        value: reglages.decimales.toDouble(),
        max: Reglages.maxDecimales.toDouble(),
        divisions: Reglages.maxDecimales,
        label: '${reglages.decimales}',
        onChanged: (valeur) => reglages.decimales = valeur.round(),
      ),
      Text('Exemple : π s\'affiche $apercu'),
    ];
  }
}

class _ChampTechnicien extends StatelessWidget {
  final Reglages reglages;
  const _ChampTechnicien(this.reglages);

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      initialValue: reglages.technicien,
      maxLength: 30,
      textCapitalization: TextCapitalization.words,
      onChanged: (nom) => reglages.technicien = nom,
      decoration: const InputDecoration(
        labelText: 'Nom du technicien',
        helperText: 'Affiché en haut de l\'accueil',
      ),
    );
  }
}

class _ChampUrl extends StatefulWidget {
  final Reglages reglages;
  const _ChampUrl(this.reglages);

  @override
  State<_ChampUrl> createState() => _ChampUrlState();
}

class _ChampUrlState extends State<_ChampUrl> {
  late final _url = TextEditingController(text: widget.reglages.urlCatalogue);
  String? _erreur;

  @override
  void dispose() {
    _url.dispose();
    super.dispose();
  }

  void _enregistrer() {
    final adresse = Uri.tryParse(_url.text.trim());
    final valide =
        adresse != null && adresse.isScheme('https') && adresse.host.isNotEmpty;
    setState(() {
      _erreur = valide
          ? null
          : 'Saisissez une adresse complète qui commence par https://';
    });
    if (!valide) return;
    FocusScope.of(context).unfocus();
    widget.reglages.urlCatalogue = _url.text;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Adresse du catalogue enregistrée')),
    );
  }

  void _retablir() {
    _url.text = urlCatalogueParDefaut;
    _enregistrer();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextField(
          controller: _url,
          keyboardType: TextInputType.url,
          autocorrect: false,
          minLines: 1,
          maxLines: 3,
          decoration: InputDecoration(
            labelText: 'Adresse du catalogue',
            errorText: _erreur,
          ),
        ),
        const SizedBox(height: 4),
        Wrap(
          spacing: 8,
          children: [
            TextButton(
              onPressed: _enregistrer,
              child: const Text('Enregistrer l\'adresse'),
            ),
            TextButton(
              onPressed: _retablir,
              child: const Text('Rétablir l\'adresse d\'origine'),
            ),
          ],
        ),
      ],
    );
  }
}
