import 'package:material_ui/material_ui.dart';

import '../../composants/menu_lateral.dart';
import '../ecran_zone.dart';
import 'circuit_rc.dart';
import 'code_couleurs.dart';
import 'diviseur_tension.dart';
import 'loi_ohm.dart';
import 'resistance_led.dart';
import 'section_cable.dart';

const outilsElectronique = [
  Outil(
    'Code des couleurs',
    'Lire la valeur d\'une résistance à 4 ou 5 bandes',
    Icons.palette_outlined,
    EcranCodeCouleurs(),
  ),
  Outil(
    'Loi d\'Ohm et puissance',
    'Trouver U, I ou R, et la puissance',
    Icons.bolt,
    EcranLoiOhm(),
  ),
  Outil(
    'Diviseur de tension',
    'Tension de sortie de deux résistances',
    Icons.call_split,
    EcranDiviseurTension(),
  ),
  Outil(
    'Résistance série d\'une LED',
    'Protéger une LED sur son alimentation',
    Icons.lightbulb_outline,
    EcranResistanceLed(),
  ),
  Outil(
    'Circuit RC',
    'Constante de temps et fréquence de coupure',
    Icons.show_chart,
    EcranCircuitRC(),
  ),
  Outil(
    'Section de câble',
    'Choisir un câble selon le courant et la longueur',
    Icons.cable,
    EcranSectionCable(),
  ),
];

class EcranElectronique extends StatelessWidget {
  const EcranElectronique({super.key});

  @override
  Widget build(BuildContext context) {
    return const EcranZone(zone: Zone.electronique, outils: outilsElectronique);
  }
}
