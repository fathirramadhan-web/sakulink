import 'package:material_ui/material_ui.dart';
import 'package:sakulink/modals/bookmark_actions_sheet.dart';
import 'package:sakulink/models/app_models.dart';
import 'package:sakulink/state/app_controller.dart';
import 'package:sakulink/theme/app_theme.dart';
import 'package:sakulink/widgets/bookmark_card.dart';

Future<void> showDuplicateShowcaseSheet(
  BuildContext context, {
  required AppController controller,
  required Bookmark bookmark,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) => _DuplicateShowcaseSheet(
      controller: controller,
      bookmark: bookmark,
    ),
  );
}

class _DuplicateShowcaseSheet extends StatelessWidget {
  final AppController controller;
  final Bookmark bookmark;

  const _DuplicateShowcaseSheet({
    required this.controller,
    required this.bookmark,
  });

  @override
  Widget build(BuildContext context) {
    final p = SakuPalette.of(context);
    final tr = controller.tr;
    return ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * 0.90,
      ),
      child: Material(
        color: p.bg,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
        clipBehavior: Clip.antiAlias,
        child: SafeArea(
          top: false,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(22, 12, 22, 22),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: p.border,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Flexible(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(
                          color: p.primarySoft,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.bookmarks_rounded,
                                size: 15, color: p.primary),
                            const SizedBox(width: 6),
                            Flexible(
                              child: Text(
                                tr.duplicateBadge,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: p.primary,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Semantics(
                      container: true,
                      button: true,
                      label: tr.close,
                      child: GestureDetector(
                        onTap: () => Navigator.of(context).pop(),
                        child: Container(
                          width: 38,
                          height: 38,
                          decoration: BoxDecoration(
                            color: p.card,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(Icons.close_rounded, color: p.ink),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  tr.duplicateSub,
                  style: TextStyle(fontSize: 13.5, color: p.muted),
                ),
                const SizedBox(height: 14),
                AnimatedBuilder(
                  animation: controller,
                  builder: (context, _) {
                    final latest = controller.bookmarkById(
                          bookmark.id,
                          isArchived: bookmark.isArchived,
                        ) ??
                        bookmark;
                    return Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        BookmarkCard(
                          bookmark: latest,
                          collectionName:
                              controller.collectionNameForId(latest.collectionId),
                          strings: tr,
                          isSelecting: false,
                          isSelected: false,
                          onTap: () => controller.platform.openUrl(latest.url),
                          onOpenLink: () =>
                              controller.platform.openUrl(latest.url),
                          onToggleFavorite: () =>
                              controller.toggleFavorite(latest),
                          onOpenMenu: () {
                            Navigator.of(context).pop();
                            showBookmarkActionsSheet(
                              context,
                              controller: controller,
                              bookmark: latest,
                            );
                          },
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton.icon(
                                onPressed: () {
                                  Navigator.of(context).pop();
                                  controller.jumpToSavedFilter(
                                    scope:
                                        latest.isArchived ? 'archived' : 'all',
                                    collectionId: latest.collectionId,
                                  );
                                },
                                icon: Icon(Icons.bookmark_outline_rounded,
                                    size: 18, color: p.ink),
                                label: Text(
                                  tr.viewInShelf,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(color: p.ink),
                                ),
                                style: OutlinedButton.styleFrom(
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 14),
                                  side: BorderSide(color: p.border),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(22),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: ElevatedButton.icon(
                                onPressed: () {
                                  Navigator.of(context).pop();
                                  controller.platform.openUrl(latest.url);
                                },
                                icon: const Icon(Icons.north_east_rounded,
                                    size: 18),
                                label: Text(
                                  tr.openLink,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: p.primary,
                                  foregroundColor: Colors.white,
                                  elevation: 0,
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 14),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(22),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
