import 'package:material_ui/material_ui.dart';
import 'package:sakulink/modals/bookmark_actions_sheet.dart';
import 'package:sakulink/modals/companion_studio_sheet.dart';
import 'package:sakulink/modals/create_collection_sheet.dart';
import 'package:sakulink/modals/data_dialogs.dart';
import 'package:sakulink/modals/filter_sort_sheet.dart';
import 'package:sakulink/models/app_models.dart';
import 'package:sakulink/state/app_controller.dart';
import 'package:sakulink/theme/app_theme.dart';
import 'package:sakulink/widgets/bookmark_card.dart';
import 'package:sakulink/widgets/companion_painter.dart';
import 'package:sakulink/widgets/editorial_header.dart';
import 'package:sakulink/widgets/interactive_companion.dart';

class SavedScreen extends StatefulWidget {
  final AppController controller;

  const SavedScreen({super.key, required this.controller});

  @override
  State<SavedScreen> createState() => _SavedScreenState();
}

class _SavedScreenState extends State<SavedScreen> {
  final _searchCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _searchCtrl.text = widget.controller.query.search;
    widget.controller.addListener(_syncSearchFromController);
  }

  @override
  void didUpdateWidget(covariant SavedScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.controller != oldWidget.controller) {
      oldWidget.controller.removeListener(_syncSearchFromController);
      widget.controller.addListener(_syncSearchFromController);
      _syncSearchFromController();
    }
  }

  void _syncSearchFromController() {
    final target = widget.controller.query.search;
    if (_searchCtrl.text != target) {
      _searchCtrl.value = TextEditingValue(
        text: target,
        selection: TextSelection.collapsed(offset: target.length),
      );
    }
  }

  @override
  void dispose() {
    widget.controller.removeListener(_syncSearchFromController);
    _searchCtrl.dispose();
    super.dispose();
  }

  String _headingTitle(AppController c) {
    final q = c.query;
    if (q.scope == 'trash') return 'Sampah';
    if (q.scope == 'archived') return 'Arsip';
    if (q.scope == 'today') return 'Disimpan hari ini';
    if (q.scope == 'inbox') return 'Masuk';
    if (q.collectionId != null) {
      return c.collectionNameForId(q.collectionId);
    }
    if (q.status == 'unread') return 'Belum dibaca';
    if (q.status == 'favorite') return 'Favorit';
    return 'Rak temuanmu';
  }

  String _sortLabel(String sort) {
    switch (sort) {
      case 'oldest':
        return 'Terlama';
      case 'title_asc':
        return 'Judul A-Z';
      case 'domain_asc':
        return 'Domain A-Z';
      case 'newest':
      default:
        return 'Terbaru';
    }
  }

  bool _hasActiveFilters(BookmarkQuery q) {
    return q.scope != 'all' ||
        q.collectionId != null ||
        q.status != 'all' ||
        q.sort != 'newest';
  }

  String _dateBucketLabel(int createdAtMs) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final dt = DateTime.fromMillisecondsSinceEpoch(createdAtMs);
    final day = DateTime(dt.year, dt.month, dt.day);
    final diff = today.difference(day).inDays;
    if (diff == 0) return 'Hari ini';
    if (diff == 1) return 'Kemarin';
    const months = [
      'Januari',
      'Februari',
      'Maret',
      'April',
      'Mei',
      'Juni',
      'Juli',
      'Agustus',
      'September',
      'Oktober',
      'November',
      'Desember',
    ];
    return '${dt.day} ${months[dt.month - 1]}';
  }

  Future<void> _onCollectionLongPress(CollectionFolder col) async {
    final p = SakuPalette.of(context);
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        decoration: BoxDecoration(
          color: p.bg,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(22, 16, 22, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(col.name, style: SakuTheme.serif(ctx, size: 22)),
                const SizedBox(height: 12),
                ListTile(
                  leading: Icon(Icons.auto_fix_high_rounded, color: p.primary),
                  title: const Text('Ubah penjaga koleksi'),
                  onTap: () async {
                    final nav = Navigator.of(ctx);
                    nav.pop();
                    final updated = await showCompanionStudioSheet(
                      context,
                      controller: widget.controller,
                      initial: col.guardian,
                      title: 'Penjaga ${col.name}',
                      confirmLabel: 'Simpan penjaga',
                    );
                    if (updated != null) {
                      widget.controller.saveCompanion(
                        updated,
                        target: 'collection',
                        collectionId: col.id,
                      );
                    }
                  },
                ),
                ListTile(
                  leading: Icon(Icons.delete_outline_rounded, color: p.danger),
                  title: Text(
                    'Hapus koleksi',
                    style: TextStyle(color: p.danger),
                  ),
                  subtitle: const Text(
                    'Bookmark di dalamnya dipindahkan ke Masuk',
                  ),
                  onTap: () {
                    Navigator.of(ctx).pop();
                    widget.controller.deleteCollection(col.id);
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    final p = SakuPalette.of(context);
    final q = c.query;
    final isTrash = q.scope == 'trash';
    final isArchive = q.scope == 'archived';
    final items = c.bookmarks;
    final mainCollections =
        c.collections.where((col) => col.parentId == null).toList();
    final selectedCol = q.collectionId == null
        ? null
        : c.collections.where((col) => col.id == q.collectionId).firstOrNull;
    final activeParentId =
        selectedCol == null ? null : (selectedCol.parentId ?? selectedCol.id);
    final activeSubfolders = activeParentId == null
        ? <CollectionFolder>[]
        : c.collections
            .where((col) => col.parentId == activeParentId)
            .toList();

    final grouped = <String, List<Bookmark>>{};
    for (final bm in items) {
      final bucket = _dateBucketLabel(bm.createdAt);
      grouped.putIfAbsent(bucket, () => []).add(bm);
    }

    return Stack(
      children: [
        CustomScrollView(
          slivers: [
            const SliverToBoxAdapter(child: EditorialHeader()),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 14, 24, 16),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        _headingTitle(c),
                        style: SakuTheme.serif(context, size: 32),
                      ),
                    ),
                    InteractiveCompanion(
                      controller: c,
                      size: 54,
                      showPocketShadow: false,
                    ),
                    const SizedBox(width: 10),
                    Semantics(
                      container: true,
                      button: true,
                      label: 'Tambah tautan baru',
                      child: GestureDetector(
                        onTap: c.jumpToHomeForNewLink,
                        child: Container(
                          width: 46,
                          height: 46,
                          decoration: BoxDecoration(
                            color: p.card,
                            shape: BoxShape.circle,
                            border: Border.all(color: p.border),
                          ),
                          child: Icon(Icons.add_rounded, color: p.primary, size: 24),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 22),
                child: Row(
                  children: [
                    Expanded(
                      child: Container(
                        height: 52,
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        decoration: BoxDecoration(
                          color: p.bgElevated,
                          borderRadius: BorderRadius.circular(28),
                          border: Border.all(color: p.border),
                        ),
                        child: Row(
                          children: [
                            Icon(Icons.search_rounded, color: p.muted, size: 22),
                            const SizedBox(width: 10),
                            Expanded(
                              child: TextField(
                                controller: _searchCtrl,
                                onChanged: (val) => c.updateQuery(search: val),
                                style: TextStyle(fontSize: 15, color: p.ink),
                                decoration: InputDecoration(
                                  hintText: isTrash
                                      ? 'Cari di Sampah...'
                                      : 'Cari temuanmu...',
                                  hintStyle:
                                      TextStyle(fontSize: 15, color: p.muted),
                                  border: InputBorder.none,
                                  isDense: true,
                                ),
                              ),
                            ),
                            if (_searchCtrl.text.isNotEmpty)
                              Semantics(
                                container: true,
                                button: true,
                                label: 'Hapus pencarian',
                                child: GestureDetector(
                                  onTap: () {
                                    _searchCtrl.clear();
                                    c.updateQuery(search: '');
                                  },
                                  child: Icon(Icons.close_rounded,
                                      color: p.muted, size: 20),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Semantics(
                      container: true,
                      button: true,
                      label: 'Filter dan urutan',
                      child: GestureDetector(
                        onTap: () => showFilterSortSheet(context, controller: c),
                        child: Stack(
                          clipBehavior: Clip.none,
                          children: [
                            Container(
                              width: 52,
                              height: 52,
                              decoration: BoxDecoration(
                                color: _hasActiveFilters(q)
                                    ? p.sageSoft
                                    : p.card,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: _hasActiveFilters(q)
                                      ? p.sage
                                      : p.border,
                                ),
                              ),
                              child: Icon(Icons.tune_rounded,
                                  color: p.ink, size: 22),
                            ),
                            if (_hasActiveFilters(q))
                              Positioned(
                                right: 4,
                                top: 4,
                                child: Container(
                                  width: 10,
                                  height: 10,
                                  decoration: BoxDecoration(
                                    color: p.primary,
                                    shape: BoxShape.circle,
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
            ),
            if (!isTrash && !isArchive)
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(22, 12, 22, 0),
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        for (final chip in const [
                          ('all', 'Semua'),
                          ('unread', 'Belum dibaca'),
                          ('read', 'Dibaca'),
                          ('favorite', 'Favorit'),
                        ])
                          Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: GestureDetector(
                              onTap: () => c.updateQuery(status: chip.$1),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 180),
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 14, vertical: 7),
                                decoration: BoxDecoration(
                                  color: q.status == chip.$1
                                      ? p.primarySoft
                                      : p.card,
                                  borderRadius: BorderRadius.circular(18),
                                  border: Border.all(
                                    color: q.status == chip.$1
                                        ? p.primary
                                        : p.border,
                                  ),
                                ),
                                child: Text(
                                  chip.$2,
                                  style: TextStyle(
                                    fontSize: 12.5,
                                    fontWeight: q.status == chip.$1
                                        ? FontWeight.w700
                                        : FontWeight.w500,
                                    color: q.status == chip.$1
                                        ? p.primary
                                        : p.muted,
                                  ),
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            if (isTrash)
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(22, 20, 22, 10),
                  child: Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: p.card,
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: p.border),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        GestureDetector(
                          onTap: c.resetFilters,
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.chevron_left_rounded,
                                  size: 20, color: p.ink),
                              const SizedBox(width: 4),
                              Text(
                                'Kembali ke temuan',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: p.ink,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 14),
                        Text(
                          'Dapat dipulihkan selama 30 hari. Salinan kedaluwarsa dibersihkan otomatis oleh mesin penyimpanan lokal.',
                          style: TextStyle(
                              fontSize: 13.5, color: p.muted, height: 1.4),
                        ),
                        const SizedBox(height: 14),
                        GestureDetector(
                          onTap: c.stats.trashCount == 0
                              ? null
                              : () => showEmptyTrashDialog(
                                    context,
                                    controller: c,
                                  ),
                          child: Text(
                            'Kosongkan Sampah',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: c.stats.trashCount == 0
                                  ? p.muted.withValues(alpha: 0.5)
                                  : p.danger,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              )
            else if (isArchive)
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(22, 20, 22, 10),
                  child: Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: p.card,
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: p.border),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        GestureDetector(
                          onTap: c.resetFilters,
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.chevron_left_rounded,
                                  size: 20, color: p.ink),
                              const SizedBox(width: 4),
                              Text(
                                'Kembali ke temuan',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: p.ink,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          'Temuan yang kamu arsipkan tetap tersimpan aman di sini.',
                          style: TextStyle(fontSize: 13.5, color: p.muted),
                        ),
                      ],
                    ),
                  ),
                ),
              )
            else ...[
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(24, 24, 24, 6),
                  child: Text(
                    'KOLEKSI',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 1.8,
                      color: p.muted,
                    ),
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: SizedBox(
                  height: 148,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.fromLTRB(22, 26, 22, 8),
                    children: [
                      _CollectionShelfCard(
                        title: 'Semua',
                        count: c.stats.totalSaved,
                        companion: c.companion.current,
                        interactiveController: c,
                        selected: q.scope == 'all' && q.collectionId == null,
                        onTap: () => c.updateQuery(
                          scope: 'all',
                          collectionId: () => null,
                        ),
                      ),
                      const SizedBox(width: 12),
                      _CollectionShelfCard(
                        title: 'Masuk',
                        count: c.stats.inboxCount,
                        companion: c.companion.inboxGuardian,
                        selected: q.scope == 'inbox',
                        onTap: () => c.updateQuery(
                          scope: 'inbox',
                          collectionId: () => null,
                        ),
                      ),
                      for (final col in mainCollections) ...[
                        const SizedBox(width: 12),
                        _CollectionShelfCard(
                          title: col.name,
                          count: col.itemCount,
                          companion: col.guardian,
                          selected: activeParentId == col.id,
                          onTap: () => c.updateQuery(
                            scope: 'all',
                            collectionId: () => col.id,
                          ),
                          onLongPress: () => _onCollectionLongPress(col),
                        ),
                      ],
                      const SizedBox(width: 12),
                      GestureDetector(
                        onTap: () =>
                            showCreateCollectionSheet(context, controller: c),
                        child: Container(
                          width: 96,
                          decoration: BoxDecoration(
                            color: p.card.withValues(alpha: 0.5),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: p.muted.withValues(alpha: 0.45),
                              width: 1.2,
                            ),
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.add_rounded,
                                  size: 26, color: p.primary),
                              const SizedBox(height: 6),
                              Text(
                                'Baru',
                                style: TextStyle(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w600,
                                  color: p.muted,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              if (activeSubfolders.isNotEmpty)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(22, 6, 22, 4),
                    child: Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: [
                        for (final sub in activeSubfolders)
                          Builder(
                            builder: (_) {
                              final isSubSelected = q.collectionId == sub.id;
                              return ActionChip(
                                avatar: CompanionWidget(
                                  config: sub.guardian,
                                  size: 20,
                                  showPocketShadow: false,
                                ),
                                label: Text(
                                  '${sub.name} (${sub.itemCount})',
                                  style: TextStyle(
                                    fontWeight: isSubSelected
                                        ? FontWeight.w700
                                        : FontWeight.w500,
                                    color: isSubSelected ? p.primary : p.ink,
                                  ),
                                ),
                                backgroundColor:
                                    isSubSelected ? p.primarySoft : p.sageSoft,
                                side: BorderSide(
                                  color: isSubSelected ? p.primary : p.border,
                                ),
                                onPressed: () => c.updateQuery(
                                  scope: 'all',
                                  collectionId: () =>
                                      isSubSelected ? activeParentId : sub.id,
                                ),
                              );
                            },
                          ),
                      ],
                    ),
                  ),
                ),
            ],
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 16, 24, 10),
                child: LayoutBuilder(
                  builder: (context, constraints) => FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        minWidth: constraints.maxWidth,
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            q.search.isNotEmpty || _hasActiveFilters(q)
                                ? '${items.length} link ditemukan'
                                : '${items.length} link',
                            maxLines: 1,
                            style: TextStyle(fontSize: 13.5, color: p.muted),
                          ),
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const SizedBox(width: 12),
                              if (items.isNotEmpty) ...[
                                GestureDetector(
                                  onTap: c.toggleSelectionMode,
                                  child: Text(
                                    c.isSelecting ? 'Batal' : 'Pilih',
                                    style: TextStyle(
                                      fontSize: 13.5,
                                      fontWeight: FontWeight.w700,
                                      color: c.isSelecting ? p.primary : p.ink,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                              ],
                              if (!isTrash) ...[
                                GestureDetector(
                                  onTap: () =>
                                      c.jumpToSavedFilter(scope: 'trash'),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(Icons.delete_outline_rounded,
                                          size: 17, color: p.muted),
                                      const SizedBox(width: 4),
                                      Text(
                                        'Sampah · ${c.stats.trashCount}',
                                        style: TextStyle(
                                            fontSize: 13.5, color: p.muted),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 12),
                              ],
                              GestureDetector(
                                onTap: () =>
                                    showFilterSortSheet(context, controller: c),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      _sortLabel(q.sort),
                                      style: TextStyle(
                                        fontSize: 13.5,
                                        fontWeight: FontWeight.w500,
                                        color: p.ink,
                                      ),
                                    ),
                                    const SizedBox(width: 2),
                                    Icon(Icons.keyboard_arrow_down_rounded,
                                        size: 18, color: p.ink),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
            if (items.isEmpty)
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(32, 10, 32, 24),
                  child: Column(
                    children: [
                      InteractiveCompanion(
                        controller: c,
                        size: 92,
                        showSpeechCaption: true,
                      ),
                      const SizedBox(height: 10),
                      Text(
                        isTrash
                            ? 'Sampah masih bersih.'
                            : 'Belum ada temuan di sini.',
                        textAlign: TextAlign.center,
                        style: SakuTheme.serif(context, size: 22),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        isTrash
                            ? 'Link yang kamu hapus akan muncul di sini selama 30 hari.'
                            : 'Tempel tautan di Home untuk menyimpannya ke rak temuanmu.',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 13.5, color: p.muted),
                      ),
                    ],
                  ),
                ),
              )
            else
              SliverPadding(
                padding: EdgeInsets.fromLTRB(
                    22, 4, 22, c.isSelecting ? 148 : 24),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (ctx, idx) {
                      final entries = grouped.entries.toList();
                      final entry = entries[idx];
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding: const EdgeInsets.only(top: 10, bottom: 12),
                            child: Row(
                              children: [
                                Text(
                                  '${entry.key}   ${entry.value.length}',
                                  style: TextStyle(
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w600,
                                    color: p.muted,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Divider(color: p.border, height: 1),
                                ),
                              ],
                            ),
                          ),
                          for (final bm in entry.value) ...[
                            BookmarkCard(
                              bookmark: bm,
                              collectionName:
                                  c.collectionNameForId(bm.collectionId),
                              isSelecting: c.isSelecting,
                              isSelected: c.selectedIds.contains(bm.id),
                              onTap: () {
                                if (c.isSelecting) {
                                  c.toggleBookmarkSelected(bm.id);
                                } else {
                                  c.platform.openUrl(bm.url);
                                }
                              },
                              onOpenLink: () => c.platform.openUrl(bm.url),
                              onToggleFavorite: () => c.toggleFavorite(bm),
                              onOpenMenu: () => showBookmarkActionsSheet(
                                context,
                                controller: c,
                                bookmark: bm,
                              ),
                            ),
                            const SizedBox(height: 12),
                          ],
                        ],
                      );
                    },
                    childCount: grouped.length,
                  ),
                ),
              ),
          ],
        ),
        if (c.isSelecting)
          Positioned(
            left: 16,
            right: 16,
            bottom: 12,
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: p.bgElevated,
                borderRadius: BorderRadius.circular(28),
                border: Border.all(color: p.border),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black
                        .withValues(alpha: p.isDark ? 0.45 : 0.14),
                    blurRadius: 24,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  LayoutBuilder(
                    builder: (context, constraints) => FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: ConstrainedBox(
                        constraints: BoxConstraints(
                          minWidth: constraints.maxWidth,
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              '${c.selectedIds.length} dipilih',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                color: p.ink,
                              ),
                            ),
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const SizedBox(width: 12),
                                GestureDetector(
                                  onTap: c.clearSelection,
                                  child: Text(
                                    'Batal pilih semua',
                                    style: TextStyle(
                                      fontSize: 13.5,
                                      color: p.muted,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 14),
                                GestureDetector(
                                  onTap: c.toggleSelectionMode,
                                  child: Text(
                                    'Selesai',
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w700,
                                      color: p.primary,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      if (!isTrash) ...[
                        Expanded(
                          child: _BatchBtn(
                            icon: Icons.folder_outlined,
                            label: 'Pindahkan',
                            onTap: c.selectedIds.isEmpty
                                ? null
                                : () async {
                                    final picked =
                                        await showMoveCollectionDialog(
                                      context,
                                      controller: c,
                                    );
                                    if (picked.$1) {
                                      c.runBatchAction(
                                        'move',
                                        collectionId: picked.$2,
                                      );
                                    }
                                  },
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _BatchBtn(
                            icon: Icons.inventory_2_outlined,
                            label: isArchive ? 'Keluarkan' : 'Arsipkan',
                            onTap: c.selectedIds.isEmpty
                                ? null
                                : () => c.runBatchAction(
                                      isArchive ? 'unarchive' : 'archive',
                                    ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _BatchBtn(
                            icon: Icons.delete_outline_rounded,
                            label: 'Sampah',
                            danger: true,
                            onTap: c.selectedIds.isEmpty
                                ? null
                                : () => c.runBatchAction('trash'),
                          ),
                        ),
                      ] else ...[
                        Expanded(
                          child: _BatchBtn(
                            icon: Icons.restore_from_trash_rounded,
                            label: 'Pulihkan',
                            onTap: c.selectedIds.isEmpty
                                ? null
                                : () => c.runBatchAction('restore'),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _BatchBtn(
                            icon: Icons.delete_forever_rounded,
                            label: 'Hapus',
                            danger: true,
                            onTap: c.selectedIds.isEmpty
                                ? null
                                : () => c.runBatchAction('delete_forever'),
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class _CollectionShelfCard extends StatelessWidget {
  final String title;
  final int count;
  final CompanionConfig companion;
  final AppController? interactiveController;
  final bool selected;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;

  const _CollectionShelfCard({
    required this.title,
    required this.count,
    required this.companion,
    this.interactiveController,
    required this.selected,
    required this.onTap,
    this.onLongPress,
  });

  @override
  Widget build(BuildContext context) {
    final p = SakuPalette.of(context);
    return GestureDetector(
      onTap: onTap,
      onLongPress: onLongPress,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            width: 132,
            padding: const EdgeInsets.fromLTRB(14, 24, 14, 12),
            decoration: BoxDecoration(
              color: p.bgElevated,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(
                color: selected ? p.primary : p.border,
                width: selected ? 2 : 1,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black
                      .withValues(alpha: p.isDark ? 0.25 : 0.05),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: p.ink,
                  ),
                ),
                Row(
                  children: [
                    Icon(Icons.link_rounded, size: 15, color: p.muted),
                    const SizedBox(width: 5),
                    Text(
                      '$count',
                      style: TextStyle(fontSize: 13.5, color: p.muted),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Positioned(
            right: 8,
            top: -26,
            child: interactiveController != null
                ? InteractiveCompanion(
                    controller: interactiveController!,
                    size: 52,
                    showPocketShadow: false,
                    peeking: true,
                    showStatusBadge: false,
                  )
                : CompanionWidget(
                    config: companion,
                    size: 52,
                    showPocketShadow: false,
                    peeking: true,
                  ),
          ),
        ],
      ),
    );
  }
}

class _BatchBtn extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool danger;
  final VoidCallback? onTap;

  const _BatchBtn({
    required this.icon,
    required this.label,
    this.danger = false,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final p = SakuPalette.of(context);
    final fg = danger ? p.danger : p.ink;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: p.card,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Column(
          children: [
            Icon(icon, size: 22, color: fg),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: fg,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
