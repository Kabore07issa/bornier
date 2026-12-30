import 'package:material_ui/material_ui.dart';

import '../../calculs/calculs.dart';
import '../../composants/resistance_dessinee.dart';
import '../../modeles/intervention.dart';
import '../../modeles/resultat_calcul.dart';
import '../../theme/couleurs.dart';
import '../page_calculateur.dart';

class EcranCodeCouleurs extends StatefulWidget {
  const EcranCodeCouleurs({super.key});

  @override
  State<EcranCodeCouleurs> createState() => _EcranCodeCouleursState();
}

class _EcranCodeCouleursState extends State<EcranCodeCouleurs> {
  // Chaque mode garde ses propres bandes quand on passe de 4 à 5.
  final _quatreBandes = ['jaune', 'violet', 'rouge', 'or'];
  final _cinqBandes = ['marron', 'noir', 'noir', 'rouge', 'marron'];
  bool _modeCinq = false;

  List<String> get _bandes => _modeCinq ? _cinqBandes : _quatreBandes;

  ResultatCalcul _calculer() {
    final r = decoderResistance(_bandes);
    final valeur = formaterOhms(r.ohms);
    final tolerance = '± ${formaterCompact(r.tolerance)} %';
    return ResultatCalcul(
      libelle: 'Valeur de la résistance',
      valeur: valeur,
      lignes: [LigneResultat('Tolérance', tolerance)],
      resume: 'Résistance ${_bandes.join('-')} : $valeur $tolerance',
    );
  }

  @override
  Widget build(BuildContext context) {
    return PageCalculateur(
      titre: 'Code des couleurs',
      domaine: domaineElectronique,
      formule: 'Placez la bande isolée à droite, puis lisez de gauche à droite',
      calculImmediat: true,
      calculer: _calculer,
      champs: [
        SegmentedButton<bool>(
          segments: const [
            ButtonSegment(value: false, label: Text('4 bandes')),
            ButtonSegment(value: true, label: Text('5 bandes')),
          ],
          selected: {_modeCinq},
          onSelectionChanged: (choix) => setState(() {
            _modeCinq = choix.first;
          }),
        ),
        ResistanceDessinee(bandes: _bandes),
        for (var rang = 0; rang < _bandes.length; rang++) _liste(rang),
      ],
    );
  }

  Widget _liste(int rang) {
    final (libelle, couleurs) = switch (_bandes.length - rang) {
      1 => ('Tolérance', tolerances.keys.toList()),
      2 => ('Multiplicateur', couleursMultiplicateurs),
      _ => ('Chiffre ${rang + 1}', couleursChiffres),
    };
    return DropdownButtonFormField<String>(
      // La clé change avec le mode : la liste repart de la bonne couleur.
      isExpanded: true,
      key: ValueKey('$_modeCinq-$rang'),
      initialValue: _bandes[rang],
      decoration: InputDecoration(labelText: libelle),
      items: [
        for (final couleur in couleurs)
          DropdownMenuItem(value: couleur, child: _Pastille(couleur)),
      ],
      onChanged: (couleur) => setState(() => _bandes[rang] = couleur!),
    );
  }
}

/// Une couleur dans une liste déroulante : échantillon et nom.
class _Pastille extends StatelessWidget {
  final String couleur;
  const _Pastille(this.couleur);

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 34,
          height: 22,
          decoration: BoxDecoration(
            color: couleursBandes[couleur],
            border: Border.all(color: Theme.of(context).colorScheme.outline),
            borderRadius: BorderRadius.circular(3),
          ),
        ),
        const SizedBox(width: 12),
        Text(couleur),
      ],
    );
  }
}
