import 'package:copycast_app/focus/tv_focusable.dart';
import 'package:copycast_app/theme/tv_theme.dart';
import 'package:material_ui/material_ui.dart';

/// A text button that a remote can reach. It turns red when it has the focus.
class TvButton extends StatelessWidget {
  const TvButton({super.key, required this.label, required this.onActivate, this.autofocus = false});

  final String label;
  final VoidCallback onActivate;
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    return TvFocusable(
      label: label,
      autofocus: autofocus,
      onActivate: onActivate,
      child: Builder(
        builder: (context) {
          final theme = Theme.of(context);
          final focused = TvFocusable.isFocused(context);
          return Container(
            padding: const EdgeInsets.symmetric(horizontal: 48, vertical: 16),
            decoration: BoxDecoration(
              color: focused ? VideoClubColors.red : theme.colorScheme.surface,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              label,
              style: theme.textTheme.labelLarge!.copyWith(color: focused ? VideoClubColors.paper : VideoClubColors.cream),
            ),
          );
        },
      ),
    );
  }
}
