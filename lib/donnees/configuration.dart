/// Adresse publique du catalogue du groupe.
///
/// Elle peut être remplacée à la compilation, sans toucher au code :
/// `flutter build apk --dart-define=URL_CATALOGUE=https://...`
/// et par l'utilisateur, dans les réglages de l'application.
const String urlCatalogueParDefaut = String.fromEnvironment(
  'URL_CATALOGUE',
  defaultValue: 'https://raw.githubusercontent.com/Kabore07issa/bornier/main/catalogue/catalogue.json',
);
