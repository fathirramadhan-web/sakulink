import 'package:material_ui/material_ui.dart';
import 'package:sakulink/models/app_models.dart';
import 'package:sakulink/state/app_controller.dart';
import 'package:sakulink/theme/app_theme.dart';

Future<void> showFilterSortSheet(
  BuildContext context, {
  required AppController controller,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) => _FilterSortSheet(controller: controller),
  );
}

class _FilterSortSheet extends StatefulWidget {
  final AppController controller;

  const _FilterSortSheet({required this.controller});

  @override
  State<_FilterSortSheet> createState() => _FilterSortSheetState();
}

class _FilterSortSheetState extends State<_FilterSortSheet> {
  late String _scope;
  late String? _collectionId;
  late String _status;
  late String _sort;
  late int _previewCount;

  @override
  void initState() {
    super.initState();
    final q = widget.controller.query;
    _scope = q.scope;
    _collectionId = q.collectionId;
    _status = q.status;
    _sort = q.sort;
    _previewCount = _computePreviewCount();
  }

  String get _scopeKey {
    if (_collectionId != null) return 'col:$_collectionId';
    return _scope;
  }

  void _setScopeKey(String key) {
    setState(() {
      if (key.startsWith('col:')) {
        _scope = 'all';
        _collectionId = key.substring(4);
      } else {
        _scope = key;
        _collectionId = null;
      }
      _previewCount = _computePreviewCount();
    });
  }

  int _computePreviewCount() {
    final q = BookmarkQuery(
      search: widget.controller.query.search,
      scope: _scope,
      collectionId: _collectionId,
      status: _status,
      sort: _sort,
    );
    return widget.controller.countBookmarksForQuery(q);
  }

  @override
  Widget build(BuildContext context) {
    final p = SakuPalette.of(context);
    final tr = widget.controller.tr;
    final stats = widget.controller.stats;
    final cols = CollectionFolder.flattenHierarchy(widget.controller.collections);

    return Container(
      decoration: BoxDecoration(
        color: p.bg,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
      ),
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
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          tr.filterEyebrow,
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 1.5,
                            color: p.muted,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          tr.filterSheetTitle,
                          style: SakuTheme.serif(context, size: 28),
                        ),
                      ],
                    ),
                  ),
                  Semantics(
                    container: true,
                    button: true,
                    label: tr.close,
                    child: GestureDetector(
                      onTap: () => Navigator.of(context).pop(),
                      child: Container(
                        width: 40,
                        height: 40,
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
              const SizedBox(height: 18),
              Text(
                tr.showLabel,
                style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w600,
                  color: p.muted,
                ),
              ),
              const SizedBox(height: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                decoration: BoxDecoration(
                  color: p.bgElevated,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: p.border),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: _scopeKey,
                    isExpanded: true,
                    dropdownColor: p.bgElevated,
                    items: [
                      DropdownMenuItem(
                        value: 'all',
                        child: Text(tr.allBookmarksCount(stats.totalSaved)),
                      ),
                      DropdownMenuItem(
                        value: 'inbox',
                        child: Text(tr.inboxFilterCount(stats.inboxCount)),
                      ),
                      DropdownMenuItem(
                        value: 'today',
                        child: Text(tr.todayFilterCount(stats.savedToday)),
                      ),
                      DropdownMenuItem(
                        value: 'archived',
                        child: Text(tr.archiveFilterCount(stats.archivedCount)),
                      ),
                      DropdownMenuItem(
                        value: 'trash',
                        child: Text(tr.trashFilterCount(stats.trashCount)),
                      ),
                      for (final c in cols)
                        DropdownMenuItem(
                          value: 'col:${c.id}',
                          child: Text(
                            '${c.parentId != null ? '  └ ' : ''}${c.name} (${c.itemCount})',
                          ),
                        ),
                    ],
                    onChanged: (v) {
                      if (v != null) _setScopeKey(v);
                    },
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Text(
                tr.findStatusLabel,
                style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w600,
                  color: p.muted,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final item in [
                    ('all', tr.all),
                    ('unread', tr.unreadLabel),
                    ('read', tr.readLabel),
                    ('favorite', tr.favoritesLabel),
                  ])
                    ChoiceChip(
                      label: Text(item.$2),
                      selected: _status == item.$1,
                      selectedColor: p.sageSoft,
                      backgroundColor: p.bgElevated,
                      side: BorderSide(
                        color: _status == item.$1 ? p.sage : p.border,
                      ),
                      labelStyle: TextStyle(
                        color: _status == item.$1 ? p.ink : p.muted,
                        fontWeight: FontWeight.w600,
                      ),
                      onSelected: (_) => setState(() {
                        _status = item.$1;
                        _previewCount = _computePreviewCount();
                      }),
                    ),
                ],
              ),
              const SizedBox(height: 18),
              Text(
                tr.sortLabelHeading,
                style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w600,
                  color: p.muted,
                ),
              ),
              const SizedBox(height: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                decoration: BoxDecoration(
                  color: p.bgElevated,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: p.border),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: _sort,
                    isExpanded: true,
                    dropdownColor: p.bgElevated,
                    items: [
                      DropdownMenuItem(
                        value: 'newest',
                        child: Text(tr.sortLabel('newest')),
                      ),
                      DropdownMenuItem(
                        value: 'oldest',
                        child: Text(tr.sortLabel('oldest')),
                      ),
                      DropdownMenuItem(
                        value: 'title_asc',
                        child: Text(tr.sortLabel('title_asc')),
                      ),
                      DropdownMenuItem(
                        value: 'domain_asc',
                        child: Text(tr.sortLabel('domain_asc')),
                      ),
                    ],
                    onChanged: (v) {
                      if (v != null) setState(() => _sort = v);
                    },
                  ),
                ),
              ),
              const SizedBox(height: 22),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  TextButton(
                    onPressed: () {
                      setState(() {
                        _scope = 'all';
                        _collectionId = null;
                        _status = 'all';
                        _sort = 'newest';
                        _previewCount = _computePreviewCount();
                      });
                    },
                    child: Text(
                      tr.reset,
                      style: TextStyle(
                        fontSize: 15,
                        color: p.muted,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Flexible(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: ElevatedButton(
                        onPressed: () {
                          widget.controller.updateQuery(
                            scope: _scope,
                            collectionId: () => _collectionId,
                            status: _status,
                            sort: _sort,
                          );
                          Navigator.of(context).pop();
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: p.primary,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          padding: const EdgeInsets.symmetric(
                              horizontal: 24, vertical: 15),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(26),
                          ),
                        ),
                        child: Text(
                          tr.viewLinksButton(_previewCount),
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
