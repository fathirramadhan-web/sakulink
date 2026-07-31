import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:sakulink/modals/create_collection_sheet.dart';
import 'package:sakulink/modals/destination_picker_sheet.dart';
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
    final ok = await widget.controller.saveLink(text);
    if (ok && mounted) {
      _linkCtrl.clear();
    }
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
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 6),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  InkWell(
                    borderRadius: BorderRadius.circular(18),
                    onTap: () => showCreateCollectionSheet(
                      context,
                      controller: c,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 6),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.create_new_folder_outlined,
                              size: 20, color: p.primary),
                          const SizedBox(width: 8),
                          Text(
                            'Buat koleksi',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: p.ink,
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
              savedCount: c.stats.totalSaved,
              savedToday: c.stats.savedToday,
              onTapCompanion: c.tapCompanion,
              onPetCompanion: c.petCompanion,
              onTapTemuanCard: () =>
                  showRecentFindingsSheet(context, controller: c),
            ),
            const SizedBox(height: 6),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Row(
                children: [
                  Icon(Icons.volunteer_activism_outlined,
                      size: 18, color: p.sage),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Sentuh atau usap karaktermu',
                      style: TextStyle(fontSize: 13.5, color: p.muted),
                    ),
                  ),
                  GestureDetector(
                    onTap: () =>
                        c.toggleThemeQuick(MediaQuery.platformBrightnessOf(context)),
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: p.card,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: p.border),
                      ),
                      child: Icon(
                        isDark
                            ? Icons.wb_sunny_outlined
                            : Icons.nights_stay_outlined,
                        size: 20,
                        color: p.primary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                decoration: BoxDecoration(
                  color: p.bgElevated,
                  borderRadius: BorderRadius.circular(28),
                  border: Border.all(
                    color: _focusNode.hasFocus ? p.primary : p.border,
                    width: _focusNode.hasFocus ? 1.5 : 1,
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
                child: Row(
                  children: [
                    IconButton(
                      onPressed: _pasteFromClipboard,
                      icon: Icon(Icons.add_rounded, size: 24, color: p.primary),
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
                          hintStyle: TextStyle(fontSize: 14.5, color: p.muted),
                          border: InputBorder.none,
                          isDense: true,
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    GestureDetector(
                      onTap: hasText && !c.isSavingLink ? _submitLink : null,
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        width: hasText ? 40 : 12,
                        height: hasText ? 40 : 12,
                        margin: EdgeInsets.only(right: hasText ? 2 : 12),
                        decoration: BoxDecoration(
                          color: hasText ? p.primary : p.border,
                          shape: BoxShape.circle,
                        ),
                        child: hasText
                            ? (c.isSavingLink
                                ? const Padding(
                                    padding: EdgeInsets.all(10),
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Colors.white,
                                    ),
                                  )
                                : const Icon(
                                    Icons.arrow_upward_rounded,
                                    color: Colors.white,
                                    size: 20,
                                  ))
                            : null,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'Simpan ke',
                  style: TextStyle(fontSize: 14, color: p.muted),
                ),
                const SizedBox(width: 10),
                GestureDetector(
                  onTap: () => showDestinationPickerSheet(
                    context,
                    controller: c,
                  ),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 9),
                    decoration: BoxDecoration(
                      color: p.sageSoft,
                      borderRadius: BorderRadius.circular(22),
                      border: Border.all(color: p.sage.withValues(alpha: 0.4)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.folder_outlined, size: 17, color: p.sage),
                        const SizedBox(width: 7),
                        Text(
                          destName,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: p.ink,
                          ),
                        ),
                        const SizedBox(width: 4),
                        Icon(Icons.keyboard_arrow_down_rounded,
                            size: 18, color: p.ink),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
