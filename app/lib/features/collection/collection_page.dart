import 'package:copycast_app/widgets/navigation_buttons.dart';
import 'package:material_ui/material_ui.dart';

/// The screen of one collection, such as a series, an album or a podcast: its
/// cover on the left and, on the right, its title, a line about it, optional
/// [tabs] and its [rows], which scroll.
///
/// The first row of [rows] should have the autofocus. [cover] is built by the
/// caller, with the width of [coverWidth].
class CollectionPage extends StatelessWidget {
  const CollectionPage({
    super.key,
    required this.cover,
    required this.title,
    required this.meta,
    required this.rows,
    this.tabs,
  });

  final Widget cover;
  final String title;
  final String meta;
  final Widget? tabs;
  final List<Widget> rows;

  static const coverWidth = 440.0;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(60, 24, 60, 0),
            child: Row(children: [BackTvButton(), SizedBox(width: 24), HomeTvButton()]),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(96, 24, 96, 0),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(width: coverWidth, child: Align(alignment: Alignment.topLeft, child: cover)),
                  const SizedBox(width: 80),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Semantics(
                          header: true,
                          child: Text(title, style: theme.textTheme.headlineMedium, maxLines: 1, overflow: TextOverflow.ellipsis),
                        ),
                        Text(meta, style: theme.textTheme.bodyLarge!.copyWith(color: theme.colorScheme.onSurfaceVariant)),
                        if (tabs != null) ...[const SizedBox(height: 24), tabs!],
                        const SizedBox(height: 24),
                        Expanded(
                          child: ListView.separated(
                            // Room for the focus border of the first and last rows.
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            itemCount: rows.length,
                            itemBuilder: (context, index) => rows[index],
                            separatorBuilder: (context, index) => const SizedBox(height: 12),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
