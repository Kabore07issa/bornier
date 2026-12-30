import 'package:material_ui/material_ui.dart';

import '../../donnees/acces_donnees.dart';
import '../../modeles/element_catalogue.dart';

/// Liste du matériel utilisé : saisie libre ou choix dans le catalogue.
class ChampMateriel extends StatefulWidget {
  /// Liste modifiée sur place par ce champ.
  final List<String> materiel;
  final VoidCallback surChangement;

  const ChampMateriel({
    super.key,
    required this.materiel,
    required this.surChangement,
  });

  @override
  State<ChampMateriel> createState() => _ChampMaterielState();
}

class _ChampMaterielState extends State<ChampMateriel> {
  final _saisie = TextEditingController();

  @override
  void dispose() {
    _saisie.dispose();
    super.dispose();
  }

  void _ajouter(String nom) {
    final propre = nom.trim();
    if (propre.isEmpty || widget.materiel.contains(propre)) return;
    widget.materiel.add(propre);
    widget.surChangement();
  }

  void _ajouterSaisie() {
    _ajouter(_saisie.text);
    _saisie.clear();
  }

  Future<void> _choisirDansCatalogue() async {
    final element = await showModalBottomSheet<ElementCatalogue>(
      context: context,
      showDragHandle: true,
      builder: (context) => ListView(
        children: [
          for (final element in AccesDonnees.de(context).catalogue.elements)
            ListTile(
              title: Text(element.nom),
              subtitle: Text(categories[element.categorie]!),
              onTap: () => Navigator.pop(context, element),
            ),
        ],
      ),
    );
    if (element != null) _ajouter(element.nom);
  }

  @override
  Widget build(BuildContext context) {
    final catalogueVide = AccesDonnees.de(context).catalogue.elements.isEmpty;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextField(
          controller: _saisie,
          textCapitalization: TextCapitalization.sentences,
          onSubmitted: (_) => _ajouterSaisie(),
          decoration: InputDecoration(
            labelText: 'Matériel utilisé',
            suffixIcon: IconButton(
              icon: const Icon(Icons.add),
              tooltip: 'Ajouter ce matériel',
              onPressed: _ajouterSaisie,
            ),
          ),
        ),
        Wrap(
          spacing: 8,
          children: [
            for (final nom in widget.materiel)
              InputChip(
                label: Text(nom),
                deleteButtonTooltipMessage: 'Retirer',
                onDeleted: () {
                  widget.materiel.remove(nom);
                  widget.surChangement();
                },
              ),
          ],
        ),
        if (!catalogueVide)
          TextButton.icon(
            icon: const Icon(Icons.inventory_2_outlined),
            label: const Text('Choisir dans le catalogue'),
            onPressed: _choisirDansCatalogue,
          ),
      ],
    );
  }
}
