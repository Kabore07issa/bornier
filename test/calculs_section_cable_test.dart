import 'package:bornier/calculs/calculs.dart';
import 'package:test/test.dart';

ChoixCable _choisir({
  double courant = 10,
  double longueur = 20,
  double tension = 48,
  double chute = 3,
  String materiau = 'Cuivre',
}) => choisirSection(
  courantA: courant,
  longueurM: longueur,
  tensionV: tension,
  chuteMaxPourcent: chute,
  materiau: materiau,
);

void main() {
  test('Chute de tension : 2 x 0,0225 x 20 x 10 / 6 = 1,5 V', () {
    final chute = chuteTension(
      courantA: 10,
      longueurM: 20,
      sectionMm2: 6,
      resistivite: 0.0225,
    );
    expect(chute, closeTo(1.5, 1e-9));
  });

  test('48 V, 10 A, 20 m, 3 % : 6,25 mm² calculés, 10 mm² à poser', () {
    final choix = _choisir();
    expect(choix.sectionCalculee, closeTo(6.25, 1e-9));
    expect(choix.sectionNormalisee, 10);
    expect(choix.chuteVolts, closeTo(0.9, 1e-9));
    expect(choix.chutePourcent, closeTo(1.875, 1e-9));
  });

  test('La section retenue respecte toujours la chute admise', () {
    for (final longueur in [1.0, 5.0, 12.0, 40.0, 100.0]) {
      final choix = _choisir(longueur: longueur);
      expect(choix.chutePourcent, lessThanOrEqualTo(3));
    }
  });

  test('L\'aluminium demande une section plus grosse que le cuivre', () {
    expect(_choisir(longueur: 30).sectionNormalisee, 10);
    final aluminium = _choisir(longueur: 30, materiau: 'Aluminium');
    expect(aluminium.sectionCalculee, closeTo(15, 1e-9));
    expect(aluminium.sectionNormalisee, 16);
  });

  test('Une section calculée égale à une section du commerce est retenue', () {
    expect(_choisir(materiau: 'Aluminium').sectionNormalisee, 10);
  });

  test('Les entrées invalides sont refusées', () {
    expect(() => _choisir(courant: 0), throwsArgumentError);
    expect(() => _choisir(longueur: -5), throwsArgumentError);
    expect(() => _choisir(tension: 0), throwsArgumentError);
    expect(() => _choisir(chute: 0), throwsArgumentError);
    expect(() => _choisir(chute: 100), throwsArgumentError);
    expect(() => _choisir(materiau: 'Or'), throwsArgumentError);
  });

  test('Une ligne trop longue pour le tableau est refusée', () {
    expect(() => _choisir(longueur: 5000), throwsArgumentError);
  });
}
