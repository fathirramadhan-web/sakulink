import 'package:material_ui/material_ui.dart';
import 'package:sakulink/modals/backup_transfer_sheet.dart';
import 'package:sakulink/modals/companion_studio_sheet.dart';
import 'package:sakulink/modals/data_dialogs.dart';
import 'package:sakulink/modals/room_backdrop_sheet.dart';
import 'package:sakulink/models/app_models.dart';
import 'package:sakulink/screens/privacy_screen.dart';
import 'package:sakulink/state/app_controller.dart';
import 'package:sakulink/theme/app_theme.dart';
import 'package:sakulink/widgets/editorial_header.dart';
import 'package:sakulink/widgets/interactive_companion.dart';
import 'package:sakulink/widgets/room_backdrop_view.dart';

class SettingsScreen extends StatelessWidget {
  final AppController controller;

  const SettingsScreen({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    final p = SakuPalette.of(context);
    final tr = controller.tr;
    final comp = controller.companion.current;
    final canUndo = controller.companion.undoStack.isNotEmpty;
    final settings = controller.settings;
    final compact = MediaQuery.sizeOf(context).height < 500;

    return SingleChildScrollView(
      padding: const EdgeInsets.only(bottom: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          EditorialHeader(strings: tr),
          SizedBox(height: compact ? 8 : 14),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Container(
              padding: EdgeInsets.fromLTRB(16, compact ? 12 : 18, 16, 14),
              decoration: BoxDecoration(
                color: p.card,
                borderRadius: BorderRadius.circular(26),
                border: Border.all(color: p.border),
              ),
              child: Column(
                children: [
                  Container(
                    height: compact ? 116 : 160,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: p.border),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(19),
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          Positioned.fill(
                            child: RoomBackdropView(
                              sceneId: settings.roomScene,
                            ),
                          ),
                          InteractiveCompanion(
                            controller: controller,
                            size: compact ? 96 : 124,
                            showSpeechCaption: false,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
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
                  const SizedBox(height: 6),
                  Text(
                    comp.name,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: p.ink,
                    ),
                  ),
                  const SizedBox(height: 10),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        _CompactStudioBtn(
                          icon: Icons.edit_outlined,
                          iconColor: p.primary,
                          label: tr.editBuddy,
                          labelColor: p.ink,
                          onTap: () async {
                            final updated = await showCompanionStudioSheet(
                              context,
                              controller: controller,
                              initial: comp,
                              title: tr.homeBuddyTitle,
                              confirmLabel: tr.saveBuddy,
                            );
                            if (updated != null) {
                              controller.saveCompanion(updated);
                            }
                          },
                        ),
                        const SizedBox(width: 8),
                        _CompactStudioBtn(
                          icon: Icons.shuffle_rounded,
                          iconColor: p.sage,
                          label: tr.randomize,
                          labelColor: p.ink,
                          onTap: controller.randomizeCompanion,
                        ),
                        const SizedBox(width: 8),
                        _CompactStudioBtn(
                          icon: Icons.undo_rounded,
                          iconColor: canUndo ? p.ink : p.muted,
                          label: tr.undo,
                          labelColor: canUndo ? p.ink : p.muted,
                          onTap: canUndo ? controller.undoCompanion : null,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  Divider(color: p.border, height: 1),
                  const SizedBox(height: 10),
                  GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => showRoomBackdropSheet(
                      context,
                      controller: controller,
                    ),
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        final badge = Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 6),
                          decoration: BoxDecoration(
                            color: p.primarySoft,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            tr.changeBackdrop,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: p.primary,
                            ),
                          ),
                        );
                        final minSingleRowWidth =
                            MediaQuery.textScalerOf(context).scale(260);
                        final stackBadge =
                            constraints.maxWidth < minSingleRowWidth;
                        return Row(
                          crossAxisAlignment: stackBadge
                              ? CrossAxisAlignment.start
                              : CrossAxisAlignment.center,
                          children: [
                            Container(
                              width: 46,
                              height: 36,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(color: p.border),
                              ),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(9),
                                child: RoomBackdropView(
                                  sceneId: settings.roomScene,
                                  mini: true,
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    tr.backdropTitle,
                                    style: TextStyle(
                                      fontSize: 13.5,
                                      fontWeight: FontWeight.w600,
                                      color: p.ink,
                                    ),
                                  ),
                                  Text(
                                    RoomSceneOption.labelFor(
                                      settings.roomScene,
                                      language: settings.language,
                                    ),
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: p.muted,
                                    ),
                                  ),
                                  if (stackBadge) ...[
                                    const SizedBox(height: 8),
                                    badge,
                                  ],
                                ],
                              ),
                            ),
                            if (!stackBadge) ...[
                              const SizedBox(width: 8),
                              Flexible(child: badge),
                            ],
                          ],
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 22),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Text(
              tr.appearanceSection,
              style: TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w600,
                color: p.muted,
              ),
            ),
          ),
          const SizedBox(height: 10),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: p.card,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: p.border),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: _ThemeOption(
                      icon: Icons.settings_outlined,
                      label: tr.themeSystem,
                      selected: settings.themeMode == 'system',
                      onTap: () => controller.setThemeMode('system'),
                    ),
                  ),
                  Expanded(
                    child: _ThemeOption(
                      icon: Icons.wb_sunny_outlined,
                      label: tr.themeLight,
                      selected: settings.themeMode == 'light',
                      onTap: () => controller.setThemeMode('light'),
                    ),
                  ),
                  Expanded(
                    child: _ThemeOption(
                      icon: Icons.nights_stay_outlined,
                      label: tr.themeDark,
                      selected: settings.themeMode == 'dark',
                      onTap: () => controller.setThemeMode('dark'),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Text(
              tr.languageSection,
              style: TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w600,
                color: p.muted,
              ),
            ),
          ),
          const SizedBox(height: 10),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: p.card,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: p.border),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: _ThemeOption(
                      icon: Icons.public_rounded,
                      label: tr.languageId,
                      selected: settings.language != 'en',
                      onTap: () => controller.setLanguage('id'),
                    ),
                  ),
                  Expanded(
                    child: _ThemeOption(
                      icon: Icons.translate_rounded,
                      label: tr.languageEn,
                      selected: settings.language == 'en',
                      onTap: () => controller.setLanguage('en'),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Material(
              color: p.bgElevated,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24),
                side: BorderSide(color: p.border),
              ),
              clipBehavior: Clip.antiAlias,
              child: Column(
                children: [
                  SwitchListTile(
                    contentPadding:
                        const EdgeInsets.symmetric(horizontal: 18, vertical: 4),
                    secondary: Icon(
                      settings.soundEnabled
                          ? Icons.volume_up_outlined
                          : Icons.volume_off_outlined,
                      color: p.primary,
                    ),
                    title: Text(
                      tr.soundTitle,
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: p.ink,
                      ),
                    ),
                    subtitle: Text(
                      settings.soundEnabled ? tr.soundOnSub : tr.offLabel,
                      style: TextStyle(fontSize: 13, color: p.muted),
                    ),
                    activeTrackColor: p.primary,
                    value: settings.soundEnabled,
                    onChanged: controller.setSoundEnabled,
                  ),
                  Divider(color: p.border, height: 1, indent: 18, endIndent: 18),
                  SwitchListTile(
                    contentPadding:
                        const EdgeInsets.symmetric(horizontal: 18, vertical: 4),
                    secondary: Icon(Icons.vibration_rounded, color: p.sage),
                    title: Text(
                      tr.hapticsTitle,
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: p.ink,
                      ),
                    ),
                    subtitle: Text(
                      settings.hapticsEnabled ? tr.hapticsOnSub : tr.offLabel,
                      style: TextStyle(fontSize: 13, color: p.muted),
                    ),
                    activeTrackColor: p.sage,
                    value: settings.hapticsEnabled,
                    onChanged: controller.setHapticsEnabled,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 22),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Text(
              tr.dataSection,
              style: TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w600,
                color: p.muted,
              ),
            ),
          ),
          const SizedBox(height: 10),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Material(
              color: p.bgElevated,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24),
                side: BorderSide(color: p.border),
              ),
              clipBehavior: Clip.antiAlias,
              child: Column(
                children: [
                  _DataRow(
                    icon: Icons.cleaning_services_outlined,
                    title: tr.clearCacheTitle,
                    subtitle: tr.clearCacheSub,
                    onTap: () => showClearPreviewDialog(
                      context,
                      controller: controller,
                    ),
                  ),
                  Divider(color: p.border, height: 1, indent: 18, endIndent: 18),
                  _DataRow(
                    icon: Icons.download_rounded,
                    title: tr.backupTransferTitle,
                    subtitle: tr.backupTransferSub,
                    onTap: () => showBackupTransferSheet(
                      context,
                      controller: controller,
                    ),
                  ),
                  Divider(color: p.border, height: 1, indent: 18, endIndent: 18),
                  _DataRow(
                    icon: Icons.history_rounded,
                    title: tr.legacyRecoveryTitle,
                    subtitle: tr.legacyRecoverySub,
                    onTap: () => showLegacyRecoveryDialog(
                      context,
                      controller: controller,
                    ),
                  ),
                  Divider(color: p.border, height: 1, indent: 18, endIndent: 18),
                  _DataRow(
                    icon: Icons.delete_outline_rounded,
                    title: tr.trash,
                    subtitle: tr.trashSub,
                    onTap: () => controller.jumpToSavedFilter(scope: 'trash'),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Material(
              color: p.bgElevated,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24),
                side: BorderSide(color: p.border),
              ),
              clipBehavior: Clip.antiAlias,
              child: _DataRow(
                icon: Icons.link_rounded,
                title: tr.privacyPolicyTitle,
                subtitle: tr.privacyPolicySub,
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => PrivacyScreen(strings: tr),
                  ),
                ),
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
                    tr.localStorageNotice,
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

class _ThemeOption extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _ThemeOption({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final p = SakuPalette.of(context);
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 6),
        decoration: BoxDecoration(
          color: selected ? p.bgElevated : Colors.transparent,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: selected ? p.primary.withValues(alpha: 0.45) : Colors.transparent,
          ),
        ),
        child: Column(
          children: [
            Icon(
              icon,
              size: 20,
              color: selected ? p.primary : p.muted,
            ),
            const SizedBox(height: 6),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                color: selected ? p.ink : p.muted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DataRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _DataRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final p = SakuPalette.of(context);
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 6),
      leading: Icon(icon, color: p.primary, size: 23),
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

class _CompactStudioBtn extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String label;
  final Color labelColor;
  final VoidCallback? onTap;

  const _CompactStudioBtn({
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.labelColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 17, color: iconColor),
            const SizedBox(width: 5),
            Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: labelColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
