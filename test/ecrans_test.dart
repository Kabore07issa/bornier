import 'package:bornier/composants/resistance_dessinee.dart';
import 'package:bornier/donnees/reglages.dart';
import 'package:bornier/modeles/intervention.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'outils_test.dart';

/// Un téléphone d'entrée de gamme : 360 x 720 points.
void _petitTelephone(WidgetTester tester) {
  tester.view.physicalSize = const Size(720, 1440);
  tester.view.devicePixelRatio = 2;
  addTearDown(tester.view.reset);
}

Future<void> _toucher(WidgetTester tester, Finder cible) async {
  await tester.ensureVisible(cible);
  await tester.pumpAndSettle();
  await tester.tap(cible);
  await tester.pumpAndSettle();
}

Future<void> _saisir(WidgetTester tester, String libelle, String valeur) async {
  final champ = find.widgetWithText(TextFormField, libelle);
  await tester.ensureVisible(champ);
  await tester.enterText(champ, valeur);
  await tester.pumpAndSettle();
}

Future<void> _ouvrirOutil(
  WidgetTester tester,
  String domaine,
  String outil,
) async {
  await _toucher(tester, find.text(domaine));
  await _toucher(tester, find.text(outil));
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('Chaque zone s\'ouvre et le retour ramène à l\'accueil', (
    tester,
  ) async {
    _petitTelephone(tester);
    await lancerApplication(tester);
    const zones = [
      'Électronique',
      'Réseaux',
      'Télécoms',
      'Carnet',
      'Catalogue',
      'Réglages',
    ];
    for (final zone in zones) {
      await _toucher(tester, find.text(zone));
      expect(find.widgetWithText(AppBar, zone), findsOneWidget);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('Sur quoi travaillez-vous ?'), findsOneWidget);
    }
  });

  testWidgets('Le menu latéral passe d\'une zone à l\'autre', (tester) async {
    _petitTelephone(tester);
    await lancerApplication(tester);
    await _toucher(tester, find.text('Réseaux'));
    await _toucher(tester, find.byType(DrawerButton));
    await _toucher(tester, find.text('Télécoms'));
    expect(find.text('Bilan de liaison radio'), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Sur quoi travaillez-vous ?'), findsOneWidget);
  });

  testWidgets('Un calcul IPv4 s\'enregistre dans le carnet', (tester) async {
    _petitTelephone(tester);
    final donnees = await lancerApplication(tester);
    await _ouvrirOutil(tester, 'Réseaux', 'Calculateur IPv4');
    await _saisir(tester, 'Adresse IPv4', '192.168.10.77');
    await _toucher(tester, find.text('Calculer'));
    expect(find.text('192.168.10.0'), findsOneWidget);
    expect(find.text('254'), findsWidgets);

    await _toucher(tester, find.text('Enregistrer dans le carnet'));
    expect(
      find.text('IPv4 192.168.10.77/24 : réseau 192.168.10.0'),
      findsOneWidget,
    );
    await _saisir(tester, 'Client ou lieu', 'Mairie');
    await _saisir(tester, 'Description du travail', 'Plan d\'adressage');
    await _saisir(tester, 'Durée', '90');
    await _toucher(tester, find.text('Enregistrer l\'intervention'));

    final creee = donnees.carnet.interventions.single;
    expect(creee.domaine, domaineReseaux);
    expect(creee.dureeMinutes, 90);
    expect(creee.calculLie, 'IPv4 192.168.10.77/24 : réseau 192.168.10.0');
  });

  testWidgets('Les saisies fausses donnent un message, jamais un plantage', (
    tester,
  ) async {
    _petitTelephone(tester);
    await lancerApplication(tester);
    await _ouvrirOutil(tester, 'Électronique', 'Résistance série d\'une LED');
    await _toucher(tester, find.text('Calculer'));
    expect(find.text('Saisissez une valeur.'), findsNWidgets(3));

    await _saisir(tester, 'Tension d\'alimentation Vcc', '2');
    await _saisir(tester, 'Tension directe de la LED Vf', '3');
    await _saisir(tester, 'Courant voulu', '20');
    await tester.pumpAndSettle();
    expect(find.textContaining('doit dépasser la tension'), findsOneWidget);
    expect(find.text('Enregistrer dans le carnet'), findsNothing);

    // 1e308 volts : le résultat dépasse la capacité d'un double.
    await _saisir(tester, 'Tension d\'alimentation Vcc', '1e308');
    await tester.pumpAndSettle();
    expect(find.textContaining('Résultat hors limites'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Le code des couleurs suit les bandes choisies', (tester) async {
    _petitTelephone(tester);
    await lancerApplication(tester);
    await _ouvrirOutil(tester, 'Électronique', 'Code des couleurs');
    expect(find.text('4.7 kΩ'), findsOneWidget);
    await _toucher(tester, find.text('5 bandes'));
    expect(find.text('10 kΩ'), findsOneWidget);
    final dessin = tester.widget<ResistanceDessinee>(
      find.byType(ResistanceDessinee),
    );
    expect(dessin.bandes, hasLength(5));
  });

  testWidgets('Supprimer demande confirmation et peut être annulé', (
    tester,
  ) async {
    _petitTelephone(tester);
    final donnees = await lancerApplication(tester);
    await donnees.carnet.enregistrer(intervention('a', site: 'Mairie'));
    await tester.pumpAndSettle();
    await _toucher(tester, find.text('Carnet'));
    await _toucher(tester, find.text('Mairie'));
    await _toucher(tester, find.byTooltip('Supprimer'));
    await _toucher(tester, find.widgetWithText(FilledButton, 'Supprimer'));
    expect(donnees.carnet.interventions, isEmpty);

    await _toucher(tester, find.text('Annuler'));
    expect(donnees.carnet.interventions.single.site, 'Mairie');
  });

  testWidgets('Le catalogue annonce une panne puis les données à jour', (
    tester,
  ) async {
    _petitTelephone(tester);
    final donnees = await lancerApplication(tester, client: clientCatalogue());
    await _toucher(tester, find.text('Catalogue'));
    expect(find.text('Catalogue vide'), findsOneWidget);
    await _toucher(tester, find.text('Télécharger le catalogue'));
    expect(find.textContaining('Données à jour'), findsOneWidget);
    await _toucher(tester, find.text('Câble UTP'));
    expect(find.text('Longueur max'), findsOneWidget);
    await _toucher(tester, find.byTooltip('Ajouter aux favoris'));
    expect(donnees.catalogue.estFavori('r1'), isTrue);
  });

  testWidgets('Tous les écrans tiennent en grande police et thème sombre', (
    tester,
  ) async {
    _petitTelephone(tester);
    tester.platformDispatcher.textScaleFactorTestValue = 1.6;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    final donnees = await lancerApplication(tester);
    donnees.reglages.theme = ChoixTheme.sombre;
    const outils = {
      'Électronique': ['Code des couleurs', 'Loi d\'Ohm et puissance'],
      'Réseaux': ['Découpage en sous-réseaux', 'Convertisseur de bases'],
      'Télécoms': ['Convertisseur dBm et mW', 'Bilan de liaison radio'],
    };
    for (final MapEntry(key: zone, value: titres) in outils.entries) {
      await _toucher(tester, find.text(zone));
      for (final titre in titres) {
        await _toucher(tester, find.text(titre));
        expect(tester.takeException(), isNull, reason: titre);
        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();
      }
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
    }
  });
}
