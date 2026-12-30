import 'package:material_ui/material_ui.dart';

import '../theme/couleurs.dart';

/// Logo et nom de l'application : trois bornes, une par domaine.
class Marque extends StatelessWidget {
  const Marque({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.all(5),
          decoration: BoxDecoration(
            color: Palette.jauneTest,
            borderRadius: BorderRadius.circular(6),
          ),
          child: const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _Barrette(Palette.filElectronique),
              _Barrette(Palette.filReseaux),
              _Barrette(Palette.filTelecoms),
            ],
          ),
        ),
        const SizedBox(width: 12),
        Text('Bornier', style: Theme.of(context).textTheme.titleLarge),
      ],
    );
  }
}

class _Barrette extends StatelessWidget {
  final Color couleur;
  const _Barrette(this.couleur);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 7,
      height: 22,
      margin: const EdgeInsets.symmetric(horizontal: 1),
      alignment: const Alignment(0, -0.6),
      color: couleur,
      child: const CircleAvatar(radius: 2, backgroundColor: Colors.white),
    );
  }
}
