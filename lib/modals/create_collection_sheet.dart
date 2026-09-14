import 'package:material_ui/material_ui.dart';
import 'package:sakulink/modals/companion_studio_sheet.dart';
import 'package:sakulink/models/app_models.dart';
import 'package:sakulink/state/app_controller.dart';
import 'package:sakulink/theme/app_theme.dart';
import 'package:sakulink/widgets/companion_painter.dart';

Future<CollectionFolder?> showCreateCollectionSheet(
  BuildContext context, {
  required AppController controller,
}) {
  return showModalBottomSheet<CollectionFolder>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) => _CreateCollectionSheet(controller: controller),
  );
}

class _CreateCollectionSheet extends StatefulWidget {
  final AppController controller;

  const _CreateCollectionSheet({required this.controller});

  @override
  State<_CreateCollectionSheet> createState() => _CreateCollectionSheetState();
}

class _CreateCollectionSheetState extends State<_CreateCollectionSheet> {
  final _nameCtrl = TextEditingController();
  final _nameFocus = FocusNode();
  String? _parentId;
  String? _nameError;
  late CompanionConfig _guardian;

  @override
  void initState() {
    super.initState();
    _guardian = CompanionConfig(
      name: widget.controller.tr.pick('Penjaga Kecil', 'Little Guardian'),
      bodyShape: 'kendi',
      eyeStyle: 'berbinar',
      accessory: 'tunas',
      colorId: 'terakota',
      textureId: 'tanah_liat',
    );
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _nameFocus.dispose();
    super.dispose();
  }

  void _submit() {
    final tr = widget.controller.tr;
    if (_nameCtrl.text.trim().isEmpty) {
      setState(() {
        _nameError = tr.localizeError('Nama koleksi tidak boleh kosong');
      });
      _nameFocus.requestFocus();
      return;
    }
    final created = widget.controller.createCollection(
      name: _nameCtrl.text,
      parentId: _parentId,
      guardian: _guardian,
    );
    if (created != null) {
      Navigator.of(context).pop(created);
    }
  }

  Future<void> _pickGuardian() async {
    final tr = widget.controller.tr;
    final picked = await showCompanionStudioSheet(
      context,
      controller: widget.controller,
      initial: _guardian,
      title: tr.collectionGuardianLabel,
      confirmLabel: tr.useGuardian,
      showBackArrow: true,
    );
    if (picked != null && mounted) {
      setState(() => _guardian = picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = SakuPalette.of(context);
    final tr = widget.controller.tr;
    final rootFolders = widget.controller.collections
        .where((c) => c.parentId == null)
        .toList();
    OutlineInputBorder outline(Color color, [double width = 1.0]) =>
        OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide(color: color, width: width),
        );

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
            padding: const EdgeInsets.fromLTRB(22, 12, 22, 20),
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
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        tr.newCollectionSheetTitle,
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
                const SizedBox(height: 6),
                Text(
                  tr.newCollectionSheetSub,
                  style: TextStyle(fontSize: 14, color: p.muted),
                ),
                const SizedBox(height: 18),
                Text(
                  tr.collectionNameLabel,
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                    color: p.muted,
                  ),
                ),
                const SizedBox(height: 6),
                TextField(
                  controller: _nameCtrl,
                  focusNode: _nameFocus,
                  autofocus: true,
                  textInputAction: TextInputAction.done,
                  onSubmitted: (_) => _submit(),
                  onChanged: (_) {
                    if (_nameError != null) {
                      setState(() => _nameError = null);
                    }
                  },
                  decoration: InputDecoration(
                    hintText: tr.collectionNameHint,
                    hintStyle: TextStyle(color: p.muted),
                    errorText: _nameError,
                    errorStyle: TextStyle(color: p.danger, fontSize: 12.5),
                    filled: true,
                    fillColor: p.bgElevated,
                    border: outline(p.border),
                    enabledBorder: outline(p.border),
                    focusedBorder: outline(p.primary, 1.6),
                    errorBorder: outline(p.danger, 1.4),
                    focusedErrorBorder: outline(p.danger, 1.6),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  tr.folderLocationLabel,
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
                      value: _parentId,
                      isExpanded: true,
                      dropdownColor: p.bgElevated,
                      items: [
                        DropdownMenuItem<String?>(
                          value: null,
                          child: Text(
                            tr.mainFolderOption,
                            style: TextStyle(color: p.ink),
                          ),
                        ),
                        for (final f in rootFolders)
                          DropdownMenuItem<String?>(
                            value: f.id,
                            child: Text(
                              tr.subfolderOption(f.name),
                              style: TextStyle(color: p.ink),
                            ),
                          ),
                      ],
                      onChanged: (v) => setState(() => _parentId = v),
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  tr.maxTwoLevelsNote,
                  style: TextStyle(fontSize: 12.5, color: p.muted),
                ),
                const SizedBox(height: 16),
                GestureDetector(
                  onTap: _pickGuardian,
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: p.card,
                      borderRadius: BorderRadius.circular(22),
                      border: Border.all(color: p.border),
                    ),
                    child: Row(
                      children: [
                        CompanionWidget(
                          config: _guardian,
                          size: 74,
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                tr.collectionGuardianLabel,
                                style: TextStyle(
                                  fontSize: 12.5,
                                  color: p.muted,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                _guardian.name,
                                style: TextStyle(
                                  fontSize: 17,
                                  fontWeight: FontWeight.w600,
                                  color: p.ink,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Row(
                                children: [
                                  Text(
                                    tr.changeGuardian,
                                    style: TextStyle(
                                      fontSize: 13.5,
                                      fontWeight: FontWeight.w600,
                                      color: p.primary,
                                    ),
                                  ),
                                  const SizedBox(width: 4),
                                  Icon(
                                    Icons.chevron_right_rounded,
                                    size: 18,
                                    color: p.primary,
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  tr.savedAfterCreateNote,
                  style: TextStyle(fontSize: 12, color: p.muted),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    OutlinedButton(
                      onPressed: () => Navigator.of(context).pop(),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 20, vertical: 15),
                        side: BorderSide(color: p.border),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(22),
                        ),
                      ),
                      child: Text(tr.cancel, style: TextStyle(color: p.ink)),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: _submit,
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
                          tr.createCollection,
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
