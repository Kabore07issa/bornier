import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../modeles/element_catalogue.dart';

/// Échec de téléchargement, avec un message destiné à l'utilisateur.
class ErreurCatalogue implements Exception {
  final String message;
  const ErreurCatalogue(this.message);
}

const _delaiMaximal = Duration(seconds: 10);

/// Télécharge le catalogue et renvoie son texte JSON.
/// Lève [ErreurCatalogue] quelle que soit la cause de l'échec.
Future<String> telechargerCatalogue(String url, http.Client client) async {
  try {
    final reponse = await client.get(Uri.parse(url)).timeout(_delaiMaximal);
    if (reponse.statusCode != 200) {
      throw ErreurCatalogue(
        'Le serveur a répondu avec l\'erreur ${reponse.statusCode}. '
        'Vérifiez l\'adresse du catalogue dans les réglages.',
      );
    }
    // Décoder en UTF-8 conserve les accents.
    return utf8.decode(reponse.bodyBytes);
  } on TimeoutException {
    throw const ErreurCatalogue(
      'Le serveur met trop de temps à répondre. Réessayez dans un moment.',
    );
  } on http.ClientException {
    throw const ErreurCatalogue(
      'Serveur injoignable. Vérifiez votre connexion Internet.',
    );
  } on FormatException {
    throw const ErreurCatalogue(_messageFichierInvalide);
  }
}

const _messageFichierInvalide =
    'Le fichier reçu n\'est pas un catalogue valide. '
    'Vérifiez l\'adresse dans les réglages.';

/// Transforme le texte JSON en éléments.
/// Lève [ErreurCatalogue] si le contenu n'a pas la forme attendue.
List<ElementCatalogue> lireElements(String json) {
  try {
    final elements = jsonDecode(json)['elements'] as List;
    return [for (final j in elements) ElementCatalogue.depuisJson(j)];
  } catch (_) {
    throw const ErreurCatalogue(_messageFichierInvalide);
  }
}
