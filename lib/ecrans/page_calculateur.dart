import 'package:material_ui/material_ui.dart';

import '../composants/afficheur.dart';
import '../composants/cadre_page.dart';
import '../modeles/resultat_calcul.dart';
import '../theme/couleurs.dart';
import 'carnet/formulaire_intervention.dart';

/// Structure commune aux calculateurs : un formulaire, un afficheur et le
/// bouton « Enregistrer dans le carnet ».
///
/// Chaque outil fournit ses champs et une fonction [calculer] qui appelle le
/// noyau de `lib/calculs/`. Les exceptions du noyau sont traduites ici en
/// messages lisibles.
class PageCalculateur extends StatefulWidget {
  final String titre, domaine, formule;
  final List<Widget> champs;
  final ResultatCalcul Function() calculer;

  /// Contenu affiché sous le résultat, par exemple une liste détaillée.
  final Widget Function()? complement;

  /// Vrai si les champs ont toujours une valeur : le calcul se fait seul.
  final bool calculImmediat;

  const PageCalculateur({
    super.key,
    required this.titre,
    required this.domaine,
    required this.formule,
    required this.champs,
    required this.calculer,
    this.complement,
    this.calculImmediat = false,
  });

  @override
  State<PageCalculateur> createState() => _PageCalculateurState();
}

class _PageCalculateurState extends State<PageCalculateur> {
  final _cleFormulaire = GlobalKey<FormState>();
  ResultatCalcul? _resultat;
  String? _erreur;
  late bool _dejaCalcule = widget.calculImmediat;

  @override
  void initState() {
    super.initState();
    _planifierRecalcul();
  }

  @override
  void didUpdateWidget(PageCalculateur ancien) {
    super.didUpdateWidget(ancien);
    _planifierRecalcul();
  }

  /// Après un premier calcul, le résultat suit chaque modification. On attend
  /// la fin de l'image en cours : tous les champs ont alors leur valeur.
  void _planifierRecalcul() {
    if (!_dejaCalcule) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _calculer();
    });
  }

  void _calculer() {
    _dejaCalcule = true;
    ResultatCalcul? resultat;
    String? erreur;
    if (_cleFormulaire.currentState!.validate()) {
      try {
        resultat = widget.calculer();
      } on ArgumentError catch (e) {
        erreur = '${e.message}';
      } on FormatException catch (e) {
        erreur = e.message;
      }
    }
    setState(() {
      _resultat = resultat;
      _erreur = erreur;
    });
  }

  void _toucherCalculer() {
    FocusScope.of(context).unfocus();
    _calculer();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.titre)),
      body: CadrePage(
        largeurMax: 1040,
        child: LayoutBuilder(
          builder: (context, contraintes) {
            final deuxColonnes = contraintes.maxWidth >= 760;
            return SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
              child: deuxColonnes
                  ? Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(child: _formulaire()),
                        const SizedBox(width: 24),
                        Expanded(child: _sortie()),
                      ],
                    )
                  : Column(
                      children: [
                        _formulaire(),
                        const SizedBox(height: 16),
                        _sortie(),
                      ],
                    ),
            );
          },
        ),
      ),
    );
  }

  Widget _formulaire() {
    final couleur = CouleursBornier.de(context).domaine(widget.domaine);
    return Form(
      key: _cleFormulaire,
      onChanged: _planifierRecalcul,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            widget.formule,
            style: TextStyle(
              color: couleur,
              fontSize: 16,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 20),
          for (final champ in widget.champs) ...[
            champ,
            const SizedBox(height: 16),
          ],
          if (!widget.calculImmediat)
            FilledButton(
              onPressed: _toucherCalculer,
              child: const Text('Calculer'),
            ),
        ],
      ),
    );
  }

  Widget _sortie() {
    final resultat = _resultat;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Afficheur(resultat: resultat, erreur: _erreur),
        if (resultat != null) ...[
          if (widget.complement != null) ...[
            const SizedBox(height: 16),
            widget.complement!(),
          ],
          const SizedBox(height: 16),
          OutlinedButton.icon(
            icon: const Icon(Icons.assignment_add),
            label: const Text('Enregistrer dans le carnet'),
            onPressed: () => ouvrirFormulaire(
              context,
              domaine: widget.domaine,
              calculLie: resultat.resume,
            ),
          ),
        ],
      ],
    );
  }
}
