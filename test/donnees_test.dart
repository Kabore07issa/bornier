import 'dart:convert';
import 'dart:io';

import 'package:bornier/calculs/calculs.dart';
import 'package:bornier/donnees/carnet.dart';
import 'package:bornier/donnees/catalogue.dart';
import 'package:bornier/donnees/catalogue_service.dart';
import 'package:bornier/donnees/export_csv.dart';
import 'package:bornier/donnees/reglages.dart';
import 'package:bornier/donnees/stockage.dart';
import 'package:bornier/modeles/intervention.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'outils_test.dart';

const _url = 'https://exemple.test/catalogue.json';

void main() {
  late Stockage stockage;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    stockage = await Stockage.ouvrir();
  });

  group('Carnet', () {
    test('Trie de la plus récente à la plus ancienne et persiste', () async {
      final carnet = Carnet(stockage);
      await carnet.enregistrer(intervention('a', jour: 1));
      await carnet.enregistrer(intervention('b', jour: 20));
      await carnet.enregistrer(intervention('c', jour: 10));

      final relu = Carnet(stockage);
      expect(relu.interventions.map((i) => i.id), ['b', 'c', 'a']);
      expect(relu.trouver('a')!.materiel, ['Multimètre']);
    });

    test('Enregistrer avec le même identifiant remplace', () async {
      final carnet = Carnet(stockage);
      await carnet.enregistrer(intervention('a'));
      await carnet.enregistrer(intervention('a', site: 'Nouveau site'));
      expect(carnet.interventions.single.site, 'Nouveau site');
    });

    test('Filtre par domaine, statut et mot', () async {
      final carnet = Carnet(stockage);
      await carnet.enregistrerPlusieurs([
        intervention('a', domaine: domaineReseaux, statut: 'Planifiée'),
        intervention('b', domaine: domaineReseaux, site: 'Mairie'),
        intervention('c', domaine: domaineTelecoms, site: 'Mairie'),
      ]);
      List<String> ids({String? domaine, String? statut, String mot = ''}) =>
          carnet
              .filtrer(domaine: domaine, statut: statut, mot: mot)
              .map((i) => i.id)
              .toList();
      expect(ids(domaine: domaineReseaux), unorderedEquals(['a', 'b']));
      expect(ids(statut: 'Planifiée'), ['a']);
      expect(ids(mot: ' MAIRIE '), unorderedEquals(['b', 'c']));
      expect(ids(domaine: domaineTelecoms, mot: 'mairie'), ['c']);
    });

    test('Un carnet abîmé ne bloque pas le démarrage', () async {
      SharedPreferences.setMockInitialValues({'carnet': '{abîmé'});
      final carnet = Carnet(await Stockage.ouvrir());
      expect(carnet.interventions, isEmpty);
    });
  });

  test('Statistiques : domaines, durée totale et pourcentage', () {
    final stats = calculerStatistiques([
      intervention('a', domaine: domaineReseaux),
      intervention('b', domaine: domaineReseaux, statut: 'En cours'),
      intervention('c', domaine: domaineTelecoms, statut: 'En cours'),
      intervention('d', domaine: domaineTelecoms, statut: 'En cours'),
    ]);
    expect(stats.parDomaine, {
      domaineElectronique: 0,
      domaineReseaux: 2,
      domaineTelecoms: 2,
    });
    expect(stats.dureeTotaleMinutes, 240);
    expect(stats.pourcentageTerminees, 25);
    expect(calculerStatistiques([]).pourcentageTerminees, 0);
  });

  test('Export CSV : les caractères spéciaux sont protégés', () {
    final csv = carnetVersCsv([intervention('a', site: 'Bureau; "étage 2"')]);
    expect(csv.split('\r\n'), hasLength(2));
    expect(csv, contains('"Bureau; ""étage 2"""'));
  });

  test('Les réglages sont relus au lancement suivant', () {
    Reglages(stockage)
      ..theme = ChoixTheme.sombre
      ..decimales = 4
      ..technicien = ' Awa ';
    final relus = Reglages(stockage);
    expect(relus.theme, ChoixTheme.sombre);
    expect(relus.decimales, 4);
    expect(relus.technicien, 'Awa');
  });

  group('Catalogue', () {
    test(
      'Un téléchargement réussi remplit le cache, accents compris',
      () async {
        final catalogue = Catalogue(stockage, client: clientCatalogue());
        expect(catalogue.etat, EtatCatalogue.vide);
        await catalogue.actualiser(_url);
        expect(catalogue.etat, EtatCatalogue.aJour);

        final horsLigne = Catalogue(stockage, client: clientEnPanne());
        expect(horsLigne.etat, EtatCatalogue.horsLigne);
        expect(horsLigne.elements.first.nom, 'Câble UTP');
        expect(horsLigne.derniereMiseAJour, isNotNull);
      },
    );

    test('Un échec garde le cache et explique le problème', () async {
      await Catalogue(stockage, client: clientCatalogue()).actualiser(_url);
      final pannes = {
        'réseau coupé': clientEnPanne(),
        'erreur 404': MockClient((_) async => http.Response('', 404)),
        'page web': MockClient((_) async => http.Response('<html>', 200)),
        'champ manquant': MockClient(
          (_) async => http.Response('{"elements": [{"id": "x"}]}', 200),
        ),
      };
      for (final MapEntry(key: nom, value: client) in pannes.entries) {
        final catalogue = Catalogue(stockage, client: client);
        await catalogue.actualiser(_url);
        expect(catalogue.etat, EtatCatalogue.erreur, reason: nom);
        expect(catalogue.erreur, isNotEmpty, reason: nom);
        expect(catalogue.elements, hasLength(2), reason: nom);
        expect(
          Catalogue(stockage).elements,
          hasLength(2),
          reason: 'cache après $nom',
        );
      }
    });

    test('Regroupe par catégorie, cherche et garde les favoris', () async {
      final catalogue = Catalogue(stockage, client: clientCatalogue());
      await catalogue.actualiser(_url);
      expect(catalogue.parCategorie().keys, ['composant', 'reseau']);
      expect(catalogue.parCategorie(mot: 'utp').keys, ['reseau']);

      await catalogue.basculerFavori('c1');
      final relu = Catalogue(stockage);
      expect(relu.estFavori('c1'), isTrue);
      expect(relu.parCategorie(favorisSeulement: true).keys, ['composant']);
    });
  });

  group('Fichiers fournis', () {
    test('Le catalogue du dépôt est valide et sans doublon', () {
      final json = File('catalogue/catalogue.json').readAsStringSync();
      final elements = lireElements(json);
      expect(elements.length, greaterThanOrEqualTo(14));
      expect(elements.map((e) => e.id).toSet(), hasLength(elements.length));
    });

    test('Les calculs liés des exemples sont exacts', () {
      final json = File('assets/interventions_exemples.json');
      final textes = [
        for (final j in jsonDecode(json.readAsStringSync()))
          Intervention.depuisJson(j).calculLie,
      ];
      final marge = bilanLiaison(
        ptxDbm: 20,
        gtxDbi: 12,
        grxDbi: 12,
        dKm: 10,
        fMhz: 2400,
        pertesDb: 3,
        sensibiliteDbm: -85,
      ).marge;
      expect(textes, hasLength(3));
      expect(textes[0], contains(calculerReseau('192.168.10.77', 26).reseau));
      expect(textes[1], contains(formaterNombre(marge, 2)));
      expect(textes[2], contains(formaterNombre(resistanceLed(5, 2, 20), 2)));
    });
  });
}
