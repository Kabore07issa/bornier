import 'dart:math';

/// mW = 10^(dBm / 10)
double dbmVersMw(double dbm) => pow(10, dbm / 10).toDouble();

/// dBm = 10 log10(mW). Lève [ArgumentError] si mw <= 0.
double mwVersDbm(double mw) {
  if (mw <= 0) {
    throw ArgumentError('Une puissance en mW doit être supérieure à 0.');
  }
  return 10 * _log10(mw);
}

/// Rapport de puissances correspondant à un gain en dB.
double dbVersRapport(double db) => pow(10, db / 10).toDouble();

/// Affaiblissement en espace libre en dB : d en km, f en MHz.
/// FSPL = 20 log10(d) + 20 log10(f) + 32,44
double affaiblissementEspaceLibre(double dKm, double fMhz) {
  if (dKm <= 0 || fMhz <= 0) {
    throw ArgumentError(
      'La distance et la fréquence doivent être supérieures à 0.',
    );
  }
  return 20 * _log10(dKm) + 20 * _log10(fMhz) + 32.44;
}

/// `log` de dart:math est un logarithme népérien, d'où la division par ln(10).
double _log10(double x) => log(x) / ln10;

class BilanLiaison {
  final double fspl, puissanceRecue, marge;
  final bool liaisonOk;
  BilanLiaison(this.fspl, this.puissanceRecue, this.marge, this.liaisonOk);
}

/// Prx = Ptx + Gtx + Grx - FSPL - pertes ; marge = Prx - sensibilité ;
/// la liaison est possible si marge >= 0.
BilanLiaison bilanLiaison({
  required double ptxDbm,
  required double gtxDbi,
  required double grxDbi,
  required double dKm,
  required double fMhz,
  required double pertesDb,
  required double sensibiliteDbm,
}) {
  final fspl = affaiblissementEspaceLibre(dKm, fMhz);
  final puissanceRecue = ptxDbm + gtxDbi + grxDbi - fspl - pertesDb;
  final marge = puissanceRecue - sensibiliteDbm;
  return BilanLiaison(fspl, puissanceRecue, marge, marge >= 0);
}

/// Durée en secondes : taille en Mo x 8 / débit en Mbit/s.
/// Lève [ArgumentError] si le débit est inférieur ou égal à 0.
double dureeTransfert(double tailleMo, double debitMbps) {
  if (debitMbps <= 0) {
    throw ArgumentError('Le débit doit être supérieur à 0 Mbit/s.');
  }
  if (tailleMo < 0) {
    throw ArgumentError('La taille du fichier ne peut pas être négative.');
  }
  return tailleMo * 8 / debitMbps;
}
