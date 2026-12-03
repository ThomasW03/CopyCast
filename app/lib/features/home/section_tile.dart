import 'package:material_ui/material_ui.dart';

/// The look of one home entry: a large icon above its name.
class SectionTile extends StatelessWidget {
  const SectionTile({super.key, required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      width: 220,
      height: 180,
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 64),
          const SizedBox(height: 12),
          Text(label, style: theme.textTheme.titleLarge),
        ],
      ),
    );
  }
}
