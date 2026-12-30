import 'package:material_ui/material_ui.dart';

import '../../calculs/calculs.dart';

/// Champ d'une adresse IPv4, vérifiée par le noyau de calcul.
class ChampAdresse extends StatelessWidget {
  final TextEditingController controleur;
  final String libelle, exemple;

  const ChampAdresse({
    super.key,
    required this.controleur,
    required this.libelle,
    required this.exemple,
  });

  String? _valider(String? texte) {
    try {
      ipVersEntier(texte!);
      return null;
    } on FormatException catch (e) {
      return e.message;
    }
  }

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controleur,
      validator: _valider,
      // Le pavé numérique avec point suffit pour une adresse.
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      decoration: InputDecoration(labelText: libelle, hintText: 'ex. $exemple'),
    );
  }
}

/// Liste des préfixes de /0 à /32 avec le masque correspondant.
class ChampPrefixe extends StatelessWidget {
  final int prefixe;
  final ValueChanged<int> surChoix;

  const ChampPrefixe({
    super.key,
    required this.prefixe,
    required this.surChoix,
  });

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<int>(
      isExpanded: true,
      initialValue: prefixe,
      decoration: const InputDecoration(labelText: 'Préfixe et masque'),
      menuMaxHeight: 360,
      items: [
        for (var p = 0; p <= 32; p++)
          DropdownMenuItem(
            value: p,
            child: Text('/$p   ${entierVersIp(masqueDepuisPrefixe(p))}'),
          ),
      ],
      onChanged: (p) => surChoix(p!),
    );
  }
}

/// Les 32 bits de l'adresse : la partie réseau est pleine, la partie hôte est
/// claire. On voit d'un coup d'œil où passe la limite du préfixe.
class BandeBits extends StatelessWidget {
  final String adresse;
  final int prefixe;
  const BandeBits({super.key, required this.adresse, required this.prefixe});

  @override
  Widget build(BuildContext context) {
    final octets = adresse.split('.');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('$prefixe bits pour le réseau, ${32 - prefixe} pour les hôtes'),
        const SizedBox(height: 8),
        for (final (rang, octet) in octets.indexed)
          Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Row(
              children: [
                SizedBox(
                  width: 44,
                  child: Text(octet, style: const TextStyle(fontSize: 16)),
                ),
                for (final (i, bit) in _bits(octet).indexed)
                  Expanded(
                    child: _Bit(
                      valeur: bit,
                      dansReseau: rang * 8 + i < prefixe,
                    ),
                  ),
              ],
            ),
          ),
      ],
    );
  }

  List<String> _bits(String octet) {
    return convertirBase(octet, 10, 2).padLeft(8, '0').split('');
  }
}

class _Bit extends StatelessWidget {
  final String valeur;
  final bool dansReseau;
  const _Bit({required this.valeur, required this.dansReseau});

  @override
  Widget build(BuildContext context) {
    final couleurs = Theme.of(context).colorScheme;
    return Container(
      height: 28,
      margin: const EdgeInsets.symmetric(horizontal: 1),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: dansReseau ? couleurs.primary : Colors.transparent,
        border: Border.all(
          color: dansReseau ? couleurs.primary : couleurs.outline,
        ),
      ),
      child: Text(
        valeur,
        style: TextStyle(
          color: dansReseau ? couleurs.onPrimary : couleurs.onSurface,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}
