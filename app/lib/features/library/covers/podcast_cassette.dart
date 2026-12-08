import 'package:copycast_app/api/models/media_item.dart';
import 'package:copycast_app/features/library/media_poster.dart';
import 'package:copycast_app/theme/tv_theme.dart';
import 'package:material_ui/material_ui.dart';

/// A podcast: an audio cassette with the picture on its label. Its colour
/// depends on the item, so a shelf is not all the same.
class PodcastCassette extends StatelessWidget {
  const PodcastCassette({super.key, required this.item, required this.width});

  final MediaItem item;
  final double width;

  static const _colors = [
    VideoClubColors.teal,
    VideoClubColors.red,
    VideoClubColors.yellow,
    VideoClubColors.blue,
    VideoClubColors.plum,
  ];

  /// The cassette is drawn at this size, then scaled to [width].
  static const _size = Size(400, 250);

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      height: width * _size.height / _size.width,
      child: FittedBox(
        child: SizedBox.fromSize(
          size: _size,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: _colors[item.id % _colors.length],
              borderRadius: BorderRadius.circular(20),
            ),
            child: Stack(
              children: [
                _box(const Rect.fromLTWH(24, 22, 352, 150), VideoClubColors.paper, 12),
                _box(const Rect.fromLTWH(24, 46, 352, 10), VideoClubColors.red, 0),
                Positioned(left: 36, top: 34, child: MediaPoster(item: item, width: 126, aspectRatio: 1)),
                _box(const Rect.fromLTWH(178, 82, 186, 70), VideoClubColors.background, 35),
                ..._reel(213),
                ..._reel(329),
                _box(const Rect.fromLTWH(80, 195, 240, 55), VideoClubColors.background, 8),
                _dot(const Offset(129, 222), 9, VideoClubColors.cream),
                _dot(const Offset(271, 222), 9, VideoClubColors.cream),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _box(Rect rect, Color color, double radius) {
    return Positioned.fromRect(
      rect: rect,
      child: DecoratedBox(decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(radius))),
    );
  }

  Widget _dot(Offset center, double radius, Color color) {
    return _box(Rect.fromCircle(center: center, radius: radius), color, radius);
  }

  List<Widget> _reel(double x) {
    return [
      _dot(Offset(x, 117), 27, VideoClubColors.cream),
      _dot(Offset(x, 117), 9, VideoClubColors.background),
    ];
  }
}
