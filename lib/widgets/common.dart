import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';

/// Displays an asset or in-memory image, or the mint placeholder from the
/// design system when neither is available.
class AppImage extends StatelessWidget {
  const AppImage({
    super.key,
    this.asset,
    this.bytes,
    this.fit = BoxFit.cover,
    this.placeholderIconSize = 28,
    this.alignment = Alignment.center,
  });

  final String? asset;
  final Uint8List? bytes;
  final BoxFit fit;
  final double placeholderIconSize;
  final Alignment alignment;

  @override
  Widget build(BuildContext context) {
    if (bytes != null) {
      return Image.memory(
        bytes!,
        fit: fit,
        alignment: alignment,
        gaplessPlayback: true,
      );
    }
    if (asset != null) {
      return Image.asset(asset!, fit: fit, alignment: alignment);
    }
    return DecoratedBox(
      decoration: const BoxDecoration(gradient: AppColors.placeholderGradient),
      child: Center(
        child: Icon(
          Icons.image_outlined,
          color: AppColors.primary.withValues(alpha: 0.55),
          size: placeholderIconSize,
        ),
      ),
    );
  }
}

class IconCircle extends StatelessWidget {
  const IconCircle({
    super.key,
    required this.icon,
    this.background = AppColors.mintStrong,
    this.foreground = AppColors.primary,
    this.size = 32,
  });

  final IconData icon;
  final Color background;
  final Color foreground;
  final double size;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(color: background, shape: BoxShape.circle),
    child: Icon(icon, color: foreground, size: size * 0.56),
  );
}

/// White circular outlined button used in the Scans header.
class CircleIconButton extends StatelessWidget {
  const CircleIconButton({
    super.key,
    required this.icon,
    required this.onTap,
    this.tooltip,
    this.badge = false,
  });

  final IconData icon;
  final VoidCallback onTap;
  final String? tooltip;
  final bool badge;

  @override
  Widget build(BuildContext context) {
    final btn = Material(
      color: Colors.white,
      shape: const CircleBorder(side: BorderSide(color: AppColors.border)),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(
          width: 40,
          height: 40,
          child: Icon(icon, size: 21, color: AppColors.ink),
        ),
      ),
    );
    return Tooltip(
      message: tooltip ?? '',
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          btn,
          if (badge)
            Positioned(
              right: 2,
              top: 2,
              child: Container(
                width: 9,
                height: 9,
                decoration: BoxDecoration(
                  color: AppColors.orange,
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 1.5),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class TagChip extends StatelessWidget {
  const TagChip(
    this.label, {
    super.key,
    this.background = AppColors.mint,
    this.foreground = AppColors.primary,
  });
  final String label;
  final Color background;
  final Color foreground;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
    decoration: BoxDecoration(
      color: background,
      borderRadius: BorderRadius.circular(20),
    ),
    child: Text(
      label,
      style: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        color: foreground,
      ),
    ),
  );
}

class InfoBox extends StatelessWidget {
  const InfoBox(this.text, {super.key});
  final String text;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.fromLTRB(14, 12, 16, 12),
    decoration: BoxDecoration(
      color: AppColors.surfaceMuted,
      borderRadius: BorderRadius.circular(16),
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.only(top: 1),
          child: Icon(Icons.info_outline, size: 19, color: AppColors.primary),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            text,
            style: Theme.of(context).textTheme.bodyMedium
                ?.copyWith(color: AppColors.ink),
          ),
        ),
      ],
    ),
  );
}

class BulletBox extends StatelessWidget {
  const BulletBox(this.items, {super.key});
  final List<String> items;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
    decoration: BoxDecoration(
      color: AppColors.surfaceMuted,
      borderRadius: BorderRadius.circular(16),
    ),
    child: Column(
      children: [
        for (final item in items)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  margin: const EdgeInsets.only(top: 8, right: 12),
                  width: 6,
                  height: 6,
                  decoration: const BoxDecoration(
                    color: AppColors.primary,
                    shape: BoxShape.circle,
                  ),
                ),
                Expanded(
                  child: Text(
                    item,
                    style: Theme.of(context).textTheme.bodyMedium
                        ?.copyWith(color: AppColors.ink),
                  ),
                ),
              ],
            ),
          ),
      ],
    ),
  );
}

class SectionHeading extends StatelessWidget {
  const SectionHeading({
    super.key,
    required this.icon,
    required this.title,
    this.background = AppColors.mintStrong,
    this.foreground = AppColors.primary,
  });

  final IconData icon;
  final String title;
  final Color background;
  final Color foreground;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      IconCircle(icon: icon, background: background, foreground: foreground),
      const SizedBox(width: 10),
      Text(title, style: Theme.of(context).textTheme.titleMedium),
    ],
  );
}

/// "List Row" component: thumbnail, title, green subtitle, description.
class ListRowCard extends StatelessWidget {
  const ListRowCard({
    super.key,
    required this.title,
    required this.description,
    this.subtitle,
    this.asset,
    this.onTap,
    this.trailing,
    this.dimmed = false,
  });

  final String title;
  final String? subtitle;
  final String description;
  final String? asset;
  final VoidCallback? onTap;
  final Widget? trailing;
  final bool dimmed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).textTheme;
    return Opacity(
      opacity: dimmed ? 0.55 : 1,
      child: Material(
        color: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: const BorderSide(color: AppColors.border),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: SizedBox(
                    width: 66,
                    height: 66,
                    child: AppImage(asset: asset, placeholderIconSize: 24),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: theme.titleMedium?.copyWith(fontSize: 16),
                      ),
                      if (subtitle != null) ...[
                        const SizedBox(height: 2),
                        Text(
                          subtitle!,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.bodySmall?.copyWith(
                            color: AppColors.primary,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                      const SizedBox(height: 3),
                      Text(
                        description,
                        maxLines: subtitle == null ? 3 : 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.bodySmall,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                trailing ??
                    const Icon(Icons.chevron_right, color: AppColors.muted),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class SectionTitleRow extends StatelessWidget {
  const SectionTitleRow({super.key, required this.title, this.trailing});
  final String title;
  final String? trailing;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: Theme.of(context).textTheme.titleMedium
                ?.copyWith(fontSize: 18),
          ),
        ),
        if (trailing != null)
          Text(
            trailing!,
            style: const TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              color: AppColors.primary,
            ),
          ),
      ],
    ),
  );
}

/// Status note box (warning / error / success) used on Confirm Image.
class NoteBox extends StatelessWidget {
  const NoteBox({
    super.key,
    required this.icon,
    required this.child,
    required this.background,
    required this.border,
    required this.foreground,
  });

  factory NoteBox.warning(Widget child) => NoteBox(
    icon: Icons.warning_amber_rounded,
    background: AppColors.warningBg,
    border: AppColors.warningBorder,
    foreground: AppColors.warning,
    child: child,
  );

  factory NoteBox.error(Widget child) => NoteBox(
    icon: Icons.error_outline,
    background: AppColors.dangerBg,
    border: const Color(0xFFF5C6C0),
    foreground: AppColors.danger,
    child: child,
  );

  factory NoteBox.success(Widget child) => NoteBox(
    icon: Icons.check_circle_outline,
    background: AppColors.mint,
    border: AppColors.mintStrong,
    foreground: AppColors.primary,
    child: child,
  );

  final IconData icon;
  final Widget child;
  final Color background;
  final Color border;
  final Color foreground;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.fromLTRB(14, 14, 16, 14),
    decoration: BoxDecoration(
      color: background,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: border),
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: foreground, size: 22),
        const SizedBox(width: 12),
        Expanded(
          child: DefaultTextStyle.merge(
            style: TextStyle(
              fontSize: 13.5,
              height: 1.45,
              color: Color.lerp(foreground, Colors.black, 0.45),
            ),
            child: child,
          ),
        ),
      ],
    ),
  );
}
