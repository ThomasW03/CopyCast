import 'package:copycast_app/focus/tv_focusable.dart';
import 'package:copycast_app/theme/tv_theme.dart';
import 'package:material_ui/material_ui.dart';

/// One line of a list, such as an episode or a track: its title on the left
/// and, on the right, its length. It turns red when it has the focus.
class ListRow extends StatelessWidget {
  const ListRow({super.key, required this.title, required this.onActivate, this.trailing, this.autofocus = false});

  final String title;
  final String? trailing;
  final VoidCallback onActivate;
  final bool autofocus;

  static const height = 96.0;

  @override
  Widget build(BuildContext context) {
    return TvFocusable(
      label: trailing == null ? title : '$title, $trailing',
      autofocus: autofocus,
      onActivate: onActivate,
      focusScale: 1,
      borderRadius: 12,
      child: Builder(
        builder: (context) {
          final theme = Theme.of(context);
          final focused = TvFocusable.isFocused(context);
          return Container(
            height: height - 2 * TvFocusable.borderWidth,
            padding: const EdgeInsets.symmetric(horizontal: 32 - TvFocusable.borderWidth),
            decoration: BoxDecoration(
              color: focused ? VideoClubColors.red : theme.colorScheme.surface,
              borderRadius: BorderRadius.circular(6),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    title,
                    style: theme.textTheme.titleLarge!.copyWith(
                      color: focused ? VideoClubColors.paper : VideoClubColors.cream,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                if (trailing != null) ...[
                  const SizedBox(width: 24),
                  Text(
                    trailing!,
                    style: theme.textTheme.bodyLarge!.copyWith(
                      color: focused ? VideoClubColors.paper : theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ],
            ),
          );
        },
      ),
    );
  }
}
