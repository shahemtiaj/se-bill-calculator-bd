import 'package:flutter/material.dart';
import '../../../core/theme/app_palette.dart';

/// Soft card: white with a faint shadow in light mode, bordered in dark mode.
class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.radius = AppPalette.radius,
    this.color,
    this.onTap,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final double radius;
  final Color? color;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final shape = BorderRadius.circular(radius);
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: shape,
        boxShadow: p.cardShadow,
      ),
      child: Material(
        color: color ?? p.card,
        shape: RoundedRectangleBorder(
          borderRadius: shape,
          side: isDark ? BorderSide(color: p.border) : BorderSide.none,
        ),
        clipBehavior: Clip.antiAlias,
        child: onTap == null
            ? Padding(padding: padding, child: child)
            : InkWell(onTap: onTap, child: Padding(padding: padding, child: child)),
      ),
    );
  }
}

class AppSegment<T> {
  const AppSegment(this.value, this.label, {this.icon});
  final T value;
  final String label;
  final IconData? icon;
}

/// iOS-style segmented control: grey track, raised white thumb.
class AppSegmented<T> extends StatelessWidget {
  const AppSegmented({
    super.key,
    required this.segments,
    required this.selected,
    required this.onChanged,
    this.height = 44,
    this.fontSize = 14,
  });

  final List<AppSegment<T>> segments;
  final T selected;
  final ValueChanged<T> onChanged;
  final double height;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: p.track,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          for (final s in segments)
            Expanded(
              child: Semantics(
                button: true,
                selected: s.value == selected,
                inMutuallyExclusiveGroup: true,
                child: _SegmentButton(
                  label: s.label,
                  icon: s.icon,
                  on: s.value == selected,
                  height: height,
                  fontSize: fontSize,
                  onTap: () => onChanged(s.value),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _SegmentButton extends StatelessWidget {
  const _SegmentButton({
    required this.label,
    required this.icon,
    required this.on,
    required this.height,
    required this.fontSize,
    required this.onTap,
  });

  final String label;
  final IconData? icon;
  final bool on;
  final double height;
  final double fontSize;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    final color = on ? p.ink : p.subtle;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      curve: Curves.easeOut,
      height: height,
      decoration: BoxDecoration(
        color: on ? p.thumb : Colors.transparent,
        borderRadius: BorderRadius.circular(9),
        boxShadow: on ? const [BoxShadow(color: Color(0x240F172A), blurRadius: 3, offset: Offset(0, 1))] : null,
      ),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          borderRadius: BorderRadius.circular(9),
          onTap: onTap,
          child: Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (icon != null) ...[
                    Icon(icon, size: fontSize + 2, color: color),
                    const SizedBox(width: 4),
                  ],
                  Flexible(
                    child: Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: fontSize,
                        fontWeight: on ? FontWeight.w700 : FontWeight.w500,
                        color: color,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Collapsing large title for tab roots: big like iOS, shrinks on scroll.
///
/// Kept compact on purpose: the stock Material large app bar is 152 px tall,
/// which left a big empty band above the title on phones.
class AppLargeTitleBar extends StatelessWidget {
  const AppLargeTitleBar({super.key, required this.title, this.actions});

  final String title;
  final List<Widget>? actions;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    return SliverAppBar(
      pinned: true,
      expandedHeight: 108,
      toolbarHeight: 56,
      actions: actions,
      backgroundColor: p.bg,
      surfaceTintColor: Colors.transparent,
      scrolledUnderElevation: 0,
      automaticallyImplyLeading: false,
      flexibleSpace: FlexibleSpaceBar(
        centerTitle: false,
        titlePadding: const EdgeInsetsDirectional.only(start: 16, bottom: 12, end: 16),
        expandedTitleScale: 1.55,
        title: Text(
          title,
          style: TextStyle(fontSize: 19, fontWeight: FontWeight.w700, color: p.ink),
        ),
      ),
    );
  }
}

/// Small rounded pill, e.g. the "BERC tariff" badge.
class AppPill extends StatelessWidget {
  const AppPill({super.key, required this.label, this.icon, this.background, this.foreground});

  final String label;
  final IconData? icon;
  final Color? background;
  final Color? foreground;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    final fg = foreground ?? p.accentInk;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: background ?? p.accentSoft, borderRadius: BorderRadius.circular(999)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[Icon(icon, size: 14, color: fg), const SizedBox(width: 5)],
          Flexible(
            child: Text(label, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: fg)),
          ),
        ],
      ),
    );
  }
}

/// Grey label above a group of cards.
class AppSectionLabel extends StatelessWidget {
  const AppSectionLabel(this.text, {super.key});
  final String text;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 8, 4, 8),
      child: Text(text, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: p.muted)),
    );
  }
}

/// Row inside a grouped card: icon tile, title, subtitle, chevron.
class AppListRow extends StatelessWidget {
  const AppListRow({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    this.trailing,
    this.onTap,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    return InkWell(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 56),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(color: p.accentSoft, borderRadius: BorderRadius.circular(12)),
                child: Icon(icon, size: 20, color: p.accentInk),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: p.ink)),
                    if (subtitle != null)
                      Text(subtitle!, style: TextStyle(fontSize: 12, height: 1.35, color: p.muted)),
                  ],
                ),
              ),
              trailing ?? Icon(Icons.chevron_right_rounded, color: p.muted),
            ],
          ),
        ),
      ),
    );
  }
}

/// Hairline between rows of a grouped card, inset past the icon tile.
class AppRowDivider extends StatelessWidget {
  const AppRowDivider({super.key});

  @override
  Widget build(BuildContext context) {
    return const Divider(height: 1, indent: 66);
  }
}
