import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../data/app_state.dart';
import '../models/hardware.dart';
import '../theme/app_colors.dart';
import '../widgets/common.dart';

/// Manual pump control with safety validation (manuscript Fig. 14).
class PumpControlScreen extends StatelessWidget {
  const PumpControlScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    return Scaffold(
      appBar: AppBar(title: const Text('Manual Pump Control')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
        children: [
          if (state.connectedUnit == null)
            Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: NoteBox.error(
                const Text(
                  'No hardware connected. Pump commands are disabled.',
                ),
              ),
            )
          else
            const Padding(
              padding: EdgeInsets.only(bottom: 14),
              child: Text(
                'Commands are checked against per-dose safety limits and the remaining solution before they are sent to the controller.',
                style: TextStyle(fontSize: 13, color: AppColors.body),
              ),
            ),
          for (final pump in state.pumps)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _PumpCard(pump: pump),
            ),
        ],
      ),
    );
  }
}

class _PumpCard extends StatefulWidget {
  const _PumpCard({required this.pump});
  final Pump pump;

  @override
  State<_PumpCard> createState() => _PumpCardState();
}

class _PumpCardState extends State<_PumpCard> {
  late double _amount = widget.pump.maxDoseMl >= 1000 ? 500 : 10;

  List<double> get _presets => widget.pump.maxDoseMl >= 1000
      ? const [250, 500, 1000]
      : const [5, 10, 25];

  void _dose() {
    final state = context.read<AppState>();
    final err = state.dose(widget.pump, _amount);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          err ??
              'Dosed ${_amount.toStringAsFixed(0)} mL of ${widget.pump.name}.',
        ),
        backgroundColor: err == null ? AppColors.primary : AppColors.danger,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pump = widget.pump;
    final low = pump.level < 0.25;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const IconCircle(icon: Icons.water_drop_outlined, size: 36),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      pump.name,
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 15,
                        color: AppColors.ink,
                      ),
                    ),
                    Text(
                      '${pump.reservoirMl.toStringAsFixed(0)} / ${pump.capacityMl.toStringAsFixed(0)} mL · max ${pump.maxDoseMl.toStringAsFixed(0)} mL/dose',
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.body,
                      ),
                    ),
                  ],
                ),
              ),
              TextButton(
                onPressed: () => context.read<AppState>().refillPump(pump),
                child: const Text('Refill'),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: pump.level,
              minHeight: 8,
              backgroundColor: AppColors.surfaceMuted,
              color: low ? AppColors.orange : AppColors.primary,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    for (final v in _presets)
                      ChoiceChip(
                        label: Text('${v.toStringAsFixed(0)} mL'),
                        selected: _amount == v,
                        onSelected: (_) => setState(() => _amount = v),
                        selectedColor: AppColors.mint,
                        showCheckmark: false,
                        visualDensity: VisualDensity.compact,
                        side: const BorderSide(color: AppColors.border),
                      ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              FilledButton(
                style: FilledButton.styleFrom(
                  minimumSize: const Size(84, 42),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: _dose,
                child: const Text('Dose'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
