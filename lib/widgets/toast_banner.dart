import 'package:material_ui/material_ui.dart';
import 'package:sakulink/l10n/app_strings.dart';
import 'package:sakulink/models/app_models.dart';
import 'package:sakulink/state/app_controller.dart';
import 'package:sakulink/theme/app_theme.dart';
import 'package:sakulink/widgets/companion_painter.dart';

class ToastBanner extends StatelessWidget {
  final String message;
  final CompanionConfig companion;
  final AppStrings strings;
  final VoidCallback onDismiss;

  const ToastBanner({
    super.key,
    required this.message,
    required this.companion,
    this.strings = const AppStrings('id'),
    required this.onDismiss,
  });

  @override
  Widget build(BuildContext context) {
    final p = SakuPalette.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            left: 16,
            top: -28,
            child: CompanionWidget(
              config: companion,
              size: 56,
              mood: CompanionMood.happy,
              showPocketShadow: false,
              peeking: true,
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 15),
            decoration: BoxDecoration(
              color: p.bgElevated,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: p.border),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: p.isDark ? 0.35 : 0.1),
                  blurRadius: 20,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    message,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: p.ink,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Semantics(
                  container: true,
                  button: true,
                  label: strings.closeNotification,
                  child: GestureDetector(
                    onTap: onDismiss,
                    child: Icon(Icons.close_rounded, size: 20, color: p.muted),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
