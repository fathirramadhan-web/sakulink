import 'package:material_ui/material_ui.dart';
import 'package:sakulink/modals/create_collection_sheet.dart';
import 'package:sakulink/models/app_models.dart';
import 'package:sakulink/state/app_controller.dart';
import 'package:sakulink/theme/app_theme.dart';
import 'package:sakulink/widgets/companion_painter.dart';

Future<void> showDestinationPickerSheet(
  BuildContext context, {
  required AppController controller,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) => _DestinationPickerSheet(controller: controller),
  );
}

class _DestinationPickerSheet extends StatelessWidget {
  final AppController controller;

  const _DestinationPickerSheet({required this.controller});

  @override
  Widget build(BuildContext context) {
    final p = SakuPalette.of(context);
    final tr = controller.tr;
    final activeId = controller.settings.activeDestinationId;
    final mains =
        controller.collections.where((c) => c.parentId == null).toList();

    return ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.78,
      ),
      child: Material(
        color: p.bg,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
        clipBehavior: Clip.antiAlias,
        child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 10),
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: p.border,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(22, 14, 22, 6),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          tr.saveLinkToTitle,
                          style: SakuTheme.serif(context, size: 28),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          tr.saveLinkToSub,
                          style: TextStyle(fontSize: 14, color: p.muted),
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
            ),
            Flexible(
              child: ListView(
                shrinkWrap: true,
                padding: const EdgeInsets.fromLTRB(22, 10, 22, 16),
                children: [
                  _DestinationTile(
                    title: tr.inbox,
                    subtitle: tr.inboxCountSub(controller.stats.inboxCount),
                    companion: controller.companion.inboxGuardian,
                    selected: activeId == null,
                    onTap: () {
                      controller.setActiveDestination(null);
                      Navigator.of(context).pop();
                    },
                  ),
                  for (final mainCol in mains) ...[
                    const SizedBox(height: 8),
                    _DestinationTile(
                      title: mainCol.name,
                      subtitle: tr.collectionCountSub(mainCol.itemCount),
                      companion: mainCol.guardian,
                      selected: activeId == mainCol.id,
                      onTap: () {
                        controller.setActiveDestination(mainCol.id);
                        Navigator.of(context).pop();
                      },
                    ),
                    for (final sub in controller.collections
                        .where((s) => s.parentId == mainCol.id)) ...[
                      const SizedBox(height: 6),
                      Padding(
                        padding: const EdgeInsets.only(left: 20),
                        child: _DestinationTile(
                          title: sub.name,
                          subtitle:
                              tr.subfolderCountSub(mainCol.name, sub.itemCount),
                          companion: sub.guardian,
                          selected: activeId == sub.id,
                          onTap: () {
                            controller.setActiveDestination(sub.id);
                            Navigator.of(context).pop();
                          },
                        ),
                      ),
                    ],
                  ],
                  const SizedBox(height: 12),
                  Divider(color: p.border),
                  ListTile(
                    leading: Icon(Icons.create_new_folder_outlined,
                        color: p.primary),
                    title: Text(
                      tr.createNewCollectionRow,
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: p.ink,
                      ),
                    ),
                    trailing: Icon(Icons.chevron_right_rounded, color: p.muted),
                    onTap: () async {
                      final nav = Navigator.of(context);
                      nav.pop();
                      final created = await showCreateCollectionSheet(
                        context,
                        controller: controller,
                      );
                      if (created != null) {
                        controller.setActiveDestination(created.id);
                      }
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      ),
    );
  }
}

class _DestinationTile extends StatelessWidget {
  final String title;
  final String subtitle;
  final CompanionConfig companion;
  final bool selected;
  final VoidCallback onTap;

  const _DestinationTile({
    required this.title,
    required this.subtitle,
    required this.companion,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final p = SakuPalette.of(context);
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: selected ? p.sageSoft : p.card,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected ? p.sage : p.border,
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Row(
          children: [
            CompanionWidget(
              config: companion,
              size: 46,
              showPocketShadow: false,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 15.5,
                      fontWeight: FontWeight.w600,
                      color: p.ink,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: TextStyle(fontSize: 12.5, color: p.muted),
                  ),
                ],
              ),
            ),
            if (selected)
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: p.sage,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.check_rounded,
                  size: 18,
                  color: Colors.white,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
