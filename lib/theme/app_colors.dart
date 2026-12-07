import 'package:material_ui/material_ui.dart';

/// Colour tokens sampled from the HydroSage redesign mock-ups.
abstract final class AppColors {
  // Brand
  static const primary = Color(0xFF2F7A4F);
  static const primaryDark = Color(0xFF1D4B30);
  static const primaryLight = Color(0xFF3A8058);
  static const lime = Color(0xFFD4F06A);

  // Surfaces
  static const background = Color(0xFFF7FAF8);
  static const surface = Colors.white;
  static const surfaceMuted = Color(0xFFF4F7F5);
  static const border = Color(0xFFE3EBE6);
  static const mint = Color(0xFFE3F2E8);
  static const mintStrong = Color(0xFFDDEFE3);

  // Text
  static const ink = Color(0xFF1B2B21);
  static const body = Color(0xFF4A5A50);
  static const muted = Color(0xFFA0ABA5);
  static const accentText = Color(0xFF498A65);

  // Status
  static const warning = Color(0xFFC77C0E);
  static const warningBg = Color(0xFFFFF6E5);
  static const warningBorder = Color(0xFFF5DDB0);
  static const orange = Color(0xFFC2650A);
  static const orangeBg = Color(0xFFFDEBD3);
  static const danger = Color(0xFFC0392B);
  static const dangerBg = Color(0xFFFDECEA);
  static const blue = Color(0xFF2F6FB5);
  static const blueBg = Color(0xFFDCEBFA);

  static const splashGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF2F7650), Color(0xFF1C4730)],
  );

  static const placeholderGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFE3F2E8), Color(0xFFB9DCC6)],
  );
}
