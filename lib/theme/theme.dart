import 'package:material_ui/material_ui.dart';

import 'couleurs.dart';

const String policeTitres = 'RobotoCondensed';

ThemeData themeClair() {
  final couleurs =
      ColorScheme.fromSeed(
        seedColor: Palette.petrole,
        dynamicSchemeVariant: DynamicSchemeVariant.neutral,
      ).copyWith(
        primary: Palette.petrole,
        onPrimary: Colors.white,
        secondaryContainer: const Color(0xFFD3E0E8),
        onSecondaryContainer: Palette.encre,
        surface: Palette.brume,
        surfaceContainerLowest: Colors.white,
        surfaceContainerLow: Colors.white,
        onSurface: Palette.encre,
        onSurfaceVariant: const Color(0xFF4A5963),
        outline: const Color(0xFF73828C),
        outlineVariant: const Color(0xFFCAD4DB),
      );
  return _theme(couleurs, CouleursBornier.clair);
}

ThemeData themeSombre() {
  final couleurs =
      ColorScheme.fromSeed(
        seedColor: Palette.petrole,
        brightness: Brightness.dark,
        dynamicSchemeVariant: DynamicSchemeVariant.neutral,
      ).copyWith(
        primary: Palette.jauneTest,
        onPrimary: Palette.encre,
        secondaryContainer: const Color(0xFF2F434F),
        onSecondaryContainer: const Color(0xFFE4EAED),
        surface: Palette.ardoise,
        surfaceContainerLowest: const Color(0xFF1C262C),
        surfaceContainerLow: const Color(0xFF1C262C),
        onSurface: const Color(0xFFE4EAED),
        onSurfaceVariant: const Color(0xFFAFBDC5),
        outline: const Color(0xFF82929C),
        outlineVariant: const Color(0xFF35444D),
      );
  return _theme(couleurs, CouleursBornier.sombre);
}

ThemeData _theme(ColorScheme couleurs, CouleursBornier bornier) {
  final base = ThemeData(colorScheme: couleurs, fontFamily: 'Roboto');
  return base.copyWith(
    extensions: [bornier],
    textTheme: _textes(base.textTheme),
    appBarTheme: AppBarTheme(
      backgroundColor: couleurs.surface,
      titleTextStyle: _textes(base.textTheme).titleLarge,
    ),
    inputDecorationTheme: InputDecorationThemeData(
      filled: true,
      fillColor: couleurs.surfaceContainerLowest,
      border: const OutlineInputBorder(),
      enabledBorder: OutlineInputBorder(
        borderSide: BorderSide(color: couleurs.outline),
      ),
      errorMaxLines: 3,
      helperMaxLines: 3,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(64, 52),
        shape: _formeBouton,
        textStyle: _texteBouton,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(64, 52),
        shape: _formeBouton,
        textStyle: _texteBouton,
      ),
    ),
    dividerTheme: DividerThemeData(color: couleurs.outlineVariant, space: 1),
  );
}

const _formeBouton = RoundedRectangleBorder(
  borderRadius: BorderRadius.all(Radius.circular(6)),
);

const _texteBouton = TextStyle(
  fontFamily: 'Roboto',
  fontSize: 16,
  fontWeight: FontWeight.w500,
);

/// Les titres utilisent une police étroite, comme les étiquettes de repérage
/// d'une armoire électrique.
TextTheme _textes(TextTheme base) {
  TextStyle titre(TextStyle? style, double taille) => style!.copyWith(
    fontFamily: policeTitres,
    fontWeight: FontWeight.w700,
    fontSize: taille,
    letterSpacing: 0,
  );
  return base.copyWith(
    headlineMedium: titre(base.headlineMedium, 30),
    titleLarge: titre(base.titleLarge, 23),
    titleMedium: titre(base.titleMedium, 19),
  );
}
