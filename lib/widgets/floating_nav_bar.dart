import 'package:material_ui/material_ui.dart';
import 'package:sakulink/l10n/app_strings.dart';
import 'package:sakulink/theme/app_theme.dart';

class FloatingNavBar extends StatelessWidget {
  final int currentIndex;
  final AppStrings strings;
  final ValueChanged<int> onSelect;

  const FloatingNavBar({
    super.key,
    required this.currentIndex,
    this.strings = const AppStrings('id'),
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    final p = SakuPalette.of(context);
    final compact = MediaQuery.sizeOf(context).height < 500;
    return SafeArea(
      top: false,
      child: Padding(
        padding: compact
            ? const EdgeInsets.fromLTRB(20, 4, 20, 6)
            : const EdgeInsets.fromLTRB(20, 4, 20, 12),
        child: Container(
          padding: EdgeInsets.all(compact ? 4 : 6),
          decoration: BoxDecoration(
            color: p.navSurface.withValues(alpha: 0.96),
            borderRadius: BorderRadius.circular(36),
            border: Border.all(color: p.border),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: p.isDark ? 0.35 : 0.08),
                blurRadius: 24,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Row(
            children: [
              _NavItem(
                icon: Icons.home_outlined,
                activeIcon: Icons.home_rounded,
                label: strings.navHome,
                selected: currentIndex == 0,
                compact: compact,
                onTap: () => onSelect(0),
              ),
              _NavItem(
                icon: Icons.bookmark_border_rounded,
                activeIcon: Icons.bookmark_rounded,
                label: strings.navSaved,
                selected: currentIndex == 1,
                compact: compact,
                onTap: () => onSelect(1),
              ),
              _NavItem(
                icon: Icons.person_outline_rounded,
                activeIcon: Icons.person_rounded,
                label: strings.navMe,
                selected: currentIndex == 2,
                compact: compact,
                onTap: () => onSelect(2),
              ),
              _NavItem(
                icon: Icons.settings_outlined,
                activeIcon: Icons.settings_rounded,
                label: strings.navSettings,
                selected: currentIndex == 3,
                compact: compact,
                onTap: () => onSelect(3),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final IconData activeIcon;
  final String label;
  final bool selected;
  final bool compact;
  final VoidCallback onTap;

  const _NavItem({
    required this.icon,
    required this.activeIcon,
    required this.label,
    required this.selected,
    required this.compact,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final p = SakuPalette.of(context);
    return Expanded(
      child: Semantics(
        button: true,
        selected: selected,
        child: GestureDetector(
          onTap: onTap,
          behavior: HitTestBehavior.opaque,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            padding: EdgeInsets.symmetric(vertical: compact ? 6 : 8),
            decoration: BoxDecoration(
              color: selected ? p.primarySoft : Colors.transparent,
              borderRadius: BorderRadius.circular(28),
            ),
            child: compact
                ? Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        selected ? activeIcon : icon,
                        size: 18,
                        color: selected ? p.primary : p.muted,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        label,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight:
                              selected ? FontWeight.w700 : FontWeight.w500,
                          color: selected ? p.ink : p.muted,
                        ),
                      ),
                    ],
                  )
                : Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: selected
                              ? p.primary.withValues(alpha: 0.16)
                              : Colors.transparent,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          selected ? activeIcon : icon,
                          size: 20,
                          color: selected ? p.primary : p.muted,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        label,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight:
                              selected ? FontWeight.w700 : FontWeight.w500,
                          color: selected ? p.ink : p.muted,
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
