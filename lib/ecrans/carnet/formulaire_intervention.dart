import 'package:material_ui/material_ui.dart';

import '../../calculs/formatage.dart';
import '../../composants/cadre_page.dart';
import '../../donnees/acces_donnees.dart';
import '../../donnees/carnet.dart';
import '../../modeles/intervention.dart';
import 'champ_materiel.dart';

/// Ouvre le formulaire, puis confirme l'enregistrement par un message.
Future<void> ouvrirFormulaire(
  BuildContext context, {
  Intervention? intervention,
  String? domaine,
  String? calculLie,
}) async {
  final messages = ScaffoldMessenger.of(context);
  final enregistree = await Navigator.push<bool>(
    context,
    MaterialPageRoute(
      builder: (_) => FormulaireIntervention(
        intervention: intervention,
        domaine: domaine,
        calculLie: calculLie,
      ),
    ),
  );
  if (enregistree ?? false) {
    messages.showSnackBar(
      const SnackBar(content: Text('Intervention enregistrée dans le carnet')),
    );
  }
}

/// Formulaire d'ajout, ou de modification si [intervention] est donnée.
class FormulaireIntervention extends StatefulWidget {
  final Intervention? intervention;
  final String? domaine, calculLie;

  const FormulaireIntervention({
    super.key,
    this.intervention,
    this.domaine,
    this.calculLie,
  });

  @override
  State<FormulaireIntervention> createState() => _FormulaireInterventionState();
}

class _FormulaireInterventionState extends State<FormulaireIntervention> {
  final _cle = GlobalKey<FormState>();
  late final Intervention? _origine = widget.intervention;

  late final _site = TextEditingController(text: _origine?.site);
  late final _description = TextEditingController(text: _origine?.description);
  late final _duree = TextEditingController(
    text: _origine?.dureeMinutes.toString(),
  );
  late final _calculLie = TextEditingController(
    text: _origine?.calculLie ?? widget.calculLie,
  );

  late DateTime _date = _origine?.date ?? DateUtils.dateOnly(DateTime.now());
  late String _domaine = _origine?.domaine ?? widget.domaine ?? domaines.first;
  late String _type = _origine?.type ?? typesIntervention.first;
  late String _statut = _origine?.statut ?? statuts.first;
  late final List<String> _materiel = [...?_origine?.materiel];

  bool _modifie = false;

  @override
  void dispose() {
    for (final controleur in [_site, _description, _duree, _calculLie]) {
      controleur.dispose();
    }
    super.dispose();
  }

  Future<void> _enregistrer() async {
    if (!_cle.currentState!.validate()) return;
    final calcul = _calculLie.text.trim();
    await AccesDonnees.de(context).carnet.enregistrer(
      Intervention(
        id: _origine?.id ?? Carnet.nouvelIdentifiant(),
        date: _date,
        site: _site.text.trim(),
        domaine: _domaine,
        type: _type,
        description: _description.text.trim(),
        statut: _statut,
        dureeMinutes: int.parse(_duree.text.trim()),
        materiel: _materiel,
        calculLie: calcul.isEmpty ? null : calcul,
      ),
    );
    if (mounted) Navigator.pop(context, true);
  }

  Future<void> _quitter() async {
    final abandonner = await confirmer(
      context,
      titre: 'Quitter sans enregistrer ?',
      texte: 'Les informations saisies seront perdues.',
      action: 'Quitter',
    );
    if (abandonner && mounted) Navigator.pop(context, false);
  }

  /// Modifie une valeur et retient que le formulaire a changé.
  void _changer(VoidCallback changement) {
    setState(() {
      changement();
      _modifie = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_modifie,
      onPopInvokedWithResult: (parti, _) {
        if (!parti) _quitter();
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            _origine == null
                ? 'Nouvelle intervention'
                : 'Modifier l\'intervention',
          ),
        ),
        body: CadrePage(
          child: Form(
            key: _cle,
            onChanged: () => setState(() => _modifie = true),
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 16,
                children: [
                  ..._champsMission(),
                  ..._champsTravail(),
                  FilledButton(
                    onPressed: _enregistrer,
                    child: const Text('Enregistrer l\'intervention'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// Où, quand et de quel type.
  List<Widget> _champsMission() {
    return [
      TextFormField(
        controller: _site,
        textCapitalization: TextCapitalization.sentences,
        decoration: const InputDecoration(labelText: 'Client ou lieu'),
        validator: (texte) =>
            texte!.trim().isEmpty ? 'Indiquez le client ou le lieu.' : null,
      ),
      _ChampDate(date: _date, surChoix: (date) => _changer(() => _date = date)),
      _ChampListe(
        libelle: 'Domaine',
        valeur: _domaine,
        choix: domaines,
        surChoix: (v) => _domaine = v,
      ),
      _ChampListe(
        libelle: 'Type',
        valeur: _type,
        choix: typesIntervention,
        surChoix: (v) => _type = v,
      ),
      _ChampListe(
        libelle: 'Statut',
        valeur: _statut,
        choix: statuts,
        surChoix: (v) => _statut = v,
      ),
    ];
  }

  /// Ce qui a été fait, avec quoi et en combien de temps.
  List<Widget> _champsTravail() {
    return [
      TextFormField(
        controller: _description,
        minLines: 3,
        maxLines: 6,
        textCapitalization: TextCapitalization.sentences,
        decoration: const InputDecoration(
          labelText: 'Description du travail',
          helperText: '10 caractères au minimum',
          alignLabelWithHint: true,
        ),
        validator: (texte) => texte!.trim().length < 10
            ? 'Décrivez le travail en 10 caractères au minimum.'
            : null,
      ),
      TextFormField(
        controller: _duree,
        keyboardType: TextInputType.number,
        decoration: const InputDecoration(
          labelText: 'Durée',
          suffixText: 'min',
          hintText: 'ex. 90',
        ),
        validator: (texte) {
          final minutes = int.tryParse(texte!.trim());
          return minutes == null || minutes <= 0
              ? 'Saisissez un nombre entier de minutes, supérieur à 0.'
              : null;
        },
      ),
      ChampMateriel(materiel: _materiel, surChangement: () => _changer(() {})),
      TextFormField(
        controller: _calculLie,
        minLines: 1,
        maxLines: 4,
        decoration: const InputDecoration(
          labelText: 'Calcul lié (facultatif)',
          helperText: 'Rempli tout seul depuis un calculateur',
        ),
      ),
    ];
  }
}

class _ChampDate extends StatelessWidget {
  final DateTime date;
  final ValueChanged<DateTime> surChoix;
  const _ChampDate({required this.date, required this.surChoix});

  Future<void> _choisir(BuildContext context) async {
    final choisie = await showDatePicker(
      context: context,
      initialDate: date,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (choisie != null) surChoix(choisie);
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      child: InkWell(
        onTap: () => _choisir(context),
        child: InputDecorator(
          decoration: const InputDecoration(
            labelText: 'Date',
            suffixIcon: Icon(Icons.calendar_month_outlined),
          ),
          child: Text(formaterDate(date), style: const TextStyle(fontSize: 16)),
        ),
      ),
    );
  }
}

class _ChampListe extends StatelessWidget {
  final String libelle, valeur;
  final List<String> choix;
  final ValueChanged<String> surChoix;

  const _ChampListe({
    required this.libelle,
    required this.valeur,
    required this.choix,
    required this.surChoix,
  });

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<String>(
      isExpanded: true,
      initialValue: valeur,
      decoration: InputDecoration(labelText: libelle),
      validator: (v) => v == null ? 'Choisissez une valeur.' : null,
      items: [
        for (final texte in choix)
          DropdownMenuItem(value: texte, child: Text(texte)),
      ],
      onChanged: (v) => surChoix(v!),
    );
  }
}
