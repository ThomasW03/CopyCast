import 'package:copycast_app/api/models/media_item.dart';
import 'package:copycast_app/features/library/media_poster.dart';
import 'package:copycast_app/theme/tv_theme.dart';
import 'package:material_ui/material_ui.dart';

/// Music: a square record sleeve with the vinyl coming out of its right side.
class VinylSleeve extends StatelessWidget {
  const VinylSleeve({super.key, required this.item, required this.side, this.pulledOut = 0.2});

  final MediaItem item;

  /// Side of the sleeve.
  final double side;

  /// How far the record sticks out, as a share of [side].
  final double pulledOut;

  @override
  Widget build(BuildContext context) {
    final disc = side * 0.9;
    return SizedBox(
      width: side * (1 + pulledOut),
      height: side,
      child: Stack(
        children: [
          Positioned(
            right: 0,
            top: (side - disc) / 2,
            child: CustomPaint(size: Size.square(disc), painter: const _VinylPainter()),
          ),
          MediaPoster(item: item, width: side, aspectRatio: 1),
        ],
      ),
    );
  }
}

class _VinylPainter extends CustomPainter {
  const _VinylPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = size.width / 2;
    canvas.drawCircle(center, radius, Paint()..color = const Color(0xFF0C0806));
    final groove = Paint()
      ..color = VideoClubColors.wood
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    for (final share in const [0.99, 0.84, 0.69, 0.54]) {
      canvas.drawCircle(center, radius * share, groove);
    }
    canvas.drawCircle(center, radius * 0.3, Paint()..color = VideoClubColors.yellow);
  }

  @override
  bool shouldRepaint(_VinylPainter old) => false;
}
