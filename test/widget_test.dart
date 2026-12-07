import 'package:flutter_test/flutter_test.dart';
import 'package:hydrosage/data/app_state.dart';
import 'package:hydrosage/main.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('splash → scans → result → almanac', (tester) async {
    tester.view.physicalSize = const Size(390, 844) * 3;
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    final state = AppState(simulateTelemetry: false);
    addTearDown(state.dispose);
    await tester.pumpWidget(HydroSageApp(state: state));

    expect(find.text('Start'), findsOneWidget);
    await tester.tap(find.text('Start'));
    await tester.pumpAndSettle();

    expect(find.text('Recent Scans'), findsOneWidget);
    expect(find.text('Eithan Serrano'), findsOneWidget);

    // Open the seeded leaf-spot scan.
    await tester.tap(find.text('Scan VI'));
    await tester.pumpAndSettle();
    expect(find.text('Results'), findsOneWidget);
    expect(find.text('This could lead to:'), findsOneWidget);
    expect(find.text('Leaf Isolation'), findsOneWidget);

    // Almanac tab and search.
    await tester.tap(find.text('Almanac').last);
    await tester.pumpAndSettle();
    expect(find.text('Crop Profiles'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'chlor');
    await tester.pumpAndSettle();
    expect(find.text('Chlorosis'), findsOneWidget);
    expect(find.text('Lettuce'), findsNothing);

    await tester.tap(find.text('Chlorosis'));
    await tester.pumpAndSettle();
    expect(find.text('Treatment Plan'), findsOneWidget);
  });
}
