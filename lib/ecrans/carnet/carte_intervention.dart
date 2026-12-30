import 'package:material_ui/material_ui.dart';

import '../../calculs/formatage.dart';
import '../../modeles/intervention.dart';
import '../../theme/couleurs.dart';
import 'detail_intervention.dart';

IconData iconeStatut(String statut) => switch (statut) {
  'Planifiée' => Icons.event_outlined,
  'En cours' => Icons.timelapse,
  _ => Icons.check_circle_outline,
};

/// Une intervention dans la liste du carnet.
class CarteIntervention extends StatelessWidget {
  final Intervention intervention;
  const CarteIntervention({super.key, required this.intervention});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: theme.colorScheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(6),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute<void>(
              builder: (_) => EcranDetailIntervention(id: intervention.id),
            ),
          ),
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(width: 6, color: couleurFil(intervention.domaine)),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: _contenu(theme),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _contenu(ThemeData theme) {
    final discret = theme.textTheme.bodyMedium?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(intervention.site, style: theme.textTheme.titleMedium),
        const SizedBox(height: 2),
        Text(
          intervention.description,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Icon(
              iconeStatut(intervention.statut),
              size: 18,
              color: theme.colorScheme.onSurfaceVariant,
            ),
            const SizedBox(width: 6),
            Expanded(child: Text(intervention.statut, style: discret)),
            Text(formaterDate(intervention.date), style: discret),
          ],
        ),
      ],
    );
  }
}
