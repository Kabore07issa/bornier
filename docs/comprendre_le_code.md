# Comprendre le code avant la présentation

Le sujet est clair : tout code que vous ne savez pas expliquer ligne par ligne
vous sera retiré à l'oral. L'enseignant interroge chaque membre et demande une
modification en direct. Ce guide indique quoi lire, dans quel ordre, et propose
des exercices.

## 1. Suivre un calcul du doigt jusqu'au résultat

Exemple : l'écran « Loi d'Ohm et puissance ».

1. `lib/ecrans/electronique/loi_ohm.dart` : l'écran déclare ses champs et une
   fonction `_calculer`.
2. L'utilisateur touche « Calculer ». `PageCalculateur`
   (`lib/ecrans/page_calculateur.dart`) valide d'abord le formulaire.
3. Chaque `ChampGrandeur` (`lib/composants/saisie_grandeur.dart`) vérifie son
   texte avec `lireNombre`, puis affiche un message sous le champ s'il est faux.
4. Si tout est bon, `_calculer` appelle `courant`, `tension` ou `resistance` du
   fichier `lib/calculs/electronique.dart`.
5. Si le noyau lève une `ArgumentError` ou une `FormatException`, le `try` de
   `PageCalculateur` en affiche le message. Sinon, `Afficheur` montre le résultat.
6. « Enregistrer dans le carnet » ouvre le formulaire avec `calculLie` rempli.

Les douze outils suivent ce même chemin.

## 2. Suivre une donnée jusqu'au téléphone

1. Le formulaire crée une `Intervention` et appelle `carnet.enregistrer`.
2. `Carnet` (`lib/donnees/carnet.dart`) remplace sa liste, appelle
   `notifyListeners`, puis demande l'écriture à `Stockage`.
3. `Stockage` transforme la liste en texte JSON avec `versJson` et l'écrit avec
   `shared_preferences`.
4. Les écrans placés dans un `ListenableBuilder` se redessinent.
5. Au lancement suivant, `lireCarnet` fait le chemin inverse avec `depuisJson`.

## 3. Questions probables

**Pourquoi séparer `calculs/` des écrans ?** Pour tester les formules sans
téléphone et changer l'interface sans risquer de casser un calcul.

**Quelle est la différence entre `StatelessWidget` et `StatefulWidget` ?** Le
second garde un état qui change, par exemple l'unité choisie. `setState` demande
à Flutter de le redessiner.

**À quoi sert `dispose` ?** À libérer les `TextEditingController` quand l'écran
se ferme.

**Pourquoi un `InheritedWidget` ?** `AccesDonnees` donne le carnet, le catalogue
et les réglages à tous les écrans, sans les passer de constructeur en
constructeur.

**Que se passe-t-il sans Internet ?** `Catalogue` lit d'abord son cache. Si le
téléchargement échoue, les éléments restent affichés et un message donne leur
date.

**Pourquoi `utf8.decode(reponse.bodyBytes)` ?** Sans cela, les accents peuvent
être mal lus quand le serveur n'annonce pas l'encodage.

**Comment marche le masque IPv4 ?** Une adresse est un entier de 32 bits.
Adresse ET masque donne le réseau. Le réseau OU le masque inversé donne
l'adresse de diffusion.

**Pourquoi `BigInt` dans le convertisseur de bases ?** Un `int` de Dart s'arrête
à 64 bits. `BigInt` n'a pas cette limite.

**Pourquoi la section de câble contient-elle un facteur 2 ?** Le courant parcourt
le câble à l'aller et au retour.

## 4. S'entraîner à modifier en direct

Du plus simple au plus difficile. Revenez en arrière avec Git après chaque essai.

1. Changer la couleur du domaine Réseaux (`lib/theme/couleurs.dart`).
2. Ajouter l'unité `A` ou `µA` au courant (`unitesCourant`).
3. Ajouter 150 mm² aux sections normalisées, puis un test.
4. Ajouter un type d'intervention (`lib/modeles/intervention.dart`).
5. Afficher la conductance 1/R dans la loi d'Ohm : fonction dans `calculs/`,
   test, puis ligne de résultat.
6. Écrire un petit calculateur complet, par exemple Mbit/s vers Mo/s, en copiant
   la structure de `duree_transfert.dart`.

## 5. Répartition conseillée pour la relecture

Chaque membre explique sa partie aux autres, puis vous échangez.

| Partie | Fichiers |
| --- | --- |
| Électronique et module libre | `calculs/electronique.dart`, `calculs/section_cable.dart`, `ecrans/electronique/` |
| Réseaux | `calculs/reseaux.dart`, `ecrans/reseaux/` |
| Télécoms et formatage | `calculs/telecoms.dart`, `calculs/formatage.dart`, `ecrans/telecoms/` |
| Carnet et stockage | `modeles/`, `donnees/stockage.dart`, `donnees/carnet.dart`, `ecrans/carnet/` |
| Catalogue, thème et navigation | `donnees/catalogue*.dart`, `ecrans/catalogue/`, `theme/`, `composants/` |
