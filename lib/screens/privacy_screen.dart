import 'package:material_ui/material_ui.dart';
import 'package:sakulink/theme/app_theme.dart';

class PrivacyScreen extends StatelessWidget {
  const PrivacyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final p = SakuPalette.of(context);
    return Scaffold(
      backgroundColor: p.bg,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 20, 24, 36),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              GestureDetector(
                onTap: () => Navigator.of(context).pop(),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.arrow_back_rounded, size: 18, color: p.sage),
                    const SizedBox(width: 6),
                    Text(
                      'Kembali ke SakuLink',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: p.sage,
                        decoration: TextDecoration.underline,
                        decorationColor: p.sage,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              Text(
                'Kebijakan Privasi SakuLink',
                style: SakuTheme.serif(context, size: 30),
              ),
              const SizedBox(height: 10),
              Text(
                'Diperbarui secara lokal di perangkat Anda',
                style: TextStyle(fontSize: 13.5, color: p.muted),
              ),
              const SizedBox(height: 18),
              Text(
                'SakuLink dirancang dengan prinsip penyimpanan lokal utama. Kebijakan ini menjelaskan cara aplikasi mengelola data Anda dan pengambilan preview tautan.',
                style: TextStyle(fontSize: 15, color: p.ink, height: 1.55),
              ),
              const SizedBox(height: 22),
              Text(
                'Data yang disimpan di perangkat',
                style: TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.w700,
                  color: p.ink,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                'Bookmark, URL, judul, catatan, folder dan subfolder koleksi, favorit, status baca, arsip, Sampah, serta pengaturan tema dan desain karakter disimpan langsung dalam penyimpanan privat aplikasi di perangkat Anda melalui mesin inti Rust.',
                style: TextStyle(fontSize: 15, color: p.ink, height: 1.55),
              ),
              const SizedBox(height: 20),
              Text(
                'Pengambilan preview tautan',
                style: TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.w700,
                  color: p.ink,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                'Saat Anda menyimpan tautan baru, aplikasi mengambil metadata judul, deskripsi, dan gambar thumbnail langsung dari halaman web tujuan untuk disimpan secara lokal sebagai cache preview. Anda dapat membersihkan cache gambar preview kapan saja melalui menu Settings.',
                style: TextStyle(fontSize: 15, color: p.ink, height: 1.55),
              ),
              const SizedBox(height: 20),
              Text(
                'Cadangan & pemulihan mandiri',
                style: TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.w700,
                  color: p.ink,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                'Ekspor dan impor file cadangan JSON sepenuhnya dikelola oleh Anda secara offline. Tidak ada akun, pelacakan iklan, ataupun sinkronisasi paksa ke server pihak ketiga.',
                style: TextStyle(fontSize: 15, color: p.ink, height: 1.55),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
