import 'package:material_ui/material_ui.dart';

import '../models/scan.dart';
import '../theme/app_colors.dart';
import 'common.dart';

enum ScanCardAction { rename, delete }

/// "Scan Card" component: photo with a wavy green footer.
class ScanCard extends StatelessWidget {
  const ScanCard({
    super.key,
    required this.scan,
    required this.onTap,
    required this.onAction,
  });

  final Scan scan;
  final VoidCallback onTap;
  final ValueChanged<ScanCardAction> onAction;

  static String formatDate(DateTime d) =>
      '${d.month.toString().padLeft(2, '0')}/${d.day.toString().padLeft(2, '0')}/${(d.year % 100).toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.primary,
      elevation: 3,
      shadowColor: Colors.black26,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: InkWell(
        onTap: onTap,
        child: Stack(
          fit: StackFit.expand,
          children: [
            Positioned.fill(
              bottom: 40,
              child: AppImage(asset: scan.imageAsset, bytes: scan.imageBytes),
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              height: 72,
              child: ClipPath(
                clipper: _WaveClipper(),
                child: Container(color: AppColors.primary),
              ),
            ),
            Positioned(
              left: 14,
              right: 4,
              bottom: 10,
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          scan.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Text(
                          formatDate(scan.createdAt),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                  PopupMenuButton<ScanCardAction>(
                    icon: const Icon(Icons.more_vert, color: Colors.white),
                    tooltip: 'Scan options',
                    onSelected: onAction,
                    itemBuilder: (_) => const [
                      PopupMenuItem(
                        value: ScanCardAction.rename,
                        child: Text('Rename'),
                      ),
                      PopupMenuItem(
                        value: ScanCardAction.delete,
                        child: Text('Delete'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _WaveClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final w = size.width, h = size.height;
    return Path()
      ..moveTo(0, h * 0.30)
      ..cubicTo(w * 0.30, h * 0.02, w * 0.55, h * 0.42, w, h * 0.0)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}
