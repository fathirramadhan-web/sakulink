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
                  'Hapus data preview?',
                  style: SakuTheme.serif(ctx, size: 26),
                ),
                const SizedBox(height: 12),
                Text(
                  'Cache gambar thumbnail dan berkas preview sementara akan dibersihkan dari perangkat. Bookmark, koleksi, catatan, dan pengaturan karakter kamu tetap tersimpan dengan aman.',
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
                      child: Text('Batal', style: TextStyle(color: p.ink)),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () async {
                          final nav = Navigator.of(ctx);
                          await controller.clearServerPreviewCache();
                          nav.pop();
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
                        child: const Text(
                          'Bersihkan cache',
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

Future<void> showLegacyRecoveryDialog(
  BuildContext context, {
  required AppController controller,
}) {
  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: Colors.transparent,
    builder: (ctx) {
      final p = SakuPalette.of(ctx);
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
                  'Pemulihan data lama',
                  style: SakuTheme.serif(ctx, size: 26),
                ),
                const SizedBox(height: 12),
                Text(
                  'Salinan sumber lama disimpan terpisah dari temuanmu setiap kali kamu menerapkan file cadangan baru. Salinan ini tersimpan lokal di perangkat ini.',
                  style: TextStyle(fontSize: 14, color: p.muted, height: 1.45),
                ),
                const SizedBox(height: 14),
                Text(
                  legacy.hasSnapshot
                      ? 'Tersedia salinan data sebelum pemulihan terakhir (${legacy.bookmarkCount} link, ${legacy.collectionCount} koleksi).'
                      : 'Belum ada sumber data lama yang disimpan. Untuk pindah HP, buka Cadangkan & pindahkan data di Settings, lalu pilih Buat file cadangan.',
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
                      child: const Text(
                        'Selesai',
                        style: TextStyle(fontWeight: FontWeight.w600),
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
                          child: const Text(
                            'Pulihkan salinan',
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
                  'Kosongkan Sampah?',
                  style: SakuTheme.serif(ctx, size: 26),
                ),
                const SizedBox(height: 12),
                Text(
                  '$count temuan di Sampah akan dihapus permanen dan tidak dapat dipulihkan kembali.',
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
                      child: Text('Batal', style: TextStyle(color: p.ink)),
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
                        child: const Text(
                          'Hapus permanen',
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
