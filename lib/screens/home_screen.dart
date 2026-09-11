import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:sakulink/modals/create_collection_sheet.dart';
import 'package:sakulink/modals/destination_picker_sheet.dart';
import 'package:sakulink/modals/duplicate_showcase_sheet.dart';
import 'package:sakulink/modals/recent_findings_sheet.dart';
import 'package:sakulink/modals/room_backdrop_sheet.dart';
import 'package:sakulink/state/app_controller.dart';
import 'package:sakulink/theme/app_theme.dart';
import 'package:sakulink/widgets/cozy_room_scene.dart';
import 'package:sakulink/widgets/editorial_header.dart';

class HomeScreen extends StatefulWidget {
  final AppController controller;

  const HomeScreen({super.key, required this.controller});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _linkCtrl = TextEditingController();
  final _focusNode = FocusNode();
  bool _consumeScheduled = false;

  @override
  void initState() {
    super.initState();
    _linkCtrl.addListener(_onLinkTextChanged);
    widget.controller.addListener(_onControllerChanged);
    _scheduleConsumeRequests();
  }

  @override
  void didUpdateWidget(covariant HomeScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.controller != oldWidget.controller) {
      oldWidget.controller.removeListener(_onControllerChanged);
      widget.controller.addListener(_onControllerChanged);
    }
    _scheduleConsumeRequests();
  }

  void _onLinkTextChanged() {
    if (mounted) setState(() {});
  }

  void _onControllerChanged() {
    _scheduleConsumeRequests();
  }

  void _scheduleConsumeRequests() {
    if (_consumeScheduled) return;
    final hasShare = widget.controller.pendingSharedUrl != null &&
        !widget.controller.isSavingLink;
    final wantsFocus = widget.controller.focusHomeInputRequested;
    if (!hasShare && !wantsFocus) return;
    _consumeScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _consumeScheduled = false;
      if (!mounted) return;
      _consumeRequests();
    });
  }

  void _consumeRequests() {
    final route = ModalRoute.of(context);
    final isTopRoute = route == null || route.isCurrent;
    if (!isTopRoute && widget.controller.pendingSharedUrl != null) {
      Navigator.of(context).popUntil((r) => r.isFirst);
      _scheduleConsumeRequests();
      return;
    }
    if (!isTopRoute) return;
    if (!widget.controller.isSavingLink) {
      final shared = widget.controller.takePendingSharedUrl();
      if (shared != null && shared.isNotEmpty) {
        _linkCtrl.text = shared;
        _submitLink();
      }
    }
    if (widget.controller.takeFocusHomeInputRequest()) {
      _focusNode.requestFocus();
    }
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onControllerChanged);
    _linkCtrl.removeListener(_onLinkTextChanged);
    _linkCtrl.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  Future<void> _pasteFromClipboard() async {
    final clip = await Clipboard.getData(Clipboard.kTextPlain);
    final tr = widget.controller.tr;
    final text = clip?.text?.trim() ?? '';
    if (text.isNotEmpty) {
      _linkCtrl.text = text;
      _focusNode.requestFocus();
    } else {
      _focusNode.requestFocus();
      widget.controller.showToast(tr.pasteHintPrompt);
    }
  }

  Future<void> _submitLink() async {
    if (widget.controller.isSavingLink) return;
    final text = _linkCtrl.text.trim();
    if (text.isEmpty) return;
    _focusNode.unfocus();
    final res = await widget.controller.saveLink(
      text,
      onAccepted: () {
        if (mounted && _linkCtrl.text.trim() == text) {
          _linkCtrl.clear();
        }
      },
    );
    if (res == null || !mounted) return;
    if (res.duplicate && (ModalRoute.of(context)?.isCurrent ?? true)) {
      await showDuplicateShowcaseSheet(
        context,
        controller: widget.controller,
        bookmark: res.bookmark,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    final tr = c.tr;
    final p = SakuPalette.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final hasText = _linkCtrl.text.trim().isNotEmpty;
    final destName = c.collectionNameForId(c.settings.activeDestinationId);
    final compact = MediaQuery.sizeOf(context).height < 500;

    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 24),
        child: Column(
          children: [
            EditorialHeader(
              secondaryLabel: tr.headerCollectionsLabel,
              strings: tr,
            ),
            Padding(
              padding: compact
                  ? const EdgeInsets.fromLTRB(20, 0, 20, 6)
                  : const EdgeInsets.fromLTRB(20, 4, 20, 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Flexible(
                    child: GestureDetector(
                      onTap: () => showCreateCollectionSheet(
                        context,
                        controller: c,
                      ),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 7),
                        decoration: BoxDecoration(
                          color: p.primarySoft,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.create_new_folder_outlined,
                                size: 17, color: p.primary),
                            const SizedBox(width: 6),
                            Flexible(
                              child: Text(
                                tr.createCollection,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w700,
                                  color: p.primary,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            CozyRoomScene(
              companion: c.companion.current,
              mood: c.mood,
              message: c.companionMessage,
              offset: c.companionOffset,
              facingRight: c.companionFacingRight,
              isDancing: c.isDancing,
              eatEventTick: c.eatEventTick,
              eatingDomain: c.eatingDomain,
              duplicateEventTick: c.duplicateEventTick,
              angryEventTick: c.angryEventTick,
              dizzyEventTick: c.dizzyEventTick,
              savedCount: c.stats.totalSaved,
              savedToday: c.stats.savedToday,
              isDark: isDark,
              roomScene: c.settings.roomScene,
              strings: tr,
              onTapCompanion: c.tapCompanion,
              onPetCompanion: c.petCompanion,
              onMoveLeft: c.moveCompanionLeft,
              onMoveRight: c.moveCompanionRight,
              onToggleDance: c.toggleDance,
              onToggleTheme: () =>
                  c.toggleThemeQuick(MediaQuery.platformBrightnessOf(context)),
              onTapTemuanCard: () =>
                  showRecentFindingsSheet(context, controller: c),
              onPickBackdrop: () =>
                  showRoomBackdropSheet(context, controller: c),
            ),
            const SizedBox(height: 14),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              child: Container(
                padding: const EdgeInsets.fromLTRB(10, 10, 10, 10),
                decoration: BoxDecoration(
                  color: p.bgElevated,
                  borderRadius: BorderRadius.circular(28),
                  border: Border.all(
                    color: _focusNode.hasFocus ? p.primary : p.border,
                    width: _focusNode.hasFocus ? 1.6 : 1,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black
                          .withValues(alpha: p.isDark ? 0.25 : 0.06),
                      blurRadius: 18,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        IconButton(
                          onPressed: _pasteFromClipboard,
                          icon: Icon(Icons.add_circle_outline_rounded,
                              size: 24, color: p.primary),
                          tooltip: tr.pasteFromClipboard,
                        ),
                        Expanded(
                          child: TextField(
                            controller: _linkCtrl,
                            focusNode: _focusNode,
                            textInputAction: TextInputAction.done,
                            keyboardType: TextInputType.url,
                            onSubmitted: (_) => _submitLink(),
                            style: TextStyle(fontSize: 15, color: p.ink),
                            decoration: InputDecoration(
                              hintText: tr.linkInputHint,
                              hintStyle:
                                  TextStyle(fontSize: 14.5, color: p.muted),
                              border: InputBorder.none,
                              isDense: true,
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Semantics(
                          container: true,
                          button: true,
                          enabled: hasText && !c.isSavingLink,
                          label: tr.sendLinkLabel,
                          child: GestureDetector(
                            onTap:
                                hasText && !c.isSavingLink ? _submitLink : null,
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              width: hasText ? 42 : 34,
                              height: hasText ? 42 : 34,
                              margin: const EdgeInsets.only(right: 4),
                              decoration: BoxDecoration(
                                color: hasText ? p.primary : p.cardSoft,
                                shape: BoxShape.circle,
                              ),
                              child: c.isSavingLink
                                  ? const Padding(
                                      padding: EdgeInsets.all(10),
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: Colors.white,
                                      ),
                                    )
                                  : Icon(
                                      Icons.arrow_upward_rounded,
                                      color: hasText ? Colors.white : p.muted,
                                      size: 19,
                                    ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(12, 4, 8, 2),
                      child: Row(
                        children: [
                          Text(
                            tr.saveTo,
                            style: TextStyle(fontSize: 12.5, color: p.muted),
                          ),
                          const SizedBox(width: 8),
                          Flexible(
                            child: GestureDetector(
                              onTap: () => showDestinationPickerSheet(
                                context,
                                controller: c,
                              ),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 11, vertical: 5),
                                decoration: BoxDecoration(
                                  color: p.sageSoft,
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(Icons.folder_outlined,
                                        size: 14, color: p.sage),
                                    const SizedBox(width: 5),
                                    Flexible(
                                      child: Text(
                                        destName,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontSize: 12.5,
                                          fontWeight: FontWeight.w700,
                                          color: p.ink,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 2),
                                    Icon(Icons.keyboard_arrow_down_rounded,
                                        size: 16, color: p.ink),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
