import 'package:bornier/calculs/calculs.dart';
import 'package:test/test.dart';

void main() {
  group('Code des couleurs', () {
    test('4 bandes : jaune violet rouge or = 4 700 Ω à 5 %', () {
      final r = decoderResistance(['jaune', 'violet', 'rouge', 'or']);
      expect(r.ohms, 4700);
      expect(r.tolerance, 5);
    });

    test('5 bandes : marron noir noir rouge marron = 10 000 Ω à 1 %', () {
      final r = decoderResistance([
        'marron',
        'noir',
        'noir',
        'rouge',
        'marron',
      ]);
      expect(r.ohms, 10000);
      expect(r.tolerance, 1);
    });

    test('4 bandes : rouge rouge orange argent = 22 000 Ω à 10 %', () {
      final r = decoderResistance(['rouge', 'rouge', 'orange', 'argent']);
      expect(r.ohms, 22000);
      expect(r.tolerance, 10);
    });

    test('Le multiplicateur or divise par 10', () {
      final r = decoderResistance(['vert', 'bleu', 'noir', 'or', 'or']);
      expect(r.ohms, 56);
      expect(r.tolerance, 5);
    });

    test('Le multiplicateur argent divise par 100', () {
      expect(decoderResistance(['vert', 'bleu', 'argent', 'or']).ohms, 0.56);
    });

    test('Le multiplicateur blanc vaut 10⁹', () {
      expect(decoderResistance(['marron', 'noir', 'blanc', 'or']).ohms, 1e10);
    });

    test('Une couleur inconnue est refusée', () {
      expect(
        () => decoderResistance(['rose', 'noir', 'rouge', 'or']),
        throwsArgumentError,
      );
    });

    test('Une couleur à la mauvaise place est refusée', () {
      expect(
        () => decoderResistance(['or', 'noir', 'rouge', 'or']),
        throwsArgumentError,
      );
      expect(
        () => decoderResistance(['marron', 'noir', 'rouge', 'noir']),
        throwsArgumentError,
      );
    });

    test('3 ou 6 bandes sont refusées', () {
      expect(
        () => decoderResistance(['marron', 'noir', 'rouge']),
        throwsArgumentError,
      );
      expect(
        () => decoderResistance(List.filled(6, 'marron')),
        throwsArgumentError,
      );
    });
  });

  test('formaterOhms choisit l\'unité et retire les zéros inutiles', () {
    expect(formaterOhms(4700), '4.7 kΩ');
    expect(formaterOhms(22000), '22 kΩ');
    expect(formaterOhms(56), '56 Ω');
    expect(formaterOhms(1500000), '1.5 MΩ');
    expect(formaterOhms(100), '100 Ω');
    expect(formaterOhms(0.56), '0.56 Ω');
  });

  group('Loi d\'Ohm et puissance', () {
    test('Tension', () => expect(tension(470, 0.02), closeTo(9.4, 1e-9)));

    test('Courant', () => expect(courant(12, 470), closeTo(0.02553, 1e-5)));

    test('Résistance', () => expect(resistance(12, 0.025), closeTo(480, 1e-9)));

    test('Puissance', () => expect(puissance(12, 0.025), closeTo(0.3, 1e-9)));

    test('Une division par zéro est refusée', () {
      expect(() => courant(5, 0), throwsArgumentError);
      expect(() => resistance(5, 0), throwsArgumentError);
    });
  });

  group('Diviseur de tension', () {
    test('5 V, 10 kΩ et 20 kΩ donnent 3,3333 V', () {
      expect(diviseurTension(5, 10000, 20000), closeTo(3.3333, 1e-4));
    });

    test('R1 + R2 = 0 est refusé', () {
      expect(() => diviseurTension(5, 0, 0), throwsArgumentError);
    });
  });

  group('Résistance série d\'une LED', () {
    test('5 V, 2 V et 20 mA donnent 150 Ω et 60 mW', () {
      expect(resistanceLed(5, 2.0, 20), closeTo(150, 1e-9));
      expect(puissanceResistanceLed(5, 2.0, 20), closeTo(0.06, 1e-9));
    });

    test('Un courant nul ou une alimentation trop faible sont refusés', () {
      expect(() => resistanceLed(5, 2, 0), throwsArgumentError);
      expect(() => resistanceLed(2, 2, 20), throwsArgumentError);
    });
  });

  group('Circuit RC', () {
    test('Constante de temps', () {
      expect(constanteTempsRC(10000, 100e-6), closeTo(1.0, 1e-9));
    });

    test('Fréquence de coupure', () {
      expect(frequenceCoupureRC(1000, 100e-9), closeTo(1591.5, 0.1));
    });

    test('Un composant nul est refusé', () {
      expect(() => frequenceCoupureRC(0, 1e-6), throwsArgumentError);
      expect(() => constanteTempsRC(1000, 0), throwsArgumentError);
    });
  });
}
