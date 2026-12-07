/// Models for the NFT hardware subsystem (ESP32 controller, sensors, pumps).
library;

enum SensorKind {
  ph('pH', '', 2),
  ec('EC', 'mS/cm', 2),
  waterTemp('Water temp', '°C', 1),
  airTemp('Air temp', '°C', 1),
  humidity('Humidity', '%', 0),
  waterLevel('Water level', '%', 0);

  const SensorKind(this.label, this.unit, this.digits);
  final String label;
  final String unit;
  final int digits;

  String format(double v) =>
      '${v.toStringAsFixed(digits)}${unit.isEmpty ? '' : ' $unit'}';
}

class HardwareUnit {
  HardwareUnit({
    required this.id,
    required this.name,
    required this.brokerHost,
    required this.deviceId,
    this.active = true,
    this.connected = false,
    DateTime? lastSeen,
  }) : lastSeen = lastSeen ?? DateTime.now();

  final String id;
  String name;
  final String brokerHost;
  final String deviceId;
  bool active;
  bool connected;
  DateTime lastSeen;
}

class Pump {
  Pump({
    required this.id,
    required this.name,
    required this.reservoirMl,
    required this.capacityMl,
    this.maxDoseMl = 50,
  });

  final String id;
  final String name;
  double reservoirMl;
  final double capacityMl;
  final double maxDoseMl;
  DateTime? lastRun;

  double get level => (reservoirMl / capacityMl).clamp(0, 1);
}
