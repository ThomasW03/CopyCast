import 'package:copycast_app/api/models/media_item.dart';
import 'package:copycast_app/features/library/media_poster.dart';
import 'package:copycast_app/theme/tv_theme.dart';
import 'package:material_ui/material_ui.dart';

/// A series: a case with a red edge, and two more stacked behind it.
class SeriesStack extends StatelessWidget {
  const SeriesStack({super.key, required this.item, required this.width});

  final MediaItem item;

  /// Width of the front case. The two others stick out on its right.
  final double width;

  @override
  Widget build(BuildContext context) {
    final step = width / 22;
    final height = width * 3 / 2;
    return SizedBox(
      width: width + 2 * step,
      height: height,
      child: Stack(
        children: [
          _behind(left: 2 * step, inset: 2 * step, color: VideoClubColors.plum),
          _behind(left: step, inset: step, color: VideoClubColors.teal),
          MediaPoster(item: item, width: width, edge: VideoClubColors.red),
        ],
      ),
    );
  }

  /// A case seen only by its right side, a little shorter than the one before.
  Widget _behind({required double left, required double inset, required Color color}) {
    return Positioned(
      left: left,
      width: width,
      top: inset,
      bottom: 0,
      child: DecoratedBox(decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(8))),
    );
  }
}
