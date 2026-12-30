import 'dart:convert';

import 'package:flutter/services.dart';

import '../modeles/intervention.dart';

/// Les trois interventions d'exemple fournies avec l'application.
Future<List<Intervention>> chargerExemples() async {
  final texte = await rootBundle.loadString(
    'assets/interventions_exemples.json',
  );
  return [for (final j in jsonDecode(texte)) Intervention.depuisJson(j)];
}
