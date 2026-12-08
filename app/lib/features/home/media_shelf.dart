import 'package:copycast_app/api/models/media_item.dart';
import 'package:copycast_app/features/library/media_format.dart';
import 'package:copycast_app/features/library/media_poster.dart';
import 'package:copycast_app/focus/tv_focusable.dart';
import 'package:copycast_app/theme/tv_theme.dart';
import 'package:material_ui/material_ui.dart';

/// A shelf of the video club: covers seen from the front, standing on a
/// wooden plank, with their title written horizontally under it.
class MediaShelf extends StatelessWidget {
  const MediaShelf({super.key, required this.items, required this.onActivate});

  final List<MediaItem> items;
  final ValueChanged<MediaItem> onActivate;

  static const coverWidth = 260.0;

  /// Height of a cover with its focus border: where the plank starts.
  static const _plankTop = coverWidth * 3 / 2 + 2 * TvFocusable.borderWidth;

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        const Positioned(top: _plankTop, left: 0, right: 0, child: ShelfPlank()),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          clipBehavior: Clip.none,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final item in items)
                Padding(
                  padding: const EdgeInsets.only(right: 24),
                  child: _ShelfItem(item: item, onActivate: () => onActivate(item)),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ShelfItem extends StatelessWidget {
  const _ShelfItem({required this.item, required this.onActivate});

  final MediaItem item;
  final VoidCallback onActivate;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TvFocusable(
          label: mediaLabel(item),
          onActivate: onActivate,
          child: MediaPoster(item: item, width: MediaShelf.coverWidth),
        ),
        const SizedBox(height: ShelfPlank.height + 16),
        // The focusable cover already says the title to screen readers.
        ExcludeSemantics(
          child: Padding(
            padding: const EdgeInsets.only(left: TvFocusable.borderWidth),
            child: SizedBox(
              width: MediaShelf.coverWidth,
              child: Text(
                item.title,
                style: Theme.of(context).textTheme.titleLarge,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// A shelf with nothing on it yet: a word of explanation above the plank.
/// It takes no focus.
class EmptyShelf extends StatelessWidget {
  const EmptyShelf({super.key, required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          height: 72,
          child: Align(
            alignment: Alignment.bottomLeft,
            child: Padding(
              padding: const EdgeInsets.only(left: TvFocusable.borderWidth, bottom: 12),
              child: Text(message, style: theme.textTheme.bodyLarge!.copyWith(color: theme.colorScheme.onSurfaceVariant)),
            ),
          ),
        ),
        const ShelfPlank(),
      ],
    );
  }
}

/// The wooden board of a shelf.
class ShelfPlank extends StatelessWidget {
  const ShelfPlank({super.key});

  static const height = 22.0;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      decoration: BoxDecoration(
        color: VideoClubColors.wood,
        borderRadius: BorderRadius.circular(3),
        boxShadow: const [BoxShadow(color: Color(0x80000000), offset: Offset(0, 12), blurRadius: 22)],
      ),
    );
  }
}
