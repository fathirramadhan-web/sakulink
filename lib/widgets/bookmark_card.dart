import 'dart:io';
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:sakulink/l10n/app_strings.dart';
import 'package:sakulink/models/app_models.dart';
import 'package:sakulink/theme/app_theme.dart';

class BookmarkCard extends StatelessWidget {
  final Bookmark bookmark;
  final String collectionName;
  final AppStrings strings;
  final bool isSelecting;
  final bool isSelected;
  final VoidCallback onTap;
  final VoidCallback onOpenLink;
  final VoidCallback onToggleFavorite;
  final VoidCallback onOpenMenu;

  const BookmarkCard({
    super.key,
    required this.bookmark,
    required this.collectionName,
    this.strings = const AppStrings('id'),
    required this.isSelecting,
    required this.isSelected,
    required this.onTap,
    required this.onOpenLink,
    required this.onToggleFavorite,
    required this.onOpenMenu,
  });

  @override
  Widget build(BuildContext context) {
    final p = SakuPalette.of(context);
    final hasLocalImage = bookmark.cachedImagePath.isNotEmpty &&
        File(bookmark.cachedImagePath).existsSync();

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: p.bgElevated,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: isSelected ? p.primary : p.border,
            width: isSelected ? 2 : 1,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: p.isDark ? 0.24 : 0.05),
              blurRadius: 14,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _PreviewThumb(
                      localPath: hasLocalImage ? bookmark.cachedImagePath : null,
                      imageUrl: bookmark.imageUrl,
                      domain: bookmark.domain,
                      palette: p,
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            bookmark.title,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: p.ink,
                              height: 1.25,
                            ),
                          ),
                          if (bookmark.description.isNotEmpty) ...[
                            const SizedBox(height: 6),
                            Text(
                              bookmark.description,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 13.5,
                                color: p.muted,
                                height: 1.35,
                              ),
                            ),
                          ],
                          if (bookmark.note.isNotEmpty) ...[
                            const SizedBox(height: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: p.primarySoft,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                bookmark.note,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 12,
                                  color: p.primary,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ],
                          const SizedBox(height: 10),
                          GestureDetector(
                            onTap: isSelecting ? null : onOpenLink,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 7),
                              decoration: BoxDecoration(
                                color: p.card,
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(color: p.border),
                              ),
                              child: Row(
                                children: [
                                  Icon(Icons.link_rounded,
                                      size: 15, color: p.muted),
                                  const SizedBox(width: 6),
                                  Expanded(
                                    child: Text(
                                      bookmark.domain,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 12.5,
                                        color: p.ink,
                                      ),
                                    ),
                                  ),
                                  Icon(Icons.north_east_rounded,
                                      size: 15, color: p.muted),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final trailingReserved = isSelecting ? 10.0 : 82.0;
                    final maxPillWidth = math.max(
                      0.0,
                      (constraints.maxWidth - trailingReserved) * 0.52,
                    );
                    return Row(
                      children: [
                        ConstrainedBox(
                          constraints: BoxConstraints(maxWidth: maxPillWidth),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: p.sageSoft,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              collectionName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: p.sage,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            '${strings.shortDate(bookmark.createdAt)} · ${bookmark.isRead ? strings.readLabel : strings.unreadLabel}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(fontSize: 12, color: p.muted),
                          ),
                        ),
                        if (!isSelecting) ...[
                          Semantics(
                            container: true,
                            button: true,
                            label: bookmark.isFavorite
                                ? strings.removeFavoriteLabel
                                : strings.markFavoriteLabel,
                            child: GestureDetector(
                              onTap: onToggleFavorite,
                              child: Padding(
                                padding: const EdgeInsets.all(6),
                                child: Icon(
                                  bookmark.isFavorite
                                      ? Icons.star_rounded
                                      : Icons.star_border_rounded,
                                  size: 22,
                                  color: bookmark.isFavorite ? p.amber : p.muted,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 4),
                          Semantics(
                            container: true,
                            button: true,
                            label: strings.bookmarkMenuLabel,
                            child: GestureDetector(
                              onTap: onOpenMenu,
                              child: Padding(
                                padding: const EdgeInsets.all(6),
                                child: Icon(
                                  Icons.more_horiz_rounded,
                                  size: 22,
                                  color: p.muted,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ],
                    );
                  },
                ),
              ],
            ),
            if (isSelecting)
              Positioned(
                left: 6,
                top: 6,
                child: Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    color: isSelected ? p.primary : p.bgElevated,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: isSelected ? p.primary : p.muted,
                      width: 1.5,
                    ),
                  ),
                  child: isSelected
                      ? const Icon(Icons.check_rounded,
                          size: 18, color: Colors.white)
                      : null,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _PreviewThumb extends StatelessWidget {
  final String? localPath;
  final String imageUrl;
  final String domain;
  final SakuPalette palette;

  const _PreviewThumb({
    required this.localPath,
    required this.imageUrl,
    required this.domain,
    required this.palette,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(18),
      child: Container(
        width: 108,
        height: 108,
        color: palette.card,
        child: localPath != null
            ? Image.file(
                File(localPath!),
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => _fallback(),
              )
            : (imageUrl.isNotEmpty
                ? Image.network(
                    imageUrl,
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => _fallback(),
                  )
                : _fallback()),
      ),
    );
  }

  Widget _fallback() {
    final letter =
        domain.isNotEmpty ? domain[0].toUpperCase() : 'S';
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [palette.primarySoft, palette.sageSoft],
        ),
      ),
      child: Center(
        child: Text(
          letter,
          style: TextStyle(
            fontFamily: 'serif',
            fontSize: 34,
            fontWeight: FontWeight.w600,
            color: palette.primary,
          ),
        ),
      ),
    );
  }
}
