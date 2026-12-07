import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../data/app_state.dart';
import '../models/almanac.dart';
import '../models/hardware.dart';
import '../theme/app_colors.dart';
import '../widgets/common.dart';
import 'pump_control_screen.dart';

/// Solution chemistry & real-time telemetry, with nutrient reminders
/// comparing readings to the growing crop's thresholds (Fig. 23).
class TelemetryScreen extends StatelessWidget {
  const TelemetryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final unit = state.connectedUnit;
    final alerts = state.nutrientAlerts;
    final p = state.activeCrop.parameters;
    final ranges = <SensorKind, Range?>{
      SensorKind.ph: p.ph,
      SensorKind.ec: p.ecEarly,
      SensorKind.waterTemp: p.waterTemp,
      SensorKind.airTemp: p.airTemp,
      SensorKind.humidity: null,
      SensorKind.waterLevel: const Range(30, 100),
    };

    return Scaffold(
      appBar: AppBar(title: const Text('Nutrient Reminders')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
        children: [
          Text(
            unit == null
                ? 'No hardware connected. Connect a unit in Settings → Hardware.'
                : '${unit.name} · ${state.activeCrop.name} thresholds · simulated feed',
            style: const TextStyle(fontSize: 13, color: AppColors.body),
          ),
          const SizedBox(height: 14),
          if (alerts.isEmpty)
            NoteBox.success(
              const Text(
                'All readings are within the growing crop\'s ideal ranges.',
              ),
            )
          else
            for (final a in alerts)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: NoteBox.warning(
                  Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(
                          text: '${a.kind.label} ${a.kind.format(a.value)}. ',
                          style: const TextStyle(fontWeight: FontWeight.w800),
                        ),
                        TextSpan(
                          text:
                              '${a.message} Target ${a.range.format(digits: a.kind.digits)}${a.kind.unit.isEmpty ? '' : ' ${a.kind.unit}'}.',
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          if (alerts.isNotEmpty)
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const PumpControlScreen()),
                ),
                icon: const Icon(Icons.water_drop_outlined),
                label: const Text('Open pump control'),
              ),
            ),
          const SizedBox(height: 10),
          for (var i = 0; i < SensorKind.values.length; i += 2)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final k in SensorKind.values.skip(i).take(2)) ...[
                      if (k != SensorKind.values[i]) const SizedBox(width: 12),
                      Expanded(
                        child: _SensorCard(
                          kind: k,
                          value: state.readings[k],
                          range: ranges[k],
                          history: state.history[k] ?? const [],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _SensorCard extends StatelessWidget {
  const _SensorCard({
    required this.kind,
    required this.value,
    required this.range,
    required this.history,
  });
  final SensorKind kind;
  final double? value;
  final Range? range;
  final List<double> history;

  @override
  Widget build(BuildContext context) {
    final ok = value == null || range == null || range!.contains(value!);
    final color = ok ? AppColors.primary : AppColors.orange;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: ok ? AppColors.border : AppColors.warningBorder,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  kind.label,
                  style: const TextStyle(fontSize: 13, color: AppColors.body),
                ),
              ),
              Icon(
                ok ? Icons.check_circle : Icons.error_outline,
                size: 16,
                color: color,
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            value == null ? '--' : kind.format(value!),
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: AppColors.ink,
            ),
          ),
          if (range != null)
            Text(
              'Target ${range!.format(digits: kind.digits)}',
              style: const TextStyle(fontSize: 11.5, color: AppColors.muted),
            ),
          const SizedBox(height: 10),
          SizedBox(
            height: 30,
            width: double.infinity,
            child: CustomPaint(painter: _Sparkline(history, color)),
          ),
        ],
      ),
    );
  }
}

class _Sparkline extends CustomPainter {
  _Sparkline(this.data, this.color);
  final List<double> data;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    if (data.length < 2) return;
    final lo = data.reduce(min), hi = data.reduce(max);
    final span = (hi - lo).abs() < 1e-9 ? 1.0 : hi - lo;
    final path = Path();
    for (var i = 0; i < data.length; i++) {
      final x = size.width * i / (data.length - 1);
      final y = size.height - (data[i] - lo) / span * size.height;
      i == 0 ? path.moveTo(x, y) : path.lineTo(x, y);
    }
    canvas.drawPath(
      path,
      Paint()
        ..color = color
        ..strokeWidth = 2
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(covariant _Sparkline old) => true;
}
