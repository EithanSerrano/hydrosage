import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../data/app_state.dart';
import '../theme/app_colors.dart';
import '../widgets/common.dart';
import 'hardware_screen.dart';
import 'pump_control_screen.dart';
import 'telemetry_screen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final activeCrops = state.crops.where((c) => c.active).toList();

    void push(Widget w) =>
        Navigator.of(context).push(MaterialPageRoute(builder: (_) => w));

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        children: [
          const _Label('PROFILE'),
          _Group(
            children: [
              _Tile(
                icon: Icons.person_outline,
                title: 'Display name',
                subtitle: state.userName,
                onTap: () async {
                  final v = await _prompt(
                    context,
                    'Display name',
                    state.userName,
                  );
                  if (v != null && v.trim().isNotEmpty) {
                    state.userName = v.trim();
                  }
                },
              ),
              _Tile(
                icon: Icons.spa_outlined,
                title: 'Growing crop',
                trailing: DropdownButton<String>(
                  value: state.activeCropId,
                  underline: const SizedBox(),
                  items: [
                    for (final c in activeCrops)
                      DropdownMenuItem(value: c.id, child: Text(c.name)),
                  ],
                  onChanged: (v) {
                    if (v != null) state.activeCropId = v;
                  },
                ),
              ),
            ],
          ),
          const _Label('HYDROPONIC SYSTEM'),
          _Group(
            children: [
              _Tile(
                icon: Icons.memory_rounded,
                title: 'Hardware',
                subtitle: state.connectedUnit?.name ?? 'Not connected',
                onTap: () => push(const HardwareScreen()),
              ),
              _Tile(
                icon: Icons.sensors,
                title: 'Telemetry & nutrient reminders',
                subtitle: '${state.nutrientAlerts.length} active reminder(s)',
                onTap: () => push(const TelemetryScreen()),
              ),
              _Tile(
                icon: Icons.water_drop_outlined,
                title: 'Manual pump control',
                subtitle: 'Dose pH, nutrients and water',
                onTap: () => push(const PumpControlScreen()),
              ),
            ],
          ),
          const _Label('DIAGNOSTICS'),
          _Group(
            children: [
              _Tile(
                icon: Icons.dns_outlined,
                title: 'Diagnosis server',
                subtitle: state.serverUrl.isEmpty
                    ? 'Not set: using on-device preview'
                    : state.serverUrl,
                onTap: () async {
                  final v = await _prompt(
                    context,
                    'Server URL',
                    state.serverUrl,
                    hint: 'http://192.168.1.10:8000/',
                  );
                  if (v != null) state.serverUrl = v;
                },
              ),
            ],
          ),
          const _Label('ABOUT'),
          const _Group(
            children: [
              _Tile(
                icon: Icons.info_outline,
                title: 'HydroSage',
                subtitle: 'Computer-vision crop-health monitoring for NFT hydroponics. v1.0.0',
              ),
            ],
          ),
        ],
      ),
    );
  }

  static Future<String?> _prompt(
    BuildContext context,
    String title,
    String initial, {
    String? hint,
  }) {
    final c = TextEditingController(text: initial);
    return showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: TextField(
          controller: c,
          autofocus: true,
          decoration: InputDecoration(hintText: hint),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, c.text),
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }
}

class _Label extends StatelessWidget {
  const _Label(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(4, 18, 0, 8),
    child: Text(
      text,
      style: const TextStyle(
        fontSize: 12,
        letterSpacing: 1.1,
        fontWeight: FontWeight.w600,
        color: AppColors.body,
      ),
    ),
  );
}

class _Group extends StatelessWidget {
  const _Group({required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Material(
    color: Colors.white,
    clipBehavior: Clip.antiAlias,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(18),
      side: const BorderSide(color: AppColors.border),
    ),
    child: Column(
      children: [
        for (var i = 0; i < children.length; i++) ...[
          if (i > 0) const Divider(height: 1, indent: 62),
          children[i],
        ],
      ],
    ),
  );
}

class _Tile extends StatelessWidget {
  const _Tile({
    required this.icon,
    required this.title,
    this.subtitle,
    this.onTap,
    this.trailing,
  });
  final IconData icon;
  final String title;
  final String? subtitle;
  final VoidCallback? onTap;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => ListTile(
    onTap: onTap,
    leading: IconCircle(icon: icon, size: 36),
    title: Text(
      title,
      style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.ink),
    ),
    subtitle: subtitle == null
        ? null
        : Text(
            subtitle!,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 12.5),
          ),
    trailing:
        trailing ??
        (onTap == null
            ? null
            : const Icon(Icons.chevron_right, color: AppColors.muted)),
  );
}
