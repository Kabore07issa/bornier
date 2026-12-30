import 'package:bornier/calculs/calculs.dart';
import 'package:test/test.dart';

BilanLiaison _bilan(double distanceKm) => bilanLiaison(
  ptxDbm: 20,
  gtxDbi: 12,
  grxDbi: 12,
  dKm: distanceKm,
  fMhz: 2400,
  pertesDb: 3,
  sensibiliteDbm: -85,
);

void main() {
  group('dBm et mW', () {
    test('dBm vers mW', () {
      expect(dbmVersMw(30), closeTo(1000, 1e-9));
      expect(dbmVersMw(0), closeTo(1, 1e-12));
      expect(dbmVersMw(-30), closeTo(0.001, 1e-12));
    });

    test('mW vers dBm', () {
      expect(mwVersDbm(100), closeTo(20, 1e-9));
    });

    test('Une puissance nulle ou négative est refusée', () {
      expect(() => mwVersDbm(0), throwsArgumentError);
      expect(() => mwVersDbm(-1), throwsArgumentError);
    });

    test('3 dB doublent la puissance', () {
      expect(dbVersRapport(3), closeTo(2, 0.01));
    });
  });

  group('Bilan de liaison', () {
    test('Affaiblissement à 10 km et 2400 MHz', () {
      expect(affaiblissementEspaceLibre(10, 2400), closeTo(120.04, 0.01));
    });

    test('Une distance ou une fréquence nulle est refusée', () {
      expect(() => affaiblissementEspaceLibre(0, 2400), throwsArgumentError);
      expect(() => affaiblissementEspaceLibre(10, 0), throwsArgumentError);
    });

    test('Liaison possible à 10 km', () {
      final b = _bilan(10);
      expect(b.fspl, closeTo(120.04, 0.01));
      expect(b.puissanceRecue, closeTo(-79.04, 0.01));
      expect(b.marge, closeTo(5.96, 0.01));
      expect(b.liaisonOk, isTrue);
    });

    test('Liaison impossible à 30 km', () {
      final b = _bilan(30);
      expect(b.fspl, closeTo(129.59, 0.01));
      expect(b.puissanceRecue, closeTo(-88.59, 0.01));
      expect(b.marge, closeTo(-3.59, 0.01));
      expect(b.liaisonOk, isFalse);
    });
  });

  group('Durée de transfert', () {
    test('100 Mo à 20 Mbit/s prennent 40 s', () {
      expect(dureeTransfert(100, 20), closeTo(40, 1e-9));
    });

    test('Un débit nul ou une taille négative sont refusés', () {
      expect(() => dureeTransfert(100, 0), throwsArgumentError);
      expect(() => dureeTransfert(-1, 20), throwsArgumentError);
    });
  });
}
