import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:sakulink/l10n/app_strings.dart';
import 'package:sakulink/modals/bookmark_actions_sheet.dart';
import 'package:sakulink/models/app_models.dart';
import 'package:sakulink/state/app_controller.dart';
import 'package:sakulink/theme/app_theme.dart';

Future<void> showRecentFindingsSheet(
  BuildContext context, {
  required AppController controller,
}) {
  return showGeneralDialog<void>(
    context: context,
    barrierDismissible: true,
    barrierLabel: controller.tr.dismissFindingsLabel,
    barrierColor: Colors.black.withValues(alpha: 0.72),
    transitionDuration: const Duration(milliseconds: 240),
    pageBuilder: (ctx, _, _) => _FannedPocketDeckOverlay(controller: controller),
    transitionBuilder: (ctx, anim, _, child) {
      final curve = CurvedAnimation(parent: anim, curve: Curves.easeOutCubic);
      return FadeTransition(
        opacity: curve,
        child: ScaleTransition(
          scale: Tween<double>(begin: 0.94, end: 1.0).animate(curve),
          child: child,
        ),
      );
    },
  );
}

class _FannedPocketDeckOverlay extends StatefulWidget {
  final AppController controller;

  const _FannedPocketDeckOverlay({required this.controller});

  @override
  State<_FannedPocketDeckOverlay> createState() =>
      _FannedPocketDeckOverlayState();
}

class _FannedPocketDeckOverlayState extends State<_FannedPocketDeckOverlay> {
  final PageController _pageCtrl = PageController();
  int _pageIndex = 0;

  @override
  void dispose() {
    _pageCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = SakuPalette.of(context);
    final compact = MediaQuery.sizeOf(context).height < 500;
    return AnimatedBuilder(
      animation: widget.controller,
      builder: (context, _) {
        final tr = widget.controller.tr;
        final todayList = widget.controller.todayBookmarks;
        final items = todayList.isNotEmpty
            ? todayList
            : widget.controller.recentBookmarks;
        final titleLabel =
            todayList.isNotEmpty ? tr.deckTodayTitle : tr.deckPocketTitle;
        final pageCount = items.isEmpty ? 1 : (items.length / 2).ceil();
        final currentPage = _pageIndex.clamp(0, pageCount - 1);
        final startIdx = currentPage * 2 + 1;
        final endIdx = ((currentPage + 1) * 2).clamp(0, items.length);

        return Material(
          type: MaterialType.transparency,
          child: SafeArea(
            child: Column(
              children: [
                const Spacer(),
                if (items.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 28),
                    child: GestureDetector(
                      onTap: () {},
                      child: Container(
                        padding: const EdgeInsets.all(26),
                        decoration: BoxDecoration(
                          color: p.bg,
                          borderRadius: BorderRadius.circular(28),
                          border: Border.all(color: p.border),
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.bookmarks_outlined,
                                size: 38, color: p.primary),
                            const SizedBox(height: 12),
                            Text(
                              tr.emptyPocketTitle,
                              style: SakuTheme.serif(context, size: 22),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              tr.emptyPocketBody,
                              textAlign: TextAlign.center,
                              style: TextStyle(fontSize: 13.5, color: p.muted),
                            ),
                          ],
                        ),
                      ),
                    ),
                  )
                else
                  SizedBox(
                    height: compact ? 220 : 256,
                    child: PageView.builder(
                      controller: _pageCtrl,
                      itemCount: pageCount,
                      onPageChanged: (idx) => setState(() => _pageIndex = idx),
                      itemBuilder: (ctx, page) {
                        final leftBm = items[page * 2];
                        final hasRight = page * 2 + 1 < items.length;
                        final rightBm = hasRight ? items[page * 2 + 1] : null;
                        return LayoutBuilder(
                          builder: (context, constraints) {
                            const horizontalPadding = 36.0;
                            const gap = 8.0;
                            final available =
                                constraints.maxWidth - horizontalPadding;
                            final cardWidth = hasRight
                                ? math.min(
                                    158.0,
                                    math.max(96.0, (available - gap) / 2),
                                  )
                                : math.min(
                                    158.0,
                                    math.max(120.0, available),
                                  );
                            return Center(
                              child: Padding(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 18),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Transform.rotate(
                                      angle: hasRight ? -0.035 : 0.0,
                                      child: _PocketDeckCard(
                                        width: cardWidth,
                                        bookmark: leftBm,
                                        strings: tr,
                                        onTapCard: () {
                                          Navigator.of(context).pop();
                                          showBookmarkActionsSheet(
                                            context,
                                            controller: widget.controller,
                                            bookmark: leftBm,
                                          );
                                        },
                                        onToggleFav: () => widget.controller
                                            .toggleFavorite(leftBm),
                                        onToggleRead: () => widget.controller
                                            .toggleRead(leftBm),
                                      ),
                                    ),
                                    if (rightBm != null) ...[
                                      const SizedBox(width: gap),
                                      Transform.rotate(
                                        angle: 0.035,
                                        child: _PocketDeckCard(
                                          width: cardWidth,
                                          bookmark: rightBm,
                                          strings: tr,
                                          onTapCard: () {
                                            Navigator.of(context).pop();
                                            showBookmarkActionsSheet(
                                              context,
                                              controller: widget.controller,
                                              bookmark: rightBm,
                                            );
                                          },
                                          onToggleFav: () => widget.controller
                                              .toggleFavorite(rightBm),
                                          onToggleRead: () => widget.controller
                                              .toggleRead(rightBm),
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                            );
                          },
                        );
                      },
                    ),
                  ),
                SizedBox(height: compact ? 8 : 18),
                if (items.length > 2)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          for (var i = 0; i < pageCount; i++)
                            AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              width: currentPage == i ? 18 : 7,
                              height: 7,
                              margin: const EdgeInsets.symmetric(horizontal: 3),
                              decoration: BoxDecoration(
                                color: currentPage == i
                                    ? p.primary
                                    : Colors.white.withValues(alpha: 0.4),
                                borderRadius: BorderRadius.circular(4),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                const Spacer(),
                GestureDetector(
                  onTap: () {},
                  child: Container(
                    margin: const EdgeInsets.fromLTRB(16, 0, 16, 18),
                  padding: const EdgeInsets.fromLTRB(20, 16, 16, 16),
                  decoration: BoxDecoration(
                    color: p.isDark
                        ? const Color(0xFF23272B).withValues(alpha: 0.96)
                        : const Color(0xFF2D2722).withValues(alpha: 0.95),
                    borderRadius: BorderRadius.circular(28),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.14),
                    ),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              titleLabel,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              items.isEmpty
                                  ? tr.emptyCountLabel
                                  : tr.deckRangeLabel(
                                      startIdx, endIdx, items.length),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 13,
                                color: Colors.white.withValues(alpha: 0.72),
                              ),
                            ),
                          ],
                        ),
                      ),
                      TextButton.icon(
                        onPressed: () {
                          Navigator.of(context).pop();
                          widget.controller.setTab(1);
                        },
                        icon: const Icon(
                          Icons.north_east_rounded,
                          size: 16,
                          color: Color(0xFFE79575),
                        ),
                        label: Text(
                          tr.deckShelfShortcut,
                          style: const TextStyle(
                            color: Color(0xFFE79575),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      const SizedBox(width: 4),
                      Semantics(
                        container: true,
                        button: true,
                        label: tr.dismissFindingsLabel,
                        child: GestureDetector(
                          onTap: () => Navigator.of(context).pop(),
                          child: Container(
                            width: 38,
                            height: 38,
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.12),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.close_rounded,
                              color: Colors.white,
                              size: 20,
                            ),
                          ),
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
      },
    );
  }
}

class _PocketDeckCard extends StatelessWidget {
  final double width;
  final Bookmark bookmark;
  final AppStrings strings;
  final VoidCallback onTapCard;
  final VoidCallback onToggleFav;
  final VoidCallback onToggleRead;

  const _PocketDeckCard({
    this.width = 158,
    required this.bookmark,
    required this.strings,
    required this.onTapCard,
    required this.onToggleFav,
    required this.onToggleRead,
  });

  @override
  Widget build(BuildContext context) {
    final p = SakuPalette.of(context);
    return GestureDetector(
      onTap: onTapCard,
      child: Container(
        width: width,
        height: 214,
        padding: const EdgeInsets.fromLTRB(14, 14, 14, 12),
        decoration: BoxDecoration(
          color: const Color(0xFFF6EFE5),
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: const Color(0xFFDFD3C3)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.28),
              blurRadius: 18,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Semantics(
                  container: true,
                  button: true,
                  label: bookmark.isFavorite
                      ? strings.removeFavoriteLabel
                      : strings.markFavoriteLabel,
                  child: GestureDetector(
                    onTap: onToggleFav,
                    child: Icon(
                      bookmark.isFavorite
                          ? Icons.favorite_rounded
                          : Icons.favorite_border_rounded,
                      size: 20,
                      color: bookmark.isFavorite
                          ? p.primary
                          : const Color(0xFF4B433C),
                    ),
                  ),
                ),
                const Spacer(),
                Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: bookmark.isRead ? p.sage : p.primary,
                    shape: BoxShape.circle,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              bookmark.domain,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 12,
                color: Color(0xFF6B6158),
              ),
            ),
            const SizedBox(height: 6),
            Expanded(
              child: Text(
                bookmark.title,
                maxLines: 4,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontFamily: 'serif',
                  fontSize: 17,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF231E1A),
                  height: 1.2,
                ),
              ),
            ),
            const SizedBox(height: 8),
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                SizedBox(
                  width: 24,
                  child: Column(
                    children: [
                      Container(height: 2, color: const Color(0xFFD5C8B8)),
                      const SizedBox(height: 3),
                      Container(height: 2, color: const Color(0xFFD5C8B8)),
                      const SizedBox(height: 3),
                      Container(height: 2, color: const Color(0xFFD5C8B8)),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: GestureDetector(
                    onTap: onToggleRead,
                    child: Text(
                      bookmark.isRead ? strings.alreadyReadLabel : strings.forLater,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                        color: bookmark.isRead
                            ? p.sage
                            : const Color(0xFF6B6158),
                      ),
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
