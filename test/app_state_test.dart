import 'package:flutter_test/flutter_test.dart';
import 'package:hydrosage/data/almanac_data.dart';
import 'package:hydrosage/data/app_state.dart';
import 'package:hydrosage/models/hardware.dart';

void main() {
  late AppState state;
  setUp(() => state = AppState(simulateTelemetry: false));
  tearDown(() => state.dispose());

  group('Manual pump control safety', () {
    Pump pump(String id) => state.pumps.firstWhere((p) => p.id == id);

    test('valid dose is executed and drawn from the reservoir', () {
      final p = pump('ph_down');
      final before = p.reservoirMl;
      final ph = state.readings[SensorKind.ph]!;
      expect(state.dose(p, 10), isNull);
      expect(p.reservoirMl, before - 10);
      expect(state.readings[SensorKind.ph]!, lessThan(ph));
    });

    test('dose above the per-dose limit is refused', () {
      expect(state.dose(pump('ph_up'), 80), contains('Safety limit'));
    });

    test('dose larger than the remaining solution is refused', () {
      final p = pump('ph_up')..reservoirMl = 5;
      expect(state.dose(p, 10), contains('Insufficient solution'));
    });

    test('back-to-back doses are rate limited', () {
      final p = pump('nutrient_a');
      expect(state.dose(p, 5), isNull);
      expect(state.dose(p, 5), contains('wait'));
    });

    test('no dosing without connected hardware', () {
      state.setHardwareActive(state.hardware.first, false);
      expect(state.dose(pump('water'), 100), 'No hardware connected.');
    });
  });

  group('Hardware connection', () {
    test('rejects invalid pairing code', () {
      final err = state.connectHardware(
        name: 'B',
        brokerHost: 'h:1883',
        deviceId: 'HS-ABCD',
        pairingCode: '12',
      );
      expect(err, contains('pairing code'));
    });

    test('valid credentials connect and become the active unit', () {
      final err = state.connectHardware(
        name: 'Rack B',
        brokerHost: 'h:1883',
        deviceId: 'HS-ESP32-02',
        pairingCode: '123456',
      );
      expect(err, isNull);
      expect(state.connectedUnit?.name, 'Rack B');
    });
  });

  group('Nutrient reminders', () {
    test('flags readings outside the growing crop thresholds', () {
      // Seed air temp (26.2 °C) is above lettuce's 20–25 °C.
      expect(
        state.nutrientAlerts.map((a) => a.kind),
        contains(SensorKind.airTemp),
      );
      state.readings[SensorKind.ph] = 7.4;
      final ph = state.nutrientAlerts.firstWhere(
        (a) => a.kind == SensorKind.ph,
      );
      expect(ph.message, contains('pH Down'));
    });
  });

  group('Almanac data', () {
    test('covers every target leafy green from the manuscript', () {
      expect(AlmanacData.crops.map((c) => c.name), [
        'Lettuce',
        'Bok Choy',
        'Spinach',
        'Kale',
        'Swiss Chard',
        'Arugula',
        'Mustard Greens',
      ]);
    });

    test('every condition has results-screen content', () {
      for (final c in AlmanacData.conditions) {
        expect(c.couldLeadTo, isNotEmpty, reason: c.id);
        expect(c.treatSteps, isNotEmpty, reason: c.id);
      }
    });

    test('preview classifier outputs resolve to almanac entries', () {
      for (final id in ['healthy', 'chlorosis', 'bacterial_leaf_spot']) {
        expect(AlmanacData.conditionById(id).id, id);
      }
    });
  });
}
