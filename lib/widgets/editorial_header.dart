import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:sakulink/l10n/app_strings.dart';
import 'package:sakulink/theme/app_theme.dart';

class EditorialHeader extends StatefulWidget {
  final String? secondaryLabel;
  final AppStrings strings;

  const EditorialHeader({
    super.key,
    this.secondaryLabel,
    this.strings = const AppStrings('id'),
  });

  @override
  State<EditorialHeader> createState() => _EditorialHeaderState();
}

class _EditorialHeaderState extends State<EditorialHeader> {
  int _index = 0;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 4), (_) {
      if (mounted) {
        final len = widget.strings.headerPhrases.length;
        setState(() => _index = (_index + 1) % len);
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = SakuPalette.of(context);
    final phrases = widget.strings.headerPhrases;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 6),
      child: Center(
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 350),
                child: Text(
                  phrases[_index % phrases.length],
                  key: ValueKey('${widget.strings.language}_$_index'),
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 3.4,
                    color: p.ink,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: p.primary,
                  shape: BoxShape.circle,
                ),
              ),
              if (widget.secondaryLabel != null) ...[
                const SizedBox(width: 8),
                Text(
                  widget.secondaryLabel!,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                    letterSpacing: 2.2,
                    color: p.muted,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
