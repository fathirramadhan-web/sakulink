import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:sakulink/theme/app_theme.dart';

class EditorialHeader extends StatefulWidget {
  final String? secondaryLabel;

  const EditorialHeader({
    super.key,
    this.secondaryLabel,
  });

  @override
  State<EditorialHeader> createState() => _EditorialHeaderState();
}

class _EditorialHeaderState extends State<EditorialHeader> {
  static const _phrases = [
    'SAKULINK',
    'SIMPAN DULU',
    'TEMUKAN LAGI',
  ];

  int _index = 0;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 4), (_) {
      if (mounted) {
        setState(() => _index = (_index + 1) % _phrases.length);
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
    return Padding(
      padding: const EdgeInsets.only(top: 12, bottom: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 350),
            child: Text(
              _phrases[_index],
              key: ValueKey(_index),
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
    );
  }
}
