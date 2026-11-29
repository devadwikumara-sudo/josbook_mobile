import 'package:flutter/foundation.dart';

import '../../core/api_client.dart';
import 'nilai_model.dart';
import 'nilai_service.dart';

class NilaiProvider extends ChangeNotifier {
  NilaiProvider({required NilaiService service}) : _service = service;

  static const List<String> daftarKelas = ['Kelas 10', 'Kelas 11', 'Kelas 12'];
  static const List<String> daftarSemester = ['Ganjil', 'Genap'];

  final NilaiService _service;

  List<NilaiPeriode> periode = const [];
  Map<String, String> tahunAjaranPerKelas = const {};
  String kelasTerpilih = daftarKelas.first;
  String semesterTerpilih = daftarSemester.first;
  NilaiPeriode? periodeTerpilih;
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
<<<<<<< Updated upstream
      periodeTerpilih = hasil.isEmpty ? null : hasil.first;
=======
      final tahunAjaran = hasil.map((item) => item.tahunAjaran).toSet().toList()
        ..sort(_bandingTahunAjaran);
      tahunAjaranPerKelas = {
        for (
          var index = 0;
          index < tahunAjaran.length && index < daftarKelas.length;
          index++
        )
          daftarKelas[index]: tahunAjaran[index],
      };
      periodeTerpilih = hasil.isEmpty
          ? null
          : hasil.firstWhere(
              (item) => item.terpilih,
              orElse: () => hasil.first,
            );
      final periodeAwal = periodeTerpilih;
      if (periodeAwal != null) {
        kelasTerpilih = daftarKelas.first;
        for (final entry in tahunAjaranPerKelas.entries) {
          if (entry.value == periodeAwal.tahunAjaran) {
            kelasTerpilih = entry.key;
            break;
          }
        }
        semesterTerpilih = periodeAwal.semester;
      }
>>>>>>> Stashed changes
      memuatPeriode = false;
      notifyListeners();

      await muatNilai();
    } catch (error) {
      if (request != _requestPeriode) return;
      errorPeriode = _pesanError(error);
      memuatPeriode = false;
      notifyListeners();
    }
  }

  Future<void> pilihTahun(String kelas) async {
    if (!daftarKelas.contains(kelas)) return;
    kelasTerpilih = kelas;
    await muatNilai();
  }

  Future<void> pilihSemester(String semester) async {
    if (!daftarSemester.contains(semester)) return;
    semesterTerpilih = semester;
    await muatNilai();
  }

  Future<void> muatNilai() async {
    final request = ++_requestNilai;
    final tahunAjaran = tahunAjaranPerKelas[kelasTerpilih];
    NilaiPeriode? pilihan;
    if (tahunAjaran != null) {
      for (final item in periode) {
        if (item.tahunAjaran == tahunAjaran &&
            item.semester == semesterTerpilih) {
          pilihan = item;
          break;
        }
      }
    }

    periodeTerpilih = pilihan;
    data = null;
    errorNilai = null;
    if (pilihan == null) {
      memuatNilai = false;
      errorNilai =
          'Nilai gagal dimuat. Kelas ini atau semester ini belum bisa dibuka.';
      notifyListeners();
      return;
    }

    memuatNilai = true;
    notifyListeners();

    try {
      final hasil = await _service.ambilNilai(pilihan);
      if (request != _requestNilai) return;
      data = hasil;
    } catch (_) {
      if (request != _requestNilai) return;
<<<<<<< Updated upstream
      errorNilai = _pesanError(error);
=======
      errorNilai =
          'Nilai gagal dimuat. Kelas ini atau semester ini belum bisa dibuka.';
>>>>>>> Stashed changes
    } finally {
      if (request == _requestNilai) {
        memuatNilai = false;
        notifyListeners();
      }
    }
  }

  String _pesanError(Object error) =>
<<<<<<< Updated upstream
      error is ApiException ? error.pesan : error.toString();
=======
      error is ApiException ? error.pesan : 'Terjadi kesalahan. Coba lagi.';

  int _bandingTahunAjaran(String pertama, String kedua) {
    final tahunPertama = int.tryParse(pertama.split('/').first.trim());
    final tahunKedua = int.tryParse(kedua.split('/').first.trim());
    if (tahunPertama != null && tahunKedua != null) {
      final urutan = tahunPertama.compareTo(tahunKedua);
      if (urutan != 0) return urutan;
    }
    return pertama.compareTo(kedua);
  }
>>>>>>> Stashed changes
}
