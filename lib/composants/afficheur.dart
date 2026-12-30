import 'package:material_ui/material_ui.dart';

import '../modeles/resultat_calcul.dart';
import '../theme/couleurs.dart';
import '../theme/theme.dart';

/// Panneau de résultat, inspiré de l'écran d'un multimètre.
class Afficheur extends StatelessWidget {
  final ResultatCalcul? resultat;
  final String? erreur;

  const Afficheur({super.key, this.resultat, this.erreur});

  @override
  Widget build(BuildContext context) {
    final couleurs = CouleursBornier.de(context);
    final sansAnimation = MediaQuery.disableAnimationsOf(context);
    return Semantics(
      liveRegion: true,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: couleurs.ecran,
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: couleurs.chiffres.withValues(alpha: 0.35)),
        ),
        // Le fondu signale que la valeur vient de changer.
        child: AnimatedSwitcher(
          duration: Duration(milliseconds: sansAnimation ? 0 : 180),
          layoutBuilder: (enfant, _) => enfant ?? const SizedBox.shrink(),
          child: _contenu(couleurs.chiffres),
        ),
      ),
    );
  }

  Widget _contenu(Color encre) {
    final resultat = this.resultat;
    if (erreur != null) {
      return _MessageAfficheur(
        icone: Icons.error_outline,
        texte: erreur!,
        encre: encre,
      );
    }
    if (resultat == null) {
      return _MessageAfficheur(
        icone: Icons.edit_outlined,
        texte: 'Remplissez les champs, puis touchez Calculer.',
        encre: encre,
      );
    }
    return _Mesure(
      key: ValueKey(resultat.resume),
      resultat: resultat,
      encre: encre,
    );
  }
}

class _MessageAfficheur extends StatelessWidget {
  final IconData icone;
  final String texte;
  final Color encre;

  const _MessageAfficheur({
    required this.icone,
    required this.texte,
    required this.encre,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      key: ValueKey(texte),
      children: [
        Icon(icone, color: encre),
        const SizedBox(width: 12),
        Expanded(
          child: Text(texte, style: TextStyle(color: encre, fontSize: 16)),
        ),
      ],
    );
  }
}

class _Mesure extends StatelessWidget {
  final ResultatCalcul resultat;
  final Color encre;

  const _Mesure({super.key, required this.resultat, required this.encre});

  @override
  Widget build(BuildContext context) {
    final verdict = resultat.verdict;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(resultat.libelle, style: TextStyle(color: encre, fontSize: 15)),
        // Une valeur longue rétrécit au lieu de passer à la ligne.
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(
            resultat.valeur,
            style: TextStyle(
              color: encre,
              fontFamily: policeTitres,
              fontSize: 44,
              fontWeight: FontWeight.w700,
              height: 1.2,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ),
        if (verdict != null) _LigneVerdict(verdict: verdict, encre: encre),
        for (final ligne in resultat.lignes)
          _LigneDetail(ligne: ligne, encre: encre),
      ],
    );
  }
}

class _LigneVerdict extends StatelessWidget {
  final Verdict verdict;
  final Color encre;

  const _LigneVerdict({required this.verdict, required this.encre});

  @override
  Widget build(BuildContext context) {
    final couleur = verdict.favorable
        ? CouleursBornier.de(context).favorable
        : Theme.of(context).colorScheme.error;
    return Padding(
      padding: const EdgeInsets.only(top: 4, bottom: 8),
      child: Row(
        children: [
          Icon(
            verdict.favorable ? Icons.check_circle : Icons.cancel,
            color: couleur,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              verdict.texte,
              style: TextStyle(
                color: encre,
                fontSize: 17,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LigneDetail extends StatelessWidget {
  final LigneResultat ligne;
  final Color encre;

  const _LigneDetail({required this.ligne, required this.encre});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: encre.withValues(alpha: 0.2))),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Text(
              ligne.libelle,
              style: TextStyle(color: encre, fontSize: 15),
            ),
          ),
          const SizedBox(width: 12),
          Flexible(
            child: Text(
              ligne.valeur,
              textAlign: TextAlign.end,
              style: TextStyle(
                color: encre,
                fontSize: 16,
                fontWeight: FontWeight.w700,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
