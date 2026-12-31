import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/config.dart';
import '../../core/theme.dart';
import '../../shared/widgets/latar_profil.dart';

/// Bantuan: FAQ dan tombol Chat Admin.
class BantuanScreen extends StatelessWidget {
  const BantuanScreen({super.key});

  static const List<(String, String)> _faq = [
    (
      'Cara melihat biodata',
      'Buka menu Biodata di navigasi bawah. Data biodata bersifat hanya lihat dan tidak dapat diubah sendiri.',
    ),
    (
      'Cara melihat nilai per semester',
      'Buka menu Nilai, pilih kelas (10/11/12), lalu pilih semester Ganjil atau Genap. Rata-rata nilai tampil di bagian bawah daftar.',
    ),
    (
      'Cara mengunduh dokumen PDF',
      'Buka menu Unduh, pilih jenis dokumen (Biodata, Nilai, Hadir, Ekskul, atau Semua), lalu tekan tombol Unduh PDF.',
    ),
    (
      'Kenapa nilai semester saya kosong?',
      'Semester yang belum memiliki nilai akan tampil kosong, namun tetap dapat diunduh. Nilai akan muncul setelah diinput oleh pihak sekolah.',
    ),
    (
      'Data biodata saya salah, bagaimana mengubahnya?',
      'Biodata tidak dapat diubah dari aplikasi. Silakan hubungi admin melalui Chat Admin atau wali kelas.',
    ),
    (
      'Cara mengubah profil',
      'Buka menu Profil > Edit Profil, ubah data yang tersedia, lalu simpan.',
    ),
    (
      'Cara mengganti password',
      'Buka menu Profil > Ganti Password, masukkan password lama dan password baru, lalu simpan.',
    ),
    (
      'Di mana riwayat unduhan saya?',
      'Tekan ikon lonceng di beranda untuk membuka halaman Notifikasi. Setiap unduhan PDF yang berhasil tercatat di sana.',
    ),
  ];

  Future<void> _chatAdmin(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);

    if (KontakAdmin.whatsapp.isEmpty) {
      messenger.showSnackBar(
        const SnackBar(
          content: Text(
            'Kontak admin belum diatur. Hubungi admin sekolah langsung.',
          ),
        ),
      );
      return;
    }

    final uri = Uri(
      scheme: 'https',
      host: 'wa.me',
      pathSegments: [KontakAdmin.whatsapp],
      queryParameters: {'text': 'Halo Admin JosBook, saya butuh bantuan.'},
    );

    bool berhasil = false;
    try {
      berhasil = await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      berhasil = false;
    }
    if (!berhasil) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Tidak dapat membuka WhatsApp.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return LatarProfil(
      judul: 'Bantuan',
      kembaliKe: '/home',
      denganHeaderPengguna: false,
      isi: [
        KartuProfil(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Row(
                children: [
                  Icon(
                    Icons.help_outline_rounded,
                    size: 20,
                    color: Color(0xFF8A94A6),
                  ),
                  SizedBox(width: 8),
                  Text(
                    'FAQ',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF123A82),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              for (final f in _faq) _ItemFaq(tanya: f.$1, jawab: f.$2),
            ],
          ),
        ),
        const SizedBox(height: 16),
        KartuProfil(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Row(
                children: [
                  Icon(
                    Icons.headset_mic_outlined,
                    size: 18,
                    color: Color(0xFF8A94A6),
                  ),
                  SizedBox(width: 8),
                  Text(
                    'Hubungi Admin',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF123A82),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              const Text(
                'Jika mengalami kendala, silakan hubungi admin kami.',
                style: TextStyle(fontSize: 11, color: Color(0xFF6B7A99)),
              ),
              const SizedBox(height: 14),
              SizedBox(
                width: double.infinity,
                height: 44,
                child: OutlinedButton.icon(
                  onPressed: () => _chatAdmin(context),
                  icon: const Icon(Icons.chat_bubble_outline_rounded, size: 18),
                  label: const Text(
                    'Chat Admin',
                    style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13),
                  ),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFF1F6FEB),
                    side: const BorderSide(color: Color(0xFF1F6FEB)),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        SizedBox(
          width: double.infinity,
          height: 44,
          child: OutlinedButton.icon(
            onPressed: () => context.go('/home'),
            icon: const Icon(Icons.arrow_back_rounded, size: 18),
            label: const Text(
              'Kembali ke Home',
              style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13),
            ),
            style: OutlinedButton.styleFrom(
              foregroundColor: const Color(0xFF1F6FEB),
              side: const BorderSide(color: Color(0xFF1F6FEB)),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _ItemFaq extends StatelessWidget {
  const _ItemFaq({required this.tanya, required this.jawab});

  final String tanya;
  final String jawab;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFD6E0F0)),
        ),
        child: Theme(
          data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
          child: ExpansionTile(
            tilePadding: const EdgeInsets.symmetric(horizontal: 12),
            childrenPadding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
            expandedAlignment: Alignment.centerLeft,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            collapsedShape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            title: Text(
              tanya,
              style: const TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w800,
                color: WarnaJosBook.teks,
              ),
            ),
            children: [
              Text(
                jawab,
                style: const TextStyle(
                  fontSize: 12,
                  height: 1.5,
                  color: Color(0xFF51607F),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
