import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../modeles/intervention.dart';
import '../theme/couleurs.dart';
import '../theme/theme.dart';

/// Un module du bornier : un domaine et l'écran qu'il ouvre.
class Borne {
  final String domaine, detail;
  final VoidCallback surAppui;
  const Borne(this.domaine, this.detail, this.surAppui);
}

/// Bornier sur rail, élément central de l'accueil. Chaque module porte la
/// couleur de fil de son domaine.
class BornierDomaines extends StatelessWidget {
  final List<Borne> bornes;
  const BornierDomaines({super.key, required this.bornes});

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        const Positioned(left: 0, right: 0, child: _Rail()),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: Row(
            children: [
              for (final borne in bornes) Expanded(child: _Module(borne)),
            ],
          ),
        ),
      ],
    );
  }
}

/// Le rail métallique qui traverse l'écran derrière les modules.
class _Rail extends StatelessWidget {
  const _Rail();

  @override
  Widget build(BuildContext context) {
    final couleurs = Theme.of(context).colorScheme;
    return Container(
      height: 56,
      decoration: BoxDecoration(
        color: couleurs.outlineVariant,
        border: Border.symmetric(
          horizontal: BorderSide(color: couleurs.outline, width: 3),
        ),
      ),
    );
  }
}

class _Module extends StatelessWidget {
  final Borne borne;
  const _Module(this.borne);

  @override
  Widget build(BuildContext context) {
    final fil = couleurFil(borne.domaine);
    return Column(
      children: [
        _Fil(couleur: fil),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 2),
          child: Material(
            color: fil,
            borderRadius: BorderRadius.circular(4),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: borne.surAppui,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 6,
                  vertical: 14,
                ),
                child: _contenu(),
              ),
            ),
          ),
        ),
        _Fil(couleur: fil),
      ],
    );
  }

  Widget _contenu() {
    return Column(
      children: [
        // Occupe toute la largeur : les trois modules ont la même taille.
        const SizedBox(width: double.infinity),
        const _Vis(angle: pi / 5),
        const SizedBox(height: 14),
        Icon(_iconeDomaine(borne.domaine), color: Colors.white, size: 30),
        const SizedBox(height: 6),
        // Le nom rétrécit si l'utilisateur a choisi une grande police.
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            borne.domaine,
            style: const TextStyle(
              color: Colors.white,
              fontFamily: policeTitres,
              fontWeight: FontWeight.w700,
              fontSize: 20,
            ),
          ),
        ),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            borne.detail,
            style: const TextStyle(color: Colors.white, fontSize: 14),
          ),
        ),
        const SizedBox(height: 14),
        const _Vis(angle: -pi / 7),
      ],
    );
  }
}

IconData _iconeDomaine(String domaine) => switch (domaine) {
  domaineElectronique => Icons.memory,
  domaineReseaux => Icons.lan_outlined,
  _ => Icons.cell_tower,
};

class _Fil extends StatelessWidget {
  final Color couleur;
  const _Fil({required this.couleur});

  @override
  Widget build(BuildContext context) {
    return Container(width: 9, height: 22, color: couleur);
  }
}

class _Vis extends StatelessWidget {
  final double angle;
  const _Vis({required this.angle});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 24,
      height: 24,
      alignment: Alignment.center,
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        color: Color(0xFFD5DBDF),
      ),
      child: Transform.rotate(
        angle: angle,
        child: Container(width: 17, height: 3.5, color: Palette.encre),
      ),
    );
  }
}
