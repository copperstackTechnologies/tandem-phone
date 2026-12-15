import 'package:flutter/material.dart';

import '../theme.dart';

/// Space a scrolling screen leaves at the bottom for the floating nav bar.
const double kNavClearance = 112;

/// A rounded bento tile. Defaults to the theme's plain tile colour.
class BentoTile extends StatelessWidget {
  const BentoTile({
    super.key,
    required this.child,
    this.color,
    this.padding = const EdgeInsets.all(16),
    this.radius = 28,
    this.height,
    this.onTap,
    this.onLongPress,
    this.tooltip,
  });

  final Widget child;
  final Color? color;
  final EdgeInsetsGeometry padding;
  final double radius;
  final double? height;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final String? tooltip;

  @override
  Widget build(BuildContext context) {
    final b = Bento.of(context);
    final fill = color ?? b.tile;
    final plain = color == null || color == b.tile;
    Widget tile = Container(
      height: height,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        boxShadow: plain ? b.shadows : const [],
      ),
      child: Material(
        color: fill,
        borderRadius: BorderRadius.circular(radius),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          onLongPress: onLongPress,
          child: Padding(padding: padding, child: child),
        ),
      ),
    );
    if (tooltip != null) tile = Tooltip(message: tooltip, child: tile);
    return tile;
  }
}

/// A round icon button: [background] defaults to the theme's alt tile.
class RoundIconButton extends StatelessWidget {
  const RoundIconButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.size = 44,
    this.iconSize = 20,
    this.background,
    this.foreground,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;
  final double size;
  final double iconSize;
  final Color? background;
  final Color? foreground;

  @override
  Widget build(BuildContext context) {
    final b = Bento.of(context);
    return SizedBox(
      width: size,
      height: size,
      child: IconButton(
        tooltip: tooltip,
        onPressed: onPressed,
        padding: EdgeInsets.zero,
        iconSize: iconSize,
        style: IconButton.styleFrom(
          backgroundColor: background ?? b.tileAlt,
          foregroundColor: foreground ?? b.text,
          disabledBackgroundColor: (background ?? b.tileAlt).withValues(alpha: 0.5),
          shape: const CircleBorder(),
        ),
        icon: Icon(icon),
      ),
    );
  }
}

/// Small muted label above a big headline, as used at the top of every tab.
class ScreenHeader extends StatelessWidget {
  const ScreenHeader({super.key, required this.title, this.eyebrow, this.actions = const []});

  final String title;
  final String? eyebrow;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final b = Bento.of(context);
    final t = Theme.of(context).textTheme;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (eyebrow != null)
                Text(eyebrow!, style: t.bodyMedium?.copyWith(color: b.muted, fontWeight: FontWeight.w700)),
              Text(title, style: t.headlineMedium?.copyWith(fontSize: 34, height: 1.1)),
            ],
          ),
        ),
        for (final a in actions) ...[const SizedBox(width: 8), a],
      ],
    );
  }
}

/// Bold section title with an optional trailing widget.
class SectionTitle extends StatelessWidget {
  const SectionTitle(this.text, {super.key, this.trailing});

  final String text;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(child: Text(text, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontSize: 18))),
        ?trailing,
      ],
    );
  }
}

/// A pill-shaped choice chip: inverse colours when selected.
class PillChip extends StatelessWidget {
  const PillChip({super.key, required this.label, required this.selected, required this.onTap, this.icon});

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final b = Bento.of(context);
    return Semantics(
      selected: selected,
      button: true,
      child: Material(
        color: selected ? b.inverse : b.tile,
        shape: const StadiumBorder(),
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: onTap,
          child: Container(
            constraints: const BoxConstraints(minHeight: 44),
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (icon != null) ...[
                  Icon(icon, size: 16, color: selected ? b.onInverse : b.text),
                  const SizedBox(width: 6),
                ],
                Text(
                  label,
                  style: TextStyle(
                    color: selected ? b.onInverse : b.text,
                    fontWeight: selected ? FontWeight.w800 : FontWeight.w700,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A coloured status dot.
class StatusDot extends StatelessWidget {
  const StatusDot(this.color, {super.key, this.size = 8});

  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) =>
      Container(width: size, height: size, decoration: BoxDecoration(color: color, shape: BoxShape.circle));
}

/// The floating pill navigation bar used by the home shell.
class BentoNavBar extends StatelessWidget {
  const BentoNavBar({super.key, required this.index, required this.onSelect, required this.items});

  final int index;
  final ValueChanged<int> onSelect;
  final List<({IconData icon, IconData selectedIcon, String label})> items;

  @override
  Widget build(BuildContext context) {
    final b = Bento.of(context);
    return SafeArea(
      top: false,
      minimum: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 10),
        child: Container(
          height: 66,
          padding: const EdgeInsets.symmetric(horizontal: 8),
          decoration: BoxDecoration(
            color: b.nav,
            borderRadius: BorderRadius.circular(33),
            boxShadow: b.shadows.isEmpty
                ? const []
                : const [BoxShadow(color: Color(0x3816161C), blurRadius: 28, offset: Offset(0, 12))],
          ),
          child: Row(
            children: [
              for (var i = 0; i < items.length; i++)
                Expanded(
                  child: Tooltip(
                    message: items[i].label,
                    child: Semantics(
                      selected: i == index,
                      button: true,
                      label: items[i].label,
                      child: InkWell(
                        customBorder: const StadiumBorder(),
                        onTap: () => onSelect(i),
                        child: Center(
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            width: 58,
                            height: 50,
                            decoration: BoxDecoration(
                              color: i == index ? const Color(0xFFF2F2F5) : Colors.transparent,
                              borderRadius: BorderRadius.circular(25),
                            ),
                            child: Icon(
                              i == index ? items[i].selectedIcon : items[i].icon,
                              color: i == index ? Bento.onAccent : b.navIcon,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
