import 'package:material_ui/material_ui.dart';
import 'package:sakulink/state/app_controller.dart';
import 'package:sakulink/theme/app_theme.dart';

Future<void> showClearPreviewDialog(
  BuildContext context, {
  required AppController controller,
}) {
  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: Colors.transparent,
    builder: (ctx) {
      final p = SakuPalette.of(ctx);
      final tr = controller.tr;
      var clearing = false;
      return StatefulBuilder(
        builder: (ctx, setSheetState) => Container(
          decoration: BoxDecoration(
            color: p.bg,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
          ),
          child: SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 22),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    tr.clearPreviewDialogTitle,
                    style: SakuTheme.serif(ctx, size: 26),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    tr.clearPreviewDialogBody,
                    style: TextStyle(fontSize: 14, color: p.muted, height: 1.45),
                  ),
                  const SizedBox(height: 24),
                  Row(
                    children: [
                      OutlinedButton(
                        onPressed: clearing ? null : () => Navigator.of(ctx).pop(),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 22, vertical: 14),
                          side: BorderSide(color: p.border),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                          ),
                        ),
                        child: Text(tr.cancel, style: TextStyle(color: p.ink)),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: clearing
                              ? null
                              : () async {
                                  setSheetState(() => clearing = true);
                                  final route = ModalRoute.of(ctx);
                                  final nav = Navigator.of(ctx);
                                  await controller.clearServerPreviewCache();
                                  if (ctx.mounted && (route?.isCurrent ?? false)) {
                                    nav.pop();
                                  }
                                },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: p.primary,
                            foregroundColor: Colors.white,
                            elevation: 0,
                            padding: const EdgeInsets.symmetric(vertical: 15),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(22),
                            ),
                          ),
                          child: Text(
                            tr.clearCacheButton,
                            style: const TextStyle(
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
    },
  );
}

Future<void> showLegacyRecoveryDialog(
  BuildContext context, {
  required AppController controller,
}) {
  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: Colors.transparent,
    builder: (ctx) {
      final p = SakuPalette.of(ctx);
      final tr = controller.tr;
      final legacy = controller.legacy;
      return Container(
        decoration: BoxDecoration(
          color: p.bg,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 24, 24, 22),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  tr.legacyDialogTitle,
                  style: SakuTheme.serif(ctx, size: 26),
                ),
                const SizedBox(height: 12),
                Text(
                  tr.legacyDialogBody,
                  style: TextStyle(fontSize: 14, color: p.muted, height: 1.45),
                ),
                const SizedBox(height: 14),
                Text(
                  legacy.hasSnapshot
                      ? tr.legacySnapshotAvailable(
                          legacy.bookmarkCount, legacy.collectionCount)
                      : tr.legacySnapshotEmpty,
                  style: TextStyle(fontSize: 14.5, color: p.ink, height: 1.45),
                ),
                const SizedBox(height: 22),
                Row(
                  children: [
                    ElevatedButton(
                      onPressed: () => Navigator.of(ctx).pop(),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: p.primarySoft,
                        foregroundColor: p.primary,
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 24, vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                      ),
                      child: Text(
                        tr.done,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ),
                    if (legacy.hasSnapshot) ...[
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () {
                            controller.restoreLegacySnapshot();
                            Navigator.of(ctx).pop();
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: p.primary,
                            foregroundColor: Colors.white,
                            elevation: 0,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20),
                            ),
                          ),
                          child: Text(
                            tr.restoreSnapshotButton,
                            style: TextStyle(fontWeight: FontWeight.w600),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ),
      );
    },
  );
}

Future<void> showEmptyTrashDialog(
  BuildContext context, {
  required AppController controller,
}) {
  final count = controller.stats.trashCount;
  if (count <= 0) return Future.value();
  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: Colors.transparent,
    builder: (ctx) {
      final p = SakuPalette.of(ctx);
      final tr = controller.tr;
      return Container(
        decoration: BoxDecoration(
          color: p.bg,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 24, 24, 22),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  tr.emptyTrashDialogTitle,
                  style: SakuTheme.serif(ctx, size: 26),
                ),
                const SizedBox(height: 12),
                Text(
                  tr.emptyTrashDialogBody(count),
                  style: TextStyle(fontSize: 14, color: p.muted, height: 1.45),
                ),
                const SizedBox(height: 24),
                Row(
                  children: [
                    OutlinedButton(
                      onPressed: () => Navigator.of(ctx).pop(),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 22, vertical: 14),
                        side: BorderSide(color: p.border),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                      ),
                      child: Text(tr.cancel, style: TextStyle(color: p.ink)),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.of(ctx).pop();
                          controller.emptyTrash();
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: p.danger,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          padding: const EdgeInsets.symmetric(vertical: 15),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(22),
                          ),
                        ),
                        child: Text(
                          tr.deleteForever,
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
      );
    },
  );
}
