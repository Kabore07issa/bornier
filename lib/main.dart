import 'package:material_ui/material_ui.dart';

import 'donnees/acces_donnees.dart';
import 'donnees/carnet.dart';
import 'donnees/catalogue.dart';
import 'donnees/connexion.dart';
import 'donnees/reglages.dart';
import 'donnees/stockage.dart';
import 'ecrans/accueil.dart';
import 'theme/theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final stockage = await Stockage.ouvrir();
  final reglages = Reglages(stockage);
  final catalogue = Catalogue(stockage);
  final connexion = Connexion();
  runApp(
    AccesDonnees(
      stockage: stockage,
      carnet: Carnet(stockage),
      catalogue: catalogue,
      reglages: reglages,
      connexion: connexion,
      child: const BornierApp(),
    ),
  );
  connexion.surveiller();
  // Premier lancement : rien en cache, on télécharge tout de suite.
  if (catalogue.etat == EtatCatalogue.vide) {
    catalogue.actualiser(reglages.urlCatalogue);
  }
}

class BornierApp extends StatelessWidget {
  const BornierApp({super.key});

  @override
  Widget build(BuildContext context) {
    final reglages = AccesDonnees.de(context).reglages;
    return ListenableBuilder(
      listenable: reglages,
      builder: (_, _) => MaterialApp(
        title: 'Bornier',
        debugShowCheckedModeBanner: false,
        theme: themeClair(),
        darkTheme: themeSombre(),
        themeMode: switch (reglages.theme) {
          ChoixTheme.automatique => ThemeMode.system,
          ChoixTheme.clair => ThemeMode.light,
          ChoixTheme.sombre => ThemeMode.dark,
        },
        locale: const Locale('fr'),
        supportedLocales: const [Locale('fr')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        home: const EcranAccueil(),
      ),
    );
  }
}
