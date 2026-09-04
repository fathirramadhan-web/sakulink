import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:sakulink/models/app_models.dart';
import 'package:sakulink/state/app_controller.dart';
import 'package:sakulink/theme/app_theme.dart';

Future<void> showBookmarkActionsSheet(
  BuildContext context, {
  required AppController controller,
  required Bookmark bookmark,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) => _BookmarkActionsSheet(
      controller: controller,
      bookmark: bookmark,
    ),
  );
}

class _BookmarkActionsSheet extends StatelessWidget {
  final AppController controller;
  final Bookmark bookmark;

  const _BookmarkActionsSheet({
    required this.controller,
    required this.bookmark,
  });

  @override
  Widget build(BuildContext context) {
    final p = SakuPalette.of(context);
    final tr = controller.tr;
    final colName = controller.collectionNameForId(bookmark.collectionId);
    final inTrash = bookmark.deletedAt != null;

    return Material(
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
              const SizedBox(height: 16),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          bookmark.domain,
                          style: TextStyle(fontSize: 12.5, color: p.muted),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          bookmark.title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: SakuTheme.serif(context, size: 24),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          '$colName · ${bookmark.isRead ? tr.alreadyReadLabel : tr.unreadLabel}',
                          style: TextStyle(fontSize: 13.5, color: p.muted),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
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
              const SizedBox(height: 14),
              _ActionRow(
                icon: Icons.north_east_rounded,
                label: tr.openLink,
                showArrow: true,
                onTap: () {
                  Navigator.of(context).pop();
                  controller.platform.openUrl(bookmark.url);
                },
              ),
              Divider(color: p.border, height: 1),
              _ActionRow(
                icon: Icons.copy_rounded,
                label: tr.copyLink,
                onTap: () async {
                  final route = ModalRoute.of(context);
                  final nav = Navigator.of(context);
                  await Clipboard.setData(ClipboardData(text: bookmark.url));
                  if (context.mounted && (route?.isCurrent ?? false)) {
                    nav.pop();
                  }
                  controller.showToast(tr.toastLinkCopied);
                },
              ),
              if (!inTrash) ...[
                Divider(color: p.border, height: 1),
                _ActionRow(
                  icon: Icons.edit_outlined,
                  label: tr.editDetails,
                  showArrow: true,
                  onTap: () {
                    Navigator.of(context).pop();
                    showEditBookmarkSheet(
                      context,
                      controller: controller,
                      bookmark: bookmark,
                    );
                  },
                ),
                Divider(color: p.border, height: 1),
                _ActionRow(
                  icon: Icons.folder_outlined,
                  label: tr.moveCollection,
                  showArrow: true,
                  onTap: () async {
                    Navigator.of(context).pop();
                    final picked = await showMoveCollectionDialog(
                      context,
                      controller: controller,
                      currentId: bookmark.collectionId,
                    );
                    if (picked.$1) {
                      controller.moveBookmarkToCollection(
                        bookmark.id,
                        picked.$2,
                      );
                    }
                  },
                ),
                Divider(color: p.border, height: 1),
                _ActionRow(
                  icon: Icons.check_rounded,
                  label: bookmark.isRead ? tr.markUnread : tr.markRead,
                  onTap: () {
                    Navigator.of(context).pop();
                    controller.toggleRead(bookmark);
                  },
                ),
                Divider(color: p.border, height: 1),
                _ActionRow(
                  icon: Icons.inventory_2_outlined,
                  label: bookmark.isArchived
                      ? tr.removeFromArchive
                      : tr.batchArchive,
                  onTap: () {
                    Navigator.of(context).pop();
                    controller.archiveBookmark(
                      bookmark,
                      archive: !bookmark.isArchived,
                    );
                  },
                ),
                Divider(color: p.border, height: 1),
                _ActionRow(
                  icon: Icons.delete_outline_rounded,
                  label: tr.moveToTrash,
                  color: p.danger,
                  onTap: () {
                    Navigator.of(context).pop();
                    controller.moveToTrash(bookmark.id);
                  },
                ),
              ] else ...[
                Divider(color: p.border, height: 1),
                _ActionRow(
                  icon: Icons.restore_from_trash_rounded,
                  label: tr.restoreFind,
                  color: p.sage,
                  onTap: () {
                    Navigator.of(context).pop();
                    controller.restoreFromTrash(bookmark.id);
                  },
                ),
                Divider(color: p.border, height: 1),
                _ActionRow(
                  icon: Icons.delete_forever_rounded,
                  label: tr.deleteForever,
                  color: p.danger,
                  onTap: () {
                    Navigator.of(context).pop();
                    controller.deleteBookmarkForever(bookmark.id);
                  },
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _ActionRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool showArrow;
  final Color? color;
  final VoidCallback onTap;

  const _ActionRow({
    required this.icon,
    required this.label,
    this.showArrow = false,
    this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final p = SakuPalette.of(context);
    final fg = color ?? p.ink;
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
      leading: Icon(icon, color: fg, size: 22),
      title: Text(
        label,
        style: TextStyle(
          fontSize: 15.5,
          fontWeight: FontWeight.w500,
          color: fg,
        ),
      ),
      trailing:
          showArrow ? Icon(Icons.chevron_right_rounded, color: p.muted) : null,
      onTap: onTap,
    );
  }
}

Future<void> showEditBookmarkSheet(
  BuildContext context, {
  required AppController controller,
  required Bookmark bookmark,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) => _EditBookmarkSheet(
      controller: controller,
      bookmark: bookmark,
    ),
  );
}

class _EditBookmarkSheet extends StatefulWidget {
  final AppController controller;
  final Bookmark bookmark;

  const _EditBookmarkSheet({
    required this.controller,
    required this.bookmark,
  });

  @override
  State<_EditBookmarkSheet> createState() => _EditBookmarkSheetState();
}

class _EditBookmarkSheetState extends State<_EditBookmarkSheet> {
  late TextEditingController _titleCtrl;
  late TextEditingController _noteCtrl;
  String? _collectionId;

  @override
  void initState() {
    super.initState();
    _titleCtrl = TextEditingController(text: widget.bookmark.title);
    _noteCtrl = TextEditingController(text: widget.bookmark.note);
    _collectionId = widget.bookmark.collectionId;
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _noteCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = SakuPalette.of(context);
    final tr = widget.controller.tr;
    final cols = CollectionFolder.flattenHierarchy(widget.controller.collections);
    final safeCollectionId =
        cols.any((c) => c.id == _collectionId) ? _collectionId : null;

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: Container(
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
                      child: Text(
                        tr.findDetailsTitle,
                        style: SakuTheme.serif(context, size: 28),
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
                const SizedBox(height: 16),
                Text(
                  tr.titleFieldLabel,
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                    color: p.muted,
                  ),
                ),
                const SizedBox(height: 6),
                TextField(
                  controller: _titleCtrl,
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: p.bgElevated,
                    suffixIcon: IconButton(
                      onPressed: () => _titleCtrl.clear(),
                      icon: Icon(Icons.close_rounded, color: p.muted),
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(18),
                      borderSide: BorderSide(color: p.border),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(18),
                      borderSide: BorderSide(color: p.border),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  tr.linkFieldLabel,
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                    color: p.muted,
                  ),
                ),
                const SizedBox(height: 6),
                GestureDetector(
                  onTap: () async {
                    await Clipboard.setData(
                        ClipboardData(text: widget.bookmark.url));
                    widget.controller.showToast(tr.toastLinkCopiedShort);
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 14),
                    decoration: BoxDecoration(
                      color: p.bgElevated,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: p.border),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            widget.bookmark.url,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(fontSize: 14, color: p.ink),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Icon(Icons.copy_rounded, size: 18, color: p.muted),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  tr.tapToCopyLink,
                  style: TextStyle(fontSize: 12, color: p.muted),
                ),
                const SizedBox(height: 14),
                Text(
                  tr.collectionFieldLabel,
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
                    child: DropdownButton<String?>(
                      value: safeCollectionId,
                      isExpanded: true,
                      dropdownColor: p.bgElevated,
                      items: [
                        DropdownMenuItem<String?>(
                          value: null,
                          child: Text(tr.inbox),
                        ),
                        for (final c in cols)
                          DropdownMenuItem<String?>(
                            value: c.id,
                            child: Text(
                              '${c.parentId != null ? '└ ' : ''}${c.name}',
                            ),
                          ),
                      ],
                      onChanged: (v) => setState(() => _collectionId = v),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  tr.noteFieldLabel,
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                    color: p.muted,
                  ),
                ),
                const SizedBox(height: 6),
                TextField(
                  controller: _noteCtrl,
                  maxLines: 3,
                  decoration: InputDecoration(
                    hintText: tr.noteHint,
                    hintStyle: TextStyle(color: p.muted),
                    filled: true,
                    fillColor: p.bgElevated,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(18),
                      borderSide: BorderSide(color: p.border),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(18),
                      borderSide: BorderSide(color: p.border),
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    TextButton(
                      onPressed: () {
                        Navigator.of(context).pop();
                        widget.controller.archiveBookmark(
                          widget.bookmark,
                          archive: !widget.bookmark.isArchived,
                        );
                      },
                      child: Text(
                        widget.bookmark.isArchived
                            ? tr.unarchiveShort
                            : tr.batchArchive,
                        style: TextStyle(color: p.muted, fontSize: 14.5),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () {
                          widget.controller.updateBookmarkDetails(
                            widget.bookmark.id,
                            title: _titleCtrl.text,
                            note: _noteCtrl.text,
                            collectionId: _collectionId,
                          );
                          Navigator.of(context).pop();
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: p.primary,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          padding: const EdgeInsets.symmetric(vertical: 15),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(26),
                          ),
                        ),
                        child: Text(
                          tr.saveChanges,
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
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
      ),
    );
  }
}

Future<(bool, String?)> showMoveCollectionDialog(
  BuildContext context, {
  required AppController controller,
  String? currentId,
}) async {
  final res = await showModalBottomSheet<(bool, String?)>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) {
      final p = SakuPalette.of(ctx);
      final tr = controller.tr;
      final cols = CollectionFolder.flattenHierarchy(controller.collections);
      return ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(ctx).size.height * 0.78,
        ),
        child: Material(
          color: p.bg,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
          clipBehavior: Clip.antiAlias,
          child: SafeArea(
            top: false,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 10),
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
                Padding(
                  padding: const EdgeInsets.fromLTRB(22, 14, 22, 12),
                  child: Text(
                    tr.moveToCollectionTitle,
                    style: SakuTheme.serif(ctx, size: 24),
                  ),
                ),
                Flexible(
                  child: ListView(
                    shrinkWrap: true,
                    padding: const EdgeInsets.fromLTRB(22, 0, 22, 22),
                    children: [
                      ListTile(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        tileColor: currentId == null ? p.sageSoft : p.card,
                        leading: Icon(Icons.inbox_rounded, color: p.primary),
                        title: Text(tr.inbox),
                        onTap: () => Navigator.of(ctx).pop((true, null)),
                      ),
                      for (final c in cols) ...[
                        const SizedBox(height: 6),
                        ListTile(
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                          tileColor: currentId == c.id ? p.sageSoft : p.card,
                          leading: Icon(Icons.folder_outlined, color: p.sage),
                          title: Text(
                            '${c.parentId != null ? '└ ' : ''}${c.name}',
                          ),
                          onTap: () => Navigator.of(ctx).pop((true, c.id)),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    },
  );
  return res ?? (false, null);
}
