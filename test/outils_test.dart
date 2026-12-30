import 'dart:convert';
import 'dart:io';

import 'package:bornier/donnees/acces_donnees.dart';
import 'package:bornier/donnees/carnet.dart';
import 'package:bornier/donnees/catalogue.dart';
import 'package:bornier/donnees/connexion.dart';
import 'package:bornier/donnees/reglages.dart';
import 'package:bornier/donnees/stockage.dart';
import 'package:bornier/main.dart';
import 'package:bornier/modeles/intervention.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

/// Fonctions partagées par les tests : données factices et faux serveur.

Intervention intervention(
  String id, {
  int jour = 1,
  String site = 'Atelier',
  String domaine = domaineElectronique,
  String statut = statutTerminee,
}) => Intervention(
  id: id,
  date: DateTime(2026, 12, jour),
  site: site,
  domaine: domaine,
  type: 'Mesure',
  description: 'Contrôle de l\'alimentation',
  statut: statut,
  dureeMinutes: 60,
  materiel: const ['Multimètre'],
);

const _catalogue = {
  'version': 1,
  'elements': [
    {
      'id': 'r1',
      'nom': 'Câble UTP',
      'categorie': 'reseau',
      'description': 'Câble réseau',
      'caracteristiques': {'longueur_max': '100 m'},
      'prix_indicatif_fcfa': 12500,
    },
    {'id': 'c1', 'nom': 'Diode', 'categorie': 'composant'},
  ],
};

MockClient clientCatalogue() => MockClient(
  (_) async => http.Response.bytes(utf8.encode(jsonEncode(_catalogue)), 200),
);

MockClient clientEnPanne() =>
    MockClient((_) async => throw http.ClientException('Réseau coupé'));

/// Sans cela, les tests dessinent chaque lettre comme un carré, et les largeurs
/// mesurées sont fausses.
Future<void> _chargerPolices() async {
  const familles = {'Roboto': 'roboto', 'RobotoCondensed': 'robotocondensed'};
  for (final MapEntry(key: famille, value: fichier) in familles.entries) {
    final chargeur = FontLoader(famille);
    for (final graisse in ['regular', 'bold']) {
      final octets = File('assets/polices/$fichier-$graisse.ttf')
          .readAsBytesSync();
      chargeur.addFont(Future.value(octets.buffer.asByteData()));
    }
    await chargeur.load();
  }
}

/// Affiche l'application complète et renvoie ses données.
Future<AccesDonnees> lancerApplication(
  WidgetTester tester, {
  MockClient? client,
}) async {
  await tester.runAsync(_chargerPolices);
  final stockage = await Stockage.ouvrir();
  final application = AccesDonnees(
    stockage: stockage,
    carnet: Carnet(stockage),
    catalogue: Catalogue(stockage, client: client ?? clientEnPanne()),
    reglages: Reglages(stockage),
    connexion: Connexion(),
    child: const BornierApp(),
  );
  await tester.pumpWidget(application);
  await tester.pumpAndSettle();
  return application;
}
