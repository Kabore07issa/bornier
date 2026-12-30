// Cet outil se lance comme un test, mais hors du dossier test/ : l'analyse ne
// le reconnaît donc pas comme tel.
// ignore_for_file: invalid_use_of_visible_for_testing_member
// ignore_for_file: invalid_use_of_protected_member
import 'dart:io';

import 'package:bornier/donnees/exemples.dart';
import 'package:bornier/donnees/reglages.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../test/outils.dart';

/// Dessine les écrans dans captures/, sans téléphone :
/// `flutter test --update-goldens tool/apercus_test.dart`
void main() {
  testWidgets('Aperçus', (tester) async {
    tester.view.physicalSize = const Size(824, 1784);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    debugDisableShadows = false;
    var enLigne = true;
    SharedPreferences.setMockInitialValues({});
    final racine = Platform.environment['FLUTTER_ROOT']!;
    final icones = File(
      '$racine/bin/cache/artifacts/material_fonts/materialicons-regular.otf',
    ).readAsBytesSync();
    await tester.runAsync(
      () => (FontLoader(
        'MaterialIcons',
      )..addFont(Future.value(icones.buffer.asByteData()))).load(),
    );
    final json = File('catalogue/catalogue.json').readAsBytesSync();
    final donnees = await lancerApplication(
      tester,
      client: MockClient(
        (_) async => enLigne
            ? http.Response.bytes(json, 200)
            : throw http.ClientException('coupé'),
      ),
    );
    donnees.reglages.technicien = 'Awa';
    donnees.reglages.theme = ChoixTheme.clair;
    final exemples = await tester.runAsync(chargerExemples);
    await donnees.carnet.enregistrerPlusieurs(exemples!);
    await donnees.catalogue.actualiser('https://exemple.test');
    await tester.pumpAndSettle();

    Future<void> photo(String nom) => expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('../captures/$nom.png'),
    );
    Future<void> toucher(String texte) async {
      final cible = find.text(texte).last;
      await tester.ensureVisible(cible);
      await tester.pumpAndSettle();
      await tester.tap(cible);
      await tester.pumpAndSettle();
    }

    Future<void> saisir(List<String> valeurs) async {
      for (final (rang, valeur) in valeurs.indexed) {
        await tester.enterText(find.byType(TextFormField).at(rang), valeur);
        await tester.pumpAndSettle();
      }
    }

    Future<void> retour() async {
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
    }

    await photo('01_accueil');
    await toucher('Électronique');
    await photo('02_electronique');
    await toucher('Code des couleurs');
    await photo('03_code_couleurs');
    await retour();
    await toucher('Section de câble');
    await saisir(['48', '10', '20']);
    await toucher('Calculer');
    await photo('04_section_cable');
    await retour();
    await retour();
    await toucher('Réseaux');
    await toucher('Calculateur IPv4');
    await saisir(['192.168.10.77']);
    await tester.tap(find.byType(DropdownButtonFormField<int>));
    await tester.pumpAndSettle();
    await toucher('/26   255.255.255.192');
    await toucher('Calculer');
    await photo('05_ipv4');
    await retour();
    await retour();
    await toucher('Télécoms');
    await toucher('Bilan de liaison radio');
    await saisir(['20', 'abc']);
    await toucher('Calculer');
    await photo('06_saisie_refusee');
    await saisir(['20', '12', '12', '10', '2400', '3', '-85']);
    await toucher('Calculer');
    await tester.drag(
      find.byType(SingleChildScrollView),
      const Offset(0, -900),
    );
    await tester.pumpAndSettle();
    await photo('07_liaison');
    await retour();
    await retour();
    await toucher('Carnet');
    await photo('08_carnet');
    await toucher('Salle informatique de l\'école');
    await photo('09_detail');
    await tester.tap(find.byTooltip('Modifier'));
    await tester.pumpAndSettle();
    await photo('10_formulaire');
    await retour();
    await retour();
    await tester.tap(find.byTooltip('Voir les statistiques'));
    await tester.pumpAndSettle();
    await photo('11_statistiques');
    await retour();
    await retour();
    await toucher('Catalogue');
    await photo('12_catalogue');
    await toucher('Câble UTP catégorie 6');
    await photo('13_fiche');
    await retour();
    enLigne = false;
    donnees.connexion.value = false;
    await tester.tap(find.byTooltip('Actualiser le catalogue'));
    await tester.pumpAndSettle();
    await tester.fling(
      find.byType(Scrollable).first,
      const Offset(0, 1500),
      4000,
    );
    await tester.pumpAndSettle();
    await photo('18_catalogue_hors_ligne');
    donnees.connexion.value = true;
    await retour();
    await toucher('Réglages');
    donnees.reglages.theme = ChoixTheme.sombre;
    await tester.pumpAndSettle();
    await photo('14_reglages_sombre');
    await retour();
    await photo('15_accueil_sombre');
    await toucher('Télécoms');
    await toucher('Convertisseur dBm et mW');
    await saisir(['20']);
    await toucher('Calculer');
    await photo('16_dbm_sombre');
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(DrawerButton));
    await tester.pumpAndSettle();
    await photo('17_menu_sombre');
    debugDisableShadows = true;
  });
}
