import 'dart:async';
import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../data/app_state.dart';
import '../models/scan.dart';
import '../services/image_quality.dart';
import '../theme/app_colors.dart';
import '../widgets/common.dart';

class ConfirmResult {
  const ConfirmResult.scan(Scan this.scan) : closed = false;
  const ConfirmResult.closed() : scan = null, closed = true;
  final Scan? scan;
  final bool closed;
}

/// Shows the captured image with the Variance-of-Laplacian blur verdict.
/// Pops `null` for Retake, or a [ConfirmResult].
class ConfirmImageScreen extends StatefulWidget {
  const ConfirmImageScreen({super.key, required this.bytes});
  final Uint8List bytes;

  @override
  State<ConfirmImageScreen> createState() => _ConfirmImageScreenState();
}

class _ConfirmImageScreenState extends State<ConfirmImageScreen> {
  late final Future<ImageQuality> _quality = ImageQualityAnalyzer.analyze(
    widget.bytes,
  );
  bool _analyzing = false;

  Future<void> _confirm(ImageQuality q) async {
    setState(() => _analyzing = true);
    final state = context.read<AppState>();
    final messenger = ScaffoldMessenger.of(context);
    // Let the progress overlay paint before the heavy work starts.
    await Future<void>.delayed(const Duration(milliseconds: 900));
    final (scan, err) = await state.analyze(widget.bytes, q);
    if (!mounted) return;
    if (err != null) {
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            'Server unavailable, used on-device preview instead. ($err)',
          ),
        ),
      );
    }
    Navigator.of(context).pop(ConfirmResult.scan(scan));
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Stack(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
              child: FutureBuilder<ImageQuality>(
                future: _quality,
                builder: (context, snap) {
                  final q = snap.data;
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(28),
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              AppImage(bytes: widget.bytes),
                              Positioned(
                                top: 14,
                                right: 14,
                                child: Material(
                                  color: Colors.black.withValues(alpha: 0.55),
                                  shape: const CircleBorder(),
                                  child: IconButton(
                                    tooltip: 'Cancel scan',
                                    icon: const Icon(
                                      Icons.close,
                                      color: Colors.white,
                                    ),
                                    onPressed: () =>
                                        Navigator.of(context)
                                            .pop(const ConfirmResult.closed()),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 28),
                      Text('Confirm Image?', style: text.headlineMedium),
                      const SizedBox(height: 16),
                      _QualityNote(quality: q),
                      const SizedBox(height: 40),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: _analyzing
                                  ? null
                                  : () => Navigator.of(context).pop(),
                              icon: const Icon(Icons.replay_rounded),
                              label: const Text('Retake'),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: FilledButton.icon(
                              onPressed:
                                  q == null ||
                                      q.level == BlurLevel.severe ||
                                      _analyzing
                                  ? null
                                  : () => _confirm(q),
                              icon: const Icon(Icons.check_rounded),
                              label: const Text('Confirm'),
                            ),
                          ),
                        ],
                      ),
                    ],
                  );
                },
              ),
            ),
            if (_analyzing) const _AnalyzingOverlay(),
          ],
        ),
      ),
    );
  }
}

class _QualityNote extends StatelessWidget {
  const _QualityNote({required this.quality});
  final ImageQuality? quality;

  @override
  Widget build(BuildContext context) {
    final q = quality;
    if (q == null) {
      return const Row(
        children: [
          SizedBox(
            width: 18,
            height: 18,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
          SizedBox(width: 12),
          Text('Checking image sharpness…'),
        ],
      );
    }
    const bold = TextStyle(fontWeight: FontWeight.w800);
    return switch (q.level) {
      BlurLevel.severe => NoteBox.error(
        Text.rich(
          TextSpan(
            children: [
              const TextSpan(text: 'Too blurry: ', style: bold),
              const TextSpan(text: 'the system finds your image '),
              TextSpan(text: '${q.blurPercent}% blurry', style: bold),
              const TextSpan(
                text: '. It can\'t be analyzed reliably. Please hold steady and retake the photo.',
              ),
            ],
          ),
        ),
      ),
      BlurLevel.moderate => NoteBox.warning(
        Text.rich(
          TextSpan(
            children: [
              const TextSpan(text: 'Note: ', style: bold),
              const TextSpan(text: 'The system finds your image '),
              TextSpan(text: '${q.blurPercent}% blurry,', style: bold),
              const TextSpan(
                text: ' we might have an issue analyzing your image, would you like to retake?',
              ),
            ],
          ),
        ),
      ),
      BlurLevel.sharp => NoteBox.success(
        const Text.rich(
          TextSpan(
            children: [
              TextSpan(text: 'Looks sharp. ', style: bold),
              TextSpan(text: 'Your image is clear enough for analysis.'),
            ],
          ),
        ),
      ),
    };
  }
}

class _AnalyzingOverlay extends StatefulWidget {
  const _AnalyzingOverlay();

  @override
  State<_AnalyzingOverlay> createState() => _AnalyzingOverlayState();
}

class _AnalyzingOverlayState extends State<_AnalyzingOverlay> {
  int _step = 0;
  late final Timer _timer;
  static const _steps = [
    'Checking image quality',
    'Enhancing contrast (CLAHE)',
    'Detecting leaf regions',
    'Classifying crop health',
  ];

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(milliseconds: 260), (_) {
      if (_step < _steps.length - 1) setState(() => _step++);
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Positioned.fill(
    child: ColoredBox(
      color: Colors.white.withValues(alpha: 0.94),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(
              width: 56,
              height: 56,
              child: CircularProgressIndicator(
                strokeWidth: 4,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(height: 22),
            Text(
              'Analyzing your plant…',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 14),
            for (var i = 0; i < _steps.length; i++)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 3),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      i < _step
                          ? Icons.check_circle
                          : Icons.radio_button_unchecked,
                      size: 16,
                      color: i <= _step ? AppColors.primary : AppColors.muted,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      _steps[i],
                      style: TextStyle(
                        fontSize: 13.5,
                        color: i <= _step ? AppColors.ink : AppColors.muted,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    ),
  );
}
