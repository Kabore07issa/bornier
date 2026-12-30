import 'package:material_ui/material_ui.dart';

import '../modeles/intervention.dart';

/// Palette de Bornier. Chaque domaine a sa couleur de fil, comme dans une
/// armoire de câblage.
abstract final class Palette {
  static const encre = Color(0xFF1A2730);
  static const petrole = Color(0xFF153B50);
  static const jauneTest = Color(0xFFF5B700);
  static const brume = Color(0xFFEDF1F4);
  static const ardoise = Color(0xFF12191E);

  static const filElectronique = Color(0xFFB4500B);
  static const filReseaux = Color(0xFF1F62B8);
  static const filTelecoms = Color(0xFF7440A0);
}

/// Couleur du fil d'un domaine, assez sombre pour porter du texte blanc.
Color couleurFil(String domaine) => switch (domaine) {
  domaineElectronique => Palette.filElectronique,
  domaineReseaux => Palette.filReseaux,
  _ => Palette.filTelecoms,
};

/// Domaine qui correspond à une catégorie du catalogue.
String domaineDeCategorie(String categorie) => switch (categorie) {
  'composant' => domaineElectronique,
  'reseau' => domaineReseaux,
  _ => domaineTelecoms,
};

/// Couleurs propres à Bornier qui changent entre le thème clair et le sombre.
class CouleursBornier extends ThemeExtension<CouleursBornier> {
  final Color electronique, reseaux, telecoms;
  final Color ecran, chiffres, favorable;

  const CouleursBornier({
    required this.electronique,
    required this.reseaux,
    required this.telecoms,
    required this.ecran,
    required this.chiffres,
    required this.favorable,
  });

  static const clair = CouleursBornier(
    electronique: Palette.filElectronique,
    reseaux: Palette.filReseaux,
    telecoms: Palette.filTelecoms,
    ecran: Color(0xFFCDD8C2),
    chiffres: Color(0xFF17251A),
    favorable: Color(0xFF1E6B3A),
  );

  static const sombre = CouleursBornier(
    electronique: Color(0xFFFFAE70),
    reseaux: Color(0xFF8DBBFF),
    telecoms: Color(0xFFD5AEF5),
    ecran: Color(0xFF24352B),
    chiffres: Color(0xFFDDF0D0),
    favorable: Color(0xFF8AD9A2),
  );

  static CouleursBornier de(BuildContext context) {
    return Theme.of(context).extension<CouleursBornier>()!;
  }

  /// Couleur d'un domaine, lisible sur le fond du thème en cours.
  Color domaine(String nom) => switch (nom) {
    domaineElectronique => electronique,
    domaineReseaux => reseaux,
    _ => telecoms,
  };

  @override
  CouleursBornier copyWith() => this;

  @override
  CouleursBornier lerp(CouleursBornier? autre, double t) {
    if (autre == null) return this;
    Color melanger(Color a, Color b) => Color.lerp(a, b, t)!;
    return CouleursBornier(
      electronique: melanger(electronique, autre.electronique),
      reseaux: melanger(reseaux, autre.reseaux),
      telecoms: melanger(telecoms, autre.telecoms),
      ecran: melanger(ecran, autre.ecran),
      chiffres: melanger(chiffres, autre.chiffres),
      favorable: melanger(favorable, autre.favorable),
    );
  }
}

/// Couleurs réelles des bandes d'une résistance.
const Map<String, Color> couleursBandes = {
  'noir': Color(0xFF1B1B1B),
  'marron': Color(0xFF7A4420),
  'rouge': Color(0xFFD0261E),
  'orange': Color(0xFFF07F13),
  'jaune': Color(0xFFF7D117),
  'vert': Color(0xFF2B8A3E),
  'bleu': Color(0xFF1F5FC4),
  'violet': Color(0xFF7D3CB5),
  'gris': Color(0xFF8A9096),
  'blanc': Color(0xFFFAFAFA),
  'or': Color(0xFFC79A1E),
  'argent': Color(0xFFC3C9CE),
};
