import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:sakulink/state/app_controller.dart';
import 'package:sakulink/theme/app_theme.dart';
import 'package:sakulink/widgets/companion_painter.dart';

class InteractiveCompanion extends StatefulWidget {
  final AppController controller;
  final double size;
  final bool showPocketShadow;
  final bool peeking;
  final bool showSpeechCaption;
  final bool showStatusBadge;

  const InteractiveCompanion({
    super.key,
    required this.controller,
    this.size = 124,
    this.showPocketShadow = true,
    this.peeking = false,
    this.showSpeechCaption = false,
    this.showStatusBadge = true,
  });

  @override
  State<InteractiveCompanion> createState() => _InteractiveCompanionState();
}

class _InteractiveCompanionState extends State<InteractiveCompanion>
    with TickerProviderStateMixin {
  late final AnimationController _idleCtrl;
  late final AnimationController _angryCtrl;
  late final AnimationController _dizzyCtrl;
  late final AnimationController _danceCtrl;

  int _lastAngryTick = 0;
  int _lastDizzyTick = 0;
  double _petAccumulator = 0;

  @override
  void initState() {
    super.initState();
    _lastAngryTick = widget.controller.angryEventTick;
    _lastDizzyTick = widget.controller.dizzyEventTick;

    _idleCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2400),
    )..repeat(reverse: true);
    _angryCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 480),
    );
    _dizzyCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    _danceCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    if (widget.controller.isDancing) {
      _danceCtrl.repeat();
    }
    widget.controller.addListener(_onControllerChanged);
  }

  void _onControllerChanged() {
    _syncTicks();
  }

  @override
  void didUpdateWidget(covariant InteractiveCompanion oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.controller != oldWidget.controller) {
      oldWidget.controller.removeListener(_onControllerChanged);
      widget.controller.addListener(_onControllerChanged);
    }
    _syncTicks();
  }

  void _syncTicks() {
    final c = widget.controller;
    if (c.angryEventTick != _lastAngryTick) {
      _lastAngryTick = c.angryEventTick;
      _angryCtrl.forward(from: 0);
    }
    if (c.dizzyEventTick != _lastDizzyTick) {
      _lastDizzyTick = c.dizzyEventTick;
      _dizzyCtrl.forward(from: 0);
    }
    if (c.isDancing && !_danceCtrl.isAnimating) {
      _danceCtrl.repeat();
    } else if (!c.isDancing && _danceCtrl.isAnimating) {
      _danceCtrl.stop();
      _danceCtrl.value = 0;
    }
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onControllerChanged);
    _idleCtrl.dispose();
    _angryCtrl.dispose();
    _dizzyCtrl.dispose();
    _danceCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = SakuPalette.of(context);
    return AnimatedBuilder(
      animation: Listenable.merge([
        widget.controller,
        _idleCtrl,
        _angryCtrl,
        _dizzyCtrl,
        _danceCtrl,
      ]),
      builder: (context, _) {
        final c = widget.controller;
        final tr = c.tr;
        final mood = c.mood;

        final breath = math.sin(_idleCtrl.value * math.pi) * 0.025;
        final angryShake = _angryCtrl.isAnimating
            ? math.sin(_angryCtrl.value * 7 * math.pi) *
                (1 - _angryCtrl.value) *
                8
            : 0.0;
        final angryHop = _angryCtrl.isAnimating
            ? -math.sin(_angryCtrl.value * 2 * math.pi).abs() * 7
            : 0.0;

        final dizzySpin = _dizzyCtrl.isAnimating
            ? _dizzyCtrl.value * 2 * math.pi
            : 0.0;
        final dizzyWobble = _dizzyCtrl.isAnimating
            ? math.sin(_dizzyCtrl.value * 8 * math.pi) *
                (1 - _dizzyCtrl.value) *
                6
            : 0.0;

        final danceAngle = c.isDancing
            ? math.sin(_danceCtrl.value * 2 * math.pi) * 0.12
            : 0.0;
        final danceJump = c.isDancing
            ? -math.sin(_danceCtrl.value * 4 * math.pi).abs() * 8
            : 0.0;
        final armWave = c.isDancing
            ? math.sin(_danceCtrl.value * 2 * math.pi)
            : 0.0;

        final companionWidget = Transform.translate(
          offset: Offset(angryShake + dizzyWobble, angryHop + danceJump),
          child: Transform.rotate(
            angle: danceAngle + dizzySpin,
            child: Transform.scale(
              scaleY: 1.0 + breath,
              alignment: Alignment.bottomCenter,
              child: CompanionWidget(
                config: c.companion.current,
                size: widget.size,
                mood: mood,
                showPocketShadow: widget.showPocketShadow,
                peeking: widget.peeking,
                armWave: armWave,
              ),
            ),
          ),
        );

        return Semantics(
          button: true,
          label: tr.buddySemantics(c.companion.current.name),
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: c.tapCompanion,
            onHorizontalDragUpdate: (details) {
              _petAccumulator += details.delta.dx.abs();
              if (_petAccumulator > 22) {
                _petAccumulator = 0;
                c.petCompanion();
              }
            },
            onHorizontalDragEnd: (_) => _petAccumulator = 0,
            child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Stack(
                clipBehavior: Clip.none,
                alignment: Alignment.center,
                children: [
                  companionWidget,
                  if (widget.showStatusBadge &&
                      mood == CompanionMood.sleeping)
                    Positioned(
                      right: widget.size * 0.05,
                      top: 0,
                      child: Text(
                        'Z z',
                        style: TextStyle(
                          fontSize: widget.size < 80 ? 11 : 14,
                          fontWeight: FontWeight.w700,
                          color: p.muted,
                        ),
                      ),
                    )
                  else if (widget.showStatusBadge &&
                      mood == CompanionMood.angry)
                    Positioned(
                      right: widget.size * 0.02,
                      top: -2,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 7, vertical: 2),
                        decoration: BoxDecoration(
                          color: p.danger,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          tr.badgeAngry,
                          style: TextStyle(
                            fontSize: widget.size < 80 ? 9 : 10.5,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    )
                  else if (widget.showStatusBadge &&
                      mood == CompanionMood.dizzy)
                    Positioned(
                      right: 0,
                      top: -4,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 7, vertical: 2),
                        decoration: BoxDecoration(
                          color: p.amber,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          tr.badgeDizzy,
                          style: TextStyle(
                            fontSize: widget.size < 80 ? 9 : 10.5,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    )
                  else if (widget.showStatusBadge && c.isDancing)
                    Positioned(
                      right: widget.size * 0.04,
                      top: 0,
                      child: Text(
                        '♪ ♫',
                        style: TextStyle(
                          fontSize: widget.size < 80 ? 11 : 14,
                          fontWeight: FontWeight.w800,
                          color: p.primary,
                        ),
                      ),
                    ),
                ],
              ),
              if (widget.showSpeechCaption) ...[
                const SizedBox(height: 4),
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 220),
                  child: Text(
                    c.companionMessage,
                    key: ValueKey(c.companionMessage),
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12,
                      fontStyle: FontStyle.italic,
                      color: mood == CompanionMood.angry
                          ? p.danger
                          : mood == CompanionMood.dizzy
                              ? p.primary
                              : p.muted,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      );
      },
    );
  }
}
