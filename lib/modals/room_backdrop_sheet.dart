import 'package:material_ui/material_ui.dart';
import 'package:sakulink/models/app_models.dart';
import 'package:sakulink/state/app_controller.dart';
import 'package:sakulink/theme/app_theme.dart';
import 'package:sakulink/widgets/room_backdrop_view.dart';

Future<void> showRoomBackdropSheet(
  BuildContext context, {
  required AppController controller,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) => _RoomBackdropSheet(controller: controller),
  );
}

class _RoomBackdropSheet extends StatelessWidget {
  final AppController controller;

  const _RoomBackdropSheet({required this.controller});

  @override
  Widget build(BuildContext context) {
    final p = SakuPalette.of(context);
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final activeId = controller.settings.roomScene;
        final tr = controller.tr;
        return ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.90,
          ),
          child: Container(
            decoration: BoxDecoration(
              color: p.card,
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(32)),
              border: Border.all(color: p.border),
            ),
            padding: EdgeInsets.fromLTRB(
              18,
              10,
              18,
              MediaQuery.of(context).padding.bottom + 18,
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 44,
                      height: 4,
                      decoration: BoxDecoration(
                        color: p.border,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              tr.roomBackdropSheetTitle,
                              style: SakuTheme.serif(context, size: 22),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              tr.roomBackdropSheetSub,
                              style: TextStyle(fontSize: 13, color: p.muted),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.of(context).pop(),
                        tooltip: tr.close,
                        icon: Icon(Icons.close_rounded, color: p.muted),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: RoomSceneOption.presets.length,
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 10,
                      mainAxisSpacing: 10,
                      childAspectRatio: 1.32,
                    ),
                    itemBuilder: (ctx, idx) {
                      final preset = RoomSceneOption.presets[idx];
                      final selected = preset.id == activeId;
                      return GestureDetector(
                        onTap: () => controller.setRoomScene(preset.id),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 180),
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: selected ? p.primarySoft : p.bgElevated,
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(
                              color: selected ? p.primary : p.border,
                              width: selected ? 2 : 1,
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: Stack(
                                  children: [
                                    Positioned.fill(
                                      child: ClipRRect(
                                        borderRadius: BorderRadius.circular(12),
                                        child: RoomBackdropView(
                                          sceneId: preset.id,
                                          mini: true,
                                        ),
                                      ),
                                    ),
                                    if (selected)
                                      Positioned(
                                        right: 6,
                                        top: 6,
                                        child: Container(
                                          padding: const EdgeInsets.all(4),
                                          decoration: BoxDecoration(
                                            color: p.primary,
                                            shape: BoxShape.circle,
                                          ),
                                          child: const Icon(
                                            Icons.check_rounded,
                                            size: 12,
                                            color: Colors.white,
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                preset.labelForLang(controller.language),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color: p.ink,
                                ),
                              ),
                              const SizedBox(height: 1),
                              Text(
                                preset.subtitleForLang(controller.language),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 10.5,
                                  color: p.muted,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
