import 'package:flutter/foundation.dart';

import 'nilai_model.dart';
import 'nilai_service.dart';

class NilaiProvider extends ChangeNotifier {
  NilaiProvider({required NilaiService service}) : _service = service;

  static const String pesanNilaiGagal =
      'Nilai gagal dimuat. Kelas ini atau semester ini belum bisa dibuka.';

  final NilaiService _service;

  List<NilaiPeriode> periode = const [];
  NilaiPeriode? periodeTerpilih;
  int kelasTerpilih = 10;
  String semesterTerpilih = 'Ganjil';
  NilaiData? data;
  bool memuatPeriode = true;
  bool memuatNilai = false;
  String? errorPeriode;
  String? errorNilai;

  int _requestPeriode = 0;
  int _requestNilai = 0;

  Future<void> muatPeriode() async {
    final request = ++_requestPeriode;
    ++_requestNilai;
    memuatPeriode = true;
    memuatNilai = false;
    errorPeriode = null;
    errorNilai = null;
    data = null;
    periodeTerpilih = null;
    notifyListeners();

    try {
      final hasil = await _service.ambilPeriode();
      if (request != _requestPeriode) return;

      periode = hasil;
      final terpilih = _periodeTerpilihServer(hasil);
      if (terpilih != null) {
        final indexKelas = _daftarTahunAjaran.indexOf(terpilih.tahunAjaran);
        if (indexKelas >= 0 && indexKelas < 3) {
          kelasTerpilih = indexKelas + 10;
          semesterTerpilih = terpilih.semester;
          periodeTerpilih = terpilih;
        } else {
          periodeTerpilih = null;
        }
      } else {
        periodeTerpilih = null;
      }
      memuatPeriode = false;
      if (periodeTerpilih == null) errorNilai = pesanNilaiGagal;
      notifyListeners();

      if (periodeTerpilih != null) await muatNilai();
    } catch (error) {
      if (request != _requestPeriode) return;
      errorPeriode = pesanNilaiGagal;
      memuatPeriode = false;
      notifyListeners();
    }
  }

  Future<void> pilihKelas(int kelas) async {
    if (memuatPeriode || kelas < 10 || kelas > 12) return;
    kelasTerpilih = kelas;
    await _pilihPeriodeYangCocok();
  }

  Future<void> pilihSemester(String semester) async {
    if (memuatPeriode || (semester != 'Ganjil' && semester != 'Genap')) return;
    semesterTerpilih = semester;
    await _pilihPeriodeYangCocok();
  }

  Future<void> _pilihPeriodeYangCocok() async {
    final tahun = _tahunUntukKelas(kelasTerpilih);
    NilaiPeriode? pilihan;
    if (tahun != null) {
      for (final item in periode) {
        if (item.tahunAjaran == tahun && item.semester == semesterTerpilih) {
          pilihan = item;
          break;
        }
      }
    }

    if (pilihan == null) {
      ++_requestNilai;
      periodeTerpilih = null;
      data = null;
      memuatNilai = false;
      errorNilai = pesanNilaiGagal;
      notifyListeners();
      return;
    }
    await _pilihPeriode(pilihan);
  }

  Future<void> _pilihPeriode(NilaiPeriode pilihan) async {
    if (periodeTerpilih?.tahunAjaran == pilihan.tahunAjaran &&
        periodeTerpilih?.semester == pilihan.semester) {
      return;
    }
    periodeTerpilih = pilihan;
    data = null;
    errorNilai = null;
    await muatNilai();
  }

  Future<void> muatNilai() async {
    final pilihan = periodeTerpilih;
    if (pilihan == null) {
      await muatPeriode();
      return;
    }

    final request = ++_requestNilai;
    memuatNilai = true;
    errorNilai = null;
    data = null;
    notifyListeners();

    try {
      final hasil = await _service.ambilNilai(pilihan);
      if (request != _requestNilai) return;
      data = hasil;
    } catch (_) {
      if (request != _requestNilai) return;
      errorNilai = pesanNilaiGagal;
    } finally {
      if (request == _requestNilai) {
        memuatNilai = false;
        notifyListeners();
      }
    }
  }

  List<String> get _daftarTahunAjaran {
    final tahun = periode.map((item) => item.tahunAjaran).toSet().toList();
    tahun.sort((a, b) {
      final tahunA = int.tryParse(a.split('/').first);
      final tahunB = int.tryParse(b.split('/').first);
      if (tahunA != null && tahunB != null) return tahunA.compareTo(tahunB);
      return a.compareTo(b);
    });
    return tahun;
  }

  String? _tahunUntukKelas(int kelas) {
    final index = kelas - 10;
    final tahun = _daftarTahunAjaran;
    return index >= 0 && index < tahun.length ? tahun[index] : null;
  }

  NilaiPeriode? _periodeTerpilihServer(List<NilaiPeriode> daftar) {
    for (final item in daftar) {
      if (item.terpilih) return item;
    }
    return null;
  }
}
