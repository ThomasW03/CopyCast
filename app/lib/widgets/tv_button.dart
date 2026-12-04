import 'package:copycast_app/focus/tv_focusable.dart';
import 'package:material_ui/material_ui.dart';

/// A text button that a remote can reach, with an optional icon.
class TvButton extends StatelessWidget {
  const TvButton({super.key, required this.label, required this.onActivate, this.icon, this.autofocus = false});

  final String label;
  final VoidCallback onActivate;
  final IconData? icon;
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return TvFocusable(
      label: label,
      autofocus: autofocus,
      onActivate: onActivate,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
        decoration: BoxDecoration(
          color: theme.colorScheme.surface,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[Icon(icon, size: 32), const SizedBox(width: 12)],
            Text(label, style: theme.textTheme.labelLarge),
          ],
        ),
      ),
    );
  }
}
