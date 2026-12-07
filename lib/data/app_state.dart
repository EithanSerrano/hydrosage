import 'dart:async';
import 'dart:math';
import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/almanac.dart';
import '../models/hardware.dart';
import '../models/scan.dart';
import '../services/diagnosis_service.dart';
import '../services/image_quality.dart';
import 'almanac_data.dart';

/// Out-of-range sensor reading compared against the active crop's thresholds
/// (manuscript Fig. 23, Nutrient Reminders).
class NutrientAlert {
  const NutrientAlert(this.kind, this.value, this.range, this.message);
  final SensorKind kind;
  final double value;
  final Range range;
  final String message;
}

/// Single source of truth for the app. Telemetry and pumps are simulated
/// until the ESP32/MQTT link is wired in (see README).
class AppState extends ChangeNotifier {
  AppState({bool simulateTelemetry = true, this.prefs}) {
    _seed();
    if (simulateTelemetry) {
      _timer = Timer.periodic(const Duration(seconds: 4), (_) => _tick());
    }
  }

  /// Settings storage; null keeps settings in defaults only (tests).
  final SharedPreferences? prefs;
  Timer? _timer;
  final _rng = Random(7);

  // ---- Profile & settings --------------------------------------------------
  late String _userName = prefs?.getString('userName') ?? 'Eithan Serrano';
  String get userName => _userName;
  set userName(String v) {
    _userName = v;
    prefs?.setString('userName', v);
    notifyListeners();
  }

  late String _activeCropId = prefs?.getString('activeCropId') ?? 'lettuce';
  String get activeCropId => _activeCropId;
  set activeCropId(String v) {
    _activeCropId = v;
    prefs?.setString('activeCropId', v);
    notifyListeners();
  }

  CropProfile get activeCrop =>
      crops.firstWhere((c) => c.id == activeCropId, orElse: () => crops.first);

  /// FastAPI base URL. Empty means use the on-device preview classifier.
  late String _serverUrl = prefs?.getString('serverUrl') ?? '';
  String get serverUrl => _serverUrl;
  set serverUrl(String v) {
    _serverUrl = v.trim();
    prefs?.setString('serverUrl', _serverUrl);
    notifyListeners();
  }

  // ---- Almanac / crop profiles --------------------------------------------
  final List<CropProfile> crops = List.of(AlmanacData.crops);

  void setCropActive(String id, bool active) {
    final i = crops.indexWhere((c) => c.id == id);
    if (i < 0) return;
    crops[i] = crops[i].copyWith(active: active);
    notifyListeners();
  }

  // ---- Scans ---------------------------------------------------------------
  final List<Scan> scans = [];
  Scan? currentScan;

  void openScan(Scan s) {
    currentScan = s;
    notifyListeners();
  }

  void renameScan(Scan s, String name) {
    s.name = name;
    notifyListeners();
  }

  void deleteScan(Scan s) {
    scans.remove(s);
    if (currentScan == s) currentScan = null;
    notifyListeners();
  }

  /// Runs the diagnostics pipeline and stores the resulting scan.
  /// Returns the scan and, if the server failed, the error that triggered
  /// the fallback to the on-device preview.
  Future<(Scan, Object?)> analyze(Uint8List bytes, ImageQuality quality) async {
    Diagnosis diagnosis;
    Object? fallbackError;
    if (serverUrl.isNotEmpty) {
      try {
        diagnosis = await RemoteDiagnosisService(
          serverUrl,
        ).diagnose(imageBytes: bytes, cropId: activeCropId, quality: quality);
      } catch (e) {
        fallbackError = e;
        diagnosis = await const PreviewDiagnosisService().diagnose(
          imageBytes: bytes,
          cropId: activeCropId,
          quality: quality,
        );
      }
    } else {
      diagnosis = await const PreviewDiagnosisService().diagnose(
        imageBytes: bytes,
        cropId: activeCropId,
        quality: quality,
      );
    }
    final scan = Scan(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      name: 'Scan ${_roman(scans.length + 1)}',
      createdAt: DateTime.now(),
      cropId: activeCropId,
      diagnosis: diagnosis,
      imageBytes: bytes,
      quality: quality,
    );
    scans.insert(0, scan);
    currentScan = scan;
    notifyListeners();
    return (scan, fallbackError);
  }

  // ---- Hardware & telemetry -----------------------------------------------
  final List<HardwareUnit> hardware = [];
  final Map<SensorKind, double> readings = {};
  final Map<SensorKind, List<double>> history = {};
  final List<Pump> pumps = [];

  HardwareUnit? get connectedUnit {
    for (final h in hardware) {
      if (h.active && h.connected) return h;
    }
    return null;
  }

  /// Validates credentials and "connects" a new unit (manuscript Fig. 27).
  /// Returns an error message, or null on success.
  String? connectHardware({
    required String name,
    required String brokerHost,
    required String deviceId,
    required String pairingCode,
  }) {
    if (name.trim().isEmpty || brokerHost.trim().isEmpty) {
      return 'Name and broker host are required.';
    }
    if (!RegExp(r'^HS-[A-Z0-9-]{4,}$').hasMatch(deviceId.trim())) {
      return 'Device ID should look like HS-XXXX (printed on the controller).';
    }
    if (!RegExp(r'^\d{6}$').hasMatch(pairingCode.trim())) {
      return 'Invalid hardware credentials: pairing code must be 6 digits.';
    }
    for (final h in hardware) {
      h.connected = false;
    }
    hardware.add(
      HardwareUnit(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        name: name.trim(),
        brokerHost: brokerHost.trim(),
        deviceId: deviceId.trim(),
        connected: true,
      ),
    );
    notifyListeners();
    return null;
  }

  void setHardwareActive(HardwareUnit h, bool active) {
    h.active = active;
    h.connected = active && connectedUnit == null;
    notifyListeners();
  }

  List<NutrientAlert> get nutrientAlerts {
    final p = activeCrop.parameters;
    final checks = <SensorKind, Range>{
      SensorKind.ph: p.ph,
      SensorKind.ec: p.ecEarly,
      SensorKind.waterTemp: p.waterTemp,
      SensorKind.airTemp: p.airTemp,
      SensorKind.waterLevel: const Range(30, 100),
    };
    final out = <NutrientAlert>[];
    checks.forEach((kind, range) {
      final v = readings[kind];
      if (v == null || range.contains(v)) return;
      final low = v < range.min;
      out.add(NutrientAlert(kind, v, range, _adviceFor(kind, low)));
    });
    return out;
  }

  String _adviceFor(SensorKind k, bool low) => switch (k) {
    SensorKind.ph =>
      low ? 'pH is low — dose pH Up.' : 'pH is high — dose pH Down.',
    SensorKind.ec =>
      low
          ? 'EC is low — dose Nutrient A and B.'
          : 'EC is high — top up with fresh water.',
    SensorKind.waterTemp =>
      low
          ? 'Solution is cold — nutrient uptake slows.'
          : 'Solution is warm — risk of root rot; shade the reservoir.',
    SensorKind.airTemp =>
      low
          ? 'Air is colder than the crop prefers.'
          : 'Air is hotter than the crop prefers.',
    SensorKind.waterLevel => 'Reservoir is low — refill with water.',
    SensorKind.humidity => '',
  };

  /// Validates and executes a manual dose (manuscript Fig. 14).
  /// Returns an error message, or null on success.
  String? dose(Pump pump, double ml) {
    if (connectedUnit == null) return 'No hardware connected.';
    if (ml <= 0) return 'Enter an amount greater than 0 mL.';
    if (ml > pump.maxDoseMl) {
      return 'Safety limit: max ${pump.maxDoseMl.toStringAsFixed(0)} mL per dose.';
    }
    if (ml > pump.reservoirMl) {
      return 'Insufficient solution: only ${pump.reservoirMl.toStringAsFixed(0)} mL left.';
    }
    final last = pump.lastRun;
    if (last != null && DateTime.now().difference(last).inSeconds < 10) {
      return 'Please wait for the solution to mix before dosing again.';
    }
    pump.reservoirMl -= ml;
    pump.lastRun = DateTime.now();
    _applyDoseEffect(pump.id, ml);
    notifyListeners();
    return null;
  }

  void refillPump(Pump pump) {
    pump.reservoirMl = pump.capacityMl;
    notifyListeners();
  }

  void _applyDoseEffect(String pumpId, double ml) {
    double get(SensorKind k) => readings[k] ?? 0;
    switch (pumpId) {
      case 'ph_up':
        readings[SensorKind.ph] = get(SensorKind.ph) + ml * 0.01;
      case 'ph_down':
        readings[SensorKind.ph] = get(SensorKind.ph) - ml * 0.01;
      case 'nutrient_a':
      case 'nutrient_b':
        readings[SensorKind.ec] = get(SensorKind.ec) + ml * 0.004;
      case 'water':
        readings[SensorKind.ec] = get(SensorKind.ec) - ml * 0.002;
        readings[SensorKind.waterLevel] = min(
          100,
          get(SensorKind.waterLevel) + ml * 0.05,
        );
    }
  }

  // ---- Seeding & simulation -----------------------------------------------
  void _seed() {
    final base = DateTime(2026, 10, 3);
    const names = ['Scan I', 'Scan II', 'Scan III', 'Scan IV', 'Scan V'];
    for (var i = 0; i < names.length; i++) {
      scans.add(
        Scan(
          id: 'seed$i',
          name: names[i],
          createdAt: base.subtract(Duration(days: i ~/ 2)),
          cropId: 'lettuce',
          imageAsset: 'assets/images/scan_lettuce.jpg',
          diagnosis: const Diagnosis(
            conditionId: 'healthy',
            confidence: 0.93,
            stages: [],
            source: 'Sample data',
          ),
        ),
      );
    }
    scans.insert(
      0,
      Scan(
        id: 'seed_spot',
        name: 'Scan VI',
        createdAt: base,
        cropId: 'lettuce',
        imageAsset: 'assets/images/leaf_spot.jpg',
        diagnosis: const Diagnosis(
          conditionId: 'bacterial_leaf_spot',
          confidence: 0.88,
          stages: [],
          source: 'Sample data',
        ),
      ),
    );

    hardware.add(
      HardwareUnit(
        id: 'unit1',
        name: 'NFT Rack A',
        brokerHost: 'hydrosage.local:1883',
        deviceId: 'HS-ESP32-01',
        connected: true,
      ),
    );

    readings.addAll({
      SensorKind.ph: 6.1,
      SensorKind.ec: 1.05,
      SensorKind.waterTemp: 21.4,
      SensorKind.airTemp: 26.2,
      SensorKind.humidity: 68,
      SensorKind.waterLevel: 74,
    });
    for (final k in SensorKind.values) {
      history[k] = List.generate(
        24,
        (i) => readings[k]! + (sin(i / 3) * _spread(k) * 0.6),
      );
    }

    pumps.addAll([
      Pump(id: 'ph_up', name: 'pH Up', reservoirMl: 420, capacityMl: 500),
      Pump(id: 'ph_down', name: 'pH Down', reservoirMl: 180, capacityMl: 500),
      Pump(
        id: 'nutrient_a',
        name: 'Nutrient A',
        reservoirMl: 760,
        capacityMl: 1000,
      ),
      Pump(
        id: 'nutrient_b',
        name: 'Nutrient B',
        reservoirMl: 690,
        capacityMl: 1000,
      ),
      Pump(
        id: 'water',
        name: 'Fresh Water',
        reservoirMl: 8000,
        capacityMl: 10000,
        maxDoseMl: 2000,
      ),
    ]);
  }

  double _spread(SensorKind k) => switch (k) {
    SensorKind.ph => 0.08,
    SensorKind.ec => 0.05,
    SensorKind.waterTemp => 0.4,
    SensorKind.airTemp => 0.8,
    SensorKind.humidity => 3,
    SensorKind.waterLevel => 0.5,
  };

  void _tick() {
    if (connectedUnit == null) return;
    for (final k in SensorKind.values) {
      var v = readings[k]! + (_rng.nextDouble() - 0.5) * _spread(k);
      if (k == SensorKind.waterLevel) v -= 0.1; // evaporation / uptake
      if (k == SensorKind.ec) v -= 0.002; // plant uptake
      readings[k] = v;
      final h = history[k]!..add(v);
      if (h.length > 48) h.removeAt(0);
    }
    connectedUnit!.lastSeen = DateTime.now();
    notifyListeners();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  static String _roman(int n) {
    const map = [
      (100, 'C'),
      (90, 'XC'),
      (50, 'L'),
      (40, 'XL'),
      (10, 'X'), (9, 'IX'), (5, 'V'), (4, 'IV'), (1, 'I')];
    var out = '';
    var x = n;
    for (final (v, s) in map) {
      while (x >= v) {
        out += s;
        x -= v;
      }
    }
    return out;
  }
}
