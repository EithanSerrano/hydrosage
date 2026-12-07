import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../data/app_state.dart';
import '../models/hardware.dart';
import '../models/scan.dart';
import '../theme/app_colors.dart';
import '../widgets/common.dart';
import '../widgets/scan_card.dart';
import 'settings_screen.dart';
import 'splash_screen.dart';
import 'telemetry_screen.dart';

class ScansScreen extends StatelessWidget {
  const ScansScreen({
    super.key,
    required this.onOpenScan,
    required this.onNewScan,
  });

  final ValueChanged<Scan> onOpenScan;
  final VoidCallback onNewScan;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final text = Theme.of(context).textTheme;
    final alerts = state.nutrientAlerts;

    return SafeArea(
      bottom: false,
      child: CustomScrollView(
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
            sliver: SliverToBoxAdapter(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Welcome!',
                          style: text.bodyMedium?.copyWith(
                            color: AppColors.body,
                          ),
                        ),
                        Text(
                          state.userName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: text.headlineMedium?.copyWith(fontSize: 24),
                        ),
                      ],
                    ),
                  ),
                  CircleIconButton(
                    icon: Icons.notifications_none_rounded,
                    tooltip: 'Nutrient reminders',
                    badge: alerts.isNotEmpty,
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const TelemetryScreen(),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  CircleIconButton(
                    icon: Icons.settings_outlined,
                    tooltip: 'Settings',
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const SettingsScreen()),
                    ),
                  ),
                  const SizedBox(width: 8),
                  CircleIconButton(
                    icon: Icons.logout_rounded,
                    tooltip: 'Log out',
                    onTap: () => Navigator.of(context).pushAndRemoveUntil(
                      MaterialPageRoute(builder: (_) => const SplashScreen()),
                      (_) => false,
                    ),
                  ),
                ],
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
            sliver: SliverToBoxAdapter(child: _SystemStrip(state: state)),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 22, 20, 12),
            sliver: SliverToBoxAdapter(
              child: Text(
                'Recent Scans',
                style: text.titleLarge?.copyWith(fontSize: 20),
              ),
            ),
          ),
          if (state.scans.isEmpty)
            SliverToBoxAdapter(child: _EmptyScans(onNewScan: onNewScan))
          else
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 120),
              sliver: SliverGrid.builder(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: 18,
                  crossAxisSpacing: 20,
                  childAspectRatio: 164 / 200,
                ),
                itemCount: state.scans.length,
                itemBuilder: (context, i) {
                  final scan = state.scans[i];
                  return ScanCard(
                    scan: scan,
                    onTap: () => onOpenScan(scan),
                    onAction: (a) => _onAction(context, state, scan, a),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }

  Future<void> _onAction(
    BuildContext context,
    AppState state,
    Scan scan,
    ScanCardAction action,
  ) async {
    switch (action) {
      case ScanCardAction.delete:
        final ok = await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            title: Text('Delete ${scan.name}?'),
            content: const Text('This scan and its diagnosis will be removed.'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: const Text('Cancel'),
              ),
              TextButton(
                onPressed: () => Navigator.pop(ctx, true),
                child: const Text('Delete'),
              ),
            ],
          ),
        );
        if (ok == true) state.deleteScan(scan);
      case ScanCardAction.rename:
        final controller = TextEditingController(text: scan.name);
        final name = await showDialog<String>(
          context: context,
          builder: (ctx) => AlertDialog(
            title: const Text('Rename scan'),
            content: TextField(controller: controller, autofocus: true),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Cancel'),
              ),
              TextButton(
                onPressed: () => Navigator.pop(ctx, controller.text),
                child: const Text('Save'),
              ),
            ],
          ),
        );
        if (name != null && name.trim().isNotEmpty) {
          state.renameScan(scan, name.trim());
        }
    }
  }
}

/// Compact live-telemetry summary that links to the full telemetry view.
class _SystemStrip extends StatelessWidget {
  const _SystemStrip({required this.state});
  final AppState state;

  @override
  Widget build(BuildContext context) {
    final unit = state.connectedUnit;
    final alerts = state.nutrientAlerts.length;
    String r(SensorKind k) => state.readings[k] == null
        ? '--'
        : state.readings[k]!.toStringAsFixed(k.digits);

    return Material(
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: const BorderSide(color: AppColors.border),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: () => Navigator.of(context)
            .push(MaterialPageRoute(builder: (_) => const TelemetryScreen())),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 12, 10, 12),
          child: Row(
            children: [
              IconCircle(
                icon: unit == null ? Icons.wifi_off_rounded : Icons.sensors,
                size: 36,
                background: unit == null
                    ? AppColors.surfaceMuted
                    : AppColors.mint,
                foreground: unit == null ? AppColors.muted : AppColors.primary,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      unit?.name ?? 'No hardware connected',
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 14,
                        color: AppColors.ink,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      unit == null
                          ? 'Connect your NFT controller in Settings'
                          : 'pH ${r(SensorKind.ph)}  ·  EC ${r(SensorKind.ec)}  ·  ${r(SensorKind.waterTemp)} °C',
                      style: const TextStyle(
                        fontSize: 12.5,
                        color: AppColors.body,
                      ),
                    ),
                  ],
                ),
              ),
              if (alerts > 0)
                TagChip(
                  '$alerts alert${alerts == 1 ? '' : 's'}',
                  background: AppColors.orangeBg,
                  foreground: AppColors.orange,
                ),
              const Icon(Icons.chevron_right, color: AppColors.muted),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptyScans extends StatelessWidget {
  const _EmptyScans({required this.onNewScan});
  final VoidCallback onNewScan;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(20, 30, 20, 120),
    child: Column(
      children: [
        const IconCircle(icon: Icons.center_focus_weak_outlined, size: 72),
        const SizedBox(height: 16),
        Text('No scans yet', style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 6),
        const Text(
          'Take a photo of a leaf to check your crop\'s health.',
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 18),
        FilledButton.icon(
          onPressed: onNewScan,
          icon: const Icon(Icons.photo_camera_outlined),
          label: const Text('New scan'),
        ),
      ],
    ),
  );
}
