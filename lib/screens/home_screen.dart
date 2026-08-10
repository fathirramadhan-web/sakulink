import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:sakulink/modals/create_collection_sheet.dart';
import 'package:sakulink/modals/destination_picker_sheet.dart';
import 'package:sakulink/modals/duplicate_showcase_sheet.dart';
import 'package:sakulink/modals/recent_findings_sheet.dart';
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

  @override
  void initState() {
    super.initState();
    _linkCtrl.addListener(() {
      if (mounted) setState(() {});
    });
  }

  @override
  void didUpdateWidget(covariant HomeScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    _consumeRequests();
  }

  void _consumeRequests() {
    final shared = widget.controller.takePendingSharedUrl();
    if (shared != null && shared.isNotEmpty) {
      _linkCtrl.text = shared;
      _submitLink();
    }
    if (widget.controller.takeFocusHomeInputRequest()) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _focusNode.requestFocus();
      });
    }
  }

  @override
  void dispose() {
    _linkCtrl.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  Future<void> _pasteFromClipboard() async {
    final clip = await Clipboard.getData(Clipboard.kTextPlain);
    final text = clip?.text?.trim() ?? '';
    if (text.isNotEmpty) {
      _linkCtrl.text = text;
      _focusNode.requestFocus();
    } else {
      _focusNode.requestFocus();
      widget.controller.showToast('Tempel atau ketik tautan di kotak simpan.');
    }
  }

  Future<void> _submitLink() async {
    final text = _linkCtrl.text.trim();
    if (text.isEmpty) return;
    _focusNode.unfocus();
    final res = await widget.controller.saveLink(text);
    if (res == null || !mounted) return;
    if (res.duplicate) {
      await showDuplicateShowcaseSheet(
        context,
        controller: widget.controller,
        bookmark: res.bookmark,
      );
      return;
    }
    _linkCtrl.clear();
  }

  @override
  Widget build(BuildContext context) {
    _consumeRequests();
    final c = widget.controller;
    final p = SakuPalette.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final hasText = _linkCtrl.text.trim().isNotEmpty;
    final destName = c.collectionNameForId(c.settings.activeDestinationId);

    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 112),
        child: Column(
          children: [
            const EditorialHeader(secondaryLabel: 'KOLEKSI'),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 10),
              child: Row(
                children: [
                  Flexible(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: p.sageSoft,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.touch_app_outlined,
                              size: 14, color: p.sage),
                          const SizedBox(width: 5),
                          Flexible(
                            child: Text(
                              'Sentuh atau usap temanmu',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w600,
                                color: p.sage,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  GestureDetector(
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
                          Text(
                            'Buat koleksi',
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                              color: p.primary,
                            ),
                          ),
                        ],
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
              onTapCompanion: c.tapCompanion,
              onPetCompanion: c.petCompanion,
              onMoveLeft: c.moveCompanionLeft,
              onMoveRight: c.moveCompanionRight,
              onToggleDance: c.toggleDance,
              onToggleTheme: () =>
                  c.toggleThemeQuick(MediaQuery.platformBrightnessOf(context)),
              onTapTemuanCard: () =>
                  showRecentFindingsSheet(context, controller: c),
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
                          tooltip: 'Tempel dari papan klip',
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
                              hintText: 'Tempel link untuk disimpan...',
                              hintStyle:
                                  TextStyle(fontSize: 14.5, color: p.muted),
                              border: InputBorder.none,
                              isDense: true,
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        GestureDetector(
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
                      ],
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(12, 4, 8, 2),
                      child: Row(
                        children: [
                          Text(
                            'Simpan ke',
                            style: TextStyle(fontSize: 12.5, color: p.muted),
                          ),
                          const SizedBox(width: 8),
                          GestureDetector(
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
                                  Text(
                                    destName,
                                    style: TextStyle(
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w700,
                                      color: p.ink,
                                    ),
                                  ),
                                  const SizedBox(width: 2),
                                  Icon(Icons.keyboard_arrow_down_rounded,
                                      size: 16, color: p.ink),
                                ],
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
