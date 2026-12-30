import 'package:material_ui/material_ui.dart';

import '../../calculs/calculs.dart';
import '../../modeles/intervention.dart';
import '../../modeles/resultat_calcul.dart';
import '../page_calculateur.dart';

const _nomsBases = {2: 'Binaire', 10: 'Décimal', 16: 'Hexadécimal'};
const _exemples = {2: '1010', 10: '255', 16: 'FF'};

class EcranConvertisseurBases extends StatefulWidget {
  const EcranConvertisseurBases({super.key});

  @override
  State<EcranConvertisseurBases> createState() =>
      _EcranConvertisseurBasesState();
}

class _EcranConvertisseurBasesState extends State<EcranConvertisseurBases> {
  final _valeur = TextEditingController();
  int _base = 10;

  @override
  void dispose() {
    _valeur.dispose();
    super.dispose();
  }

  String? _valider(String? texte) {
    if (texte!.trim().isEmpty) return 'Saisissez une valeur.';
    try {
      convertirBase(texte, _base, _base);
      return null;
    } on FormatException catch (e) {
      return e.message;
    }
  }

  ResultatCalcul _calculer() {
    final autres = _nomsBases.keys.where((b) => b != _base).toList();
    final [premier, second] = [
      for (final base in autres) convertirBase(_valeur.text, _base, base),
    ];
    return ResultatCalcul(
      libelle: _nomsBases[autres[0]]!,
      valeur: premier,
      lignes: [LigneResultat(_nomsBases[autres[1]]!, second)],
      resume:
          '${_nomsBases[_base]} ${_valeur.text.trim().toUpperCase()} : '
          '${_nomsBases[autres[0]]!.toLowerCase()} $premier, '
          '${_nomsBases[autres[1]]!.toLowerCase()} $second',
    );
  }

  @override
  Widget build(BuildContext context) {
    return PageCalculateur(
      titre: 'Convertisseur de bases',
      domaine: domaineReseaux,
      formule: 'Un chiffre hexadécimal vaut quatre bits',
      calculer: _calculer,
      champs: [
        SegmentedButton<int>(
          showSelectedIcon: false,
          segments: [
            for (final MapEntry(:key, :value) in _nomsBases.entries)
              ButtonSegment(value: key, label: Text(value)),
          ],
          selected: {_base},
          onSelectionChanged: (choix) => setState(() => _base = choix.first),
        ),
        TextFormField(
          controller: _valeur,
          validator: _valider,
          keyboardType: _base == 16 ? TextInputType.text : TextInputType.number,
          textCapitalization: TextCapitalization.characters,
          autocorrect: false,
          decoration: InputDecoration(
            labelText: 'Valeur en base $_base',
            hintText: 'ex. ${_exemples[_base]}',
          ),
        ),
      ],
    );
  }
}
