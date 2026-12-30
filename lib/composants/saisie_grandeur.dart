import 'package:material_ui/material_ui.dart';

import '../calculs/formatage.dart';

/// Valeurs acceptées par un champ.
enum Bornes {
  strictementPositif('Saisissez une valeur supérieure à 0.'),
  positifOuNul('Saisissez une valeur positive ou nulle.'),
  toutes('');

  final String message;
  const Bornes(this.message);

  bool acceptent(double valeur) => switch (this) {
    strictementPositif => valeur > 0,
    positifOuNul => valeur >= 0,
    toutes => true,
  };
}

const unitesResistance = {'Ω': 1.0, 'kΩ': 1e3, 'MΩ': 1e6};
const unitesCourant = {'mA': 1e-3, 'A': 1.0};
const unitesCapacite = {'pF': 1e-12, 'nF': 1e-9, 'µF': 1e-6};

/// Le texte saisi et l'unité choisie pour une grandeur physique.
class SaisieGrandeur {
  final TextEditingController texte = TextEditingController();

  /// Unités proposées, avec leur facteur vers l'unité de base.
  final Map<String, double> unites;
  String unite;

  SaisieGrandeur(this.unites, {String? unite})
    : unite = unite ?? unites.keys.first;

  SaisieGrandeur.uneUnite(String unite) : this({unite: 1});

  /// Valeur dans l'unité de base (ohms, ampères, farads…).
  double get valeur => lireNombre(texte.text) * unites[unite]!;

  void dispose() => texte.dispose();
}

/// Champ de saisie d'un nombre, avec son unité et sa validation.
class ChampGrandeur extends StatelessWidget {
  final SaisieGrandeur saisie;
  final String libelle, exemple;
  final String? aide;
  final Bornes bornes;

  const ChampGrandeur({
    super.key,
    required this.saisie,
    required this.libelle,
    required this.exemple,
    this.aide,
    this.bornes = Bornes.strictementPositif,
  });

  String? _valider(String? texte) {
    try {
      return bornes.acceptent(lireNombre(texte!)) ? null : bornes.message;
    } on FormatException catch (e) {
      return e.message;
    }
  }

  @override
  Widget build(BuildContext context) {
    final uniteUnique = saisie.unites.length == 1;
    final champ = TextFormField(
      controller: saisie.texte,
      validator: _valider,
      keyboardType: const TextInputType.numberWithOptions(
        decimal: true,
        signed: true,
      ),
      textInputAction: TextInputAction.next,
      decoration: InputDecoration(
        labelText: libelle,
        hintText: 'ex. $exemple',
        helperText: aide,
        suffixText: uniteUnique ? saisie.unite : null,
      ),
    );
    if (uniteUnique) return champ;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: champ),
        const SizedBox(width: 8),
        SizedBox(width: 104, child: _choixUnite()),
      ],
    );
  }

  Widget _choixUnite() {
    return DropdownButtonFormField<String>(
      isExpanded: true,
      initialValue: saisie.unite,
      decoration: const InputDecoration(labelText: 'Unité'),
      items: [
        for (final unite in saisie.unites.keys)
          DropdownMenuItem(value: unite, child: Text(unite)),
      ],
      onChanged: (unite) => saisie.unite = unite!,
    );
  }
}
