import 'package:flutter/widgets.dart';

import 'carnet.dart';
import 'catalogue.dart';
import 'connexion.dart';
import 'reglages.dart';
import 'stockage.dart';

/// Met les données à la disposition de tous les écrans, sans les passer de
/// constructeur en constructeur : `AccesDonnees.de(context).carnet`.
class AccesDonnees extends InheritedWidget {
  final Stockage stockage;
  final Carnet carnet;
  final Catalogue catalogue;
  final Reglages reglages;
  final Connexion connexion;

  const AccesDonnees({
    super.key,
    required this.stockage,
    required this.carnet,
    required this.catalogue,
    required this.reglages,
    required this.connexion,
    required super.child,
  });

  static AccesDonnees de(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<AccesDonnees>()!;
  }

  /// Les objets ne sont jamais remplacés : ce sont eux qui préviennent les
  /// écrans, par l'intermédiaire de ListenableBuilder.
  @override
  bool updateShouldNotify(AccesDonnees oldWidget) => false;
}
