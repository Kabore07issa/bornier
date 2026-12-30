import 'package:bornier/calculs/calculs.dart';
import 'package:test/test.dart';

void main() {
  group('Adresses et masques', () {
    test('Conversion dans les deux sens', () {
      expect(ipVersEntier('192.168.1.1'), 3232235777);
      expect(entierVersIp(3232235777), '192.168.1.1');
      expect(entierVersIp(ipVersEntier('255.255.255.255')), '255.255.255.255');
    });

    test('Les adresses mal formées sont refusées', () {
      const mauvaises = [
        '192.168.1.300',
        '10.0.0',
        '1.2.3.4.5',
        'abc.1.2.3',
        '1..2.3',
        '-1.2.3.4',
        '',
      ];
      for (final ip in mauvaises) {
        expect(() => ipVersEntier(ip), throwsFormatException, reason: ip);
      }
    });

    test('Masques aux limites', () {
      expect(entierVersIp(masqueDepuisPrefixe(0)), '0.0.0.0');
      expect(entierVersIp(masqueDepuisPrefixe(26)), '255.255.255.192');
      expect(entierVersIp(masqueDepuisPrefixe(32)), '255.255.255.255');
      expect(entierVersIp(masqueInverse(26)), '0.0.0.63');
    });

    test('Un préfixe hors de 0 à 32 est refusé', () {
      expect(() => masqueDepuisPrefixe(-1), throwsRangeError);
      expect(() => masqueDepuisPrefixe(33), throwsRangeError);
    });
  });

  group('Calculateur IPv4', () {
    test('192.168.10.77/26', () {
      final r = calculerReseau('192.168.10.77', 26);
      expect(r.masque, '255.255.255.192');
      expect(r.reseau, '192.168.10.64');
      expect(r.diffusion, '192.168.10.127');
      expect(r.premiere, '192.168.10.65');
      expect(r.derniere, '192.168.10.126');
      expect(r.hotes, 62);
    });

    test('172.16.5.130/20', () {
      final r = calculerReseau('172.16.5.130', 20);
      expect(r.reseau, '172.16.0.0');
      expect(r.diffusion, '172.16.15.255');
      expect(r.hotes, 4094);
    });

    test('Cas limites /0, /30, /31 et /32', () {
      expect(calculerReseau('10.0.0.1', 0).hotes, 4294967294);
      expect(calculerReseau('10.0.0.1', 30).hotes, 2);
      expect(calculerReseau('10.0.0.1', 31).hotes, 0);
      expect(calculerReseau('10.0.0.1', 32).hotes, 0);
    });

    test('Une adresse invalide est refusée', () {
      expect(() => calculerReseau('192.168.1.300', 24), throwsFormatException);
    });
  });

  group('Découpage en sous-réseaux', () {
    test('192.168.1.0/24 en 4', () {
      final liste = decouperReseau('192.168.1.0', 24, 4);
      expect(liste.map((r) => r.reseau), [
        '192.168.1.0',
        '192.168.1.64',
        '192.168.1.128',
        '192.168.1.192',
      ]);
      expect(liste.every((r) => r.prefixe == 26 && r.hotes == 62), isTrue);
    });

    test('Découper en 1 redonne le réseau de départ', () {
      final liste = decouperReseau('10.0.0.5', 8, 1);
      expect(liste.single.reseau, '10.0.0.0');
      expect(liste.single.prefixe, 8);
    });

    test('Un nombre qui n\'est pas une puissance de 2 est refusé', () {
      for (final n in [-4, 0, 3, 6]) {
        expect(
          () => decouperReseau('192.168.1.0', 24, n),
          throwsArgumentError,
          reason: '$n',
        );
      }
    });

    test('Un préfixe final au-delà de /30 est refusé', () {
      expect(decouperReseau('192.168.1.0', 28, 4), hasLength(4));
      expect(() => decouperReseau('192.168.1.0', 28, 8), throwsArgumentError);
    });
  });

  group('Convertisseur de bases', () {
    test('Valeurs de l\'annexe B', () {
      expect(convertirBase('255', 10, 2), '11111111');
      expect(convertirBase('FF', 16, 10), '255');
      expect(convertirBase('1010', 2, 16), 'A');
    });

    test('Les minuscules sont acceptées, le résultat est en majuscules', () {
      expect(convertirBase('cafe', 16, 16), 'CAFE');
    });

    test('Un nombre de plus de 64 bits reste exact', () {
      expect(convertirBase('F' * 20, 16, 2), '1' * 80);
    });

    test('Les valeurs invalides sont refusées', () {
      expect(() => convertirBase('102', 2, 10), throwsFormatException);
      expect(() => convertirBase('G1', 16, 10), throwsFormatException);
      expect(() => convertirBase('-5', 10, 2), throwsFormatException);
      expect(() => convertirBase('', 10, 2), throwsFormatException);
    });
  });
}
