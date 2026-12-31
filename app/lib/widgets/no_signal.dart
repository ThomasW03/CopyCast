import 'dart:math' as math;

import 'package:copycast_app/theme/tv_theme.dart';
import 'package:material_ui/material_ui.dart';

/// The full screen shown when the daemon does not answer: the colour bars of
/// a television without a signal, a message, then [actions].
class NoSignal extends StatelessWidget {
  const NoSignal({super.key, required this.title, required this.message, required this.actions});

  final String title;
  final String message;
  final List<Widget> actions;

  static const _bars = [
    VideoClubColors.cream,
    VideoClubColors.yellow,
    VideoClubColors.teal,
    VideoClubColors.plum,
    VideoClubColors.red,
    VideoClubColors.blue,
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ExcludeSemantics(
              child: SizedBox(
                height: math.min(200.0, constraints.maxHeight * 0.18),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [for (final color in _bars) Expanded(child: ColoredBox(color: color))],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(64),
              child: Column(
                children: [
                  Semantics(
                    liveRegion: true,
                    child: Column(
                      children: [
                        Text(title, style: theme.textTheme.headlineMedium, textAlign: TextAlign.center),
                        const SizedBox(height: 24),
                        Text(
                          message,
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodyLarge!.copyWith(color: theme.colorScheme.onSurfaceVariant),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 56),
                  Wrap(spacing: 32, runSpacing: 24, children: actions),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
