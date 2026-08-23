import 'package:material_ui/material_ui.dart';
import 'package:sakulink/models/app_models.dart';
import 'package:sakulink/state/app_controller.dart';
import 'package:sakulink/theme/app_theme.dart';

Future<void> showBackupTransferSheet(
  BuildContext context, {
  required AppController controller,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) => _BackupTransferSheet(controller: controller),
  );
}

class _BackupTransferSheet extends StatefulWidget {
  final AppController controller;

  const _BackupTransferSheet({required this.controller});

  @override
  State<_BackupTransferSheet> createState() => _BackupTransferSheetState();
}

class _BackupTransferSheetState extends State<_BackupTransferSheet> {
  String? _loadedRawJson;
  BackupPreview? _preview;
  bool _busy = false;

  Future<void> _exportBackup() async {
    setState(() => _busy = true);
    try {
      final json = widget.controller.generateBackupJson();
      final now = DateTime.now();
      final stamp =
          '${now.year}${now.month.toString().padLeft(2, '0')}${now.day.toString().padLeft(2, '0')}';
      final ok = await widget.controller.platform.createBackupFile(
        'sakulink-cadangan-$stamp.json',
        json,
      );
      if (ok) {
        widget.controller.showToast('File cadangan JSON berhasil disimpan.');
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _openBackup() async {
    setState(() => _busy = true);
    try {
      final raw = await widget.controller.platform.openBackupFile();
      if (raw == null || raw.trim().isEmpty) return;
      final preview = widget.controller.previewBackupJson(raw);
      if (mounted) {
        setState(() {
          _loadedRawJson = raw;
          _preview = preview;
        });
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _applyBackup(String mode) {
    final raw = _loadedRawJson;
    if (raw == null) return;
    widget.controller.applyBackupJson(raw, mode);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final p = SakuPalette.of(context);

    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.85,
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
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(22, 16, 22, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Text(
                            'Cadangkan &\npindahkan data',
                            style: SakuTheme.serif(context, size: 28),
                          ),
                        ),
                        Semantics(
                          container: true,
                          button: true,
                          label: 'Tutup',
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
                    const SizedBox(height: 12),
                    Text(
                      'Temuanmu tersimpan di perangkat ini. Untuk pindah HP, simpan file cadangan dan buka file tersebut di HP baru. Belum ada sinkronisasi otomatis antarperangkat.',
                      style: TextStyle(fontSize: 14, color: p.muted),
                    ),
                    const SizedBox(height: 18),
                    if (_preview != null) ...[
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: _preview!.valid ? p.sageSoft : p.primarySoft,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: _preview!.valid ? p.sage : p.danger,
                          ),
                        ),
                        child: _preview!.valid
                            ? Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Tinjauan file cadangan',
                                    style: TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w700,
                                      color: p.ink,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    '${_preview!.bookmarkCount} link · ${_preview!.collectionCount} koleksi · Teman "${_preview!.companionName}"',
                                    style: TextStyle(fontSize: 13.5, color: p.ink),
                                  ),
                                  const SizedBox(height: 12),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: OutlinedButton(
                                          onPressed: () => _applyBackup('merge'),
                                          style: OutlinedButton.styleFrom(
                                            side: BorderSide(color: p.sage),
                                            shape: RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(18),
                                            ),
                                          ),
                                          child: Text(
                                            'Gabungkan',
                                            style: TextStyle(color: p.ink),
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: ElevatedButton(
                                          onPressed: () =>
                                              _applyBackup('replace'),
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor: p.primary,
                                            foregroundColor: Colors.white,
                                            elevation: 0,
                                            shape: RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(18),
                                            ),
                                          ),
                                          child: const Text('Ganti semua'),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              )
                            : Text(
                                _preview!.error ?? 'File cadangan tidak valid.',
                                style: TextStyle(color: p.danger),
                              ),
                      ),
                      const SizedBox(height: 16),
                    ],
                    GestureDetector(
                      onTap: _busy ? null : _exportBackup,
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: p.primarySoft,
                          borderRadius: BorderRadius.circular(22),
                          border: Border.all(
                              color: p.primary.withValues(alpha: 0.35)),
                        ),
                        child: Row(
                          children: [
                            Icon(Icons.download_rounded, color: p.primary),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Buat file cadangan',
                                    style: TextStyle(
                                      fontSize: 15.5,
                                      fontWeight: FontWeight.w600,
                                      color: p.ink,
                                    ),
                                  ),
                                  Text(
                                    'Di HP lama · simpan file JSON',
                                    style: TextStyle(
                                        fontSize: 13, color: p.muted),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    GestureDetector(
                      onTap: _busy ? null : _openBackup,
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: p.bgElevated,
                          borderRadius: BorderRadius.circular(22),
                          border: Border.all(color: p.border),
                        ),
                        child: Row(
                          children: [
                            Icon(Icons.upload_rounded, color: p.ink),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Buka file cadangan',
                                    style: TextStyle(
                                      fontSize: 15.5,
                                      fontWeight: FontWeight.w600,
                                      color: p.ink,
                                    ),
                                  ),
                                  Text(
                                    'Di HP baru · tinjau sebelum disimpan',
                                    style: TextStyle(
                                        fontSize: 13, color: p.muted),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 22),
                    Text(
                      'Pindah HP dalam 3 langkah',
                      style: TextStyle(
                        fontSize: 15.5,
                        fontWeight: FontWeight.w600,
                        color: p.ink,
                      ),
                    ),
                    const SizedBox(height: 12),
                    _stepItem(
                      p,
                      '1. Buat cadangan di HP lama',
                      'Tekan Buat file cadangan, lalu pilih tempat menyimpan file .json. Pastikan file sudah selesai ditulis.',
                    ),
                    const SizedBox(height: 10),
                    _stepItem(
                      p,
                      '2. Pindahkan file cadangan',
                      'Kirim file .json tersebut ke HP baru lewat penyimpanan cloud, kabel data, atau berbagi lokal.',
                    ),
                    const SizedBox(height: 10),
                    _stepItem(
                      p,
                      '3. Buka dan tinjau di HP baru',
                      'Tekan Buka file cadangan di HP baru, periksa ringkasan link dan koleksi, lalu pilih Gabungkan atau Ganti semua.',
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _stepItem(SakuPalette p, String title, String body) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: p.ink,
          ),
        ),
        const SizedBox(height: 3),
        Text(
          body,
          style: TextStyle(fontSize: 13, color: p.muted, height: 1.45),
        ),
      ],
    );
  }
}
