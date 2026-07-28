import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:sakulink/models/app_models.dart';
import 'package:sakulink/state/app_controller.dart';
import 'package:sakulink/theme/app_theme.dart';
import 'package:sakulink/widgets/companion_painter.dart';

class CozyRoomScene extends StatefulWidget {
  final CompanionConfig companion;
  final CompanionMood mood;
  final String message;
  final int savedCount;
  final int savedToday;
  final VoidCallback onTapCompanion;
  final VoidCallback onPetCompanion;
  final VoidCallback onTapTemuanCard;

  const CozyRoomScene({
    super.key,
    required this.companion,
    required this.mood,
    required this.message,
    required this.savedCount,
    required this.savedToday,
    required this.onTapCompanion,
    required this.onPetCompanion,
    required this.onTapTemuanCard,
  });

  @override
  State<CozyRoomScene> createState() => _CozyRoomSceneState();
}

class _CozyRoomSceneState extends State<CozyRoomScene>
    with SingleTickerProviderStateMixin {
  late final AnimationController _breathCtrl;
  double _petAccumulator = 0;

  @override
  void initState() {
    super.initState();
    _breathCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2400),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _breathCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = SakuPalette.of(context);
    return SizedBox(
      height: 236,
      width: double.infinity,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(
            child: CustomPaint(
              painter: _RoomBackgroundPainter(palette: p),
            ),
          ),
          Positioned(
            left: 16,
            top: 98,
            child: GestureDetector(
              onTap: widget.onTapTemuanCard,
              child: Column(
                children: [
                  Transform.rotate(
                    angle: -0.05,
                    child: Container(
                      width: 86,
                      padding: const EdgeInsets.fromLTRB(10, 10, 10, 12),
                      decoration: BoxDecoration(
                        color: p.bgElevated,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: p.border),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black
                                .withValues(alpha: p.isDark ? 0.3 : 0.08),
                            blurRadius: 12,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Align(
                            alignment: Alignment.topRight,
                            child: Icon(
                              Icons.bookmark_border_rounded,
                              size: 14,
                              color: p.primary,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'TEMUANMU',
                            style: TextStyle(
                              fontSize: 8.5,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.7,
                              color: p.muted,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${widget.savedCount}',
                            style: SakuTheme.serif(
                              context,
                              size: 24,
                              color: p.ink,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Container(
                            height: 2,
                            width: 34,
                            color: p.border,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    widget.savedToday > 0
                        ? '${widget.savedToday} hari ini'
                        : (widget.savedCount > 0 ? 'tersimpan' : 'belum ada'),
                    style: TextStyle(
                      fontSize: 11.5,
                      color: p.muted,
                    ),
                  ),
                ],
              ),
            ),
          ),
          Align(
            alignment: const Alignment(0.08, 0.2),
            child: GestureDetector(
              onTap: widget.onTapCompanion,
              onHorizontalDragUpdate: (details) {
                _petAccumulator += details.delta.dx.abs();
                if (_petAccumulator > 28) {
                  _petAccumulator = 0;
                  widget.onPetCompanion();
                }
              },
              onHorizontalDragEnd: (_) => _petAccumulator = 0,
              child: AnimatedBuilder(
                animation: _breathCtrl,
                builder: (context, child) {
                  final scaleY = 1.0 + math.sin(_breathCtrl.value * math.pi) * 0.03;
                  return Transform.scale(
                    scaleY: scaleY,
                    alignment: Alignment.bottomCenter,
                    child: child,
                  );
                },
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (widget.mood == CompanionMood.surprised)
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 6),
                        margin: const EdgeInsets.only(bottom: 4),
                        decoration: BoxDecoration(
                          color: p.bgElevated,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: p.border),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            _dot(p.primary),
                            const SizedBox(width: 4),
                            _dot(p.sage),
                            const SizedBox(width: 4),
                            _dot(p.primary),
                          ],
                        ),
                      )
                    else if (widget.mood == CompanionMood.sleeping)
                      Padding(
                        padding: const EdgeInsets.only(left: 58),
                        child: Text(
                          'Z z',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: p.muted,
                          ),
                        ),
                      ),
                    CompanionWidget(
                      config: widget.companion,
                      size: 144,
                      mood: widget.mood,
                      showPocketShadow: true,
                    ),
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            right: 28,
            left: 115,
            bottom: 8,
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 260),
              child: Text(
                widget.message,
                key: ValueKey(widget.message),
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 13.5,
                  color: p.muted,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _dot(Color color) {
    return Container(
      width: 6,
      height: 6,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );
  }
}

class _RoomBackgroundPainter extends CustomPainter {
  final SakuPalette palette;

  _RoomBackgroundPainter({required this.palette});

  @override
  void paint(Canvas canvas, Size size) {
    final rugPaint = Paint()
      ..color = palette.card.withValues(alpha: palette.isDark ? 0.65 : 0.85);
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(size.width * 0.54, size.height * 0.66),
        width: size.width * 0.86,
        height: size.height * 0.36,
      ),
      rugPaint,
    );

    final windowRect = Rect.fromLTWH(28, 18, 66, 92);
    final windowPath = Path()
      ..moveTo(windowRect.left, windowRect.bottom)
      ..lineTo(windowRect.left, windowRect.top + 33)
      ..arcToPoint(
        Offset(windowRect.right, windowRect.top + 33),
        radius: const Radius.circular(33),
      )
      ..lineTo(windowRect.right, windowRect.bottom)
      ..close();

    canvas.drawPath(
      windowPath,
      Paint()
        ..color = palette.isDark
            ? const Color(0xFF232C38)
            : const Color(0xFFF3E8D8),
    );
    canvas.drawPath(
      windowPath,
      Paint()
        ..color = palette.border
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4,
    );

    canvas.drawCircle(
      Offset(windowRect.center.dx + 10, windowRect.top + 32),
      9,
      Paint()
        ..color = palette.isDark
            ? const Color(0xFFF3DFC1)
            : const Color(0xFFE6C27D),
    );

    final paneLine = Paint()
      ..color = palette.border
      ..strokeWidth = 3;
    canvas.drawLine(
      Offset(windowRect.center.dx, windowRect.top),
      Offset(windowRect.center.dx, windowRect.bottom),
      paneLine,
    );
    canvas.drawLine(
      Offset(windowRect.left, windowRect.center.dy + 4),
      Offset(windowRect.right, windowRect.center.dy + 4),
      paneLine,
    );

    final shelfPaint = Paint()
      ..color = palette.isDark
          ? const Color(0xFF5A483A)
          : const Color(0xFFD5BEAA)
      ..strokeWidth = 7
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
      Offset(size.width * 0.52, 34),
      Offset(size.width * 0.94, 34),
      shelfPaint,
    );

    final potCenter = Offset(size.width * 0.87, 118);
    final potPath = Path()
      ..moveTo(potCenter.dx - 19, potCenter.dy - 10)
      ..lineTo(potCenter.dx + 19, potCenter.dy - 10)
      ..lineTo(potCenter.dx + 14, potCenter.dy + 18)
      ..lineTo(potCenter.dx - 14, potCenter.dy + 18)
      ..close();
    canvas.drawPath(potPath, Paint()..color = palette.primary);

    final stemPaint = Paint()
      ..color = palette.sage
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
      Offset(potCenter.dx, potCenter.dy - 10),
      Offset(potCenter.dx, potCenter.dy - 48),
      stemPaint,
    );
    final leafPaint = Paint()..color = palette.sage;
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(potCenter.dx - 11, potCenter.dy - 30),
        width: 17,
        height: 10,
      ),
      leafPaint,
    );
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(potCenter.dx + 12, potCenter.dy - 38),
        width: 17,
        height: 10,
      ),
      leafPaint,
    );
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(potCenter.dx + 1, potCenter.dy - 54),
        width: 12,
        height: 16,
      ),
      leafPaint,
    );

    final notePaint = Paint()
      ..color = palette.muted.withValues(alpha: 0.45)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    final noteBase = Offset(58, 128);
    canvas.drawCircle(noteBase, 3.5, notePaint);
    canvas.drawCircle(noteBase.translate(14, -4), 3.5, notePaint);
    canvas.drawLine(noteBase.translate(3, 0), noteBase.translate(3, -16), notePaint);
    canvas.drawLine(
        noteBase.translate(17, -4), noteBase.translate(17, -20), notePaint);
    canvas.drawLine(
        noteBase.translate(3, -16), noteBase.translate(17, -20), notePaint);
  }

  @override
  bool shouldRepaint(covariant _RoomBackgroundPainter oldDelegate) {
    return oldDelegate.palette.isDark != palette.isDark;
  }
}
