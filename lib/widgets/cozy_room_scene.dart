import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:sakulink/l10n/app_strings.dart';
import 'package:sakulink/models/app_models.dart';
import 'package:sakulink/state/app_controller.dart';
import 'package:sakulink/theme/app_theme.dart';
import 'package:sakulink/widgets/companion_painter.dart';
import 'package:sakulink/widgets/room_backdrop_view.dart';

class CozyRoomScene extends StatefulWidget {
  final CompanionConfig companion;
  final CompanionMood mood;
  final String message;
  final double offset;
  final bool facingRight;
  final bool isDancing;
  final int eatEventTick;
  final String eatingDomain;
  final int duplicateEventTick;
  final int angryEventTick;
  final int dizzyEventTick;
  final int savedCount;
  final int savedToday;
  final bool isDark;
  final String roomScene;
  final AppStrings strings;
  final VoidCallback onTapCompanion;
  final VoidCallback onPetCompanion;
  final VoidCallback onMoveLeft;
  final VoidCallback onMoveRight;
  final VoidCallback onToggleDance;
  final VoidCallback onToggleTheme;
  final VoidCallback onTapTemuanCard;
  final VoidCallback onPickBackdrop;

  const CozyRoomScene({
    super.key,
    required this.companion,
    required this.mood,
    required this.message,
    required this.offset,
    required this.facingRight,
    required this.isDancing,
    required this.eatEventTick,
    required this.eatingDomain,
    required this.duplicateEventTick,
    required this.angryEventTick,
    required this.dizzyEventTick,
    required this.savedCount,
    required this.savedToday,
    required this.isDark,
    required this.roomScene,
    this.strings = const AppStrings('id'),
    required this.onTapCompanion,
    required this.onPetCompanion,
    required this.onMoveLeft,
    required this.onMoveRight,
    required this.onToggleDance,
    required this.onToggleTheme,
    required this.onTapTemuanCard,
    required this.onPickBackdrop,
  });

  @override
  State<CozyRoomScene> createState() => _CozyRoomSceneState();
}

class _CozyRoomSceneState extends State<CozyRoomScene>
    with TickerProviderStateMixin {
  late final AnimationController _idleCtrl;
  late final AnimationController _danceCtrl;
  late final AnimationController _eatCtrl;
  late final AnimationController _stepCtrl;
  late final AnimationController _shakeCtrl;
  late final AnimationController _angryCtrl;
  late final AnimationController _dizzyCtrl;

  double _petAccumulator = 0;

  @override
  void initState() {
    super.initState();
    _idleCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2400),
    )..repeat(reverse: true);
    _danceCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    _eatCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1150),
    );
    _stepCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 360),
    );
    _shakeCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _angryCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 480),
    );
    _dizzyCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    if (widget.isDancing) {
      _danceCtrl.repeat();
    }
  }

  @override
  void didUpdateWidget(covariant CozyRoomScene oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isDancing && !oldWidget.isDancing) {
      _danceCtrl.repeat();
    } else if (!widget.isDancing && oldWidget.isDancing) {
      _danceCtrl.stop();
      _danceCtrl.value = 0;
    }
    if (widget.offset != oldWidget.offset) {
      _stepCtrl.forward(from: 0);
    }
    if (widget.eatEventTick != oldWidget.eatEventTick) {
      _eatCtrl.forward(from: 0);
    }
    if (widget.duplicateEventTick != oldWidget.duplicateEventTick) {
      _shakeCtrl.forward(from: 0);
    }
    if (widget.angryEventTick != oldWidget.angryEventTick) {
      _angryCtrl.forward(from: 0);
    }
    if (widget.dizzyEventTick != oldWidget.dizzyEventTick) {
      _dizzyCtrl.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _idleCtrl.dispose();
    _danceCtrl.dispose();
    _eatCtrl.dispose();
    _stepCtrl.dispose();
    _shakeCtrl.dispose();
    _angryCtrl.dispose();
    _dizzyCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = SakuPalette.of(context);
    final compact = MediaQuery.sizeOf(context).height < 500;
    final stageHeight = compact ? 204.0 : 292.0;
    final buddySize = compact ? 92.0 : 132.0;
    final buddyBoxHeight = compact ? 112.0 : 152.0;
    final buddyTop = compact ? 26.0 : 72.0;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(32),
          border: Border.all(color: p.border, width: 1.2),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: p.isDark ? 0.34 : 0.08),
              blurRadius: 22,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(31),
          child: SizedBox(
            height: stageHeight,
            width: double.infinity,
            child: LayoutBuilder(
              builder: (context, constraints) {
                final stageW = constraints.maxWidth;
                final stageH = constraints.maxHeight;
                final companionCenterX =
                    stageW * 0.5 + widget.offset * (stageW * 0.25);

                return Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Positioned.fill(
                      child: RoomBackdropView(sceneId: widget.roomScene),
                    ),
                    Positioned(
                      left: 14,
                      top: 14,
                      child: _TemuanPocketTile(
                        savedCount: widget.savedCount,
                        savedToday: widget.savedToday,
                        strings: widget.strings,
                        onTap: widget.onTapTemuanCard,
                      ),
                    ),
                    Positioned(
                      right: 14,
                      top: 14,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Semantics(
                            button: true,
                            child: GestureDetector(
                              onTap: widget.onPickBackdrop,
                              child: Container(
                                height: 40,
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 11),
                                decoration: BoxDecoration(
                                  color: p.bgElevated.withValues(alpha: 0.92),
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(color: p.border),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.wallpaper_outlined,
                                      size: 17,
                                      color: p.sage,
                                    ),
                                    const SizedBox(width: 5),
                                    Text(
                                      widget.strings.sceneButton,
                                      style: TextStyle(
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w700,
                                        color: p.ink,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Semantics(
                            container: true,
                            button: true,
                            label: widget.isDark
                                ? widget.strings.switchToLightTheme
                                : widget.strings.switchToDarkTheme,
                            child: GestureDetector(
                              onTap: widget.onToggleTheme,
                              child: Container(
                                width: 40,
                                height: 40,
                                decoration: BoxDecoration(
                                  color: p.bgElevated.withValues(alpha: 0.92),
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(color: p.border),
                                ),
                                child: Icon(
                                  widget.isDark
                                      ? Icons.wb_sunny_outlined
                                      : Icons.nights_stay_outlined,
                                  size: 20,
                                  color: p.primary,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    AnimatedBuilder(
                      animation: Listenable.merge([
                        _idleCtrl,
                        _danceCtrl,
                        _eatCtrl,
                        _stepCtrl,
                        _shakeCtrl,
                        _angryCtrl,
                        _dizzyCtrl,
                      ]),
                      builder: (context, _) {
                        final breath = math.sin(_idleCtrl.value * math.pi) * 0.025;
                        final angryShake = _angryCtrl.isAnimating
                            ? math.sin(_angryCtrl.value * 7 * math.pi) *
                                (1 - _angryCtrl.value) *
                                10
                            : 0.0;
                        final angryHop = _angryCtrl.isAnimating
                            ? -math.sin(_angryCtrl.value * 2 * math.pi).abs() * 8
                            : 0.0;
                        final dizzySpin = _dizzyCtrl.isAnimating
                            ? _dizzyCtrl.value * 2 * math.pi
                            : 0.0;
                        final dizzyWobble = _dizzyCtrl.isAnimating
                            ? math.sin(_dizzyCtrl.value * 8 * math.pi) *
                                (1 - _dizzyCtrl.value) *
                                8
                            : 0.0;
                        final danceAngle = widget.isDancing
                            ? math.sin(_danceCtrl.value * 2 * math.pi) * 0.13
                            : 0.0;
                        final danceJump = widget.isDancing
                            ? -math.sin(_danceCtrl.value * 4 * math.pi).abs() * 14
                            : 0.0;
                        final armWave = widget.isDancing
                            ? math.sin(_danceCtrl.value * 2 * math.pi)
                            : 0.0;

                        final stepHop = _stepCtrl.isAnimating
                            ? -math.sin(_stepCtrl.value * math.pi) * 16
                            : 0.0;
                        final stepPhase = _stepCtrl.isAnimating
                            ? _stepCtrl.value * 2 * math.pi
                            : 0.0;

                        final shakeX = _shakeCtrl.isAnimating
                            ? math.sin(_shakeCtrl.value * 6 * math.pi) *
                                (1 - _shakeCtrl.value) *
                                12
                            : 0.0;

                        var mouthOpen = 0.0;
                        var eatScale = 1.0;
                        if (_eatCtrl.isAnimating) {
                          final v = _eatCtrl.value;
                          if (v < 0.72) {
                            mouthOpen = (v / 0.45).clamp(0.0, 1.0);
                          } else {
                            final chomp = (v - 0.72) / 0.28;
                            mouthOpen =
                                math.sin(chomp * 2 * math.pi).abs() * 0.75;
                            eatScale = 1.0 + math.sin(chomp * math.pi) * 0.1;
                          }
                        }

                        return AnimatedPositioned(
                          duration: const Duration(milliseconds: 360),
                          curve: Curves.easeOutCubic,
                          left: companionCenterX -
                              (buddySize * 0.5) +
                              shakeX +
                              angryShake +
                              dizzyWobble,
                          top: buddyTop + danceJump + stepHop + angryHop,
                          child: Semantics(
                            button: true,
                            label: widget.strings
                                .buddySemantics(widget.companion.name),
                            child: GestureDetector(
                              onTap: widget.onTapCompanion,
                              onHorizontalDragUpdate: (details) {
                                _petAccumulator += details.delta.dx.abs();
                                if (_petAccumulator > 24) {
                                  _petAccumulator = 0;
                                  widget.onPetCompanion();
                                }
                              },
                              onHorizontalDragEnd: (_) => _petAccumulator = 0,
                              child: SizedBox(
                                width: buddySize,
                                height: buddyBoxHeight,
                                child: Stack(
                                  clipBehavior: Clip.none,
                                  alignment: Alignment.bottomCenter,
                                  children: [
                                    if (widget.isDancing) ...[
                                      _FloatingNote(
                                        symbol: '♪',
                                        progress: _danceCtrl.value,
                                        dx: -36,
                                        color: p.primary,
                                      ),
                                      _FloatingNote(
                                        symbol: '♫',
                                        progress: (_danceCtrl.value + 0.5) % 1.0,
                                        dx: 38,
                                        color: p.sage,
                                      ),
                                    ] else if (widget.mood == CompanionMood.sleeping)
                                      Positioned(
                                        right: 12,
                                        top: 0,
                                        child: Text(
                                          'Z z',
                                          style: TextStyle(
                                            fontSize: 14,
                                            fontWeight: FontWeight.w700,
                                            color: p.muted,
                                          ),
                                        ),
                                      )
                                    else if (widget.mood == CompanionMood.confused)
                                      Positioned(
                                        right: 14,
                                        top: 0,
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 8, vertical: 3),
                                          decoration: BoxDecoration(
                                            color: p.amber,
                                            borderRadius:
                                                BorderRadius.circular(12),
                                          ),
                                          child: Text(
                                            widget.strings.badgeAlreadySaved,
                                            style: const TextStyle(
                                              fontSize: 10.5,
                                              fontWeight: FontWeight.w700,
                                              color: Colors.white,
                                            ),
                                          ),
                                        ),
                                      )
                                    else if (widget.mood == CompanionMood.angry)
                                      Positioned(
                                        right: 12,
                                        top: -2,
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 8, vertical: 3),
                                          decoration: BoxDecoration(
                                            color: p.danger,
                                            borderRadius:
                                                BorderRadius.circular(12),
                                          ),
                                          child: Text(
                                            widget.strings.badgeAngry,
                                            style: const TextStyle(
                                              fontSize: 10.5,
                                              fontWeight: FontWeight.w700,
                                              color: Colors.white,
                                            ),
                                          ),
                                        ),
                                      )
                                    else if (widget.mood == CompanionMood.dizzy)
                                      Positioned(
                                        right: 8,
                                        top: -4,
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 8, vertical: 3),
                                          decoration: BoxDecoration(
                                            color: p.amber,
                                            borderRadius:
                                                BorderRadius.circular(12),
                                          ),
                                          child: Text(
                                            widget.strings.badgeDizzy,
                                            style: const TextStyle(
                                              fontSize: 10.5,
                                              fontWeight: FontWeight.w700,
                                              color: Colors.white,
                                            ),
                                          ),
                                        ),
                                      ),
                                    Transform.rotate(
                                      angle: danceAngle + dizzySpin,
                                      child: Transform.scale(
                                        scaleX: (widget.facingRight ? 1.0 : -1.0) *
                                            eatScale,
                                        scaleY: (1.0 + breath) * eatScale,
                                        alignment: Alignment.bottomCenter,
                                        child: CompanionWidget(
                                          config: widget.companion,
                                          size: buddySize,
                                          mood: widget.mood,
                                          showPocketShadow: true,
                                          mouthOpen: mouthOpen,
                                          armWave: armWave,
                                          stepPhase: stepPhase,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                    AnimatedBuilder(
                      animation: _eatCtrl,
                      builder: (context, _) {
                        if (!_eatCtrl.isAnimating || _eatCtrl.value > 0.78) {
                          return const SizedBox.shrink();
                        }
                        final t = (_eatCtrl.value / 0.78).clamp(0.0, 1.0);
                        final curveT = Curves.easeInOutCubic.transform(t);
                        final startX = stageW * 0.5;
                        final startY = stageH - 22;
                        final targetX = companionCenterX;
                        final targetY = compact ? 84.0 : 148.0;
                        final curX = startX + (targetX - startX) * curveT;
                        final arcLift = math.sin(curveT * math.pi) * 44;
                        final curY =
                            startY + (targetY - startY) * curveT - arcLift;
                        final paperScale = (1.0 - curveT * 0.65).clamp(0.25, 1.0);

                        return Positioned(
                          left: curX - 38,
                          top: curY - 22,
                          child: Transform.rotate(
                            angle: curveT * 0.5,
                            child: Transform.scale(
                              scale: paperScale,
                              child: Opacity(
                                opacity: t > 0.85 ? (1 - t) / 0.15 : 1.0,
                                child: Container(
                                  width: 76,
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 8, vertical: 6),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFFFFBF4),
                                    borderRadius: BorderRadius.circular(10),
                                    border: Border.all(
                                        color: p.primary, width: 1.5),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black
                                            .withValues(alpha: 0.16),
                                        blurRadius: 8,
                                      ),
                                    ],
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(Icons.description_outlined,
                                          size: 13, color: p.primary),
                                      const SizedBox(width: 4),
                                      Expanded(
                                        child: Text(
                                          widget.eatingDomain,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            fontSize: 9.5,
                                            fontWeight: FontWeight.w700,
                                            color: Color(0xFF25201C),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                    Positioned(
                      left: 14,
                      right: 14,
                      bottom: compact ? 44 : 52,
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 240),
                        child: Text(
                          widget.message,
                          key: ValueKey(widget.message),
                          textAlign: TextAlign.center,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 12.5,
                            fontStyle: FontStyle.italic,
                            color: widget.roomScene == 'bintang'
                                ? const Color(0xFFD6DAF2)
                                : (widget.roomScene == 'taman' && !p.isDark
                                    ? const Color(0xFF2E4034)
                                    : (widget.roomScene == 'pantai' && !p.isDark
                                        ? const Color(0xFF56422C)
                                        : p.muted)),
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      left: 14,
                      right: 14,
                      bottom: 10,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            _StageControlButton(
                              icon: Icons.chevron_left_rounded,
                              label: widget.strings.moveLeft,
                              active: false,
                              onTap: widget.onMoveLeft,
                            ),
                            const SizedBox(width: 8),
                            _StageControlButton(
                              icon: widget.isDancing
                                  ? Icons.music_note_rounded
                                  : Icons.music_note_outlined,
                              label: widget.isDancing
                                  ? widget.strings.dancing
                                  : widget.strings.dance,
                              active: widget.isDancing,
                              onTap: widget.onToggleDance,
                            ),
                            const SizedBox(width: 8),
                            _StageControlButton(
                              icon: Icons.chevron_right_rounded,
                              label: widget.strings.moveRight,
                              active: false,
                              onTap: widget.onMoveRight,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _TemuanPocketTile extends StatelessWidget {
  final int savedCount;
  final int savedToday;
  final AppStrings strings;
  final VoidCallback onTap;

  const _TemuanPocketTile({
    required this.savedCount,
    required this.savedToday,
    required this.strings,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final p = SakuPalette.of(context);
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 100,
        padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
        decoration: BoxDecoration(
          color: p.bgElevated,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: p.border),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: p.isDark ? 0.28 : 0.08),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    strings.findsBadgeTitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 9,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.7,
                      color: p.muted,
                    ),
                  ),
                ),
                const SizedBox(width: 4),
                Icon(Icons.bookmarks_outlined, size: 13, color: p.primary),
              ],
            ),
            const SizedBox(height: 2),
            Text(
              '$savedCount',
              style: SakuTheme.serif(context, size: 22, color: p.ink),
            ),
            Text(
              savedToday > 0
                  ? strings.savedTodayCountLabel(savedToday)
                  : (savedCount > 0 ? strings.openPocket : strings.emptyYet),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 10.5, color: p.primary),
            ),
          ],
        ),
      ),
    );
  }
}

class _StageControlButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool active;
  final VoidCallback onTap;

  const _StageControlButton({
    required this.icon,
    required this.label,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final p = SakuPalette.of(context);
    return Semantics(
      button: true,
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
          decoration: BoxDecoration(
            color: active ? p.primary : p.bgElevated.withValues(alpha: 0.9),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: active ? p.primary : p.border,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                size: 18,
                color: active ? Colors.white : p.ink,
              ),
              const SizedBox(width: 4),
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: active ? Colors.white : p.ink,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FloatingNote extends StatelessWidget {
  final String symbol;
  final double progress;
  final double dx;
  final Color color;

  const _FloatingNote({
    required this.symbol,
    required this.progress,
    required this.dx,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final dy = -progress * 44;
    final opacity = (1.0 - progress).clamp(0.0, 1.0);
    return Positioned(
      left: 66 + dx + math.sin(progress * math.pi * 2) * 5,
      top: 18 + dy,
      child: Opacity(
        opacity: opacity,
        child: Text(
          symbol,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: color,
          ),
        ),
      ),
    );
  }
}
