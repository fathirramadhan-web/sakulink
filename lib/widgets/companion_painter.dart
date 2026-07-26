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

  const CompanionWidget({
    super.key,
    required this.config,
    this.size = 130,
    this.mood = CompanionMood.idle,
    this.showPocketShadow = true,
    this.peeking = false,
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

  CompanionPainter({
    required this.config,
    required this.mood,
    required this.showPocketShadow,
    required this.peeking,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final palette = CompanionPalette.fromId(config.colorId);

    final baseY = peeking ? h * 0.94 : h * 0.84;
    final bodyW = w * 0.68;
    final bodyH = peeking ? h * 0.72 : h * 0.56;
    final cx = w * 0.5;

    if (showPocketShadow && !peeking) {
      final holePaint = Paint()
        ..color = const Color(0xFF171310).withValues(alpha: 0.85);
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(cx, baseY + h * 0.015),
          width: w * 0.84,
          height: h * 0.13,
        ),
        holePaint,
      );
    }

    final jumpOffset = mood == CompanionMood.surprised ? -h * 0.09 : 0.0;
    final bodyRect = Rect.fromLTWH(
      cx - bodyW / 2,
      baseY - bodyH + jumpOffset,
      bodyW,
      bodyH,
    );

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
        stops: const [0.0, 0.56, 1.0],
      ).createShader(bodyRect);

    canvas.save();
    canvas.clipPath(path);
    canvas.drawPath(path, gradientPaint);
    _paintTexture(canvas, bodyRect, config.textureId, palette);
    canvas.restore();

    final rimPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.014
      ..color = Colors.white.withValues(alpha: 0.22);
    canvas.drawPath(path, rimPaint);

    _paintAccessory(canvas, bodyRect, config.accessory, palette, w);
    _paintFace(canvas, bodyRect, config.eyeStyle, mood, palette, w);
  }

  Path _buildBodyPath(Rect r, String shape) {
    final p = Path();
    switch (shape) {
      case 'kendi':
        p.moveTo(r.left + r.width * 0.22, r.bottom);
        p.cubicTo(
          r.left - r.width * 0.06,
          r.bottom - r.height * 0.32,
          r.left + r.width * 0.08,
          r.top + r.height * 0.22,
          r.left + r.width * 0.28,
          r.top + r.height * 0.14,
        );
        p.quadraticBezierTo(
          r.center.dx,
          r.top - r.height * 0.06,
          r.right - r.width * 0.28,
          r.top + r.height * 0.14,
        );
        p.cubicTo(
          r.right - r.width * 0.08,
          r.top + r.height * 0.22,
          r.right + r.width * 0.06,
          r.bottom - r.height * 0.32,
          r.right - r.width * 0.22,
          r.bottom,
        );
        p.close();
        return p;

      case 'jamur':
        p.moveTo(r.left + r.width * 0.24, r.bottom);
        p.lineTo(r.left + r.width * 0.22, r.top + r.height * 0.56);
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
          r.right - r.width * 0.22,
          r.top + r.height * 0.56,
        );
        p.lineTo(r.right - r.width * 0.24, r.bottom);
        p.close();
        return p;

      case 'batu':
        p.moveTo(r.left + r.width * 0.08, r.bottom);
        p.cubicTo(
          r.left - r.width * 0.04,
          r.top + r.height * 0.52,
          r.left + r.width * 0.12,
          r.top + r.height * 0.06,
          r.center.dx - r.width * 0.08,
          r.top + r.height * 0.06,
        );
        p.cubicTo(
          r.right - r.width * 0.14,
          r.top + r.height * 0.02,
          r.right + r.width * 0.05,
          r.top + r.height * 0.45,
          r.right - r.width * 0.08,
          r.bottom,
        );
        p.close();
        return p;

      case 'lentera':
        p.moveTo(r.left + r.width * 0.16, r.bottom);
        p.cubicTo(
          r.left - r.width * 0.06,
          r.bottom - r.height * 0.22,
          r.left + r.width * 0.04,
          r.top + r.height * 0.24,
          r.left + r.width * 0.24,
          r.top + r.height * 0.12,
        );
        p.quadraticBezierTo(
          r.center.dx,
          r.top - r.height * 0.08,
          r.right - r.width * 0.24,
          r.top + r.height * 0.12,
        );
        p.cubicTo(
          r.right - r.width * 0.04,
          r.top + r.height * 0.24,
          r.right + r.width * 0.06,
          r.bottom - r.height * 0.22,
          r.right - r.width * 0.16,
          r.bottom,
        );
        p.close();
        return p;

      case 'kaktus':
        p.moveTo(r.left + r.width * 0.16, r.bottom);
        p.cubicTo(
          r.left + r.width * 0.04,
          r.top + r.height * 0.24,
          r.left + r.width * 0.2,
          r.top,
          r.center.dx,
          r.top,
        );
        p.cubicTo(
          r.right - r.width * 0.2,
          r.top,
          r.right - r.width * 0.04,
          r.top + r.height * 0.24,
          r.right - r.width * 0.16,
          r.bottom,
        );
        p.close();
        return p;

      case 'bantalan':
      default:
        p.moveTo(r.left + r.width * 0.1, r.bottom);
        p.quadraticBezierTo(
          r.left - r.width * 0.04,
          r.top + r.height * 0.65,
          r.left + r.width * 0.04,
          r.top + r.height * 0.42,
        );
        p.quadraticBezierTo(
          r.left + r.width * 0.04,
          r.top + r.height * 0.18,
          r.left + r.width * 0.26,
          r.top + r.height * 0.14,
        );
        p.quadraticBezierTo(
          r.center.dx,
          r.top - r.height * 0.08,
          r.right - r.width * 0.26,
          r.top + r.height * 0.14,
        );
        p.quadraticBezierTo(
          r.right - r.width * 0.04,
          r.top + r.height * 0.18,
          r.right - r.width * 0.04,
          r.top + r.height * 0.42,
        );
        p.quadraticBezierTo(
          r.right + r.width * 0.04,
          r.top + r.height * 0.65,
          r.right - r.width * 0.1,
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
        ..color = palette.shadow.withValues(alpha: 0.18);
      final lightPaint = Paint()
        ..color = Colors.white.withValues(alpha: 0.14);
      final rand = math.Random(17);
      for (int i = 0; i < 48; i++) {
        final dx = r.left + rand.nextDouble() * r.width;
        final dy = r.top + rand.nextDouble() * r.height;
        final rad = r.width * (0.012 + rand.nextDouble() * 0.014);
        canvas.drawCircle(Offset(dx, dy), rad, i.isEven ? dotPaint : lightPaint);
      }
      return;
    }

    if (textureId == 'kanvas') {
      final linePaint = Paint()
        ..color = palette.shadow.withValues(alpha: 0.14)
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
        palette.accent.withValues(alpha: 0.48),
        const Color(0xFFFAF5EE).withValues(alpha: 0.55),
        palette.shadow.withValues(alpha: 0.35),
      ];
      final rand = math.Random(91);
      for (int i = 0; i < 18; i++) {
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
            center.dx + math.cos(angle) * w * 0.062,
            center.dy + math.sin(angle) * w * 0.062,
          );
          canvas.drawCircle(pPos, w * 0.044, petalPaint);
        }
        canvas.drawCircle(
          center,
          w * 0.036,
          Paint()..color = const Color(0xFFF3C668),
        );
        break;

      case 'baret':
        final beretPaint = Paint()..color = const Color(0xFFC96846);
        final beretRect = Rect.fromCenter(
          center: top.translate(w * 0.04, r.height * 0.02),
          width: w * 0.42,
          height: w * 0.16,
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
          ..moveTo(top.dx - w * 0.16, top.dy + w * 0.04)
          ..lineTo(top.dx - w * 0.13, top.dy - w * 0.12)
          ..lineTo(top.dx - w * 0.04, top.dy - w * 0.03)
          ..lineTo(top.dx, top.dy - w * 0.16)
          ..lineTo(top.dx + w * 0.04, top.dy - w * 0.03)
          ..lineTo(top.dx + w * 0.13, top.dy - w * 0.12)
          ..lineTo(top.dx + w * 0.16, top.dy + w * 0.04)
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
        final leftTip = top.translate(-w * 0.14, -r.height * 0.22);
        final rightTip = top.translate(w * 0.14, -r.height * 0.22);
        canvas.drawLine(top.translate(-w * 0.08, w * 0.02), leftTip, stalkPaint);
        canvas.drawLine(top.translate(w * 0.08, w * 0.02), rightTip, stalkPaint);
        final bulb = Paint()..color = palette.accent;
        canvas.drawCircle(leftTip, w * 0.038, bulb);
        canvas.drawCircle(rightTip, w * 0.038, bulb);
        break;

      case 'kacamata':
        break;

      case 'tunas':
      default:
        final stem = Paint()
          ..color = const Color(0xFF4F6B51)
          ..strokeWidth = w * 0.022
          ..strokeCap = StrokeCap.round;
        final tip = top.translate(0, -r.height * 0.22);
        canvas.drawLine(top.translate(0, r.height * 0.04), tip, stem);
        final leafPaint = Paint()..color = const Color(0xFF6B8E6E);
        canvas.save();
        canvas.translate(tip.dx, tip.dy);
        canvas.save();
        canvas.rotate(-0.55);
        canvas.drawOval(
          Rect.fromLTWH(-w * 0.13, -w * 0.05, w * 0.13, w * 0.07),
          leafPaint,
        );
        canvas.restore();
        canvas.save();
        canvas.rotate(0.45);
        canvas.drawOval(
          Rect.fromLTWH(0, -w * 0.055, w * 0.14, w * 0.075),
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
    final eyeY = r.top + r.height * 0.6;
    final eyeDx = r.width * 0.16;
    final leftEye = Offset(r.center.dx - eyeDx, eyeY);
    final rightEye = Offset(r.center.dx + eyeDx, eyeY);

    final cheekPaint = Paint()..color = palette.cheek.withValues(alpha: 0.72);
    canvas.drawOval(
      Rect.fromCenter(
        center: leftEye.translate(-w * 0.06, w * 0.07),
        width: w * 0.1,
        height: w * 0.055,
      ),
      cheekPaint,
    );
    canvas.drawOval(
      Rect.fromCenter(
        center: rightEye.translate(w * 0.06, w * 0.07),
        width: w * 0.1,
        height: w * 0.055,
      ),
      cheekPaint,
    );

    final effectiveEye = mood == CompanionMood.sleeping
        ? 'sleeping'
        : mood == CompanionMood.happy
            ? 'ceria'
            : eyeStyle;

    final darkInk = const Color(0xFF231E1A);
    switch (effectiveEye) {
      case 'sleeping':
        final p = Paint()
          ..color = darkInk
          ..style = PaintingStyle.stroke
          ..strokeWidth = w * 0.022
          ..strokeCap = StrokeCap.round;
        for (final pos in [leftEye, rightEye]) {
          canvas.drawArc(
            Rect.fromCenter(center: pos, width: w * 0.09, height: w * 0.06),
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
          ..strokeWidth = w * 0.022
          ..strokeCap = StrokeCap.round;
        for (final pos in [leftEye, rightEye]) {
          canvas.drawArc(
            Rect.fromCenter(
                center: pos.translate(0, w * 0.02),
                width: w * 0.09,
                height: w * 0.07),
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
          canvas.drawCircle(pos, w * 0.042, fill);
          canvas.drawRect(
            Rect.fromLTWH(pos.dx - w * 0.05, pos.dy - w * 0.05, w * 0.1, w * 0.045),
            lid,
          );
          canvas.drawLine(
            pos.translate(-w * 0.045, -w * 0.005),
            pos.translate(w * 0.045, -w * 0.005),
            Paint()
              ..color = darkInk
              ..strokeWidth = w * 0.018
              ..strokeCap = StrokeCap.round,
          );
        }
        break;

      case 'bintang':
        final starPaint = Paint()..color = const Color(0xFF26211D);
        final shine = Paint()..color = const Color(0xFFFFF5DF);
        for (final pos in [leftEye, rightEye]) {
          canvas.drawCircle(pos, w * 0.046, starPaint);
          final sp = Path()
            ..moveTo(pos.dx, pos.dy - w * 0.03)
            ..lineTo(pos.dx + w * 0.01, pos.dy - w * 0.01)
            ..lineTo(pos.dx + w * 0.03, pos.dy)
            ..lineTo(pos.dx + w * 0.01, pos.dy + w * 0.01)
            ..lineTo(pos.dx, pos.dy + w * 0.03)
            ..lineTo(pos.dx - w * 0.01, pos.dy + w * 0.01)
            ..lineTo(pos.dx - w * 0.03, pos.dy)
            ..lineTo(pos.dx - w * 0.01, pos.dy - w * 0.01)
            ..close();
          canvas.drawPath(sp, shine);
        }
        break;

      case 'berbinar':
        final fill = Paint()..color = darkInk;
        final white = Paint()..color = Colors.white;
        for (final pos in [leftEye, rightEye]) {
          canvas.drawCircle(pos, w * 0.045, fill);
          canvas.drawCircle(pos.translate(-w * 0.014, -w * 0.015), w * 0.015, white);
          canvas.drawCircle(pos.translate(w * 0.014, w * 0.014), w * 0.008, white);
        }
        break;

      case 'kancing':
      default:
        final btnPaint = Paint()..color = const Color(0xFF2C2621);
        final stitch = Paint()
          ..color = const Color(0xFFF3ECE2)
          ..strokeWidth = w * 0.013
          ..strokeCap = StrokeCap.round;
        for (final pos in [leftEye, rightEye]) {
          canvas.drawCircle(pos, w * 0.048, btnPaint);
          final s = w * 0.018;
          canvas.drawLine(pos.translate(-s, -s), pos.translate(s, s), stitch);
          canvas.drawLine(pos.translate(s, -s), pos.translate(-s, s), stitch);
        }
        break;
    }

    if (config.accessory == 'kacamata') {
      final glassPaint = Paint()
        ..color = const Color(0xFF3E352E)
        ..style = PaintingStyle.stroke
        ..strokeWidth = w * 0.016;
      canvas.drawCircle(leftEye, w * 0.075, glassPaint);
      canvas.drawCircle(rightEye, w * 0.075, glassPaint);
      canvas.drawLine(
        leftEye.translate(w * 0.075, 0),
        rightEye.translate(-w * 0.075, 0),
        glassPaint,
      );
    }

    final mouthCenter = Offset(r.center.dx, eyeY + w * 0.072);
    if (mood == CompanionMood.surprised) {
      canvas.drawOval(
        Rect.fromCenter(center: mouthCenter, width: w * 0.1, height: w * 0.11),
        Paint()..color = const Color(0xFF231E1A),
      );
      canvas.drawOval(
        Rect.fromCenter(
          center: mouthCenter.translate(0, w * 0.025),
          width: w * 0.055,
          height: w * 0.036,
        ),
        Paint()..color = const Color(0xFFE7897B),
      );
    } else if (mood == CompanionMood.sleeping) {
      canvas.drawCircle(
        mouthCenter,
        w * 0.026,
        Paint()..color = const Color(0xFF231E1A),
      );
    } else {
      canvas.drawArc(
        Rect.fromCenter(center: mouthCenter, width: w * 0.09, height: w * 0.06),
        0.15,
        math.pi - 0.3,
        false,
        Paint()
          ..color = const Color(0xFF231E1A)
          ..style = PaintingStyle.stroke
          ..strokeWidth = w * 0.02
          ..strokeCap = StrokeCap.round,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CompanionPainter oldDelegate) {
    return oldDelegate.config != config ||
        oldDelegate.mood != mood ||
        oldDelegate.showPocketShadow != showPocketShadow ||
        oldDelegate.peeking != peeking;
  }
}
