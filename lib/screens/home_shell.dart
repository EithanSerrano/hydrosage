import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../data/app_state.dart';
import '../models/scan.dart';
import '../widgets/bottom_nav.dart';
import 'almanac_screen.dart';
import 'camera_screen.dart';
import 'results_view.dart';
import 'scans_screen.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key, this.initialIndex = 0});
  final int initialIndex;

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  late int _index = widget.initialIndex;

  Future<void> _openCamera() async {
    final scan = await Navigator.of(context).push<Scan>(
      MaterialPageRoute(
        fullscreenDialog: true,
        builder: (_) => const CameraScreen(),
      ),
    );
    if (scan != null && mounted) setState(() => _index = 1);
  }

  void _openScan(Scan s) {
    context.read<AppState>().openScan(s);
    setState(() => _index = 1);
  }

  void _onSelect(int i) {
    if (i == 1) {
      // The Scan tab always starts a new scan; past results open from the
      // Scans grid.
      _openCamera();
      return;
    }
    setState(() => _index = i);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      body: IndexedStack(
        index: _index,
        children: [
          ScansScreen(onOpenScan: _openScan, onNewScan: _openCamera),
          ResultsTab(onNewScan: _openCamera),
          const AlmanacScreen(),
        ],
      ),
      bottomNavigationBar: HydroBottomNav(index: _index, onSelect: _onSelect),
    );
  }
}
