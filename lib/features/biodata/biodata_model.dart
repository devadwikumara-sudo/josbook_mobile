import 'dart:convert';
import 'dart:typed_data';

import '../profil/profil_model.dart';

class BiodataRow {
  const BiodataRow({required this.label, required this.value});

  final String label;
  final String value;
}

class BiodataSection {
  const BiodataSection({required this.title, required this.rows});

  final String title;
  final List<BiodataRow> rows;
}

class BiodataPhoto {
  const BiodataPhoto({required this.label, required this.bytes});

  final String label;
  final Uint8List bytes;
}

class BiodataData {
  const BiodataData({required this.sections, this.photos = const []});

  final List<BiodataSection> sections;
  final List<BiodataPhoto> photos;

  factory BiodataData.dariJson(Map<String, dynamic> json) {
    final sections = <BiodataSection>[];

    void addSection(String title, List<BiodataRow?> rows) {
      final populatedRows = rows.whereType<BiodataRow>().toList(
        growable: false,
      );
      if (populatedRows.isNotEmpty) {
        sections.add(BiodataSection(title: title, rows: populatedRows));
      }
    }

    BiodataRow? row(String label, Object? value, {String suffix = ''}) {
      final text = _teks(value);
      return text == null
          ? null
          : BiodataRow(label: label, value: '$text$suffix');
    }

    BiodataRow? dateRow(String label, Object? value) {
      final text = _teks(value);
      if (text == null) return null;
      return BiodataRow(
        label: label,
        value: formatTanggalIndonesia(text) ?? text,
      );
    }

    addSection('A. Keterangan Peserta Didik', [
      BiodataRow(
        label: 'Nama lengkap',
        value: _teks(json['nama']) ?? _teks(json['nama_lengkap']) ?? '-',
      ),
      row('Nama panggilan', json['nama_panggilan']),
      BiodataRow(label: 'NISN', value: _teks(json['nisn']) ?? '-'),
      row('NIS', json['nomor_induk']),
      row('Jenis kelamin', json['jenis_kelamin']),
      row('Tempat lahir', json['tempat_lahir']),
      dateRow('Tanggal lahir', json['tanggal_lahir']),
      row('Agama', json['agama']),
      row('Kewarganegaraan', json['kewarganegaraan']),
      row('NIK', json['nik']),
      row('Anak ke', json['anak_ke']),
      row('Jumlah saudara kandung', json['jumlah_saudara']),
      row('Status yatim/yatim piatu', json['status_yatim']),
      row('Bahasa sehari-hari', json['bahasa_sehari_hari']),
    ]);

    final alamatSiswa = [
      row('Jalan', json['alamat_jalan']),
      row('RT/RW', json['alamat_rt_rw']),
      row('Desa', json['alamat_desa']),
      row('Kecamatan', json['alamat_kecamatan']),
      row('Kabupaten', json['alamat_kabupaten']),
      row('Provinsi', json['alamat_provinsi']),
      row('Kode pos', json['alamat_kode_pos']),
    ];
    if (alamatSiswa.whereType<BiodataRow>().isEmpty) {
      alamatSiswa.add(row('Alamat', json['alamat']));
    }
    addSection('B. Keterangan Tempat Tinggal', [
      ...alamatSiswa,
      row('Nomor telepon/HP', json['nomor_hp']),
      row('Tempat tinggal', json['tempat_tinggal']),
      row(
        'Jarak ke sekolah',
        _angka(json['jarak_ke_sekolah_km']),
        suffix: ' Kilometer',
      ),
    ]);

    addSection('C. Keterangan Kesehatan', [
      row('Golongan darah', json['golongan_darah']),
      row('Penyakit yang diderita', json['penyakit']),
      row('Kelainan jasmani/fisik', json['kelainan_fisik']),
      row('Tinggi badan', _angka(json['tinggi_badan_cm']), suffix: ' Cm'),
      row('Berat badan', _angka(json['berat_badan_kg']), suffix: ' Kg'),
    ]);

    final kelasRombel = [
      _teks(json['kelas_diterima']),
      _teks(json['rombel_diterima']),
    ].whereType<String>().join('-');
    addSection('D. Keterangan Pendidikan', [
      row('Sekolah asal', json['sekolah_asal']),
      dateRow('Tanggal ijazah SMP', json['tanggal_ijazah_smp']),
      row('Nomor ijazah SMP', json['nomor_ijazah_smp']),
      row('Lama belajar', _angka(json['lama_belajar_tahun']), suffix: ' Tahun'),
      row('Jenis registrasi', json['jenis_registrasi']),
      row('Pindahan dari sekolah', json['pindahan_dari_sekolah']),
      row('Alasan pindah', json['alasan_pindah']),
      row('Diterima di kelas', json['kelas_diterima']),
      row('Rombel kelas ke', kelasRombel),
      dateRow('Tanggal diterima', json['tanggal_diterima']),
    ]);

    addSection('E. Keterangan Orang Tua Kandung', [
      row('Nama ayah', json['nama_ayah']),
      row('Agama ayah', json['agama_ayah']),
      row('Kewarganegaraan ayah', json['kewarganegaraan_ayah']),
      row('Pendidikan terakhir ayah', json['pendidikan_ayah']),
      row('Pekerjaan ayah', json['pekerjaan_ayah']),
      row('Penghasilan ayah', json['penghasilan_ayah']),
      row('Nomor telepon/HP ayah', json['nomor_hp_ayah']),
      row('Keadaan ayah', json['keadaan_ayah']),
      row('Nama ibu', json['nama_ibu']),
      row('Agama ibu', json['agama_ibu']),
      row('Kewarganegaraan ibu', json['kewarganegaraan_ibu']),
      row('Pendidikan terakhir ibu', json['pendidikan_ibu']),
      row('Pekerjaan ibu', json['pekerjaan_ibu']),
      row('Penghasilan ibu', json['penghasilan_ibu']),
      row('Nomor telepon/HP ibu', json['nomor_hp_ibu']),
      row('Keadaan ibu', json['keadaan_ibu']),
      row('Alamat orang tua - Jalan', json['ortu_alamat_jalan']),
      row('Alamat orang tua - RT/RW', json['ortu_alamat_rt_rw']),
      row('Alamat orang tua - Desa', json['ortu_alamat_desa']),
      row('Alamat orang tua - Kecamatan', json['ortu_alamat_kecamatan']),
      row('Alamat orang tua - Kabupaten', json['ortu_alamat_kabupaten']),
      row('Alamat orang tua - Provinsi', json['ortu_alamat_provinsi']),
      row('Alamat orang tua - Kode pos', json['ortu_alamat_kode_pos']),
    ]);

    addSection('F. Keterangan Wali', [
      row('Nama wali', json['nama_wali']),
      row('Agama wali', json['agama_wali']),
      row('Kewarganegaraan wali', json['kewarganegaraan_wali']),
      row('Pendidikan terakhir wali', json['pendidikan_wali']),
      row('Pekerjaan wali', json['pekerjaan_wali']),
      row('Penghasilan wali', json['penghasilan_wali']),
      row('Nomor telepon/HP wali', json['nomor_hp_wali']),
      row('Alamat wali - Jalan', json['wali_alamat_jalan']),
      row('Alamat wali - RT/RW', json['wali_alamat_rt_rw']),
      row('Alamat wali - Desa', json['wali_alamat_desa']),
      row('Alamat wali - Kecamatan', json['wali_alamat_kecamatan']),
      row('Alamat wali - Kabupaten', json['wali_alamat_kabupaten']),
      row('Alamat wali - Provinsi', json['wali_alamat_provinsi']),
      row('Alamat wali - Kode pos', json['wali_alamat_kode_pos']),
    ]);

    addSection('G. Meninggalkan Sekolah dan Tamat Belajar', [
      dateRow('Tanggal meninggalkan sekolah', json['tanggal_keluar']),
      row('Alasan meninggalkan sekolah', json['alasan_keluar']),
      row('Kelas terakhir', json['kelas_keluar']),
      row('Sekolah tujuan', json['sekolah_tujuan']),
      dateRow('Tanggal SKL', json['tanggal_keluar']),
      row('Nomor SKL', json['nomor_skl']),
      dateRow('Tanggal ijazah SMA', json['tanggal_ijazah_sma']),
      row('Nomor ijazah SMA', json['nomor_ijazah_sma']),
      row('Nomor transkrip nilai', json['nomor_transkrip']),
      row('Nomor peserta PSAJ', json['nomor_peserta_psaj']),
      row('Tahun lulus', json['tahun_lulus']),
    ]);

    addSection('H. Keterangan Setelah Selesai Pendidikan', [
      row('Melanjutkan studi / bekerja', json['kegiatan_setelah_lulus']),
    ]);
    addSection('I. Catatan', [row('Catatan', json['catatan'])]);

    return BiodataData(
      sections: sections,
      photos: [
        _foto(json, 'foto_masuk_2x3', 'Foto masuk 2x3'),
        _foto(json, 'foto_masuk_3x4', 'Foto masuk 3x4'),
        _foto(json, 'foto_keluar_2x3', 'Foto keluar 2x3'),
        _foto(json, 'foto_keluar_3x4', 'Foto keluar 3x4'),
      ].whereType<BiodataPhoto>().toList(growable: false),
    );
  }
}

BiodataPhoto? _foto(Map<String, dynamic> json, String key, String label) {
  final uri = _teks(json[key]);
  if (uri == null) return null;

  final match = RegExp(
    r'^data:image/(?:jpeg|png|webp);base64,([A-Za-z0-9+/]+={0,2})$',
  ).firstMatch(uri);
  if (match == null) {
    throw const FormatException('Foto biodata dari server tidak valid.');
  }

  try {
    return BiodataPhoto(label: label, bytes: base64Decode(match.group(1)!));
  } on FormatException {
    throw const FormatException('Foto biodata dari server tidak valid.');
  }
}

String? _teks(Object? value) {
  final String? text = value?.toString().trim();
  return text == null || text.isEmpty || text == '-' ? null : text;
}

String? _angka(Object? value) {
  if (value is! num) {
    final text = _teks(value);
    return text != null && num.tryParse(text) != null
        ? text.replaceAll('.', ',')
        : text;
  }
  return value == value.roundToDouble()
      ? value.toInt().toString()
      : value.toString().replaceAll('.', ',');
}
