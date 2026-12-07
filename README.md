# HydroSage

Android app for **HydroSage: A Self-Tuning Fuzzy-PID Expert System for Adaptive
Nutrient Dosing and Lifecycle Automation in Urban Hydroponics**. It is a
computer-vision-centred crop-health monitor for NFT hydroponics, built in
Flutter as the manuscript specifies and styled after the HydroSage redesign.

![HydroSage screens](docs/preview.jpg)

## What's in this build

| Area | Screens | Status |
| --- | --- | --- |
| Onboarding | Splash / Start | Done (matches design) |
| Scans | Welcome header, Recent Scans grid, rename/delete | Done (matches design) |
| Scan | Camera with framing guides, gallery picker, flash, Confirm Image | Done (matches design) |
| Image quality | Variance-of-Laplacian blur check: severe → retake, moderate → warn, sharp → OK | **Real, on-device** |
| Diagnosis | Results: "could lead to" and "treat this by", link to Almanac | Flow done; classifier is a placeholder (see below) |
| Almanac | Search, 7 crop profiles (Table 2), 15 conditions (Table 3 + design) | Done (matches design) |
| Crop profiles | Ideal pH / EC / temperature ranges, set growing crop, deactivate / reactivate | Done |
| Nutrient reminders | Live readings vs growing-crop thresholds, sparklines | Done, **simulated data** |
| Manual pump control | Dose presets with safety limits, insufficient-solution and rate-limit checks | Done, **simulated hardware** |
| Hardware settings | View, deactivate / reactivate, connect new unit with credential validation | Done, **simulated hardware** |

The bell on the Scans header opens Nutrient Reminders. The gear opens Settings,
which leads to Hardware, Pump Control and the diagnosis-server URL.

### Placeholders to replace

* **Classifier.** `PreviewDiagnosisService` (`lib/services/diagnosis_service.dart`)
  is a colour-ratio heuristic that only tells healthy, chlorosis-like and
  leaf-spot-like images apart. It is *not* the YOLOv11s-ECA + RBF-SVM
  model. Set **Settings → Diagnosis server** to your FastAPI URL and the app
  will use `RemoteDiagnosisService` instead:

  ```
  POST {server}/diagnose        multipart: image, crop_id, blur_level
  200  {"condition_id": "bacterial_leaf_spot", "confidence": 0.91}
  ```

  `condition_id` must match an `id` in `lib/data/almanac_data.dart`.
  If the server fails, the app falls back to the on-device preview and says so.
* **Telemetry and pumps.** `AppState` simulates ESP32 sensor readings and pump
  effects. Swap `_tick()`, `dose()` and `connectHardware()` for MQTT
  publish / subscribe calls (for example with the `mqtt_client` package).
* **Blur thresholds.** `ImageQualityAnalyzer.severeThreshold` (40) and
  `sharpThreshold` (150) apply to a 512 px-wide working image. Re-calibrate
  them on your own dataset.
* **Photos.** `assets/images/*` are crops taken from the design mock-ups. Replace
  them with full-resolution photos. Crops without a photo show the design
  system's placeholder.
* **Scans are kept in memory.** Settings (name, growing crop, server URL)
  persist; scans do not survive an app restart yet.

## Run it

Requires the Flutter SDK (3.50+) and Android Studio / Android SDK.

```bash
flutter pub get
```

```bash
flutter run
```

```bash
flutter build apk --release
```

Tests and lint:

```bash
flutter test
```

```bash
flutter analyze
```

## Project layout

```
lib/
  main.dart                 app entry, Provider + theme
  theme/                    colour tokens sampled from the design, typography
  models/                   almanac (crops, conditions), scan, hardware
  data/almanac_data.dart    crop + condition content (manuscript Tables 2 and 3)
  data/app_state.dart       scans, settings, simulated telemetry, pump safety checks
  services/image_quality.dart     Variance-of-Laplacian blur routing
  services/diagnosis_service.dart remote (FastAPI) + on-device preview classifiers
  widgets/                  design-system components (scan card, list row, nav…)
  screens/                  one file per screen
assets/fonts/               Nunito (UI) and Quicksand (logo), OFL
```
