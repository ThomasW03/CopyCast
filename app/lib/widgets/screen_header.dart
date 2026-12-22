import 'package:copycast_app/theme/tv_theme.dart';
import 'package:material_ui/material_ui.dart';

/// The top of a screen: its title, an optional count, an optional widget on
/// the right, then the red rule of the video club.
class ScreenHeader extends StatelessWidget {
  const ScreenHeader({super.key, required this.title, this.leading, this.count, this.trailing, this.rule = true});

  final String title;

  /// Shown before the title, for the way back.
  final Widget? leading;
  final String? count;
  final Widget? trailing;
  final bool rule;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(96, 24, 96, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              if (leading != null) ...[leading!, const SizedBox(width: 40)],
              Expanded(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Flexible(
                      child: Semantics(
                        header: true,
                        child: Text(
                          title,
                          style: theme.textTheme.headlineMedium,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                    if (count != null) ...[
                      const SizedBox(width: 32),
                      Text(
                        count!,
                        style: theme.textTheme.bodyLarge!.copyWith(color: theme.colorScheme.onSurfaceVariant),
                      ),
                    ],
                  ],
                ),
              ),
              if (trailing != null) ...[const SizedBox(width: 32), Flexible(child: Align(alignment: Alignment.centerRight, child: trailing))],
            ],
          ),
          if (rule) ...[
            const SizedBox(height: 20),
            const SizedBox(height: 6, child: ColoredBox(color: VideoClubColors.red)),
          ],
        ],
      ),
    );
  }
}
