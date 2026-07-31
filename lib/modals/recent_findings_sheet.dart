import 'package:material_ui/material_ui.dart';
import 'package:sakulink/state/app_controller.dart';
import 'package:sakulink/theme/app_theme.dart';

Future<void> showRecentFindingsSheet(
  BuildContext context, {
  required AppController controller,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) => _RecentFindingsSheet(controller: controller),
  );
}

class _RecentFindingsSheet extends StatelessWidget {
  final AppController controller;

  const _RecentFindingsSheet({required this.controller});

  @override
  Widget build(BuildContext context) {
    final p = SakuPalette.of(context);
    final items = controller.recentBookmarks;

    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.72,
      ),
      decoration: BoxDecoration(
        color: p.bg,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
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
                          'DARI KANTONG TEMANMU',
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 1.5,
                            color: p.muted,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          items.isEmpty
                              ? 'Belum ada temuan'
                              : '${controller.stats.totalSaved} temuan tersimpan',
                          style: SakuTheme.serif(context, size: 28),
                        ),
                      ],
                    ),
                  ),
                  GestureDetector(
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
                ],
              ),
              const SizedBox(height: 20),
              if (items.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 24),
                  child: Column(
                    children: [
                      Icon(
                        Icons.bookmark_border_rounded,
                        size: 36,
                        color: p.muted,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Kantongnya masih lapang.',
                        textAlign: TextAlign.center,
                        style: SakuTheme.serif(context, size: 24),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Tempel satu link menarik. Temanmu akan menjaganya di sini.',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 14, color: p.muted),
                      ),
                    ],
                  ),
                )
              else
                Flexible(
                  child: ListView.separated(
                    shrinkWrap: true,
                    itemCount: items.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 8),
                    itemBuilder: (ctx, i) {
                      final bm = items[i];
                      return ListTile(
                        tileColor: p.card,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(18),
                          side: BorderSide(color: p.border),
                        ),
                        leading: Icon(Icons.link_rounded, color: p.primary),
                        title: Text(
                          bm.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            color: p.ink,
                          ),
                        ),
                        subtitle: Text(
                          bm.domain,
                          style: TextStyle(fontSize: 12.5, color: p.muted),
                        ),
                        trailing: Icon(
                          Icons.north_east_rounded,
                          size: 18,
                          color: p.muted,
                        ),
                        onTap: () => controller.platform.openUrl(bm.url),
                      );
                    },
                  ),
                ),
              const SizedBox(height: 18),
              ElevatedButton.icon(
                onPressed: () {
                  Navigator.of(context).pop();
                  controller.setTab(1);
                },
                iconAlignment: IconAlignment.end,
                icon: const Icon(Icons.north_east_rounded, size: 18),
                label: const Text(
                  'Lihat di Saved',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: p.primary,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(28),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
