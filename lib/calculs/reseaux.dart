/// Caractéristiques d'un réseau IPv4.
class ReseauIPv4 {
  final String adresse, masque, reseau, diffusion, premiere, derniere;
  final int prefixe, hotes;
  ReseauIPv4(
    this.adresse,
    this.masque,
    this.reseau,
    this.diffusion,
    this.premiere,
    this.derniere,
    this.prefixe,
    this.hotes,
  );
}

const int _tousLesBits = 0xFFFFFFFF;

/// Range les quatre octets dans un entier de 32 bits.
/// Lève [FormatException] si l'adresse est invalide.
int ipVersEntier(String ip) {
  final octets = ip.trim().split('.');
  if (octets.length != 4) {
    throw const FormatException(
      'Une adresse IPv4 comporte quatre nombres séparés par des points.',
    );
  }
  var resultat = 0;
  for (final octet in octets) {
    resultat = resultat * 256 + _lireOctet(octet);
  }
  return resultat;
}

int _lireOctet(String texte) {
  if (!RegExp(r'^\d{1,3}$').hasMatch(texte)) {
    throw FormatException('« $texte » n\'est pas un nombre entre 0 et 255.');
  }
  final octet = int.parse(texte);
  if (octet > 255) {
    throw FormatException('$octet dépasse 255, la limite d\'un octet.');
  }
  return octet;
}

String entierVersIp(int n) {
  return [n >> 24, n >> 16, n >> 8, n].map((v) => v & 0xFF).join('.');
}

/// Lève [RangeError] si p < 0 ou p > 32.
int masqueDepuisPrefixe(int p) {
  if (p < 0 || p > 32) {
    throw RangeError.range(p, 0, 32, 'p', 'Le préfixe va de 0 à 32');
  }
  return (_tousLesBits << (32 - p)) & _tousLesBits;
}

/// Masque inversé, utilisé dans les listes de contrôle d'accès.
int masqueInverse(int p) => _tousLesBits - masqueDepuisPrefixe(p);

ReseauIPv4 calculerReseau(String ip, int prefixe) {
  final adresse = ipVersEntier(ip);
  final masque = masqueDepuisPrefixe(prefixe);
  final reseau = adresse & masque;
  final diffusion = reseau + masqueInverse(prefixe);
  // En /31 et /32, il ne reste aucune adresse entre le réseau et la diffusion.
  final aDesHotes = prefixe <= 30;
  return ReseauIPv4(
    entierVersIp(adresse),
    entierVersIp(masque),
    entierVersIp(reseau),
    entierVersIp(diffusion),
    entierVersIp(aDesHotes ? reseau + 1 : reseau),
    entierVersIp(aDesHotes ? diffusion - 1 : diffusion),
    prefixe,
    aDesHotes ? diffusion - reseau - 1 : 0,
  );
}

/// Découpe en [n] sous-réseaux de même taille (n puissance de 2).
/// Lève [ArgumentError] si n n'est pas une puissance de 2 ou si le préfixe
/// obtenu dépasse 30.
List<ReseauIPv4> decouperReseau(String ip, int prefixe, int n) {
  if (n < 1 || n & (n - 1) != 0) {
    throw ArgumentError('Le nombre de sous-réseaux doit être 1, 2, 4, 8, 16…');
  }
  final bitsEmpruntes = n.bitLength - 1;
  final nouveauPrefixe = prefixe + bitsEmpruntes;
  if (nouveauPrefixe > 30) {
    throw ArgumentError(
      'Découper un /$prefixe en $n donne des /$nouveauPrefixe : '
      'la limite est /30.',
    );
  }
  final depart = ipVersEntier(ip) & masqueDepuisPrefixe(prefixe);
  final taille = masqueInverse(nouveauPrefixe) + 1;
  return [
    for (var i = 0; i < n; i++)
      calculerReseau(entierVersIp(depart + i * taille), nouveauPrefixe),
  ];
}

final Map<int, RegExp> _chiffresAutorises = {
  2: RegExp(r'^[01]+$'),
  10: RegExp(r'^[0-9]+$'),
  16: RegExp(r'^[0-9A-Fa-f]+$'),
};

/// Bases 2, 10 ou 16 ; résultat en majuscules, sans préfixe 0x.
/// Lève [FormatException] si la valeur est invalide pour la base de départ.
String convertirBase(String valeur, int depuis, int vers) {
  final motif = _chiffresAutorises[depuis];
  if (motif == null || !_chiffresAutorises.containsKey(vers)) {
    throw ArgumentError('Les bases acceptées sont 2, 10 et 16.');
  }
  final texte = valeur.trim();
  if (!motif.hasMatch(texte)) {
    throw FormatException('« $texte » n\'est pas un nombre en base $depuis.');
  }
  // BigInt : aucune limite de taille, même pour une longue suite de bits.
  return BigInt.parse(texte, radix: depuis).toRadixString(vers).toUpperCase();
}
