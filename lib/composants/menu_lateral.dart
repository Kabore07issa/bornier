import 'package:material_ui/material_ui.dart';

import '../ecrans/carnet/liste_carnet.dart';
import '../ecrans/catalogue/liste_catalogue.dart';
import '../ecrans/electronique/electronique.dart';
import '../ecrans/reglages.dart';
import '../ecrans/reseaux/reseaux.dart';
import '../ecrans/telecoms/telecoms.dart';
import 'marque.dart';

/// Les six zones de l'application, dans l'ordre du menu.
enum Zone {
  electronique('Électronique', Icons.memory, EcranElectronique()),
  reseaux('Réseaux', Icons.lan_outlined, EcranReseaux()),
  telecoms('Télécoms', Icons.cell_tower, EcranTelecoms()),
  carnet('Carnet', Icons.assignment_outlined, EcranCarnet()),
  catalogue('Catalogue', Icons.inventory_2_outlined, EcranCatalogue()),
  reglages('Réglages', Icons.tune, EcranReglages());

  final String titre;
  final IconData icone;
  final Widget ecran;
  const Zone(this.titre, this.icone, this.ecran);
}

/// Ouvre une zone juste au-dessus de l'accueil. Le bouton retour d'Android
/// ramène donc toujours à l'accueil, quel que soit le chemin suivi.
void ouvrirZone(BuildContext context, Zone zone) {
  Navigator.pushAndRemoveUntil(
    context,
    MaterialPageRoute<void>(builder: (_) => zone.ecran),
    (route) => route.isFirst,
  );
}

class MenuLateral extends StatelessWidget {
  /// Zone affichée, ou null sur l'accueil.
  final Zone? zoneActive;
  const MenuLateral({super.key, this.zoneActive});

  void _choisir(BuildContext context, int rang) {
    if (rang == 0) {
      Navigator.popUntil(context, (route) => route.isFirst);
    } else {
      Navigator.pop(context);
      ouvrirZone(context, Zone.values[rang - 1]);
    }
  }

  @override
  Widget build(BuildContext context) {
    return NavigationDrawer(
      selectedIndex: zoneActive == null ? 0 : zoneActive!.index + 1,
      onDestinationSelected: (rang) => _choisir(context, rang),
      children: [
        const Padding(
          padding: EdgeInsets.fromLTRB(28, 24, 16, 20),
          child: Marque(),
        ),
        const NavigationDrawerDestination(
          icon: Icon(Icons.home_outlined),
          label: Text('Accueil'),
        ),
        for (final zone in Zone.values)
          NavigationDrawerDestination(
            icon: Icon(zone.icone),
            label: Text(zone.titre),
          ),
      ],
    );
  }
}
