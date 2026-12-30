# Enquête de terrain : fiche de relevé

Le sujet demande une visite réelle et au moins 10 équipements ou composants
réels, avec une photo de chacun. Ils s'ajoutent aux 14 éléments déjà dans le
catalogue.

## Avant de partir

- Choisir le lieu : laboratoire de l'école, boutique d'électronique, local
  technique ou agence d'un opérateur.
- Demander l'autorisation de visiter et de photographier.
- Se répartir le travail : une personne photographie, une note, une vérifie.

## Sur place

Pour chaque équipement, relever :

| Information | Où la trouver |
| --- | --- |
| Nom, marque et modèle | Étiquette, boîte |
| Catégorie | `composant`, `reseau` ou `telecom` |
| 2 à 4 caractéristiques | Plaque signalétique, fiche technique |
| Prix en FCFA, si connu | Étiquette ou vendeur |
| Photo nette | De face, sans personne ni information privée |

Noter aussi le lieu, la date et le nom de la personne rencontrée.

## Au retour

1. Réduire les photos (environ 1000 pixels de large) et les placer dans
   `catalogue/photos/`, par exemple `catalogue/photos/v01.jpg`.
2. Ajouter chaque équipement dans la liste `elements` de
   `catalogue/catalogue.json` :

   ```json
   {
     "id": "v01",
     "nom": "Nom et modèle relevés",
     "categorie": "reseau",
     "description": "À quoi sert cet équipement, en une phrase.",
     "caracteristiques": { "ports": "24", "alimentation": "230 V" },
     "prix_indicatif_fcfa": 45000,
     "photo": "https://raw.githubusercontent.com/Kabore07issa/bornier/main/catalogue/photos/v01.jpg"
   }
   ```

   Chaque `id` doit être unique. `prix_indicatif_fcfa` et `photo` sont
   facultatifs, mais le sujet demande une photo pour chaque relevé.
3. Lancer `flutter test test/donnees_test.dart` : un test vérifie que le fichier
   est valide et sans doublon.
4. Publier, puis toucher « Actualiser le catalogue » dans l'application.
5. Compléter le README et la partie 5 du rapport.
