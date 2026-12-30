import 'package:material_ui/material_ui.dart';

import '../calculs/formatage.dart';
import '../composants/bornier_domaines.dart';
import '../composants/cadre_page.dart';
import '../composants/etat_catalogue.dart';
import '../composants/marque.dart';
import '../composants/menu_lateral.dart';
import '../donnees/acces_donnees.dart';
import '../modeles/intervention.dart';
import 'electronique/electronique.dart';
import 'reseaux/reseaux.dart';
import 'telecoms/telecoms.dart';

/// Point d'entrée : le bornier des trois domaines, puis les trois autres zones.
class EcranAccueil extends StatelessWidget {
  const EcranAccueil({super.key});

  @override
  Widget build(BuildContext context) {
    final donnees = AccesDonnees.de(context);
    return Scaffold(
      appBar: AppBar(title: const Marque()),
      drawer: const MenuLateral(),
      body: Column(
        children: [
          const BandeauHorsLigne(),
          Expanded(
            child: CadrePage(
              child: ListenableBuilder(
                listenable: Listenable.merge([
                  donnees.carnet,
                  donnees.catalogue,
                  donnees.reglages,
                ]),
                builder: (context, _) => ListView(
                  padding: const EdgeInsets.only(top: 12, bottom: 32),
                  children: [
                    _EnTete(technicien: donnees.reglages.technicien),
                    const SizedBox(height: 20),
                    BornierDomaines(bornes: _bornes(context)),
                    const SizedBox(height: 20),
                    ..._autresZones(donnees),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  List<Borne> _bornes(BuildContext context) {
    Borne borne(String domaine, int outils, Zone zone) =>
        Borne(domaine, '$outils outils', () => ouvrirZone(context, zone));
    return [
      borne(domaineElectronique, outilsElectronique.length, Zone.electronique),
      borne(domaineReseaux, outilsReseaux.length, Zone.reseaux),
      borne(domaineTelecoms, outilsTelecoms.length, Zone.telecoms),
    ];
  }

  List<Widget> _autresZones(AccesDonnees donnees) {
    final interventions = donnees.carnet.interventions;
    final date = donnees.catalogue.derniereMiseAJour;
    final aFaire = interventions.where((i) => i.statut != statutTerminee);
    return [
      _LigneZone(
        zone: Zone.carnet,
        detail: interventions.isEmpty
            ? 'Aucune intervention pour le moment'
            : 'Interventions : ${interventions.length}, '
                  'dont ${aFaire.length} à terminer',
      ),
      _LigneZone(
        zone: Zone.catalogue,
        detail: date == null
            ? 'À télécharger une première fois'
            : '${donnees.catalogue.elements.length} matériels, '
                  'version du ${formaterDate(date)}',
      ),
      const _LigneZone(
        zone: Zone.reglages,
        detail: 'Thème, décimales, nom et adresse du catalogue',
      ),
    ];
  }
}

class _EnTete extends StatelessWidget {
  final String technicien;
  const _EnTete({required this.technicien});

  @override
  Widget build(BuildContext context) {
    final textes = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            technicien.isEmpty ? 'Bonjour' : 'Bonjour $technicien',
            style: textes.headlineMedium,
          ),
          Text('Sur quoi travaillez-vous ?', style: textes.bodyLarge),
        ],
      ),
    );
  }
}

class _LigneZone extends StatelessWidget {
  final Zone zone;
  final String detail;
  const _LigneZone({required this.zone, required this.detail});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      leading: Icon(zone.icone, size: 28),
      title: Text(zone.titre, style: Theme.of(context).textTheme.titleMedium),
      subtitle: Text(detail),
      trailing: const Icon(Icons.chevron_right),
      onTap: () => ouvrirZone(context, zone),
    );
  }
}
