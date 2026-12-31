import 'package:copycast_app/focus/tv_focusable.dart';
import 'package:copycast_app/theme/tv_theme.dart';
import 'package:material_ui/material_ui.dart';

/// A theme to choose in the settings: three of its colours, then its name,
/// with a check mark when it is the chosen one.
class ThemeCard extends StatelessWidget {
  const ThemeCard({
    super.key,
    required this.name,
    required this.colors,
    required this.selected,
    required this.onActivate,
    this.autofocus = false,
  });

  final String name;

  /// The background, the accent and the text colours of the theme.
  final List<Color> colors;
  final bool selected;
  final VoidCallback onActivate;
  final bool autofocus;

  static const width = 300.0;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return TvFocusable(
      label: name,
      selected: selected,
      autofocus: autofocus,
      onActivate: onActivate,
      child: Container(
        width: width,
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(color: theme.colorScheme.surface, borderRadius: BorderRadius.circular(12)),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ExcludeSemantics(
              child: Row(
                children: [
                  for (final color in colors)
                    Padding(
                      padding: const EdgeInsets.only(right: 6),
                      child: DecoratedBox(
                        decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(8)),
                        child: const SizedBox.square(dimension: 74),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            Text(
              selected ? '✓ $name' : name,
              style: theme.textTheme.titleLarge!.copyWith(color: VideoClubColors.cream),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}
