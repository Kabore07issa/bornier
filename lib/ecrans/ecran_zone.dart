import 'package:material_ui/material_ui.dart';

import '../composants/cadre_page.dart';
import '../composants/menu_lateral.dart';
import '../theme/couleurs.dart';

/// Un calculateur dans la liste de sa zone.
class Outil {
  final String titre, description;
  final IconData icone;
  final Widget ecran;
  const Outil(this.titre, this.description, this.icone, this.ecran);
}

/// Liste des outils d'un domaine.
class EcranZone extends StatelessWidget {
  final Zone zone;
  final List<Outil> outils;
  const EcranZone({super.key, required this.zone, required this.outils});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(zone.titre)),
      drawer: MenuLateral(zoneActive: zone),
      body: CadrePage(
        child: ListView.separated(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
          itemCount: outils.length,
          separatorBuilder: (_, _) => const SizedBox(height: 10),
          itemBuilder: (_, rang) =>
              _CarteOutil(outil: outils[rang], domaine: zone.titre),
        ),
      ),
    );
  }
}

class _CarteOutil extends StatelessWidget {
  final Outil outil;
  final String domaine;
  const _CarteOutil({required this.outil, required this.domaine});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Material(
      color: theme.colorScheme.surfaceContainerLowest,
      borderRadius: BorderRadius.circular(6),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute<void>(builder: (_) => outil.ecran),
        ),
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // La couleur du fil rappelle le domaine de l'outil.
              Container(
                width: 52,
                color: couleurFil(domaine),
                child: Icon(outil.icone, color: Colors.white),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(outil.titre, style: theme.textTheme.titleMedium),
                      const SizedBox(height: 2),
                      Text(
                        outil.description,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
