import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/foundation.dart';

/// Vrai quand le téléphone est relié à un réseau. La valeur suit en temps réel
/// le passage en mode avion ou la perte du Wi-Fi.
class Connexion extends ValueNotifier<bool> {
  StreamSubscription<List<ConnectivityResult>>? _abonnement;

  Connexion() : super(true);

  Future<void> surveiller() async {
    final connectivite = Connectivity();
    _mettreAJour(await connectivite.checkConnectivity());
    _abonnement = connectivite.onConnectivityChanged.listen(_mettreAJour);
  }

  void _mettreAJour(List<ConnectivityResult> reseaux) {
    value = reseaux.any((r) => r != ConnectivityResult.none);
  }

  @override
  void dispose() {
    _abonnement?.cancel();
    super.dispose();
  }
}
