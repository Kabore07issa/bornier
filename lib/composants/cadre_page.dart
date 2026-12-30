import 'package:material_ui/material_ui.dart';

/// Centre le contenu et limite sa largeur, pour rester lisible sur tablette
/// et en mode paysage.
class CadrePage extends StatelessWidget {
  final Widget child;
  final double largeurMax;

  const CadrePage({super.key, required this.child, this.largeurMax = 720});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: largeurMax),
          child: child,
        ),
      ),
    );
  }
}

/// Écran sans contenu : dit ce qui manque et propose quoi faire.
class MessageVide extends StatelessWidget {
  final IconData icone;
  final String titre, texte;
  final List<Widget> actions;

  const MessageVide({
    super.key,
    required this.icone,
    required this.titre,
    required this.texte,
    this.actions = const [],
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 40),
      child: Column(
        children: [
          Icon(icone, size: 40, color: theme.colorScheme.onSurfaceVariant),
          const SizedBox(height: 16),
          Text(
            titre,
            style: theme.textTheme.titleLarge,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            texte,
            style: theme.textTheme.bodyLarge,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            alignment: WrapAlignment.center,
            children: actions,
          ),
        ],
      ),
    );
  }
}

/// Demande une confirmation avant une action qui efface des données.
Future<bool> confirmer(
  BuildContext context, {
  required String titre,
  required String texte,
  required String action,
}) async {
  final reponse = await showDialog<bool>(
    context: context,
    builder: (context) {
      final couleurs = Theme.of(context).colorScheme;
      return AlertDialog(
        title: Text(titre),
        content: Text(texte),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Annuler'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: couleurs.error,
              foregroundColor: couleurs.onError,
            ),
            onPressed: () => Navigator.pop(context, true),
            child: Text(action),
          ),
        ],
      );
    },
  );
  return reponse ?? false;
}
