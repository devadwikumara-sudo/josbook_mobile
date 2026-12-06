import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../../core/api_client.dart';
import 'pdf_download_stub.dart'
    if (dart.library.html) 'pdf_download_web.dart'
    as web_download;

enum JenisUnduhan {
  biodata('bio', 'Biodata'),
  nilai('nilai', 'Nilai'),
  hadir('hadir', 'Hadir'),
  ekskul('ekskul', 'Ekskul'),
  semua('all', 'Semua');

  const JenisUnduhan(this.apiValue, this.label);

  final String apiValue;
  final String label;
}

class FilterUnduhanSemua {
  const FilterUnduhanSemua({
    required this.biodata,
    required this.nilai,
    required this.hadir,
    required this.ekskul,
    required this.kenaikanKelas,
    required this.tingkat,
    required this.semester,
    required this.kelas,
    required this.tahunAjaran,
    required this.sembunyikanSlotKosong,
  });

  final bool biodata;
  final bool nilai;
  final bool hadir;
  final bool ekskul;
  final bool kenaikanKelas;
  final List<String> tingkat;
  final String semester;
  final String kelas;
  final String tahunAjaran;
  final bool sembunyikanSlotKosong;

  Map<String, dynamic> toQuery() {
    final query = <String, dynamic>{
      'filter_applied': 1,
      'bio': biodata ? 1 : 0,
      'nilai': nilai ? 1 : 0,
      'hadir': hadir ? 1 : 0,
      'ekskul': ekskul ? 1 : 0,
      'naik': kenaikanKelas ? 1 : 0,
      'sem': semester,
      'kelas_filter': kelas,
      'ta': tahunAjaran,
      'hide_empty': sembunyikanSlotKosong ? 1 : 0,
    };
    if (semester == 'Semua') {
      query['slots_present'] = 1;
      for (var index = 0; index < tingkat.length; index++) {
        query['slots[$index]'] = tingkat[index];
      }
    }
    return query;
  }
}

class UnduhService {
  static const MethodChannel _downloadChannel = MethodChannel(
    'josbook_mobile/downloads',
  );
  static const Set<JenisUnduhan> _tanpaPeriode = {JenisUnduhan.biodata};

  Future<void> unduh({
    required JenisUnduhan jenis,
    String? tahunAjaran,
    int? tahunAjaranId,
    String? semester,
    FilterUnduhanSemua? filterSemua,
  }) async {
    final query = <String, dynamic>{};
    if (jenis == JenisUnduhan.semua && filterSemua != null) {
      query.addAll(filterSemua.toQuery());
    } else if (!_tanpaPeriode.contains(jenis)) {
      if (tahunAjaran == null || tahunAjaranId == null || semester == null) {
        throw ArgumentError(
          'Tahun ajaran dan semester wajib untuk unduhan ${jenis.label}.',
        );
      }
      query
        ..['ta'] = tahunAjaranId
        ..['semester'] = semester;
    }

    final bytes = await ApiClient.instance.getBytes(
      '/unduh/${jenis.apiValue}',
      query: query,
      accept: 'application/pdf',
    );

    if (bytes.length < 5 || String.fromCharCodes(bytes.take(5)) != '%PDF-') {
      throw const FormatException(
        'Server tidak mengirim dokumen PDF yang valid.',
      );
    }

    final namaFile = _namaFile(jenis, tahunAjaran, semester);
    final pdf = Uint8List.fromList(bytes);
    if (kIsWeb) {
      await web_download.downloadPdf(namaFile, pdf);
      return;
    }

    if (defaultTargetPlatform != TargetPlatform.android &&
        defaultTargetPlatform != TargetPlatform.iOS) {
      throw UnsupportedError(
        'Unduhan langsung belum didukung pada platform ini.',
      );
    }

    await _downloadChannel.invokeMethod<void>('savePdf', {
      'fileName': namaFile,
      'bytes': pdf,
    });
  }

  String _namaFile(JenisUnduhan jenis, String? tahunAjaran, String? semester) {
    final periode = tahunAjaran == null || semester == null
        ? ''
        : '-${tahunAjaran.replaceAll('/', '-')}-${semester.toLowerCase()}';
    return 'josbook-${jenis.apiValue}$periode.pdf';
  }
}
