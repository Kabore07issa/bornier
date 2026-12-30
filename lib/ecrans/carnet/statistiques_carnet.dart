import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../../calculs/calculs.dart';
import '../../composants/cadre_page.dart';
import '../../donnees/acces_donnees.dart';
import '../../theme/couleurs.dart';
import 'detail_intervention.dart';

class EcranStatistiques extends StatelessWidget {
  const EcranStatistiques({super.key});

  @override
  Widget build(BuildContext context) {
    final donnees = AccesDonnees.de(context);
    final stats = calculerStatistiques(donnees.carnet.interventions);
    final pourcentage = formaterNombre(
      stats.pourcentageTerminees,
      donnees.reglages.decimales,
    );
    final titre = Theme.of(context).textTheme.titleMedium;
    return Scaffold(
      appBar: AppBar(title: const Text('Statistiques du carnet')),
      body: CadrePage(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
          children: [
            Text('Interventions par domaine', style: titre),
            const SizedBox(height: 12),
            _Barres(stats.parDomaine),
            const SizedBox(height: 28),
            Text('Avancement', style: titre),
            const SizedBox(height: 12),
            _Barre(
              libelle: 'Terminées',
              valeur: '$pourcentage %',
              proportion: stats.pourcentageTerminees / 100,
              couleur: CouleursBornier.de(context).favorable,
            ),
            const SizedBox(height: 16),
            LigneFiche('Interventions', '${stats.total}'),
            LigneFiche('Terminées', '${stats.terminees}'),
            LigneFiche(
              'Durée totale',
              formaterMinutes(stats.dureeTotaleMinutes),
            ),
          ],
        ),
      ),
    );
  }
}

class _Barres extends StatelessWidget {
  final Map<String, int> parDomaine;
  const _Barres(this.parDomaine);

  @override
  Widget build(BuildContext context) {
    final plusGrand = max(1, parDomaine.values.reduce(max));
    return Column(
      children: [
        for (final MapEntry(key: domaine, value: nombre) in parDomaine.entries)
          _Barre(
            libelle: domaine,
            valeur: '$nombre',
            proportion: nombre / plusGrand,
            couleur: CouleursBornier.de(context).domaine(domaine),
          ),
      ],
    );
  }
}

/// Une barre horizontale avec son libellé et sa valeur écrite.
class _Barre extends StatelessWidget {
  final String libelle, valeur;
  final double proportion;
  final Color couleur;

  const _Barre({
    required this.libelle,
    required this.valeur,
    required this.proportion,
    required this.couleur,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final sansAnimation = MediaQuery.disableAnimationsOf(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(child: Text(libelle, style: theme.textTheme.bodyLarge)),
              Text(valeur, style: theme.textTheme.titleMedium),
            ],
          ),
          const SizedBox(height: 4),
          // Les barres grandissent ensemble : l'œil compare leurs longueurs.
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: proportion),
            duration: Duration(milliseconds: sansAnimation ? 0 : 450),
            curve: Curves.easeOutCubic,
            builder: (_, valeurAnimee, _) => CustomPaint(
              size: const Size(double.infinity, 16),
              painter: _PeintreBarre(
                proportion: valeurAnimee,
                couleur: couleur,
                fond: theme.colorScheme.outlineVariant,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PeintreBarre extends CustomPainter {
  final double proportion;
  final Color couleur, fond;

  const _PeintreBarre({
    required this.proportion,
    required this.couleur,
    required this.fond,
  });

  @override
  void paint(Canvas canvas, Size size) {
    void dessiner(double largeur, Color teinte) {
      final forme = RRect.fromRectAndRadius(
        Offset.zero & Size(largeur, size.height),
        const Radius.circular(3),
      );
      canvas.drawRRect(forme, Paint()..color = teinte);
    }

    dessiner(size.width, fond);
    if (proportion > 0) dessiner(size.width * proportion, couleur);
  }

  @override
  bool shouldRepaint(_PeintreBarre ancien) {
    return ancien.proportion != proportion ||
        ancien.couleur != couleur ||
        ancien.fond != fond;
  }
}
