import 'package:material_ui/material_ui.dart';

import '../../composants/menu_lateral.dart';
import '../ecran_zone.dart';
import 'calculateur_ipv4.dart';
import 'convertisseur_bases.dart';
import 'decoupage.dart';

const outilsReseaux = [
  Outil(
    'Calculateur IPv4',
    'Masque, réseau, diffusion et plage d\'adresses',
    Icons.dns_outlined,
    EcranIPv4(),
  ),
  Outil(
    'Découpage en sous-réseaux',
    'Partager un réseau en parts égales',
    Icons.account_tree_outlined,
    EcranDecoupage(),
  ),
  Outil(
    'Convertisseur de bases',
    'Binaire, décimal et hexadécimal',
    Icons.swap_horiz,
    EcranConvertisseurBases(),
  ),
];

class EcranReseaux extends StatelessWidget {
  const EcranReseaux({super.key});

  @override
  Widget build(BuildContext context) {
    return const EcranZone(zone: Zone.reseaux, outils: outilsReseaux);
  }
}
