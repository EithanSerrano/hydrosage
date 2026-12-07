import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../data/app_state.dart';
import '../models/almanac.dart';
import '../theme/app_colors.dart';
import '../widgets/common.dart';

/// Article page for a crop profile or a crop-health condition.
class AlmanacDetailScreen extends StatelessWidget {
  const AlmanacDetailScreen.crop(CropProfile this.crop, {super.key})
    : condition = null;
  const AlmanacDetailScreen.condition(CropCondition this.condition, {super.key})
    : crop = null;

  final CropProfile? crop;
  final CropCondition? condition;

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    const imageHeight = 305.0;
    final image = crop?.image ?? condition?.image;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: Colors.white,
        body: Stack(
          children: [
            SingleChildScrollView(
              child: Stack(
                children: [
                  SizedBox(
                    height: imageHeight + 40,
                    width: double.infinity,
                    child: AppImage(asset: image, placeholderIconSize: 56),
                  ),
                  Container(
                    margin: const EdgeInsets.only(top: imageHeight),
                    constraints: BoxConstraints(
                      minHeight: media.size.height - imageHeight,
                    ),
                    padding: const EdgeInsets.fromLTRB(20, 26, 20, 40),
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.vertical(
                        top: Radius.circular(28),
                      ),
                    ),
                    child: crop != null
                        ? _CropBody(crop: crop!)
                        : _ConditionBody(condition: condition!),
                  ),
                ],
              ),
            ),
            Positioned(
              top: media.padding.top + 12,
              left: 16,
              child: Material(
                color: Colors.black.withValues(alpha: 0.28),
                borderRadius: BorderRadius.circular(24),
                child: InkWell(
                  borderRadius: BorderRadius.circular(24),
                  onTap: () => Navigator.of(context).pop(),
                  child: const Padding(
                    padding: EdgeInsets.fromLTRB(10, 8, 14, 8),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.arrow_back, color: Colors.white, size: 22),
                        SizedBox(width: 12),
                        Text(
                          'Almanac',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            shadows: [
                              Shadow(color: Colors.black38, blurRadius: 6),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

List<Widget> _paragraphs(BuildContext context, List<String> ps) => [
  for (final p in ps)
    Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Text(p, style: Theme.of(context).textTheme.bodyMedium),
    ),
];

const _divider = Padding(
  padding: EdgeInsets.symmetric(vertical: 14),
  child: Divider(height: 1),
);

class _ConditionBody extends StatelessWidget {
  const _ConditionBody({required this.condition});
  final CropCondition condition;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TagChip(condition.type.label),
        const SizedBox(height: 14),
        Text(condition.name, style: text.headlineLarge),
        const SizedBox(height: 16),
        InfoBox(condition.summary),
        const SizedBox(height: 18),
        const SectionHeading(icon: Icons.eco_outlined, title: 'Overview'),
        const SizedBox(height: 10),
        ..._paragraphs(context, [condition.overview]),
        BulletBox(condition.overviewBullets),
        if (condition.causes.isNotEmpty) ...[
          _divider,
          const SectionHeading(
            icon: Icons.warning_amber_rounded,
            title: 'Causes',
            background: AppColors.orangeBg,
            foreground: AppColors.orange,
          ),
          const SizedBox(height: 10),
          ..._paragraphs(context, condition.causes),
        ],
        _divider,
        const SectionHeading(
          icon: Icons.health_and_safety_outlined,
          title: 'Treatment Plan',
        ),
        const SizedBox(height: 10),
        ..._paragraphs(context, condition.treatment),
      ],
    );
  }
}

class _CropBody extends StatelessWidget {
  const _CropBody({required this.crop});
  final CropProfile crop;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final state = context.watch<AppState>();
    final live = state.crops.firstWhere(
      (c) => c.id == crop.id,
      orElse: () => crop,
    );
    final isActiveCrop = state.activeCropId == crop.id;
    final p = crop.parameters;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const TagChip('Crop Profile'),
            const SizedBox(width: 8),
            if (isActiveCrop)
              const TagChip(
                'Growing now',
                background: AppColors.primary,
                foreground: Colors.white,
              )
            else if (!live.active)
              const TagChip(
                'Inactive',
                background: AppColors.surfaceMuted,
                foreground: AppColors.body,
              ),
          ],
        ),
        const SizedBox(height: 14),
        Text(crop.name, style: text.headlineLarge),
        const SizedBox(height: 4),
        Text(
          crop.scientificName,
          style: text.bodyMedium?.copyWith(color: AppColors.primary),
        ),
        const SizedBox(height: 16),
        InfoBox(crop.summary),
        const SizedBox(height: 18),
        const SectionHeading(icon: Icons.eco_outlined, title: 'Overview'),
        const SizedBox(height: 10),
        ..._paragraphs(context, crop.overview.split('\n\n')),
        BulletBox(crop.overviewBullets),
        const SizedBox(height: 10),
        ..._paragraphs(context, [crop.overviewFooter]),
        _divider,
        const SectionHeading(
          icon: Icons.water_drop_outlined,
          title: 'Cultivation',
          background: AppColors.blueBg,
          foreground: AppColors.blue,
        ),
        const SizedBox(height: 10),
        ..._paragraphs(context, crop.cultivation),
        _divider,
        const SectionHeading(
          icon: Icons.tune_rounded,
          title: 'Ideal Conditions',
        ),
        const SizedBox(height: 12),
        _ParamTable(
          rows: [
            ('Air temp', p.airTemp.format(digits: 0, unit: ' °C')),
            ('Water temp', p.waterTemp.format(digits: 0, unit: ' °C')),
            ('Solution pH', p.ph.format()),
            ('EC (early)', p.ecEarly.format(unit: ' mS/cm')),
            ('EC (late)', p.ecLate.format(unit: ' mS/cm')),
            (
              'Nutrient demand',
              switch (crop.nutrientDemand) {
                NutrientDemand.low => 'Low',
                NutrientDemand.medium => 'Medium',
                NutrientDemand.high => 'High',
              },
            ),
            ('Germination', '~${crop.daysGerminate} days'),
            ('Transplant', '~${crop.daysTransplant} days'),
            ('Harvest', '~${crop.daysHarvest} days'),
          ],
        ),
        const SizedBox(height: 22),
        if (!isActiveCrop)
          FilledButton.icon(
            onPressed: live.active
                ? () {
                    state.activeCropId = crop.id;
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          '${crop.name} is now the crop being monitored.',
                        ),
                      ),
                    );
                  }
                : null,
            icon: const Icon(Icons.spa_outlined),
            label: const Text('Set as growing crop'),
          ),
        const SizedBox(height: 8),
        if (!isActiveCrop)
          TextButton(
            onPressed: () => state.setCropActive(crop.id, !live.active),
            child: Text(
              live.active
                  ? 'Deactivate crop profile'
                  : 'Reactivate crop profile',
            ),
          ),
      ],
    );
  }
}

class _ParamTable extends StatelessWidget {
  const _ParamTable({required this.rows});
  final List<(String, String)> rows;

  @override
  Widget build(BuildContext context) => Container(
    decoration: BoxDecoration(
      color: AppColors.surfaceMuted,
      borderRadius: BorderRadius.circular(16),
    ),
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
    child: Column(
      children: [
        for (var i = 0; i < rows.length; i++) ...[
          if (i > 0) const Divider(height: 1),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    rows[i].$1,
                    style: const TextStyle(color: AppColors.body),
                  ),
                ),
                Text(
                  rows[i].$2,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    color: AppColors.ink,
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    ),
  );
}
