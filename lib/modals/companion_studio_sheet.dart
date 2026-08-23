import 'package:material_ui/material_ui.dart';
import 'package:sakulink/models/app_models.dart';
import 'package:sakulink/state/app_controller.dart';
import 'package:sakulink/theme/app_theme.dart';
import 'package:sakulink/widgets/companion_painter.dart';

Future<CompanionConfig?> showCompanionStudioSheet(
  BuildContext context, {
  required AppController controller,
  required CompanionConfig initial,
  required String title,
  required String confirmLabel,
  bool showBackArrow = false,
}) {
  return showModalBottomSheet<CompanionConfig>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) => _CompanionStudioSheet(
      controller: controller,
      initial: initial,
      title: title,
      confirmLabel: confirmLabel,
      showBackArrow: showBackArrow,
    ),
  );
}

class _CompanionStudioSheet extends StatefulWidget {
  final AppController controller;
  final CompanionConfig initial;
  final String title;
  final String confirmLabel;
  final bool showBackArrow;

  const _CompanionStudioSheet({
    required this.controller,
    required this.initial,
    required this.title,
    required this.confirmLabel,
    required this.showBackArrow,
  });

  @override
  State<_CompanionStudioSheet> createState() => _CompanionStudioSheetState();
}

class _CompanionStudioSheetState extends State<_CompanionStudioSheet> {
  late CompanionConfig _draft;
  late TextEditingController _nameCtrl;
  final List<CompanionConfig> _localUndo = [];
  bool _customMode = false;
  int _partTab = 0;

  static const _shapes = [
    ('kantong', 'Kantong'),
    ('kendi', 'Kendi'),
    ('jamur', 'Jamur'),
    ('kapsul', 'Kapsul'),
    ('lentera', 'Lentera'),
    ('kaktus', 'Kaktus'),
  ];

  static const _eyes = [
    ('kancing', 'Kancing'),
    ('berbinar', 'Berbinar'),
    ('mengantuk', 'Mengantuk'),
    ('ceria', 'Ceria'),
    ('bintang', 'Bintang'),
  ];

  static const _accessories = [
    ('tunas', 'Tunas'),
    ('bunga', 'Bunga'),
    ('baret', 'Baret'),
    ('mahkota', 'Mahkota'),
    ('embun', 'Embun'),
    ('kacamata', 'Kacamata'),
  ];

  static const _colors = [
    ('sage', 'Sage', Color(0xFF7B947E)),
    ('terakota', 'Terakota', Color(0xFFCC6B49)),
    ('kuning', 'Kunyit', Color(0xFFD9A44E)),
    ('lumut', 'Lumut', Color(0xFF6B8053)),
    ('lembayung', 'Rosela', Color(0xFFA66F6F)),
    ('pasir', 'Pasir', Color(0xFFC5A98A)),
  ];

  static const _textures = [
    ('halus', 'Halus'),
    ('tanah_liat', 'Tanah Liat'),
    ('kanvas', 'Kanvas'),
    ('terrazzo', 'Terrazzo'),
  ];

  @override
  void initState() {
    super.initState();
    _draft = widget.initial;
    _nameCtrl = TextEditingController(text: _draft.name);
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    super.dispose();
  }

  void _pushDraft(CompanionConfig next) {
    _localUndo.add(_draft);
    if (_localUndo.length > 20) _localUndo.removeAt(0);
    setState(() {
      _draft = next;
      if (_nameCtrl.text != next.name) {
        _nameCtrl.text = next.name;
      }
    });
  }

  void _randomize() {
    final seed = DateTime.now().microsecondsSinceEpoch;
    final shapes = _shapes.map((e) => e.$1).toList();
    final eyes = _eyes.map((e) => e.$1).toList();
    final acc = _accessories.map((e) => e.$1).toList();
    final cols = _colors.map((e) => e.$1).toList();
    final tex = _textures.map((e) => e.$1).toList();
    _pushDraft(
      _draft.copyWith(
        bodyShape: shapes[seed % shapes.length],
        eyeStyle: eyes[(seed ~/ 7) % eyes.length],
        accessory: acc[(seed ~/ 13) % acc.length],
        colorId: cols[(seed ~/ 19) % cols.length],
        textureId: tex[(seed ~/ 23) % tex.length],
      ),
    );
  }

  void _undo() {
    if (_localUndo.isEmpty) return;
    setState(() {
      _draft = _localUndo.removeLast();
      _nameCtrl.text = _draft.name;
    });
  }

  @override
  Widget build(BuildContext context) {
    final p = SakuPalette.of(context);
    final presets = widget.controller.getCompanionPresets();
    final media = MediaQuery.of(context);
    final bottomInset = media.viewInsets.bottom;
    final availHeight = media.size.height - bottomInset;
    final compactPreview = bottomInset > 0 || availHeight < 520;

    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: Container(
        constraints: BoxConstraints(
          maxHeight: availHeight * 0.92,
        ),
        decoration: BoxDecoration(
          color: p.bg,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
        ),
        child: SafeArea(
          top: false,
          child: Column(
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
                padding: EdgeInsets.fromLTRB(
                    20, compactPreview ? 8 : 14, 20, compactPreview ? 6 : 10),
                child: Row(
                  children: [
                    if (widget.showBackArrow) ...[
                      _CircleIconBtn(
                        icon: Icons.chevron_left_rounded,
                        semanticLabel: 'Kembali',
                        onTap: () => Navigator.of(context).pop(),
                      ),
                      const SizedBox(width: 12),
                    ],
                    Expanded(
                      child: Text(
                        widget.title,
                        style: SakuTheme.serif(context, size: 24),
                      ),
                    ),
                    _CircleIconBtn(
                      icon: Icons.close_rounded,
                      semanticLabel: 'Tutup',
                      onTap: () => Navigator.of(context).pop(),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Container(
                        padding: compactPreview
                            ? const EdgeInsets.symmetric(
                                horizontal: 14, vertical: 10)
                            : const EdgeInsets.fromLTRB(16, 16, 16, 14),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [p.card, p.bgElevated],
                          ),
                          borderRadius: BorderRadius.circular(24),
                          border: Border.all(color: p.border),
                        ),
                        child: compactPreview
                            ? Row(
                                children: [
                                  CompanionWidget(
                                    config: _draft,
                                    size: 56,
                                    mood: CompanionMood.idle,
                                    showPocketShadow: false,
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          _draft.name,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            fontSize: 15,
                                            fontWeight: FontWeight.w600,
                                            color: p.ink,
                                          ),
                                        ),
                                        FittedBox(
                                          fit: BoxFit.scaleDown,
                                          alignment: Alignment.centerLeft,
                                          child: Row(
                                            children: [
                                              TextButton.icon(
                                                onPressed: _randomize,
                                                style: TextButton.styleFrom(
                                                  visualDensity:
                                                      VisualDensity.compact,
                                                ),
                                                icon: Icon(
                                                    Icons.shuffle_rounded,
                                                    size: 16,
                                                    color: p.primary),
                                                label: Text(
                                                  'Acak',
                                                  style: TextStyle(
                                                      fontSize: 13,
                                                      color: p.ink),
                                                ),
                                              ),
                                              TextButton.icon(
                                                onPressed: _localUndo.isEmpty
                                                    ? null
                                                    : _undo,
                                                style: TextButton.styleFrom(
                                                  visualDensity:
                                                      VisualDensity.compact,
                                                ),
                                                icon: Icon(
                                                  Icons.undo_rounded,
                                                  size: 16,
                                                  color: _localUndo.isEmpty
                                                      ? p.muted
                                                      : p.sage,
                                                ),
                                                label: Text(
                                                  'Urungkan',
                                                  style: TextStyle(
                                                    fontSize: 13,
                                                    color: _localUndo.isEmpty
                                                        ? p.muted
                                                        : p.ink,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              )
                            : Column(
                                children: [
                                  CompanionWidget(
                                    config: _draft,
                                    size: 112,
                                    mood: CompanionMood.idle,
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    _draft.name,
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                      color: p.ink,
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                  FittedBox(
                                    fit: BoxFit.scaleDown,
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        TextButton.icon(
                                          onPressed: _randomize,
                                          icon: Icon(Icons.shuffle_rounded,
                                              size: 18, color: p.primary),
                                          label: Text(
                                            'Acak',
                                            style: TextStyle(color: p.ink),
                                          ),
                                        ),
                                        const SizedBox(width: 12),
                                        TextButton.icon(
                                          onPressed: _localUndo.isEmpty
                                              ? null
                                              : _undo,
                                          icon: Icon(
                                            Icons.undo_rounded,
                                            size: 18,
                                            color: _localUndo.isEmpty
                                                ? p.muted
                                                : p.sage,
                                          ),
                                          label: Text(
                                            'Urungkan',
                                            style: TextStyle(
                                              color: _localUndo.isEmpty
                                                  ? p.muted
                                                  : p.ink,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                      ),
                    const SizedBox(height: 14),
                    Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: p.card,
                        borderRadius: BorderRadius.circular(28),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: _ModePill(
                              label: 'Pilih teman',
                              selected: !_customMode,
                              onTap: () => setState(() => _customMode = false),
                            ),
                          ),
                          Expanded(
                            child: _ModePill(
                              label: 'Racik sendiri',
                              selected: _customMode,
                              onTap: () => setState(() => _customMode = true),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    if (!_customMode) ...[
                      Text(
                        'Pilih teman untuk Home atau penjaga koleksi. Tampilannya bisa kamu racik ulang kapan saja.',
                        style: TextStyle(fontSize: 13.5, color: p.muted),
                      ),
                      const SizedBox(height: 12),
                      GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: presets.length,
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 3,
                          crossAxisSpacing: 10,
                          mainAxisSpacing: 10,
                          childAspectRatio: 0.85,
                        ),
                        itemBuilder: (ctx, i) {
                          final preset = presets[i];
                          final selected = _draft.bodyShape == preset.bodyShape &&
                              _draft.colorId == preset.colorId &&
                              _draft.accessory == preset.accessory;
                          return GestureDetector(
                            onTap: () => _pushDraft(preset),
                            child: Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: p.bgElevated,
                                borderRadius: BorderRadius.circular(18),
                                border: Border.all(
                                  color: selected ? p.primary : p.border,
                                  width: selected ? 2 : 1,
                                ),
                              ),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  CompanionWidget(
                                    config: preset,
                                    size: 64,
                                    showPocketShadow: false,
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    preset.name,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: p.ink,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ] else ...[
                      Text(
                        'Nama karakter',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: p.muted,
                        ),
                      ),
                      const SizedBox(height: 6),
                      TextField(
                        controller: _nameCtrl,
                        scrollPadding: const EdgeInsets.only(bottom: 120),
                        onChanged: (val) =>
                            setState(() => _draft = _draft.copyWith(name: val)),
                        decoration: InputDecoration(
                          filled: true,
                          fillColor: p.bgElevated,
                          contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 14),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(18),
                            borderSide: BorderSide(color: p.border),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(18),
                            borderSide: BorderSide(color: p.border),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(18),
                            borderSide: BorderSide(color: p.primary, width: 1.6),
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final entry in const [
                            (0, 'Badan'),
                            (1, 'Mata'),
                            (2, 'Aksesori'),
                            (3, 'Warna'),
                            (4, 'Tekstur'),
                          ])
                            ChoiceChip(
                              label: Text(entry.$2),
                              selected: _partTab == entry.$1,
                              selectedColor: p.primarySoft,
                              backgroundColor: p.card,
                              side: BorderSide(
                                color: _partTab == entry.$1
                                    ? p.primary
                                    : p.border,
                              ),
                              labelStyle: TextStyle(
                                color: _partTab == entry.$1
                                    ? p.primary
                                    : p.ink,
                                fontWeight: FontWeight.w600,
                              ),
                              onSelected: (_) =>
                                  setState(() => _partTab = entry.$1),
                            ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      _buildPartOptions(p),
                    ],
                  ],
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 16),
              decoration: BoxDecoration(
                color: p.bg,
                border: Border(top: BorderSide(color: p.border)),
              ),
              child: Row(
                children: [
                  OutlinedButton(
                    onPressed: () => Navigator.of(context).pop(),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 20, vertical: 14),
                      side: BorderSide(color: p.border),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(22),
                      ),
                    ),
                    child: Text('Batal', style: TextStyle(color: p.ink)),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        final cleanName = _nameCtrl.text.trim().isEmpty
                            ? 'Teman Saku'
                            : _nameCtrl.text.trim();
                        Navigator.of(context)
                            .pop(_draft.copyWith(name: cleanName));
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
                        widget.confirmLabel,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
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

  Widget _buildPartOptions(SakuPalette p) {
    if (_partTab == 3) {
      return GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: _colors.length,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3,
          crossAxisSpacing: 10,
          mainAxisSpacing: 10,
          childAspectRatio: 1.5,
        ),
        itemBuilder: (ctx, i) {
          final item = _colors[i];
          final selected = _draft.colorId == item.$1;
          return GestureDetector(
            onTap: () => _pushDraft(_draft.copyWith(colorId: item.$1)),
            child: Container(
              decoration: BoxDecoration(
                color: p.bgElevated,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: selected ? p.primary : p.border,
                  width: selected ? 2 : 1,
                ),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 28,
                    height: 28,
                    decoration: BoxDecoration(
                      color: item.$3,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    item.$2,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: p.ink,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      );
    }

    late final List<(String, String)> list;
    late final String currentValue;
    late final CompanionConfig Function(String id) updater;

    switch (_partTab) {
      case 1:
        list = _eyes;
        currentValue = _draft.eyeStyle;
        updater = (id) => _draft.copyWith(eyeStyle: id);
        break;
      case 2:
        list = _accessories;
        currentValue = _draft.accessory;
        updater = (id) => _draft.copyWith(accessory: id);
        break;
      case 4:
        list = _textures;
        currentValue = _draft.textureId;
        updater = (id) => _draft.copyWith(textureId: id);
        break;
      case 0:
      default:
        list = _shapes;
        currentValue = _draft.bodyShape;
        updater = (id) => _draft.copyWith(bodyShape: id);
        break;
    }

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: list.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
        childAspectRatio: 0.9,
      ),
      itemBuilder: (ctx, i) {
        final item = list[i];
        final selected = currentValue == item.$1;
        final preview = updater(item.$1);
        return GestureDetector(
          onTap: () => _pushDraft(preview),
          child: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: p.bgElevated,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: selected ? p.primary : p.border,
                width: selected ? 2 : 1,
              ),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                CompanionWidget(
                  config: preview,
                  size: 62,
                  showPocketShadow: false,
                ),
                const SizedBox(height: 4),
                Text(
                  item.$2,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: p.ink,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _ModePill extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _ModePill({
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
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: selected ? p.primary : Colors.transparent,
          borderRadius: BorderRadius.circular(24),
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: selected ? Colors.white : p.muted,
          ),
        ),
      ),
    );
  }
}

class _CircleIconBtn extends StatelessWidget {
  final IconData icon;
  final String semanticLabel;
  final VoidCallback onTap;

  const _CircleIconBtn({
    required this.icon,
    required this.semanticLabel,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final p = SakuPalette.of(context);
    return Semantics(
      container: true,
      button: true,
      label: semanticLabel,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: p.card,
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: p.ink, size: 22),
        ),
      ),
    );
  }
}
