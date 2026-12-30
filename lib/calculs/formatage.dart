/// Passage entre les nombres et le texte, dans les deux sens.
library;

/// Lit un nombre saisi au clavier. La virgule et le point sont acceptés.
/// Lève [FormatException] si le texte n'est pas un nombre fini.
double lireNombre(String texte) {
  final propre = texte.replaceAll(RegExp(r'\s'), '').replaceAll(',', '.');
  if (propre.isEmpty) {
    throw const FormatException('Saisissez une valeur.');
  }
  final nombre = double.tryParse(propre);
  // tryParse accepte « NaN » et « Infinity », qui ne sont pas des mesures.
  if (nombre == null || !nombre.isFinite) {
    throw const FormatException('Saisissez un nombre, par exemple 4,7.');
  }
  return nombre;
}

/// Des entrées démesurées peuvent dépasser la capacité d'un double et donner
/// l'infini. Lève alors [ArgumentError], affichée comme les autres erreurs.
void verifierFini(double valeur) {
  if (!valeur.isFinite) {
    throw ArgumentError(
      'Résultat hors limites : vérifiez les valeurs saisies.',
    );
  }
}

/// Écrit un nombre à la française, avec [decimales] chiffres après la virgule.
/// Une valeur trop petite ou trop grande passe en puissance de 10, pour ne
/// jamais afficher « 0,00 » à la place d'une valeur non nulle.
String formaterNombre(double valeur, int decimales) {
  verifierFini(valeur);
  final fixe = valeur.toStringAsFixed(decimales);
  final arrondiAZero = valeur != 0 && double.parse(fixe) == 0;
  if (arrondiAZero || valeur.abs() >= 1e12) {
    final parties = valeur.toStringAsExponential(decimales).split('e');
    final exposant = int.parse(parties[1]);
    return '${parties[0].replaceFirst('.', ',')} × 10${_enExposant(exposant)}';
  }
  return fixe.replaceFirst('.', ',');
}

/// Écrit un nombre sans zéro inutile : 2.5 -> « 2,5 », 10.0 -> « 10 ».
String formaterCompact(double valeur) {
  return '$valeur'.replaceFirst(RegExp(r'\.0$'), '').replaceFirst('.', ',');
}

/// Sépare les milliers par une espace insécable : 12500 -> « 12 500 ».
String formaterEntier(int valeur) {
  final milliers = RegExp(r'\B(?=(\d{3})+$)');
  return '$valeur'.replaceAll(milliers, '\u00A0');
}

String _enExposant(int n) {
  const signes = {'-': '⁻', '0': '⁰', '1': '¹', '2': '²', '3': '³', '4': '⁴'};
  const suite = {'5': '⁵', '6': '⁶', '7': '⁷', '8': '⁸', '9': '⁹'};
  return n.toString().split('').map((c) => signes[c] ?? suite[c]!).join();
}

const Map<String, double> _prefixes = {
  'G': 1e9,
  'M': 1e6,
  'k': 1e3,
  '': 1,
  'm': 1e-3,
  'µ': 1e-6,
  'n': 1e-9,
  'p': 1e-12,
};

/// Choisit le préfixe adapté : 0.02553 A -> « 25,53 mA ».
String formaterAvecPrefixe(double valeur, String unite, int decimales) {
  for (final MapEntry(key: prefixe, value: facteur) in _prefixes.entries) {
    if (valeur.abs() >= facteur) {
      return '${formaterNombre(valeur / facteur, decimales)} $prefixe$unite';
    }
  }
  return '${formaterNombre(valeur, decimales)} $unite';
}

/// 125 s -> « 2 min 5 s », 3700 s -> « 1 h 1 min 40 s ».
String formaterDuree(double secondes) {
  verifierFini(secondes);
  final total = secondes.round();
  final heures = total ~/ 3600;
  final minutes = total % 3600 ~/ 60;
  final reste = total % 60;
  if (heures > 0) return '$heures h $minutes min $reste s';
  return '$minutes min $reste s';
}

/// 135 min -> « 2 h 15 ».
String formaterMinutes(int minutes) {
  if (minutes < 60) return '$minutes min';
  final reste = (minutes % 60).toString().padLeft(2, '0');
  return '${minutes ~/ 60} h $reste';
}

String formaterDate(DateTime date) {
  final jour = date.day.toString().padLeft(2, '0');
  final mois = date.month.toString().padLeft(2, '0');
  return '$jour/$mois/${date.year}';
}

String formaterDateHeure(DateTime date) {
  final heure = date.hour.toString().padLeft(2, '0');
  final minute = date.minute.toString().padLeft(2, '0');
  return '${formaterDate(date)} à $heure h $minute';
}
