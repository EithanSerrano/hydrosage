import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../data/almanac_data.dart';
import '../data/app_state.dart';
import '../models/almanac.dart';
import '../theme/app_colors.dart';
import '../widgets/common.dart';
import 'almanac_detail_screen.dart';

class AlmanacScreen extends StatefulWidget {
  const AlmanacScreen({super.key});

  @override
  State<AlmanacScreen> createState() => _AlmanacScreenState();
}

class _AlmanacScreenState extends State<AlmanacScreen> {
  String _query = '';

  bool _match(String s) => s.toLowerCase().contains(_query.toLowerCase());

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final crops = state.crops
        .where(
          (c) => _query.isEmpty || _match(c.name) || _match(c.scientificName),
        )
        .toList();

    final featured = AlmanacData.featuredConditionIds;
    final conditions =
        AlmanacData.conditions
            .where(
              (c) =>
                  _query.isEmpty ||
                  _match(c.name) ||
                  _match(c.summary) ||
                  c.treatSteps.any(_match),
            )
            .toList()
          ..sort((a, b) {
            int rank(CropCondition c) {
              final i = featured.indexOf(c.id);
              return i < 0 ? featured.length : i;
            }

            return rank(a).compareTo(rank(b));
          });

    List<CropCondition> ofType(ConditionType t) =>
        conditions.where((c) => c.type == t).toList();

    final sections = [
      ('Common Diseases', 'disease', ofType(ConditionType.disease)),
      (
        'Nutrient Deficiencies',
        'deficiency',
        ofType(ConditionType.nutrientDeficiency),
      ),
      (
        'Physiological Disorders',
        'disorder',
        ofType(ConditionType.physiologicalDisorder),
      ),
    ];

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 120),
        children: [
          Row(
            children: [
              const IconCircle(icon: Icons.eco_outlined, size: 44),
              const SizedBox(width: 12),
              Text(
                'Almanac',
                style: Theme.of(context).textTheme.headlineMedium,
              ),
            ],
          ),
          const SizedBox(height: 18),
          TextField(
            onChanged: (v) => setState(() => _query = v.trim()),
            decoration: const InputDecoration(
              hintText: 'Search disease name... plant profile... treatment...',
              prefixIcon: Icon(Icons.search, color: AppColors.muted),
            ),
          ),
          const SizedBox(height: 22),
          if (crops.isNotEmpty) ...[
            SectionTitleRow(
              title: 'Crop Profiles',
              trailing: '${crops.length} crop${crops.length == 1 ? '' : 's'}',
            ),
            for (final c in crops)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: ListRowCard(
                  title: c.name,
                  subtitle: c.scientificName,
                  description: c.shortDescription,
                  asset: c.thumbnail ?? c.image,
                  dimmed: !c.active,
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => AlmanacDetailScreen.crop(c),
                    ),
                  ),
                ),
              ),
            const SizedBox(height: 10),
          ],
          for (final (title, noun, items) in sections)
            if (items.isNotEmpty) ...[
              SectionTitleRow(
                title: title,
                trailing:
                    '${items.length} ${items.length == 1 ? noun : _plural(noun)}',
              ),
              for (final c in items)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: ListRowCard(
                    title: c.name,
                    description: c.summary,
                    asset: c.image,
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => AlmanacDetailScreen.condition(c),
                      ),
                    ),
                  ),
                ),
              const SizedBox(height: 10),
            ],
          if (crops.isEmpty && conditions.isEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 40),
              child: Center(child: Text('No results for “$_query”')),
            ),
        ],
      ),
    );
  }

  static String _plural(String noun) => switch (noun) {
    'deficiency' => 'deficiencies',
    _ => '${noun}s',
  };
}
