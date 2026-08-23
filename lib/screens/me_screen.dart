import 'package:material_ui/material_ui.dart';
import 'package:sakulink/state/app_controller.dart';
import 'package:sakulink/theme/app_theme.dart';
import 'package:sakulink/widgets/editorial_header.dart';
import 'package:sakulink/widgets/interactive_companion.dart';
import 'package:sakulink/widgets/room_backdrop_view.dart';

class MeScreen extends StatelessWidget {
  final AppController controller;

  const MeScreen({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    final p = SakuPalette.of(context);
    final stats = controller.stats;
    final compact = MediaQuery.sizeOf(context).height < 500;

    return SingleChildScrollView(
      padding: const EdgeInsets.only(bottom: 24),
      child: Column(
        children: [
          const EditorialHeader(),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Container(
              padding: EdgeInsets.fromLTRB(
                  16, compact ? 10 : 12, 16, compact ? 10 : 12),
              decoration: BoxDecoration(
                color: p.card,
                borderRadius: BorderRadius.circular(28),
                border: Border.all(color: p.border),
              ),
              child: Column(
                children: [
                  Container(
                    height: compact ? 100 : 112,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(22),
                      border: Border.all(color: p.border),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(21),
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          Positioned.fill(
                            child: RoomBackdropView(
                              sceneId: controller.settings.roomScene,
                            ),
                          ),
                          InteractiveCompanion(
                            controller: controller,
                            size: compact ? 84 : 94,
                            showSpeechCaption: false,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 220),
                    child: Text(
                      controller.companionMessage,
                      key: ValueKey(controller.companionMessage),
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12,
                        fontStyle: FontStyle.italic,
                        color: p.muted,
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Ringkasanmu',
                    style: SakuTheme.serif(context, size: compact ? 24 : 26),
                  ),
                  SizedBox(height: compact ? 8 : 10),
                  Row(
                    children: [
                      Expanded(
                        child: _StatTile(
                          value: '${stats.totalSaved}',
                          label: 'Tersimpan',
                          onTap: () =>
                              controller.jumpToSavedFilter(scope: 'all'),
                        ),
                      ),
                      Expanded(
                        child: _StatTile(
                          value: '${stats.favorites}',
                          label: 'Favorit',
                          onTap: () => controller.jumpToSavedFilter(
                            scope: 'all',
                            status: 'favorite',
                          ),
                        ),
                      ),
                      Expanded(
                        child: _StatTile(
                          value: '${stats.collections}',
                          label: 'Koleksi',
                          onTap: () =>
                              controller.jumpToSavedFilter(scope: 'all'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 10),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 22),
            child: Material(
              color: p.bgElevated,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24),
                side: BorderSide(color: p.border),
              ),
              clipBehavior: Clip.antiAlias,
              child: Column(
                children: [
                  _SummaryRow(
                    icon: Icons.calendar_today_outlined,
                    title: 'Disimpan hari ini',
                    subtitle: stats.savedToday == 0
                        ? 'Belum ada link baru hari ini'
                        : '${stats.savedToday} link disimpan hari ini',
                    onTap: () => controller.jumpToSavedFilter(scope: 'today'),
                  ),
                  Divider(color: p.border, height: 1, indent: 18, endIndent: 18),
                  _SummaryRow(
                    icon: Icons.menu_book_outlined,
                    title: 'Belum dibaca',
                    subtitle: stats.unread == 0
                        ? (stats.totalSaved == 0
                            ? 'Belum ada link tersimpan'
                            : 'Semua link sudah dibaca')
                        : '${stats.unread} link belum dibaca',
                    onTap: () => controller.jumpToSavedFilter(
                      scope: 'all',
                      status: 'unread',
                    ),
                  ),
                  Divider(color: p.border, height: 1, indent: 18, endIndent: 18),
                  _SummaryRow(
                    icon: Icons.inventory_2_outlined,
                    title: 'Arsip temuan',
                    subtitle: stats.archivedCount == 0
                        ? 'Belum ada link diarsipkan'
                        : '${stats.archivedCount} link tersimpan di arsip',
                    onTap: () =>
                        controller.jumpToSavedFilter(scope: 'archived'),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 6,
                  height: 6,
                  decoration: BoxDecoration(
                    color: p.sage,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    'Tersimpan lokal di perangkat ini.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 13, color: p.muted),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  final String value;
  final String label;
  final VoidCallback onTap;

  const _StatTile({
    required this.value,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final p = SakuPalette.of(context);
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        child: Column(
          children: [
            Text(
              value,
              style: SakuTheme.serif(context, size: 32, color: p.ink),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(fontSize: 13.5, color: p.muted),
            ),
          ],
        ),
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _SummaryRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final p = SakuPalette.of(context);
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 2),
      visualDensity: VisualDensity.compact,
      leading: Icon(icon, color: p.primary, size: 24),
      title: Text(
        title,
        style: TextStyle(
          fontSize: 15.5,
          fontWeight: FontWeight.w600,
          color: p.ink,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: TextStyle(fontSize: 13, color: p.muted),
      ),
      trailing: Icon(Icons.chevron_right_rounded, color: p.muted),
      onTap: onTap,
    );
  }
}
