import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:sakulink/theme/app_theme.dart';

List<Color> roomSceneGradient(String sceneId, {required bool isDark}) {
  switch (sceneId) {
    case 'taman':
      return isDark
          ? const [Color(0xFF1A2823), Color(0xFF141E1A)]
          : const [Color(0xFFE5F0E8), Color(0xFFD5E5D9)];
    case 'kafe':
      return isDark
          ? const [Color(0xFF28201B), Color(0xFF1D1713)]
          : const [Color(0xFFF4EAE0), Color(0xFFE7D7C5)];
    case 'pantai':
      return isDark
          ? const [Color(0xFF172633), Color(0xFF111C27)]
          : const [Color(0xFFDCECF3), Color(0xFFC8E0EB)];
    case 'bintang':
      return isDark
          ? const [Color(0xFF141729), Color(0xFF1D1F38)]
          : const [Color(0xFF252A44), Color(0xFF343353)];
    case 'baca':
      return isDark
          ? const [Color(0xFF231F25), Color(0xFF1A171C)]
          : const [Color(0xFFF3EBE4), Color(0xFFE7DBD0)];
    default:
      return isDark
          ? const [Color(0xFF212529), Color(0xFF1B1E21)]
          : const [Color(0xFFF6EFE5), Color(0xFFEDE3D4)];
  }
}

class RoomBackdropView extends StatelessWidget {
  final String sceneId;
  final bool mini;

  const RoomBackdropView({
    super.key,
    required this.sceneId,
    this.mini = false,
  });

  @override
  Widget build(BuildContext context) {
    final p = SakuPalette.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: roomSceneGradient(sceneId, isDark: p.isDark),
        ),
      ),
      child: CustomPaint(
        painter: _RoomScenePainter(
          palette: p,
          sceneId: sceneId,
          mini: mini,
        ),
      ),
    );
  }
}

class _RoomScenePainter extends CustomPainter {
  final SakuPalette palette;
  final String sceneId;
  final bool mini;

  _RoomScenePainter({
    required this.palette,
    required this.sceneId,
    required this.mini,
  });

  @override
  void paint(Canvas canvas, Size size) {
    switch (sceneId) {
      case 'taman':
        _paintGarden(canvas, size);
      case 'kafe':
        _paintCafe(canvas, size);
      case 'pantai':
        _paintBeach(canvas, size);
      case 'bintang':
        _paintStarryNight(canvas, size);
      case 'baca':
        _paintLibrary(canvas, size);
      default:
        _paintStudio(canvas, size);
    }
  }

  void _paintStudio(Canvas canvas, Size size) {
    final deskTop = size.height * 0.72;
    canvas.drawRect(
      Rect.fromLTWH(0, deskTop, size.width, size.height - deskTop),
      Paint()
        ..color = palette.isDark
            ? const Color(0xFF282D32)
            : const Color(0xFFE6D9C7),
    );
    canvas.drawLine(
      Offset(0, deskTop),
      Offset(size.width, deskTop),
      Paint()
        ..color = palette.border
        ..strokeWidth = mini ? 1.0 : 1.5,
    );
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(size.width * 0.5, deskTop + (mini ? 3 : 8)),
        width: size.width * 0.82,
        height: mini ? 10 : 24,
      ),
      Paint()
        ..color =
            palette.sageSoft.withValues(alpha: palette.isDark ? 0.55 : 0.75),
    );

    final archW = (size.width * (mini ? 0.34 : 0.32)).clamp(24.0, 118.0);
    final archH = size.height * 0.42;
    final archRect = Rect.fromCenter(
      center: Offset(size.width * 0.5, size.height * 0.34),
      width: archW,
      height: archH,
    );
    final r = archW * 0.5;
    final archPath = Path()
      ..moveTo(archRect.left, archRect.bottom)
      ..lineTo(archRect.left, archRect.top + r * 0.92)
      ..arcToPoint(
        Offset(archRect.right, archRect.top + r * 0.92),
        radius: Radius.circular(r),
      )
      ..lineTo(archRect.right, archRect.bottom)
      ..close();

    canvas.drawPath(
      archPath,
      Paint()
        ..color = palette.isDark
            ? const Color(0xFF26303D)
            : const Color(0xFFFBF3E4),
    );
    canvas.drawPath(
      archPath,
      Paint()
        ..color = palette.border
        ..style = PaintingStyle.stroke
        ..strokeWidth = mini ? 1.5 : 3,
    );
    canvas.drawCircle(
      Offset(archRect.center.dx + archW * 0.16, archRect.top + archH * 0.35),
      mini ? 4.5 : 11,
      Paint()
        ..color = palette.isDark
            ? const Color(0xFFF5E3C3)
            : const Color(0xFFE8B86D),
    );

    final s = mini ? 0.45 : 1.0;
    final potCenter = Offset(size.width * 0.84, deskTop - 16 * s);
    final potPath = Path()
      ..moveTo(potCenter.dx - 16 * s, potCenter.dy - 10 * s)
      ..lineTo(potCenter.dx + 16 * s, potCenter.dy - 10 * s)
      ..lineTo(potCenter.dx + 12 * s, potCenter.dy + 16 * s)
      ..lineTo(potCenter.dx - 12 * s, potCenter.dy + 16 * s)
      ..close();
    canvas.drawPath(potPath, Paint()..color = palette.primary);

    final stem = Paint()
      ..color = palette.sage
      ..strokeWidth = 2.4 * s
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
      Offset(potCenter.dx, potCenter.dy - 10 * s),
      Offset(potCenter.dx, potCenter.dy - 42 * s),
      stem,
    );
    final leaf = Paint()..color = palette.sage;
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(potCenter.dx - 10 * s, potCenter.dy - 28 * s),
        width: 15 * s,
        height: 9 * s,
      ),
      leaf,
    );
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(potCenter.dx + 10 * s, potCenter.dy - 34 * s),
        width: 15 * s,
        height: 9 * s,
      ),
      leaf,
    );
  }

  void _paintGarden(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final groundY = h * 0.70;
    final s = mini ? 0.46 : 1.0;

    if (palette.isDark) {
      final moonCenter = Offset(w * 0.78, h * 0.22);
      canvas.drawCircle(
        moonCenter,
        16 * s,
        Paint()..color = const Color(0xFFF6E6BC),
      );
      canvas.drawCircle(
        moonCenter + Offset(6 * s, -3 * s),
        14 * s,
        Paint()..color = const Color(0xFF1A2823),
      );
      final firefly = Paint()
        ..color = const Color(0xFFF0D278).withValues(alpha: 0.78);
      for (final pt in [
        Offset(w * 0.20, h * 0.34),
        Offset(w * 0.34, h * 0.24),
        Offset(w * 0.64, h * 0.36),
        Offset(w * 0.85, h * 0.48),
      ]) {
        canvas.drawCircle(pt, 2.8 * s, firefly);
      }
    } else {
      canvas.drawCircle(
        Offset(w * 0.78, h * 0.20),
        18 * s,
        Paint()..color = const Color(0xFFF3C86A).withValues(alpha: 0.9),
      );
      _drawCloud(canvas, Offset(w * 0.26, h * 0.22), 18 * s);
      _drawCloud(canvas, Offset(w * 0.56, h * 0.16), 14 * s);
    }

    final backHill = Path()
      ..moveTo(0, groundY)
      ..quadraticBezierTo(w * 0.28, h * 0.46, w * 0.62, groundY)
      ..lineTo(0, groundY)
      ..close();
    canvas.drawPath(
      backHill,
      Paint()
        ..color = palette.isDark
            ? const Color(0xFF21352D)
            : const Color(0xFFB5CEBC),
    );

    final rightHill = Path()
      ..moveTo(w * 0.38, groundY)
      ..quadraticBezierTo(w * 0.76, h * 0.44, w, groundY - 6 * s)
      ..lineTo(w, groundY)
      ..close();
    canvas.drawPath(
      rightHill,
      Paint()
        ..color = palette.isDark
            ? const Color(0xFF273E34)
            : const Color(0xFFA2C1AB),
    );

    canvas.drawRect(
      Rect.fromLTWH(0, groundY, w, h - groundY),
      Paint()
        ..color = palette.isDark
            ? const Color(0xFF23372C)
            : const Color(0xFF93B398),
    );
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(w * 0.5, groundY + 12 * s),
        width: w * 0.62,
        height: 22 * s,
      ),
      Paint()
        ..color = palette.isDark
            ? const Color(0xFF34473B)
            : const Color(0xFFEADBC5),
    );

    _drawWildFlower(
      canvas,
      Offset(w * 0.16, groundY + 4 * s),
      const Color(0xFFEB9B6E),
      s,
    );
    _drawWildFlower(
      canvas,
      Offset(w * 0.84, groundY + 6 * s),
      const Color(0xFFF2CF75),
      s,
    );
  }

  void _paintCafe(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final deskTop = h * 0.72;
    final s = mini ? 0.46 : 1.0;

    final wainscotY = h * 0.52;
    canvas.drawRect(
      Rect.fromLTWH(0, wainscotY, w, deskTop - wainscotY),
      Paint()
        ..color = palette.isDark
            ? const Color(0xFF322720)
            : const Color(0xFFDCC7B0),
    );
    canvas.drawLine(
      Offset(0, wainscotY),
      Offset(w, wainscotY),
      Paint()
        ..color = palette.isDark
            ? const Color(0xFF47372D)
            : const Color(0xFFC2A88E)
        ..strokeWidth = 2 * s,
    );

    final glowPath = Path()
      ..moveTo(w * 0.72 - 14 * s, 26 * s)
      ..lineTo(w * 0.72 + 14 * s, 26 * s)
      ..lineTo(w * 0.72 + 54 * s, deskTop)
      ..lineTo(w * 0.72 - 54 * s, deskTop)
      ..close();
    canvas.drawPath(
      glowPath,
      Paint()
        ..color = (palette.isDark
                ? const Color(0xFFFFD89C)
                : const Color(0xFFFFE5B8))
            .withValues(alpha: palette.isDark ? 0.10 : 0.28),
    );

    canvas.drawLine(
      Offset(w * 0.72, 0),
      Offset(w * 0.72, 20 * s),
      Paint()
        ..color = palette.border
        ..strokeWidth = 2 * s,
    );
    final shade = Path()
      ..moveTo(w * 0.72 - 18 * s, 28 * s)
      ..quadraticBezierTo(w * 0.72, 12 * s, w * 0.72 + 18 * s, 28 * s)
      ..close();
    canvas.drawPath(shade, Paint()..color = palette.primary);

    final frameRect = Rect.fromCenter(
      center: Offset(w * 0.24, h * 0.28),
      width: 46 * s,
      height: 54 * s,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(frameRect, Radius.circular(6 * s)),
      Paint()
        ..color = palette.isDark
            ? const Color(0xFF3D3129)
            : const Color(0xFFFAF3EA),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(frameRect, Radius.circular(6 * s)),
      Paint()
        ..color = palette.primary.withValues(alpha: 0.7)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.2 * s,
    );
    canvas.drawCircle(
      frameRect.center,
      10 * s,
      Paint()..color = palette.sage.withValues(alpha: 0.75),
    );

    canvas.drawRect(
      Rect.fromLTWH(0, deskTop, w, h - deskTop),
      Paint()
        ..color = palette.isDark
            ? const Color(0xFF3B2C23)
            : const Color(0xFFCFA782),
    );
    canvas.drawLine(
      Offset(0, deskTop),
      Offset(w, deskTop),
      Paint()
        ..color = palette.border
        ..strokeWidth = mini ? 1.0 : 1.5,
    );

    final cupRect = Rect.fromCenter(
      center: Offset(w * 0.82, deskTop - 10 * s),
      width: 24 * s,
      height: 20 * s,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(cupRect, Radius.circular(5 * s)),
      Paint()
        ..color = palette.isDark
            ? const Color(0xFFE6D9C7)
            : const Color(0xFFFFFBF4),
    );
    canvas.drawArc(
      Rect.fromCircle(
          center: Offset(cupRect.right + 2 * s, cupRect.center.dy),
          radius: 5.5 * s),
      -math.pi * 0.5,
      math.pi,
      false,
      Paint()
        ..color = palette.isDark
            ? const Color(0xFFE6D9C7)
            : const Color(0xFFFFFBF4)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.2 * s,
    );
  }

  void _paintBeach(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final seaTop = h * 0.48;
    final sandTop = h * 0.72;
    final s = mini ? 0.46 : 1.0;

    final orbCenter = Offset(w * 0.24, h * 0.22);
    canvas.drawCircle(
      orbCenter,
      20 * s,
      Paint()
        ..color = palette.isDark
            ? const Color(0xFFF6E7BE)
            : const Color(0xFFF4B860),
    );
    if (!palette.isDark) {
      _drawCloud(canvas, Offset(w * 0.64, h * 0.18), 18 * s);
    }

    canvas.drawRect(
      Rect.fromLTWH(0, seaTop, w, sandTop - seaTop),
      Paint()
        ..color = palette.isDark
            ? const Color(0xFF1E445A)
            : const Color(0xFF6DA8C4),
    );

    final shimmerPaint = Paint()
      ..color = Colors.white.withValues(alpha: palette.isDark ? 0.18 : 0.36)
      ..strokeWidth = 2.4 * s
      ..strokeCap = StrokeCap.round;
    for (var i = 0; i < 3; i++) {
      final y = seaTop + (8 + i * 10) * s;
      final span = (26 - i * 5) * s;
      canvas.drawLine(
        Offset(orbCenter.dx - span, y),
        Offset(orbCenter.dx + span, y),
        shimmerPaint,
      );
    }

    final shorePath = Path()
      ..moveTo(0, sandTop)
      ..quadraticBezierTo(w * 0.35, sandTop - 10 * s, w * 0.7, sandTop)
      ..quadraticBezierTo(w * 0.88, sandTop + 6 * s, w, sandTop - 4 * s)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(
      shorePath,
      Paint()
        ..color = palette.isDark
            ? const Color(0xFF564B3C)
            : const Color(0xFFECD5AF),
    );

    final poleX = w * 0.82;
    canvas.drawLine(
      Offset(poleX, sandTop + 4 * s),
      Offset(poleX + 6 * s, sandTop - 52 * s),
      Paint()
        ..color = palette.isDark
            ? const Color(0xFFA89984)
            : const Color(0xFF8C6B4E)
        ..strokeWidth = 2.6 * s
        ..strokeCap = StrokeCap.round,
    );
    final umbrellaPath = Path()
      ..moveTo(poleX - 30 * s, sandTop - 44 * s)
      ..quadraticBezierTo(
        poleX + 8 * s,
        sandTop - 72 * s,
        poleX + 38 * s,
        sandTop - 38 * s,
      )
      ..close();
    canvas.drawPath(umbrellaPath, Paint()..color = palette.primary);

    canvas.drawCircle(
      Offset(w * 0.20, sandTop + 14 * s),
      5.5 * s,
      Paint()..color = const Color(0xFFE79E85),
    );
  }

  void _paintStarryNight(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final groundY = h * 0.72;
    final s = mini ? 0.46 : 1.0;

    final starPaint = Paint()..color = const Color(0xFFFFF4CC);
    final starPoints = [
      Offset(w * 0.14, h * 0.16),
      Offset(w * 0.36, h * 0.12),
      Offset(w * 0.48, h * 0.24),
      Offset(w * 0.62, h * 0.14),
      Offset(w * 0.88, h * 0.19),
      Offset(w * 0.28, h * 0.42),
      Offset(w * 0.72, h * 0.38),
      Offset(w * 0.90, h * 0.44),
    ];
    for (var i = 0; i < starPoints.length; i++) {
      final r = (i.isEven ? 2.4 : 1.7) * s;
      canvas.drawCircle(starPoints[i], r, starPaint);
    }

    final constLine = Paint()
      ..color = const Color(0xFFFFF4CC).withValues(alpha: 0.22)
      ..strokeWidth = 1.1 * s;
    canvas.drawLine(starPoints[0], starPoints[1], constLine);
    canvas.drawLine(starPoints[1], starPoints[2], constLine);
    canvas.drawLine(starPoints[2], starPoints[3], constLine);

    final planetCenter = Offset(w * 0.22, h * 0.28);
    canvas.drawCircle(
      planetCenter,
      14 * s,
      Paint()..color = const Color(0xFFD9876C),
    );
    canvas.save();
    canvas.translate(planetCenter.dx, planetCenter.dy);
    canvas.rotate(-0.28);
    canvas.drawOval(
      Rect.fromCenter(center: Offset.zero, width: 42 * s, height: 11 * s),
      Paint()
        ..color = const Color(0xFFF3CFA0)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.4 * s,
    );
    canvas.restore();

    final moonCenter = Offset(w * 0.78, h * 0.22);
    canvas.drawCircle(
      moonCenter,
      15 * s,
      Paint()..color = const Color(0xFFFCE9B8),
    );
    canvas.drawCircle(
      moonCenter + Offset(5 * s, -3 * s),
      13 * s,
      Paint()
        ..color = palette.isDark
            ? const Color(0xFF171A2F)
            : const Color(0xFF2B2F4B),
    );

    final ridge = Path()
      ..moveTo(0, groundY)
      ..lineTo(w * 0.18, h * 0.56)
      ..lineTo(w * 0.42, groundY)
      ..lineTo(w * 0.68, h * 0.54)
      ..lineTo(w * 0.92, h * 0.62)
      ..lineTo(w, groundY)
      ..close();
    canvas.drawPath(
      ridge,
      Paint()..color = const Color(0xFF2A2E4B),
    );

    canvas.drawRect(
      Rect.fromLTWH(0, groundY, w, h - groundY),
      Paint()..color = const Color(0xFF222640),
    );
    canvas.drawLine(
      Offset(0, groundY),
      Offset(w, groundY),
      Paint()
        ..color = const Color(0xFF444A73)
        ..strokeWidth = mini ? 1.0 : 1.5,
    );
  }

  void _paintLibrary(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final groundY = h * 0.72;
    final s = mini ? 0.46 : 1.0;

    final shelfRect = Rect.fromLTWH(
      w * 0.14,
      h * 0.22,
      62 * s,
      groundY - h * 0.22,
    );
    canvas.drawRRect(
      RRect.fromRectAndCorners(
        shelfRect,
        topLeft: Radius.circular(6 * s),
        topRight: Radius.circular(6 * s),
      ),
      Paint()
        ..color = palette.isDark
            ? const Color(0xFF332726)
            : const Color(0xFFCFB79F),
    );
    canvas.drawRRect(
      RRect.fromRectAndCorners(
        shelfRect,
        topLeft: Radius.circular(6 * s),
        topRight: Radius.circular(6 * s),
      ),
      Paint()
        ..color = palette.border
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2 * s,
    );

    final bookColors = [
      palette.primary,
      palette.sage,
      palette.amber,
      const Color(0xFF6B85A6),
    ];
    for (var row = 0; row < 2; row++) {
      final plankY = shelfRect.top + (row == 0 ? 44 * s : 88 * s);
      if (plankY < groundY - 8 * s) {
        canvas.drawLine(
          Offset(shelfRect.left + 3 * s, plankY),
          Offset(shelfRect.right - 3 * s, plankY),
          Paint()
            ..color = palette.border
            ..strokeWidth = 2 * s,
        );
        for (var b = 0; b < 4; b++) {
          final bx = shelfRect.left + (7 + b * 12) * s;
          final bh = (16 + (b % 2) * 5) * s;
          canvas.drawRRect(
            RRect.fromRectAndRadius(
              Rect.fromLTWH(bx, plankY - bh - 1 * s, 9 * s, bh),
              Radius.circular(2 * s),
            ),
            Paint()..color = bookColors[(b + row) % bookColors.length],
          );
        }
      }
    }

    final lampX = w * 0.80;
    final lampGlow = Path()
      ..moveTo(lampX - 10 * s, h * 0.28)
      ..lineTo(lampX + 10 * s, h * 0.28)
      ..lineTo(lampX + 42 * s, groundY)
      ..lineTo(lampX - 42 * s, groundY)
      ..close();
    canvas.drawPath(
      lampGlow,
      Paint()
        ..color = (palette.isDark
                ? const Color(0xFFFFD89E)
                : const Color(0xFFFFE7BE))
            .withValues(alpha: palette.isDark ? 0.12 : 0.30),
    );

    canvas.drawLine(
      Offset(lampX, groundY),
      Offset(lampX, h * 0.28),
      Paint()
        ..color = palette.isDark
            ? const Color(0xFF9C8B7C)
            : const Color(0xFF7D6552)
        ..strokeWidth = 2.6 * s
        ..strokeCap = StrokeCap.round,
    );
    final lampShade = Path()
      ..moveTo(lampX - 15 * s, h * 0.28)
      ..lineTo(lampX + 15 * s, h * 0.28)
      ..lineTo(lampX + 10 * s, h * 0.18)
      ..lineTo(lampX - 10 * s, h * 0.18)
      ..close();
    canvas.drawPath(lampShade, Paint()..color = palette.amber);

    canvas.drawRect(
      Rect.fromLTWH(0, groundY, w, h - groundY),
      Paint()
        ..color = palette.isDark
            ? const Color(0xFF282223)
            : const Color(0xFFDFCEBF),
    );
    canvas.drawLine(
      Offset(0, groundY),
      Offset(w, groundY),
      Paint()
        ..color = palette.border
        ..strokeWidth = mini ? 1.0 : 1.5,
    );
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(w * 0.5, groundY + (mini ? 3 : 8)),
        width: w * 0.72,
        height: mini ? 10 : 22,
      ),
      Paint()
        ..color =
            palette.primarySoft.withValues(alpha: palette.isDark ? 0.55 : 0.8),
    );
  }

  void _drawCloud(Canvas canvas, Offset center, double r) {
    final p = Paint()..color = Colors.white.withValues(alpha: 0.72);
    canvas.drawCircle(center, r * 0.62, p);
    canvas.drawCircle(center + Offset(-r * 0.55, r * 0.14), r * 0.46, p);
    canvas.drawCircle(center + Offset(r * 0.55, r * 0.14), r * 0.46, p);
  }

  void _drawWildFlower(Canvas canvas, Offset base, Color petalColor, double s) {
    canvas.drawLine(
      base,
      base - Offset(0, 18 * s),
      Paint()
        ..color = palette.sage
        ..strokeWidth = 2.0 * s
        ..strokeCap = StrokeCap.round,
    );
    final top = base - Offset(0, 20 * s);
    final pp = Paint()..color = petalColor;
    for (var i = 0; i < 4; i++) {
      final a = i * math.pi * 0.5;
      canvas.drawCircle(
        top + Offset(math.cos(a) * 4 * s, math.sin(a) * 4 * s),
        3.5 * s,
        pp,
      );
    }
    canvas.drawCircle(top, 2.5 * s, Paint()..color = const Color(0xFFFDF2CA));
  }

  @override
  bool shouldRepaint(covariant _RoomScenePainter oldDelegate) {
    return oldDelegate.palette.isDark != palette.isDark ||
        oldDelegate.sceneId != sceneId ||
        oldDelegate.mini != mini;
  }
}
