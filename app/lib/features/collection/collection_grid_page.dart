import 'package:copycast_app/api/models/collection.dart';
import 'package:copycast_app/api/models/collection_kind.dart';
import 'package:copycast_app/daemon_scope.dart';
import 'package:copycast_app/features/collection/collection_format.dart';
import 'package:copycast_app/features/collection/collection_screen.dart';
import 'package:copycast_app/features/library/media_card.dart';
import 'package:copycast_app/features/section/empty_section.dart';
import 'package:copycast_app/l10n/app_localizations.dart';
import 'package:copycast_app/widgets/load_view.dart';
import 'package:copycast_app/widgets/navigation_buttons.dart';
import 'package:copycast_app/widgets/screen_header.dart';
import 'package:material_ui/material_ui.dart';

/// The series, albums or podcasts of the library, one card each, with what
/// each holds under its title. The first card has the focus.
class CollectionGridPage extends StatelessWidget {
  const CollectionGridPage({super.key, required this.kind, required this.title});

  final CollectionKind kind;
  final String title;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    return Scaffold(
      body: LoadView<List<Collection>>(
        load: () => DaemonScope.of(context).listCollections(kind: kind),
        isEmpty: (collections) => collections.isEmpty,
        emptyBuilder: (context) => EmptySection(title: title),
        builder: (context, collections) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ScreenHeader(title: title, leading: const HomeTvButton(), rule: true),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(90, 32, 90, 48),
                child: Wrap(
                  spacing: 16,
                  runSpacing: 24,
                  children: [
                    for (final (index, collection) in collections.indexed)
                      MediaCard(
                        item: coverOf(collection),
                        subtitle: collectionDetail(strings, collection),
                        autofocus: index == 0,
                        onActivate: () => _open(context, collection),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _open(BuildContext context, Collection collection) {
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => CollectionScreen(collection: collection)));
  }
}
