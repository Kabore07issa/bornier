# Bornier

> Les passages marqués **À COMPLÉTER** attendent une information que seul le
> groupe possède. Il ne doit plus en rester au moment du rendu.

## Présentation

Bornier est la boîte à outils de poche du technicien en électronique,
informatique et télécommunications : douze calculateurs, un carnet
d'interventions et un catalogue de matériel consultable hors ligne.

Son identité vient du bornier électrique, ces blocs vissés sur un rail où
arrivent les fils : chaque domaine a sa couleur de fil, et les résultats
s'affichent comme sur l'écran d'un multimètre.

## Équipe

| Membre | Rôle |
| --- | --- |
| **À COMPLÉTER** (membre 1) | **À COMPLÉTER** |
| **À COMPLÉTER** (membre 2) | **À COMPLÉTER** |
| **À COMPLÉTER** (membre 3) | **À COMPLÉTER** |
| **À COMPLÉTER** (membre 4) | **À COMPLÉTER** |
| **À COMPLÉTER** (membre 5) | **À COMPLÉTER** |

## Fonctionnalités réalisées

- [x] F1. Noyau de calcul en Dart pur, aux signatures de l'annexe A
- [x] F2. 63 tests unitaires sur le noyau (20 demandés)
- [x] F3. Accueil et navigation vers les six zones, avec retour correct
- [x] F4. Électronique : code des couleurs, loi d'Ohm, diviseur de tension, résistance de LED, circuit RC
- [x] F5. Réseaux : calculateur IPv4, découpage en sous-réseaux, convertisseur de bases
- [x] F6. Télécoms : dBm et mW, bilan de liaison radio, durée de transfert
- [x] F7. Validation des saisies, avec un message clair en cas d'erreur
- [x] F8. Carnet : ajout, modification, suppression, filtres, recherche
- [x] F9. Persistance du carnet et des réglages
- [x] F10. Catalogue chargé par HTTP, mis en cache, consultable hors ligne
- [x] F11. Favoris du catalogue
- [x] F12. Statistiques du carnet
- [x] F13. Thèmes clair et sombre
- [x] F14. Bouton « Enregistrer dans le carnet » depuis tous les calculateurs

**Module libre** : section d'un câble d'alimentation selon le courant, la
longueur et la chute de tension admise.

**Bonus** : export CSV partagé, mode hors ligne signalé en temps réel,
graphiques dessinés avec `CustomPaint`, 8 tests de widgets, animations courtes
qui respectent le réglage « réduire les animations » du téléphone.

## Captures d'écran

| Accueil | Calculateur IPv4 | Carnet |
| --- | --- | --- |
| ![Accueil](captures/01_accueil.png) | ![IPv4](captures/05_ipv4.png) | ![Carnet](captures/08_carnet.png) |

| Catalogue | Hors ligne | Thème sombre |
| --- | --- | --- |
| ![Catalogue](captures/12_catalogue.png) | ![Hors ligne](captures/18_catalogue_hors_ligne.png) | ![Sombre](captures/15_accueil_sombre.png) |

Le dossier [captures/](captures/) en contient 18. Elles sont dessinées par
Flutter à partir du vrai code, avec l'outil
[tool/apercus_test.dart](tool/apercus_test.dart), et non prises sur un téléphone.

## Organisation du code

```text
lib/
├── main.dart        point d'entrée : prépare les données, choisit le thème
├── calculs/         noyau en Dart pur, sans aucun import Flutter
├── modeles/         Intervention, ElementCatalogue, ResultatCalcul
├── donnees/         stockage, carnet, catalogue, réglages, connexion, CSV
├── ecrans/          un dossier par zone, une page commune aux calculateurs
├── composants/      éléments visuels partagés (champs, afficheur, menu…)
└── theme/           couleurs et thèmes clair et sombre
test/                tests du noyau, des données et des écrans
catalogue/           catalogue.json, le fichier publié sur Internet
assets/              polices, icône, trois interventions d'exemple
captures/ rapport/ docs/ tool/
```

Règle suivie partout : un écran lit la saisie, appelle une fonction de
`lib/calculs/`, puis affiche le résultat. Il ne calcule rien lui-même.

## Installation

Il faut Flutter 3.50 ou plus récent.

```bash
flutter pub get
flutter run
```

Pour fabriquer l'APK destiné aux téléphones (processeurs ARM 32 et 64 bits) :

```bash
flutter build apk --release --target-platform android-arm,android-arm64
```

Le fichier produit est `build/app/outputs/flutter-apk/app-release.apk`.

Une copie est rangée dans `livrables/`, un dossier que Git ignore. Elle a été installée et
lancée le 30 décembre 2026 sur un TECNO KL5 (Android 14).

Pour utiliser une autre adresse de catalogue, il y a deux moyens : l'écran
Réglages, ou une option à la compilation.

```bash
flutter build apk --release --dart-define=URL_CATALOGUE=https://exemple.org/catalogue.json
```

## Tests

```bash
flutter test
flutter analyze
```

Résultat du 30 décembre 2026 : 83 tests réussis sur 83 (63 sur le noyau, 12 sur
les données, 8 sur les écrans), et aucun problème signalé par l'analyse.

Le noyau se teste aussi sans Flutter :

```bash
dart test test/calculs_electronique_test.dart test/calculs_reseaux_test.dart test/calculs_telecoms_test.dart test/calculs_section_cable_test.dart test/calculs_formatage_test.dart
```

## Catalogue

Adresse chargée par l'application :
<https://raw.githubusercontent.com/Kabore07issa/bornier/main/catalogue/catalogue.json>

- Le fichier de départ `catalogue_techkit.json`, cité dans l'annexe C, ne nous a
  pas été remis. Les 14 éléments actuels ont donc été rédigés au format de cette
  annexe : 5 pour les réseaux, 5 composants et 4 pour les télécoms. Le premier
  est l'exemple de l'annexe. Les prix sont indicatifs et fictifs.
- **À COMPLÉTER** : 10 équipements relevés sur le terrain, avec leurs photos.
  La marche à suivre est dans [docs/enquete_terrain.md](docs/enquete_terrain.md).
- Lieu de la visite : **À COMPLÉTER**
- Date de la visite : **À COMPLÉTER**

## Difficultés rencontrées et solutions

| Difficulté | Solution |
| --- | --- |
| Une section de 10,000000000000002 mm², due aux arrondis des nombres décimaux, faisait choisir le câble de 16 mm² au lieu de 10 | Tolérance d'un milliardième dans la comparaison, et un test qui la vérifie |
| Une saisie énorme (10³⁰⁸) donnait un résultat infini | `verifierFini` refuse ce résultat avec un message clair |
| Les listes déroulantes débordaient de l'écran | Un test de widget l'a détecté ; option `isExpanded` sur toutes les listes |
| Le retour devait toujours ramener à l'accueil, même après plusieurs zones | `pushAndRemoveUntil` ne garde que l'accueil sous la zone ouverte |

## Pistes d'amélioration

- Joindre une photo prise sur place à une intervention.
- Tenir compte de l'échauffement du câble dans le choix de la section.
- Relire un fichier CSV exporté pour changer de téléphone sans perdre le carnet.
