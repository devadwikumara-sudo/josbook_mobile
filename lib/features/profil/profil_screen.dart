import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/theme.dart';
import '../../shared/widgets/animasi_josbook.dart';
import '../../shared/widgets/latar_halaman.dart';
import '../../shared/widgets/navbar.dart';
import '../../shared/widgets/state_views.dart';
import 'profil_provider.dart';
import '../../shared/widgets/latar_profil.dart';

/// Tab Profil: avatar + empat menu + tombol Keluar Sesi.
class ProfilScreen extends StatefulWidget {
  const ProfilScreen({super.key});

  @override
  State<ProfilScreen> createState() => _ProfilScreenState();
}

class _ProfilScreenState extends State<ProfilScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<ProfilProvider>().muat();
    });
  }

  Future<void> _konfirmasiKeluarAplikasi(BuildContext context) async {
    final keluar = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Keluar aplikasi?'),
        content: const Text('Aplikasi akan ditutup.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFFE41E4D),
            ),
            child: const Text('Keluar'),
          ),
        ],
      ),
    );

    if (keluar == true) {
      await SystemNavigator.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final profil = context.watch<ProfilProvider>();

    return LatarProfil(
      judul: 'Profil',
      kembaliKe: '/home',
      navbar: const NavbarJosBook(aktif: TabNav.profil),
      isi: [
        if (profil.error != null && profil.data == null)
          _KotakGagalMuat(
            pesan: profil.error!,
            onUlang: () => profil.muat(paksa: true),
          ),
        const _MenuProfil(
          ikon: Icons.badge_outlined,
          judul: 'Data Diri',
          rute: '/profil/data-diri',
        ),
        const _MenuProfil(
          ikon: Icons.edit_outlined,
          judul: 'Edit Profil',
          rute: '/profil/edit',
        ),
        const _MenuProfil(
          ikon: Icons.lock_outline_rounded,
          judul: 'Ganti Password',
          rute: '/profil/ganti-password',
        ),
        const _MenuProfil(
          ikon: Icons.chat_outlined,
          judul: 'Bantuan',
          rute: '/profil/bantuan',
        ),
        const SizedBox(height: 8),
        KartuTekan(
          child: SizedBox(
            height: 48,
            child: FilledButton.icon(
              onPressed: () => context.go('/logout-semua?dari=profil'),
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFFE41E4D),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              icon: const Icon(Icons.logout_rounded, size: 18),
              label: const Text(
                'Keluar Sesi',
                style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13.5),
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        KartuTekan(
          child: SizedBox(
            height: 48,
            child: OutlinedButton.icon(
              onPressed: () => _konfirmasiKeluarAplikasi(context),
              style: OutlinedButton.styleFrom(
                foregroundColor: const Color(0xFFE41E4D),
                side: const BorderSide(color: Color(0xFFE41E4D)),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              icon: const Icon(Icons.power_settings_new_rounded, size: 18),
              label: const Text(
                'Keluar Aplikasi',
                style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13.5),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _MenuProfil extends StatelessWidget {
  const _MenuProfil({
    required this.ikon,
    required this.judul,
    required this.rute,
  });

  final IconData ikon;
  final String judul;
  final String rute;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: KartuTekan(
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: garisKartuJosBook),
            boxShadow: [
              BoxShadow(
                color: WarnaJosBook.navy.withValues(alpha: 0.06),
                blurRadius: 16,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Material(
            color: Colors.transparent,
            borderRadius: BorderRadius.circular(18),
            child: InkWell(
              borderRadius: BorderRadius.circular(18),
              onTap: () => context.go(rute),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 15,
                ),
                child: Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: WarnaJosBook.biruMuda,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        ikon,
                        size: 21,
                        color: const Color(0xFF2F6FED),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Text(
                        judul,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: WarnaJosBook.teks,
                        ),
                      ),
                    ),
                    const Icon(
                      Icons.chevron_right_rounded,
                      color: Color(0xFF8A94A6),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _KotakGagalMuat extends StatelessWidget {
  const _KotakGagalMuat({required this.pesan, required this.onUlang});

  final String pesan;
  final VoidCallback onUlang;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: KartuProfil(
        child: ErrorStateView(
          message: pesan,
          onRetry: onUlang,
          compact: true,
          messageStyle: const TextStyle(
            color: WarnaJosBook.merah,
            fontSize: 12,
          ),
        ),
      ),
    );
  }
}
