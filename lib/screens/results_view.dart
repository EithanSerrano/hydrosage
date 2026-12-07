import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../data/almanac_data.dart';
import '../data/app_state.dart';
import '../models/almanac.dart';
import '../models/scan.dart';
import '../theme/app_colors.dart';
import '../widgets/common.dart';
import 'almanac_detail_screen.dart';

/// Scan tab body: the current result, or a prompt to take a scan.
class ResultsTab extends StatelessWidget {
  const ResultsTab({super.key, required this.onNewScan});
  final VoidCallback onNewScan;

  @override
  Widget build(BuildContext context) {
    final scan = context.watch<AppState>().currentScan;
    if (scan == null) {
      return SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const IconCircle(icon: Icons.center_focus_weak, size: 72),
                const SizedBox(height: 16),
                Text(
                  'Scan a leaf',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 6),
                const Text(
                  'Frame a single leaf in good light and hold steady.',
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 18),
                FilledButton.icon(
                  onPressed: onNewScan,
                  icon: const Icon(Icons.photo_camera_outlined),
                  label: const Text('Open camera'),
                ),
              ],
            ),
          ),
        ),
      );
    }
    return ResultsView(scan: scan, onNewScan: onNewScan);
  }
}

class ResultsView extends StatelessWidget {
  const ResultsView({super.key, required this.scan, this.onNewScan});
  final Scan scan;
  final VoidCallback? onNewScan;

  @override
  Widget build(BuildContext context) {
    final condition = AlmanacData.conditionById(scan.diagnosis.conditionId);
    final crop = AlmanacData.cropById(scan.cropId);
    final cropName = (crop?.name ?? 'crop').toLowerCase();
    final text = Theme.of(context).textTheme;
    final media = MediaQuery.sizeOf(context);
    final imageHeight = media.height * 0.46;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: SingleChildScrollView(
        child: Stack(
          children: [
            SizedBox(
              height: imageHeight + 40,
              width: double.infinity,
              child: AppImage(asset: scan.imageAsset, bytes: scan.imageBytes),
            ),
            Container(
              margin: EdgeInsets.only(top: imageHeight),
              constraints: BoxConstraints(
                minHeight: media.height - imageHeight,
              ),
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 120),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Results', style: text.headlineMedium),
                  const SizedBox(height: 6),
                  Text.rich(
                    condition.isHealthy
                        ? TextSpan(
                            children: [
                              TextSpan(text: 'Your $cropName plant looks '),
                              const TextSpan(
                                text: 'healthy',
                                style: TextStyle(
                                  color: AppColors.primary,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const TextSpan(
                                text: '. No visible issues found.',
                              ),
                            ],
                          )
                        : TextSpan(
                            children: [
                              TextSpan(
                                text:
                                    'Your $cropName plant is currently suffering from ',
                              ),
                              TextSpan(
                                text: condition.name,
                                style: const TextStyle(
                                  color: AppColors.primary,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const TextSpan(text: '.'),
                            ],
                          ),
                    style: text.bodyLarge?.copyWith(color: AppColors.ink),
                  ),
                  const SizedBox(height: 16),
                  IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(
                          child: _ListCard(
                            icon: condition.isHealthy
                                ? Icons.trending_up_rounded
                                : Icons.warning_amber_rounded,
                            iconBg: condition.isHealthy
                                ? AppColors.mintStrong
                                : AppColors.orangeBg,
                            accent: condition.isHealthy
                                ? AppColors.primary
                                : AppColors.orange,
                            title: condition.isHealthy
                                ? 'Outlook:'
                                : 'This could lead to:',
                            items: condition.couldLeadTo,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _ListCard(
                            icon: Icons.health_and_safety_outlined,
                            iconBg: AppColors.mintStrong,
                            accent: AppColors.primary,
                            title: condition.isHealthy
                                ? 'Keep it healthy by:'
                                : 'Treat this by:',
                            items: condition.treatSteps,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  _AlmanacBanner(condition: condition, crop: crop),
                  const SizedBox(height: 14),
                  _DiagnosisMeta(scan: scan),
                  if (onNewScan != null) ...[
                    const SizedBox(height: 16),
                    OutlinedButton.icon(
                      onPressed: onNewScan,
                      icon: const Icon(Icons.photo_camera_outlined),
                      label: const Text('Scan another leaf'),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ListCard extends StatelessWidget {
  const _ListCard({
    required this.icon,
    required this.iconBg,
    required this.accent,
    required this.title,
    required this.items,
  });

  final IconData icon;
  final Color iconBg;
  final Color accent;
  final String title;
  final List<String> items;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: AppColors.surfaceMuted,
      borderRadius: BorderRadius.circular(18),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        IconCircle(
          icon: icon,
          background: iconBg,
          foreground: accent,
          size: 36,
        ),
        const SizedBox(height: 12),
        Text(
          title,
          style: const TextStyle(
            fontWeight: FontWeight.w800,
            fontSize: 14,
            color: AppColors.ink,
          ),
        ),
        const SizedBox(height: 8),
        for (var i = 0; i < items.length; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 18,
                  height: 18,
                  margin: const EdgeInsets.only(right: 8, top: 1),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: iconBg,
                    shape: BoxShape.circle,
                  ),
                  child: Text(
                    '${i + 1}',
                    style: TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w800,
                      color: accent,
                    ),
                  ),
                ),
                Expanded(
                  child: Text(
                    items[i],
                    style: const TextStyle(
                      fontSize: 13.5,
                      height: 1.35,
                      color: AppColors.ink,
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    ),
  );
}

class _AlmanacBanner extends StatelessWidget {
  const _AlmanacBanner({required this.condition, required this.crop});
  final CropCondition condition;
  final CropProfile? crop;

  @override
  Widget build(BuildContext context) {
    final topic = condition.isHealthy
        ? (crop?.name ?? 'your crop')
        : condition.name;
    return Material(
      color: AppColors.primary,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => condition.isHealthy && crop != null
                ? AlmanacDetailScreen.crop(crop!)
                : AlmanacDetailScreen.condition(condition),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 14, 10, 14),
          child: Row(
            children: [
              const IconCircle(
                icon: Icons.menu_book_outlined,
                background: Colors.white,
                foreground: AppColors.primary,
                size: 38,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                        text:
                            'Want to learn more about $topic? Check out through the ',
                      ),
                      const TextSpan(
                        text: 'Almanac',
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          decoration: TextDecoration.underline,
                          decorationColor: Colors.white,
                        ),
                      ),
                      const TextSpan(text: '.'),
                    ],
                  ),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 13.5,
                    height: 1.4,
                  ),
                ),
              ),
              const Icon(Icons.chevron_right, color: Colors.white),
            ],
          ),
        ),
      ),
    );
  }
}

/// Confidence, engine and pipeline stages; collapsed by default.
class _DiagnosisMeta extends StatelessWidget {
  const _DiagnosisMeta({required this.scan});
  final Scan scan;

  @override
  Widget build(BuildContext context) {
    final d = scan.diagnosis;
    final pct = (d.confidence * 100).round();
    return Theme(
      data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
      child: Material(
        type: MaterialType.transparency,
        child: ExpansionTile(
          tilePadding: EdgeInsets.zero,
          childrenPadding: const EdgeInsets.only(bottom: 8),
          title: Text(
            'Confidence $pct%  ·  ${d.source}',
            style: const TextStyle(fontSize: 13, color: AppColors.body),
          ),
          children: [
            if (d.source == 'On-device preview')
              const Padding(
                padding: EdgeInsets.only(bottom: 10),
                child: Text(
                  'This result comes from a simple on-device colour check, not the trained YOLOv11s-ECA + RBF-SVM model. Set a diagnosis server in Settings for full analysis.',
                  style: TextStyle(fontSize: 12.5, color: AppColors.body),
                ),
              ),
            if (scan.quality != null)
              _stage(
                'Laplacian variance ${scan.quality!.laplacianVariance.toStringAsFixed(0)} (${scan.quality!.blurPercent}% blurry)',
              ),
            for (final s in d.stages) _stage(s.label),
          ],
        ),
      ),
    );
  }

  Widget _stage(String label) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 2),
    child: Row(
      children: [
        const Icon(Icons.check_circle, size: 14, color: AppColors.primary),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            label,
            style: const TextStyle(fontSize: 12.5, color: AppColors.body),
          ),
        ),
      ],
    ),
  );
}
