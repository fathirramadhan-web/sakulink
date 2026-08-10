import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:sakulink/models/app_models.dart';
import 'package:sakulink/state/app_controller.dart';

class CompanionPalette {
  final Color base;
  final Color highlight;
  final Color shadow;
  final Color cheek;
  final Color accent;

  const CompanionPalette({
    required this.base,
    required this.highlight,
    required this.shadow,
    required this.cheek,
    required this.accent,
  });

  static CompanionPalette fromId(String id) {
    switch (id) {
      case 'terakota':
        return const CompanionPalette(
          base: Color(0xFFCC6B49),
          highlight: Color(0xFFE79575),
          shadow: Color(0xFF8C4128),
          cheek: Color(0xFFF3A795),
          accent: Color(0xFF5E7A66),
        );
      case 'kuning':
        return const CompanionPalette(
          base: Color(0xFFD9A44E),
          highlight: Color(0xFFF0C97E),
          shadow: Color(0xFF9C6D24),
          cheek: Color(0xFFE78E7B),
          accent: Color(0xFFC96846),
        );
      case 'lumut':
        return const CompanionPalette(
          base: Color(0xFF6B8053),
          highlight: Color(0xFF98AD7E),
          shadow: Color(0xFF425230),
          cheek: Color(0xFFE59D8D),
          accent: Color(0xFFD89A48),
        );
      case 'lembayung':
        return const CompanionPalette(
          base: Color(0xFFA66F6F),
          highlight: Color(0xFFCCA09E),
          shadow: Color(0xFF6E4343),
          cheek: Color(0xFFF1B3AD),
          accent: Color(0xFF6C8A74),
        );
      case 'pasir':
        return const CompanionPalette(
          base: Color(0xFFC5A98A),
          highlight: Color(0xFFE4CEB4),
          shadow: Color(0xFF897055),
          cheek: Color(0xFFE39784),
          accent: Color(0xFF5E7A66),
        );
      case 'sage':
      default:
        return const CompanionPalette(
          base: Color(0xFF7B947E),
          highlight: Color(0xFFA7BDA8),
          shadow: Color(0xFF4A5F4D),
          cheek: Color(0xFFE59B8C),
          accent: Color(0xFFC96846),
        );
    }
  }
}

class CompanionWidget extends StatelessWidget {
  final CompanionConfig config;
  final double size;
  final CompanionMood mood;
  final bool showPocketShadow;
  final bool peeking;
  final double mouthOpen;
  final double armWave;
  final double stepPhase;

  const CompanionWidget({
    super.key,
    required this.config,
    this.size = 130,
    this.mood = CompanionMood.idle,
    this.showPocketShadow = true,
    this.peeking = false,
    this.mouthOpen = 0.0,
    this.armWave = 0.0,
    this.stepPhase = 0.0,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: peeking ? size * 0.68 : size,
      child: CustomPaint(
        painter: CompanionPainter(
          config: config,
          mood: mood,
          showPocketShadow: showPocketShadow,
          peeking: peeking,
          mouthOpen: mouthOpen,
          armWave: armWave,
          stepPhase: stepPhase,
        ),
      ),
    );
  }
}

class CompanionPainter extends CustomPainter {
  final CompanionConfig config;
  final CompanionMood mood;
  final bool showPocketShadow;
  final bool peeking;
  final double mouthOpen;
  final double armWave;
  final double stepPhase;

  CompanionPainter({
    required this.config,
    required this.mood,
    required this.showPocketShadow,
    required this.peeking,
    required this.mouthOpen,
    required this.armWave,
    required this.stepPhase,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final palette = CompanionPalette.fromId(config.colorId);

    final baseY = peeking ? h * 0.96 : h * 0.84;
    final bodyW = w * 0.62;
    final bodyH = peeking ? h * 0.72 : h * 0.56;
    final cx = w * 0.5;

    if (showPocketShadow && !peeking) {
      final shadowPaint = Paint()
        ..color = palette.shadow.withValues(alpha: 0.24);
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(cx, baseY + h * 0.055),
          width: w * 0.68,
          height: h * 0.1,
        ),
        shadowPaint,
      );
    }

    final bodyRect = Rect.fromLTWH(
      cx - bodyW / 2,
      baseY - bodyH,
      bodyW,
      bodyH,
    );

    if (!peeking) {
      _paintFeet(canvas, bodyRect, palette, w);
      _paintArms(canvas, bodyRect, palette, w);
    }

    final path = _buildBodyPath(bodyRect, config.bodyShape);

    final gradientPaint = Paint()
      ..shader = RadialGradient(
        center: const Alignment(-0.28, -0.35),
        radius: 0.95,
        colors: [
          palette.highlight,
          palette.base,
          palette.shadow,
        ],
        stops: const [0.0, 0.58, 1.0],
      ).createShader(bodyRect);

    canvas.save();
    canvas.clipPath(path);
    canvas.drawPath(path, gradientPaint);
    _paintTexture(canvas, bodyRect, config.textureId, palette);
    canvas.restore();

    final rimPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.014
      ..color = Colors.white.withValues(alpha: 0.24);
    canvas.drawPath(path, rimPaint);

    if (!peeking) {
      _paintBellyPocket(canvas, bodyRect, palette, w);
    }
    _paintAccessory(canvas, bodyRect, config.accessory, palette, w);
    _paintFace(canvas, bodyRect, config.eyeStyle, mood, palette, w);
  }

  void _paintFeet(
    Canvas canvas,
    Rect r,
    CompanionPalette palette,
    double w,
  ) {
    final footPaint = Paint()..color = palette.shadow;
    final leftLift = math.max(0.0, math.sin(stepPhase)) * w * 0.04;
    final rightLift = math.max(0.0, -math.sin(stepPhase)) * w * 0.04;
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(r.center.dx - r.width * 0.22, r.bottom + w * 0.02 - leftLift),
        width: w * 0.14,
        height: w * 0.085,
      ),
      footPaint,
    );
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(r.center.dx + r.width * 0.22, r.bottom + w * 0.02 - rightLift),
        width: w * 0.14,
        height: w * 0.085,
      ),
      footPaint,
    );
  }

  void _paintArms(
    Canvas canvas,
    Rect r,
    CompanionPalette palette,
    double w,
  ) {
    final armPaint = Paint()..color = palette.base;
    final waveOffset = armWave * w * 0.08;

    canvas.save();
    canvas.translate(r.left + w * 0.03, r.top + r.height * 0.56);
    canvas.rotate(0.45 - armWave * 0.55);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(-w * 0.11, -w * 0.035 - waveOffset * 0.2, w * 0.13, w * 0.07),
        Radius.circular(w * 0.04),
      ),
      armPaint,
    );
    canvas.restore();

    canvas.save();
    canvas.translate(r.right - w * 0.03, r.top + r.height * 0.56);
    canvas.rotate(-0.45 + armWave * 0.55);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(-w * 0.02, -w * 0.035 - waveOffset * 0.2, w * 0.13, w * 0.07),
        Radius.circular(w * 0.04),
      ),
      armPaint,
    );
    canvas.restore();
  }

  void _paintBellyPocket(
    Canvas canvas,
    Rect r,
    CompanionPalette palette,
    double w,
  ) {
    final pocketW = r.width * 0.44;
    final pocketH = r.height * 0.24;
    final px = r.center.dx - pocketW / 2;
    final py = r.bottom - pocketH - r.height * 0.06;

    final bookmarkRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(r.center.dx + pocketW * 0.06, py - pocketH * 0.24, pocketW * 0.24, pocketH * 0.48),
      Radius.circular(w * 0.015),
    );
    canvas.drawRRect(
      bookmarkRect,
      Paint()..color = const Color(0xFFFDF8F0),
    );

    final pocketPath = Path()
      ..moveTo(px, py)
      ..lineTo(px + pocketW, py)
      ..lineTo(px + pocketW, py + pocketH * 0.45)
      ..quadraticBezierTo(
        r.center.dx,
        py + pocketH * 1.15,
        px,
        py + pocketH * 0.45,
      )
      ..close();

    canvas.drawPath(
      pocketPath,
      Paint()..color = palette.accent,
    );
    canvas.drawPath(
      pocketPath,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.45)
        ..style = PaintingStyle.stroke
        ..strokeWidth = w * 0.01,
    );
  }

  Path _buildBodyPath(Rect r, String shape) {
    final p = Path();
    switch (shape) {
      case 'kendi':
        p.moveTo(r.left + r.width * 0.2, r.bottom);
        p.cubicTo(
          r.left - r.width * 0.06,
          r.bottom - r.height * 0.34,
          r.left + r.width * 0.08,
          r.top + r.height * 0.22,
          r.left + r.width * 0.28,
          r.top + r.height * 0.12,
        );
        p.quadraticBezierTo(
          r.center.dx,
          r.top - r.height * 0.04,
          r.right - r.width * 0.28,
          r.top + r.height * 0.12,
        );
        p.cubicTo(
          r.right - r.width * 0.08,
          r.top + r.height * 0.22,
          r.right + r.width * 0.06,
          r.bottom - r.height * 0.34,
          r.right - r.width * 0.2,
          r.bottom,
        );
        p.close();
        return p;

      case 'jamur':
        p.moveTo(r.left + r.width * 0.22, r.bottom);
        p.lineTo(r.left + r.width * 0.2, r.top + r.height * 0.56);
        p.quadraticBezierTo(
          r.left - r.width * 0.04,
          r.top + r.height * 0.54,
          r.left + r.width * 0.02,
          r.top + r.height * 0.34,
        );
        p.cubicTo(
          r.left + r.width * 0.14,
          r.top - r.height * 0.05,
          r.right - r.width * 0.14,
          r.top - r.height * 0.05,
          r.right - r.width * 0.02,
          r.top + r.height * 0.34,
        );
        p.quadraticBezierTo(
          r.right + r.width * 0.04,
          r.top + r.height * 0.54,
          r.right - r.width * 0.2,
          r.top + r.height * 0.56,
        );
        p.lineTo(r.right - r.width * 0.22, r.bottom);
        p.close();
        return p;

      case 'kapsul':
      case 'batu':
        return Path()
          ..addRRect(
            RRect.fromRectAndRadius(r, Radius.circular(r.width * 0.46)),
          );

      case 'lentera':
        p.moveTo(r.left + r.width * 0.16, r.bottom);
        p.cubicTo(
          r.left - r.width * 0.05,
          r.bottom - r.height * 0.24,
          r.left + r.width * 0.04,
          r.top + r.height * 0.22,
          r.left + r.width * 0.24,
          r.top + r.height * 0.1,
        );
        p.quadraticBezierTo(
          r.center.dx,
          r.top - r.height * 0.06,
          r.right - r.width * 0.24,
          r.top + r.height * 0.1,
        );
        p.cubicTo(
          r.right - r.width * 0.04,
          r.top + r.height * 0.22,
          r.right + r.width * 0.05,
          r.bottom - r.height * 0.24,
          r.right - r.width * 0.16,
          r.bottom,
        );
        p.close();
        return p;

      case 'kaktus':
        p.moveTo(r.left + r.width * 0.14, r.bottom);
        p.cubicTo(
          r.left + r.width * 0.02,
          r.top + r.height * 0.24,
          r.left + r.width * 0.2,
          r.top,
          r.center.dx,
          r.top,
        );
        p.cubicTo(
          r.right - r.width * 0.2,
          r.top,
          r.right - r.width * 0.02,
          r.top + r.height * 0.24,
          r.right - r.width * 0.14,
          r.bottom,
        );
        p.close();
        return p;

      case 'kantong':
      case 'bantalan':
      default:
        p.moveTo(r.left + r.width * 0.14, r.bottom);
        p.cubicTo(
          r.left - r.width * 0.02,
          r.bottom - r.height * 0.12,
          r.left + r.width * 0.04,
          r.top + r.height * 0.16,
          r.left + r.width * 0.22,
          r.top + r.height * 0.07,
        );
        p.quadraticBezierTo(
          r.center.dx,
          r.top - r.height * 0.06,
          r.right - r.width * 0.22,
          r.top + r.height * 0.07,
        );
        p.cubicTo(
          r.right - r.width * 0.04,
          r.top + r.height * 0.16,
          r.right + r.width * 0.02,
          r.bottom - r.height * 0.12,
          r.right - r.width * 0.14,
          r.bottom,
        );
        p.close();
        return p;
    }
  }

  void _paintTexture(
    Canvas canvas,
    Rect r,
    String textureId,
    CompanionPalette palette,
  ) {
    if (textureId == 'halus') return;

    if (textureId == 'tanah_liat') {
      final dotPaint = Paint()
        ..color = palette.shadow.withValues(alpha: 0.16);
      final lightPaint = Paint()
        ..color = Colors.white.withValues(alpha: 0.14);
      final rand = math.Random(17);
      for (int i = 0; i < 42; i++) {
        final dx = r.left + rand.nextDouble() * r.width;
        final dy = r.top + rand.nextDouble() * r.height;
        final rad = r.width * (0.012 + rand.nextDouble() * 0.014);
        canvas.drawCircle(Offset(dx, dy), rad, i.isEven ? dotPaint : lightPaint);
      }
      return;
    }

    if (textureId == 'kanvas') {
      final linePaint = Paint()
        ..color = palette.shadow.withValues(alpha: 0.13)
        ..strokeWidth = r.width * 0.012;
      final step = r.width * 0.1;
      for (double x = r.left; x < r.right; x += step) {
        canvas.drawLine(Offset(x, r.top), Offset(x, r.bottom), linePaint);
      }
      for (double y = r.top; y < r.bottom; y += step) {
        canvas.drawLine(Offset(r.left, y), Offset(r.right, y), linePaint);
      }
      return;
    }

    if (textureId == 'terrazzo') {
      final chips = [
        palette.accent.withValues(alpha: 0.45),
        const Color(0xFFFAF5EE).withValues(alpha: 0.55),
        palette.shadow.withValues(alpha: 0.35),
      ];
      final rand = math.Random(91);
      for (int i = 0; i < 16; i++) {
        final dx = r.left + r.width * (0.12 + rand.nextDouble() * 0.76);
        final dy = r.top + r.height * (0.12 + rand.nextDouble() * 0.76);
        final sz = r.width * (0.032 + rand.nextDouble() * 0.025);
        final p = Paint()..color = chips[i % chips.length];
        canvas.drawOval(
          Rect.fromCenter(center: Offset(dx, dy), width: sz, height: sz * 0.7),
          p,
        );
      }
    }
  }

  void _paintAccessory(
    Canvas canvas,
    Rect r,
    String accessory,
    CompanionPalette palette,
    double w,
  ) {
    final top = Offset(r.center.dx, r.top + r.height * 0.04);
    switch (accessory) {
      case 'bunga':
        final stem = Paint()
          ..color = const Color(0xFF4D6B53)
          ..strokeWidth = w * 0.024
          ..strokeCap = StrokeCap.round;
        canvas.drawLine(
          top.translate(0, r.height * 0.04),
          top.translate(0, -r.height * 0.18),
          stem,
        );
        final center = top.translate(0, -r.height * 0.22);
        final petalPaint = Paint()..color = const Color(0xFFE07A57);
        for (int i = 0; i < 5; i++) {
          final angle = i * (2 * math.pi / 5);
          final pPos = Offset(
            center.dx + math.cos(angle) * w * 0.06,
            center.dy + math.sin(angle) * w * 0.06,
          );
          canvas.drawCircle(pPos, w * 0.042, petalPaint);
        }
        canvas.drawCircle(
          center,
          w * 0.034,
          Paint()..color = const Color(0xFFF3C668),
        );
        break;

      case 'baret':
        final beretPaint = Paint()..color = const Color(0xFFC96846);
        final beretRect = Rect.fromCenter(
          center: top.translate(w * 0.04, r.height * 0.02),
          width: w * 0.4,
          height: w * 0.15,
        );
        canvas.drawOval(beretRect, beretPaint);
        canvas.drawLine(
          top.translate(w * 0.04, -w * 0.05),
          top.translate(w * 0.06, -w * 0.1),
          Paint()
            ..color = const Color(0xFF7D3721)
            ..strokeWidth = w * 0.024
            ..strokeCap = StrokeCap.round,
        );
        break;

      case 'mahkota':
        final crownPath = Path()
          ..moveTo(top.dx - w * 0.15, top.dy + w * 0.04)
          ..lineTo(top.dx - w * 0.12, top.dy - w * 0.12)
          ..lineTo(top.dx - w * 0.04, top.dy - w * 0.03)
          ..lineTo(top.dx, top.dy - w * 0.15)
          ..lineTo(top.dx + w * 0.04, top.dy - w * 0.03)
          ..lineTo(top.dx + w * 0.12, top.dy - w * 0.12)
          ..lineTo(top.dx + w * 0.15, top.dy + w * 0.04)
          ..close();
        canvas.drawPath(
          crownPath,
          Paint()..color = const Color(0xFFE0A84B),
        );
        break;

      case 'embun':
        final stalkPaint = Paint()
          ..color = palette.shadow
          ..strokeWidth = w * 0.02
          ..strokeCap = StrokeCap.round;
        final leftTip = top.translate(-w * 0.13, -r.height * 0.2);
        final rightTip = top.translate(w * 0.13, -r.height * 0.2);
        canvas.drawLine(top.translate(-w * 0.07, w * 0.02), leftTip, stalkPaint);
        canvas.drawLine(top.translate(w * 0.07, w * 0.02), rightTip, stalkPaint);
        final bulb = Paint()..color = palette.accent;
        canvas.drawCircle(leftTip, w * 0.036, bulb);
        canvas.drawCircle(rightTip, w * 0.036, bulb);
        break;

      case 'kacamata':
        break;

      case 'tunas':
      default:
        final stem = Paint()
          ..color = const Color(0xFF4F6B51)
          ..strokeWidth = w * 0.022
          ..strokeCap = StrokeCap.round;
        final tip = top.translate(0, -r.height * 0.2);
        canvas.drawLine(top.translate(0, r.height * 0.04), tip, stem);
        final leafPaint = Paint()..color = const Color(0xFF6B8E6E);
        canvas.save();
        canvas.translate(tip.dx, tip.dy);
        canvas.save();
        canvas.rotate(-0.55);
        canvas.drawOval(
          Rect.fromLTWH(-w * 0.12, -w * 0.045, w * 0.12, w * 0.065),
          leafPaint,
        );
        canvas.restore();
        canvas.save();
        canvas.rotate(0.45);
        canvas.drawOval(
          Rect.fromLTWH(0, -w * 0.05, w * 0.13, w * 0.07),
          leafPaint,
        );
        canvas.restore();
        canvas.restore();
        break;
    }
  }

  void _paintFace(
    Canvas canvas,
    Rect r,
    String eyeStyle,
    CompanionMood mood,
    CompanionPalette palette,
    double w,
  ) {
    final eyeY = r.top + r.height * 0.44;
    final eyeDx = r.width * 0.17;
    final leftEye = Offset(r.center.dx - eyeDx, eyeY);
    final rightEye = Offset(r.center.dx + eyeDx, eyeY);

    final cheekPaint = Paint()
      ..color = mood == CompanionMood.angry
          ? const Color(0xFFD95843).withValues(alpha: 0.78)
          : palette.cheek.withValues(alpha: 0.72);
    canvas.drawOval(
      Rect.fromCenter(
        center: leftEye.translate(-w * 0.05, w * 0.065),
        width: w * 0.09,
        height: w * 0.05,
      ),
      cheekPaint,
    );
    canvas.drawOval(
      Rect.fromCenter(
        center: rightEye.translate(w * 0.05, w * 0.065),
        width: w * 0.09,
        height: w * 0.05,
      ),
      cheekPaint,
    );

    final effectiveEye = mood == CompanionMood.sleeping
        ? 'sleeping'
        : mood == CompanionMood.dizzy
            ? 'dizzy'
            : mood == CompanionMood.angry
                ? 'angry'
                : (mood == CompanionMood.happy || mood == CompanionMood.dancing)
                    ? 'ceria'
                    : mood == CompanionMood.confused
                        ? 'mengantuk'
                        : eyeStyle;

    final darkInk = const Color(0xFF231E1A);
    switch (effectiveEye) {
      case 'angry':
        final eyeFill = Paint()..color = darkInk;
        final browPaint = Paint()
          ..color = darkInk
          ..style = PaintingStyle.stroke
          ..strokeWidth = w * 0.024
          ..strokeCap = StrokeCap.round;
        for (final pos in [leftEye, rightEye]) {
          canvas.drawCircle(pos.translate(0, w * 0.008), w * 0.034, eyeFill);
        }
        canvas.drawLine(
          leftEye.translate(-w * 0.05, -w * 0.045),
          leftEye.translate(w * 0.036, -w * 0.014),
          browPaint,
        );
        canvas.drawLine(
          rightEye.translate(w * 0.05, -w * 0.045),
          rightEye.translate(-w * 0.036, -w * 0.014),
          browPaint,
        );
        final markCenter = Offset(r.right - w * 0.08, r.top + r.height * 0.22);
        final markPaint = Paint()
          ..color = const Color(0xFFD6453A)
          ..style = PaintingStyle.stroke
          ..strokeWidth = w * 0.016
          ..strokeCap = StrokeCap.round;
        for (final dir in const [
          Offset(-1, -1),
          Offset(1, -1),
          Offset(-1, 1),
          Offset(1, 1),
        ]) {
          canvas.drawArc(
            Rect.fromCenter(
              center: markCenter.translate(dir.dx * w * 0.028, dir.dy * w * 0.028),
              width: w * 0.032,
              height: w * 0.032,
            ),
            dir.dx < 0 ? -0.4 : 2.7,
            1.1,
            false,
            markPaint,
          );
        }
        break;

      case 'dizzy':
        final spiralPaint = Paint()
          ..color = darkInk
          ..style = PaintingStyle.stroke
          ..strokeWidth = w * 0.016
          ..strokeCap = StrokeCap.round;
        for (final pos in [leftEye, rightEye]) {
          final sp = Path();
          for (int i = 0; i <= 26; i++) {
            final t = i / 26.0;
            final angle = t * 4.0 * math.pi;
            final radius = t * w * 0.048;
            final pt = Offset(
              pos.dx + math.cos(angle) * radius,
              pos.dy + math.sin(angle) * radius,
            );
            if (i == 0) {
              sp.moveTo(pt.dx, pt.dy);
            } else {
              sp.lineTo(pt.dx, pt.dy);
            }
          }
          canvas.drawPath(sp, spiralPaint);
        }
        break;

      case 'sleeping':
        final p = Paint()
          ..color = darkInk
          ..style = PaintingStyle.stroke
          ..strokeWidth = w * 0.02
          ..strokeCap = StrokeCap.round;
        for (final pos in [leftEye, rightEye]) {
          canvas.drawArc(
            Rect.fromCenter(center: pos, width: w * 0.08, height: w * 0.055),
            0.2,
            math.pi - 0.4,
            false,
            p,
          );
        }
        break;

      case 'ceria':
        final p = Paint()
          ..color = darkInk
          ..style = PaintingStyle.stroke
          ..strokeWidth = w * 0.02
          ..strokeCap = StrokeCap.round;
        for (final pos in [leftEye, rightEye]) {
          canvas.drawArc(
            Rect.fromCenter(
                center: pos.translate(0, w * 0.015),
                width: w * 0.08,
                height: w * 0.065),
            math.pi + 0.25,
            math.pi - 0.5,
            false,
            p,
          );
        }
        break;

      case 'mengantuk':
        final fill = Paint()..color = darkInk;
        final lid = Paint()
          ..color = palette.base
          ..style = PaintingStyle.fill;
        for (final pos in [leftEye, rightEye]) {
          canvas.drawCircle(pos, w * 0.038, fill);
          canvas.drawRect(
            Rect.fromLTWH(pos.dx - w * 0.045, pos.dy - w * 0.045, w * 0.09, w * 0.04),
            lid,
          );
          canvas.drawLine(
            pos.translate(-w * 0.04, -w * 0.005),
            pos.translate(w * 0.04, -w * 0.005),
            Paint()
              ..color = darkInk
              ..strokeWidth = w * 0.016
              ..strokeCap = StrokeCap.round,
          );
        }
        break;

      case 'bintang':
        final starPaint = Paint()..color = const Color(0xFF26211D);
        final shine = Paint()..color = const Color(0xFFFFF5DF);
        for (final pos in [leftEye, rightEye]) {
          canvas.drawCircle(pos, w * 0.042, starPaint);
          final sp = Path()
            ..moveTo(pos.dx, pos.dy - w * 0.028)
            ..lineTo(pos.dx + w * 0.01, pos.dy - w * 0.01)
            ..lineTo(pos.dx + w * 0.028, pos.dy)
            ..lineTo(pos.dx + w * 0.01, pos.dy + w * 0.01)
            ..lineTo(pos.dx, pos.dy + w * 0.028)
            ..lineTo(pos.dx - w * 0.01, pos.dy + w * 0.01)
            ..lineTo(pos.dx - w * 0.028, pos.dy)
            ..lineTo(pos.dx - w * 0.01, pos.dy - w * 0.01)
            ..close();
          canvas.drawPath(sp, shine);
        }
        break;

      case 'kancing':
        final btnPaint = Paint()..color = const Color(0xFF2C2621);
        final stitch = Paint()
          ..color = const Color(0xFFF3ECE2)
          ..strokeWidth = w * 0.012
          ..strokeCap = StrokeCap.round;
        for (final pos in [leftEye, rightEye]) {
          canvas.drawCircle(pos, w * 0.042, btnPaint);
          final s = w * 0.016;
          canvas.drawLine(pos.translate(-s, -s), pos.translate(s, s), stitch);
          canvas.drawLine(pos.translate(s, -s), pos.translate(-s, s), stitch);
        }
        break;

      case 'berbinar':
      default:
        final fill = Paint()..color = darkInk;
        final white = Paint()..color = Colors.white;
        for (final pos in [leftEye, rightEye]) {
          canvas.drawCircle(pos, w * 0.042, fill);
          canvas.drawCircle(pos.translate(-w * 0.013, -w * 0.014), w * 0.014, white);
          canvas.drawCircle(pos.translate(w * 0.013, w * 0.013), w * 0.007, white);
        }
        break;
    }

    if (config.accessory == 'kacamata') {
      final glassPaint = Paint()
        ..color = const Color(0xFF3E352E)
        ..style = PaintingStyle.stroke
        ..strokeWidth = w * 0.015;
      canvas.drawCircle(leftEye, w * 0.068, glassPaint);
      canvas.drawCircle(rightEye, w * 0.068, glassPaint);
      canvas.drawLine(
        leftEye.translate(w * 0.068, 0),
        rightEye.translate(-w * 0.068, 0),
        glassPaint,
      );
    }

    final mouthCenter = Offset(r.center.dx, eyeY + w * 0.062);
    final openAmt = mood == CompanionMood.eating
        ? math.max(0.55, mouthOpen)
        : 0.0;

    if (openAmt > 0.1) {
      final mw = w * (0.08 + openAmt * 0.05);
      final mh = w * (0.06 + openAmt * 0.08);
      canvas.drawOval(
        Rect.fromCenter(center: mouthCenter, width: mw, height: mh),
        Paint()..color = const Color(0xFF231E1A),
      );
      canvas.drawOval(
        Rect.fromCenter(
          center: mouthCenter.translate(0, mh * 0.24),
          width: mw * 0.56,
          height: mh * 0.36,
        ),
        Paint()..color = const Color(0xFFE7897B),
      );
    } else if (mood == CompanionMood.angry) {
      canvas.drawArc(
        Rect.fromCenter(
          center: mouthCenter.translate(0, w * 0.025),
          width: w * 0.075,
          height: w * 0.05,
        ),
        math.pi + 0.25,
        math.pi - 0.5,
        false,
        Paint()
          ..color = darkInk
          ..style = PaintingStyle.stroke
          ..strokeWidth = w * 0.02
          ..strokeCap = StrokeCap.round,
      );
    } else if (mood == CompanionMood.dizzy) {
      canvas.drawOval(
        Rect.fromCenter(center: mouthCenter, width: w * 0.055, height: w * 0.065),
        Paint()
          ..color = darkInk
          ..style = PaintingStyle.stroke
          ..strokeWidth = w * 0.018,
      );
    } else if (mood == CompanionMood.confused) {
      final wave = Path()
        ..moveTo(mouthCenter.dx - w * 0.045, mouthCenter.dy)
        ..quadraticBezierTo(
          mouthCenter.dx - w * 0.02,
          mouthCenter.dy - w * 0.022,
          mouthCenter.dx,
          mouthCenter.dy,
        )
        ..quadraticBezierTo(
          mouthCenter.dx + w * 0.02,
          mouthCenter.dy + w * 0.022,
          mouthCenter.dx + w * 0.045,
          mouthCenter.dy,
        );
      canvas.drawPath(
        wave,
        Paint()
          ..color = darkInk
          ..style = PaintingStyle.stroke
          ..strokeWidth = w * 0.018
          ..strokeCap = StrokeCap.round,
      );
    } else if (mood == CompanionMood.sleeping) {
      canvas.drawCircle(
        mouthCenter,
        w * 0.022,
        Paint()..color = darkInk,
      );
    } else {
      canvas.drawArc(
        Rect.fromCenter(center: mouthCenter, width: w * 0.08, height: w * 0.055),
        0.15,
        math.pi - 0.3,
        false,
        Paint()
          ..color = darkInk
          ..style = PaintingStyle.stroke
          ..strokeWidth = w * 0.018
          ..strokeCap = StrokeCap.round,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CompanionPainter oldDelegate) {
    return oldDelegate.config != config ||
        oldDelegate.mood != mood ||
        oldDelegate.showPocketShadow != showPocketShadow ||
        oldDelegate.peeking != peeking ||
        oldDelegate.mouthOpen != mouthOpen ||
        oldDelegate.armWave != armWave ||
        oldDelegate.stepPhase != stepPhase;
  }
}
