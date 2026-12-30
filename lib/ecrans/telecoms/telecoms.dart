import 'package:material_ui/material_ui.dart';

import '../../composants/menu_lateral.dart';
import '../ecran_zone.dart';
import 'bilan_liaison.dart';
import 'convertisseur_dbm.dart';
import 'duree_transfert.dart';

const outilsTelecoms = [
  Outil(
    'Convertisseur dBm et mW',
    'Passer d\'une unité de puissance à l\'autre',
    Icons.swap_horiz,
    EcranConvertisseurDbm(),
  ),
  Outil(
    'Bilan de liaison radio',
    'Savoir si deux antennes peuvent communiquer',
    Icons.settings_input_antenna,
    EcranBilanLiaison(),
  ),
  Outil(
    'Durée de transfert',
    'Temps nécessaire pour envoyer un fichier',
    Icons.timer_outlined,
    EcranDureeTransfert(),
  ),
];

class EcranTelecoms extends StatelessWidget {
  const EcranTelecoms({super.key});

  @override
  Widget build(BuildContext context) {
    return const EcranZone(zone: Zone.telecoms, outils: outilsTelecoms);
  }
}
