import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../data/app_state.dart';
import '../models/hardware.dart';
import '../theme/app_colors.dart';
import '../widgets/common.dart';

/// Hardware settings: view, deactivate and connect NFT controllers
/// (manuscript Figs. 24–27).
class HardwareScreen extends StatelessWidget {
  const HardwareScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    return Scaffold(
      appBar: AppBar(title: const Text('Hardware')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
        children: [
          for (final h in state.hardware)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _UnitCard(unit: h),
            ),
          const SizedBox(height: 6),
          FilledButton.icon(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const ConnectHardwareScreen()),
            ),
            icon: const Icon(Icons.add_link_rounded),
            label: const Text('Connect new hardware'),
          ),
        ],
      ),
    );
  }
}

class _UnitCard extends StatelessWidget {
  const _UnitCard({required this.unit});
  final HardwareUnit unit;

  @override
  Widget build(BuildContext context) {
    final state = context.read<AppState>();
    final status = !unit.active
        ? ('Inactive', AppColors.body, AppColors.surfaceMuted)
        : unit.connected
        ? ('Connected', AppColors.primary, AppColors.mint)
        : ('Standby', AppColors.warning, AppColors.warningBg);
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
              const IconCircle(icon: Icons.memory_rounded, size: 40),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  unit.name,
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 16,
                    color: AppColors.ink,
                  ),
                ),
              ),
              TagChip(status.$1, foreground: status.$2, background: status.$3),
            ],
          ),
          const SizedBox(height: 12),
          _kv('Device ID', unit.deviceId),
          _kv('MQTT broker', unit.brokerHost),
          _kv('Last seen', _ago(unit.lastSeen)),
          const SizedBox(height: 6),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: () async {
                if (unit.active) {
                  final ok = await showDialog<bool>(
                    context: context,
                    builder: (ctx) => AlertDialog(
                      title: Text('Deactivate ${unit.name}?'),
                      content: const Text(
                        'The app will stop receiving telemetry from this unit and pump commands will be disabled until it is reactivated.',
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(ctx, false),
                          child: const Text('Cancel'),
                        ),
                        TextButton(
                          onPressed: () => Navigator.pop(ctx, true),
                          child: const Text('Deactivate'),
                        ),
                      ],
                    ),
                  );
                  if (ok == true) state.setHardwareActive(unit, false);
                } else {
                  state.setHardwareActive(unit, true);
                }
              },
              child: Text(unit.active ? 'Deactivate' : 'Reactivate'),
            ),
          ),
        ],
      ),
    );
  }

  static Widget _kv(String k, String v) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 3),
    child: Row(
      children: [
        SizedBox(
          width: 110,
          child: Text(
            k,
            style: const TextStyle(fontSize: 13, color: AppColors.body),
          ),
        ),
        Expanded(
          child: Text(
            v,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: AppColors.ink,
            ),
          ),
        ),
      ],
    ),
  );

  static String _ago(DateTime t) {
    final d = DateTime.now().difference(t);
    if (d.inSeconds < 60) return 'just now';
    if (d.inMinutes < 60) return '${d.inMinutes} min ago';
    return '${d.inHours} h ago';
  }
}

class ConnectHardwareScreen extends StatefulWidget {
  const ConnectHardwareScreen({super.key});

  @override
  State<ConnectHardwareScreen> createState() => _ConnectHardwareScreenState();
}

class _ConnectHardwareScreenState extends State<ConnectHardwareScreen> {
  final _name = TextEditingController(text: 'NFT Rack B');
  final _broker = TextEditingController(text: 'hydrosage.local:1883');
  final _device = TextEditingController();
  final _code = TextEditingController();
  String? _error;
  bool _connecting = false;

  Future<void> _connect() async {
    setState(() {
      _connecting = true;
      _error = null;
    });
    await Future<void>.delayed(const Duration(milliseconds: 700));
    if (!mounted) return;
    final err = context.read<AppState>().connectHardware(
      name: _name.text,
      brokerHost: _broker.text,
      deviceId: _device.text.toUpperCase(),
      pairingCode: _code.text,
    );
    setState(() {
      _connecting = false;
      _error = err;
    });
    if (err == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Hardware connected successfully.')),
      );
      Navigator.of(context).pop();
    }
  }

  @override
  void dispose() {
    for (final c in [_name, _broker, _device, _code]) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    InputDecoration dec(String label, {String? hint}) =>
        InputDecoration(labelText: label, hintText: hint);
    return Scaffold(
      appBar: AppBar(title: const Text('Connect Hardware')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
        children: [
          const Text(
            'Enter the details printed on your HydroSage controller. The pairing code is shown on the unit\'s OLED display.',
            style: TextStyle(fontSize: 13, color: AppColors.body),
          ),
          const SizedBox(height: 18),
          TextField(controller: _name, decoration: dec('Unit name')),
          const SizedBox(height: 12),
          TextField(controller: _broker, decoration: dec('MQTT broker host')),
          const SizedBox(height: 12),
          TextField(
            controller: _device,
            textCapitalization: TextCapitalization.characters,
            decoration: dec('Device ID', hint: 'HS-XXXX'),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _code,
            keyboardType: TextInputType.number,
            maxLength: 6,
            decoration: dec('Pairing code', hint: '6 digits'),
          ),
          if (_error != null) ...[
            const SizedBox(height: 4),
            NoteBox.error(Text(_error!)),
          ],
          const SizedBox(height: 18),
          FilledButton(
            onPressed: _connecting ? null : _connect,
            child: _connecting
                ? const SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.5,
                      color: Colors.white,
                    ),
                  )
                : const Text('Connect'),
          ),
        ],
      ),
    );
  }
}
