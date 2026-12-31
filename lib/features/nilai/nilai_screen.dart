import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme.dart';
import '../../shared/widgets/animasi_josbook.dart';
import '../../shared/widgets/latar_halaman.dart';
import '../../shared/widgets/navbar.dart';
import '../../shared/widgets/state_views.dart';
import '../unduh/unduh_service.dart';
import 'nilai_model.dart';
import 'nilai_provider.dart';
import 'nilai_service.dart';

class NilaiScreen extends StatefulWidget {
  const NilaiScreen({super.key, this.service, this.unduhService});

  final NilaiService? service;
  final UnduhService? unduhService;

  @override
  State<NilaiScreen> createState() => _NilaiScreenState();
}

class _NilaiScreenState extends State<NilaiScreen> {
  late final NilaiProvider _provider;
  late final UnduhService _unduhService;
  bool _sedangUnduh = false;

  @override
  void initState() {
    super.initState();
    _provider = NilaiProvider(service: widget.service ?? HttpNilaiService());
    _unduhService = widget.unduhService ?? UnduhService();
    unawaited(_provider.muatPeriode());
  }

  @override
  void dispose() {
    _provider.dispose();
    super.dispose();
  }

  Future<void> _unduh() async {
    final periode = _provider.periodeTerpilih;
    if (periode == null || _provider.data == null || _sedangUnduh) return;

    setState(() => _sedangUnduh = true);
    try {
      await WidgetsBinding.instance.endOfFrame;
      if (!mounted) return;
      await _unduhService.unduh(
        jenis: JenisUnduhan.nilai,
        tahunAjaran: periode.tahunAjaran,
        tahunAjaranId: periode.tahunAjaranId,
        semester: periode.semester,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text('PDF berhasil diunduh dan tersimpan ke perangkat.'),
            backgroundColor: Color(0xFF25A56A),
          ),
        );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text('Unduhan gagal: $error'),
            backgroundColor: WarnaJosBook.merah,
          ),
        );
    } finally {
      if (mounted) setState(() => _sedangUnduh = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: latarHalamanJosBook,
      bottomNavigationBar: const NavbarJosBook(aktif: TabNav.nilai),
      body: LatarGradasiJosBook(
        child: SafeArea(
          child: Column(
            children: [
              HeaderHalamanJosBook(
                judul: 'Nilai',
                tooltipKembali: 'Kembali ke Home',
                onKembali: () => context.go('/home'),
              ),
              Expanded(
                child: AnimatedBuilder(
                  animation: _provider,
                  builder: (context, _) => _isi(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _isi() {
    final provider = _provider;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
      children: [
        _PilihTahun(
          nilai: provider.kelasTerpilih,
          daftar: const [10, 11, 12],
          onChanged: (kelas) => unawaited(provider.pilihKelas(kelas)),
        ),
        const SizedBox(height: 10),
        _PilihSemester(
          terpilih: provider.semesterTerpilih,
          aktif: !provider.memuatPeriode,
          onChanged: (semester) => unawaited(provider.pilihSemester(semester)),
        ),
        const SizedBox(height: 14),
        if (provider.memuatPeriode)
          const _MemuatNilai()
        else if (provider.errorPeriode != null)
          _ErrorNilai(
            pesan: provider.errorPeriode!,
            onUlang: () => unawaited(provider.muatPeriode()),
          )
        else if (provider.errorNilai != null)
          _ErrorNilai(
            pesan: provider.errorNilai!,
            onUlang: () => unawaited(provider.muatNilai()),
          )
        else if (provider.memuatNilai)
          const _MemuatNilai()
        else
          _KartuNilai(data: provider.data),
        const SizedBox(height: 22),
        _TombolUnduh(
          sedangUnduh: _sedangUnduh,
          aktif: provider.data != null && !provider.memuatPeriode,
          onTap: _unduh,
        ),
      ],
    );
  }
}

class _PilihTahun extends StatelessWidget {
  const _PilihTahun({
    required this.nilai,
    required this.daftar,
    required this.onChanged,
  });

  final int nilai;
  final List<int> daftar;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 48,
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: garisKartuJosBook),
        boxShadow: [
          BoxShadow(
            color: WarnaJosBook.navy.withValues(alpha: 0.05),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<int>(
          value: nilai,
          isExpanded: true,
          borderRadius: BorderRadius.circular(14),
          icon: const Icon(
            Icons.keyboard_arrow_down_rounded,
            color: WarnaJosBook.navy,
          ),
          style: const TextStyle(
            color: WarnaJosBook.teks,
            fontSize: 14,
            fontWeight: FontWeight.w700,
          ),
          items: [
            for (final kelas in daftar)
              DropdownMenuItem(value: kelas, child: Text('Kelas $kelas')),
          ],
          onChanged: (kelas) {
            if (kelas != null) onChanged(kelas);
          },
        ),
      ),
    );
  }
}

class _PilihSemester extends StatelessWidget {
  const _PilihSemester({
    required this.terpilih,
    required this.aktif,
    required this.onChanged,
  });

  final String terpilih;
  final bool aktif;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: const Color(0xFFE4EAF2),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          for (final semester in const ['Ganjil', 'Genap'])
            Expanded(
              child: _ItemSemester(
                label: semester,
                aktif: terpilih == semester,
                onTap: aktif ? () => onChanged(semester) : null,
              ),
            ),
        ],
      ),
    );
  }
}

class _ItemSemester extends StatelessWidget {
  const _ItemSemester({
    required this.label,
    required this.aktif,
    required this.onTap,
  });

  final String label;
  final bool aktif;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOutCubic,
        height: 36,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: aktif ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(9),
          boxShadow: aktif
              ? [
                  BoxShadow(
                    color: WarnaJosBook.navy.withValues(alpha: 0.08),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ]
              : null,
        ),
        child: Text(
          label,
          style: TextStyle(
            color: aktif ? WarnaJosBook.navy : teksPudarJosBook,
            fontSize: 13.5,
            fontWeight: aktif ? FontWeight.w800 : FontWeight.w500,
          ),
        ),
      ),
    );
  }
}

class _MemuatNilai extends StatelessWidget {
  const _MemuatNilai();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: 36),
      child: Center(
        child: Column(
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 12),
            Text('Memuat nilai...'),
          ],
        ),
      ),
    );
  }
}

class _ErrorNilai extends StatelessWidget {
  const _ErrorNilai({required this.pesan, required this.onUlang});

  final String pesan;
  final VoidCallback onUlang;

  @override
  Widget build(BuildContext context) {
    return ErrorStateView(
      message: pesan,
      onRetry: onUlang,
      compact: true,
      retryIcon: Icons.refresh,
      titleStyle: const TextStyle(color: WarnaJosBook.merah),
      messageStyle: const TextStyle(color: WarnaJosBook.merah),
    );
  }
}

class _KartuNilai extends StatelessWidget {
  const _KartuNilai({required this.data});

  final NilaiData? data;

  @override
  Widget build(BuildContext context) {
    final mapel = data?.mapel ?? const <NilaiMapel>[];
    return MasukBertahap(
      tunda: Duration.zero,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: garisKartuJosBook),
          boxShadow: [
            BoxShadow(
              color: WarnaJosBook.navy.withValues(alpha: 0.06),
              blurRadius: 18,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: mapel.isEmpty
            ? const EmptyStateView(
                message: 'Belum ada nilai untuk semester ini',
                padding: EdgeInsets.symmetric(vertical: 28),
                textStyle: TextStyle(color: teksPudarJosBook, fontSize: 14),
              )
            : Column(
                children: [
                  for (int i = 0; i < mapel.length; i++)
                    _BarisNilai(
                      label: mapel[i].nama,
                      nilai: _formatNilai(mapel[i].nilai),
                      garis: i < mapel.length - 1,
                    ),
                  const SizedBox(height: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: WarnaJosBook.biruMuda,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        const Expanded(
                          child: Text(
                            'Rata-rata',
                            style: TextStyle(
                              color: WarnaJosBook.navy,
                              fontSize: 13.5,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        Text(
                          _formatNilai(data!.rataRata),
                          style: const TextStyle(
                            color: WarnaJosBook.navy,
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
      ),
    );
  }

  String _formatNilai(num? nilai) =>
      nilai?.toString().replaceAll('.', ',') ?? '-';
}

class _BarisNilai extends StatelessWidget {
  const _BarisNilai({
    required this.label,
    required this.nilai,
    this.garis = true,
  });

  final String label;
  final String nilai;
  final bool garis;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 9),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  label,
                  style: const TextStyle(
                    color: Color(0xFF718096),
                    fontSize: 13,
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Text(
                nilai,
                style: const TextStyle(
                  color: WarnaJosBook.teks,
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ),
        if (garis) const _GarisPutus(),
      ],
    );
  }
}

class _GarisPutus extends StatelessWidget {
  const _GarisPutus();

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        const lebar = 4.0;
        const jarak = 3.0;
        final jumlah = (constraints.maxWidth / (lebar + jarak)).floor();
        return Row(
          children: List.generate(
            jumlah,
            (_) => const Padding(
              padding: EdgeInsets.only(right: jarak),
              child: SizedBox(
                width: lebar,
                height: 1,
                child: ColoredBox(color: Color(0xFFD5DEEA)),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _TombolUnduh extends StatelessWidget {
  const _TombolUnduh({
    required this.sedangUnduh,
    required this.aktif,
    required this.onTap,
  });

  final bool sedangUnduh;
  final bool aktif;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return KartuTekan(
      child: SizedBox(
        height: 50,
        child: FilledButton.icon(
          onPressed: aktif && !sedangUnduh ? onTap : null,
          style: FilledButton.styleFrom(
            backgroundColor: WarnaJosBook.navy,
            foregroundColor: Colors.white,
            disabledBackgroundColor: const Color(0xFF9AA5B4),
            disabledForegroundColor: Colors.white70,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
          icon: sedangUnduh
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
              : const Icon(Icons.download_for_offline_outlined),
          label: Text(
            sedangUnduh ? 'Menyiapkan PDF...' : 'Unduh nilai semester ini',
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
        ),
      ),
    );
  }
}
