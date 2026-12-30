import 'package:bornier/calculs/calculs.dart';
import 'package:test/test.dart';

void main() {
  test('lireNombre accepte la virgule, le point et les espaces', () {
    expect(lireNombre('4,7'), 4.7);
    expect(lireNombre(' 4.7 '), 4.7);
    expect(lireNombre('10 000'), 10000);
    expect(lireNombre('-85'), -85);
  });

  test('lireNombre refuse ce qui n\'est pas un nombre fini', () {
    for (final texte in [
      '',
      '  ',
      'abc',
      '1,2,3',
      'NaN',
      'Infinity',
      '1e999',
    ]) {
      expect(() => lireNombre(texte), throwsFormatException, reason: texte);
    }
  });

  test('formaterNombre respecte le nombre de décimales', () {
    expect(formaterNombre(3.33333, 0), '3');
    expect(formaterNombre(3.33333, 2), '3,33');
    expect(formaterNombre(3.33333, 4), '3,3333');
    expect(formaterNombre(0, 2), '0,00');
  });

  test('Une valeur minuscule n\'est jamais affichée comme nulle', () {
    expect(formaterNombre(1.25e-8, 2), '1,25 × 10⁻⁸');
  });

  test('formaterAvecPrefixe choisit le bon multiple', () {
    expect(formaterAvecPrefixe(0.02553, 'A', 2), '25,53 mA');
    expect(formaterAvecPrefixe(1591.5, 'Hz', 1), '1,6 kHz');
    expect(formaterAvecPrefixe(12, 'V', 0), '12 V');
    expect(formaterAvecPrefixe(0, 'V', 1), '0,0 V');
  });

  test('Un résultat infini est refusé', () {
    expect(() => formaterNombre(double.infinity, 2), throwsArgumentError);
    expect(() => formaterDuree(double.infinity), throwsArgumentError);
  });

  test('Entiers et nombres compacts', () {
    expect(formaterEntier(350), '350');
    expect(formaterEntier(4294967294), '4\u00A0294\u00A0967\u00A0294');
    expect(formaterCompact(2.5), '2,5');
    expect(formaterCompact(10), '10');
  });

  test('Durées et dates', () {
    expect(formaterDuree(40), '0 min 40 s');
    expect(formaterDuree(125), '2 min 5 s');
    expect(formaterDuree(3700), '1 h 1 min 40 s');
    expect(formaterMinutes(45), '45 min');
    expect(formaterMinutes(125), '2 h 05');
    expect(
      formaterDateHeure(DateTime(2026, 12, 3, 9, 5)),
      '03/12/2026 à 09 h 05',
    );
  });
}
