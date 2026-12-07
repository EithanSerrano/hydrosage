import 'package:flutter_test/flutter_test.dart';
import 'package:hydrosage/data/app_state.dart';
import 'package:hydrosage/screens/hardware_screen.dart';
import 'package:hydrosage/screens/pump_control_screen.dart';
import 'package:hydrosage/screens/settings_screen.dart';
import 'package:hydrosage/screens/telemetry_screen.dart';
import 'package:hydrosage/theme/app_theme.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

Future<AppState> _pump(WidgetTester tester, Widget screen) async {
  tester.view.physicalSize = const Size(390, 844) * 3;
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  final state = AppState(simulateTelemetry: false);
  addTearDown(state.dispose);
  await tester.pumpWidget(
    ChangeNotifierProvider.value(
      value: state,
      child: MaterialApp(theme: AppTheme.light(), home: screen),
    ),
  );
  await tester.pumpAndSettle();
  return state;
}

void main() {
  testWidgets('settings lists system modules', (tester) async {
    await _pump(tester, const SettingsScreen());
    expect(find.text('Hardware'), findsOneWidget);
    expect(find.text('Manual pump control'), findsOneWidget);
  });

  testWidgets('telemetry shows sensors and the air-temp reminder', (
    tester,
  ) async {
    await _pump(tester, const TelemetryScreen());
    expect(find.text('pH'), findsOneWidget);
    expect(find.textContaining('Air temp'), findsWidgets);
  });

  testWidgets('pump control doses and reports the result', (tester) async {
    final state = await _pump(tester, const PumpControlScreen());
    final before = state.pumps.first.reservoirMl;
    await tester.tap(find.text('Dose').first);
    await tester.pump();
    expect(find.textContaining('Dosed 10 mL of pH Up'), findsOneWidget);
    expect(state.pumps.first.reservoirMl, before - 10);
  });

  testWidgets('hardware list and connect form validate input', (tester) async {
    await _pump(tester, const HardwareScreen());
    expect(find.text('NFT Rack A'), findsOneWidget);
    await tester.tap(find.text('Connect new hardware'));
    await tester.pumpAndSettle();
    await tester.enterText(find.widgetWithText(TextField, 'Device ID'), 'bad');
    await tester.tap(find.widgetWithText(FilledButton, 'Connect'));
    await tester.pump(const Duration(seconds: 1));
    expect(find.textContaining('HS-XXXX'), findsWidgets);
  });
}
