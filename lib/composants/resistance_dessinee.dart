import 'package:material_ui/material_ui.dart';

import '../theme/couleurs.dart';

/// Résistance dont les bandes sont des Container aux couleurs réelles.
class ResistanceDessinee extends StatelessWidget {
  final List<String> bandes;
  const ResistanceDessinee({super.key, required this.bandes});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Résistance à bandes ${bandes.join(', ')}',
      child: SizedBox(
        height: 96,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Container(height: 6, color: const Color(0xFF9AA5AC)),
            FractionallySizedBox(widthFactor: 0.72, child: _corps()),
          ],
        ),
      ),
    );
  }

  Widget _corps() {
    return Container(
      height: 78,
      clipBehavior: Clip.antiAlias,
      padding: const EdgeInsets.symmetric(horizontal: 22),
      decoration: BoxDecoration(
        color: const Color(0xFFDCC79C),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: const Color(0xFF8C7A54)),
      ),
      child: Row(
        children: [
          for (final (rang, couleur) in bandes.indexed) ...[
            // La tolérance est à l'écart : c'est ce qui donne le sens de
            // lecture sur une vraie résistance.
            if (rang > 0) Spacer(flex: rang == bandes.length - 1 ? 3 : 1),
            _bande(couleur),
          ],
        ],
      ),
    );
  }

  Widget _bande(String couleur) {
    return Container(
      width: 18,
      decoration: BoxDecoration(
        color: couleursBandes[couleur],
        border: const Border.symmetric(
          vertical: BorderSide(color: Color(0x40000000)),
        ),
      ),
    );
  }
}
