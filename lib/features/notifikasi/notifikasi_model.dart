class Notifikasi {
  const Notifikasi({
    required this.id,
    required this.judul,
    required this.deskripsi,
    required this.waktu,
    required this.jenis,
    required this.dibaca,
  });

  final String id;
  final String judul;
  final String deskripsi;
  final String waktu;
  final String jenis;
  final bool dibaca;

  Notifikasi tandaiDibaca() => Notifikasi(
    id: id,
    judul: judul,
    deskripsi: deskripsi,
    waktu: waktu,
    jenis: jenis,
    dibaca: true,
  );

  factory Notifikasi.dariJson(Map<String, dynamic> json) {
    final Object? id = json['id'] ?? json['id_notifikasi'];
    final Object? judul = json['judul'] ?? json['title'];
    final Object? deskripsi =
        json['isi'] ??
        json['deskripsi'] ??
        json['pesan'] ??
        json['message'] ??
        '';
    final Object? waktu =
        json['waktu'] ?? json['created_at'] ?? json['tanggal'];
    final Object? jenis = json['jenis'] ?? json['type'];
    final Object? statusDibaca =
        json['dibaca'] ??
        json['is_read'] ??
        json['read'] ??
        json['dibaca_pada'] ??
        json['read_at'];

    if (id == null ||
        id.toString().trim().isEmpty ||
        judul is! String ||
        deskripsi is! String ||
        waktu == null ||
        (jenis != null && jenis is! String)) {
      throw const FormatException('Data notifikasi dari server tidak valid.');
    }

    return Notifikasi(
      id: id.toString(),
      judul: judul,
      deskripsi: deskripsi,
      waktu: waktu.toString(),
      jenis: jenis?.toString() ?? 'info',
      dibaca: _statusSudahDibaca(statusDibaca),
    );
  }
}

class DaftarNotifikasi {
  const DaftarNotifikasi({
    required this.items,
    required this.jumlahBelumDibaca,
  });

  final List<Notifikasi> items;
  final int jumlahBelumDibaca;

  factory DaftarNotifikasi.dariJson(Map<String, dynamic> json) {
    final Object? isi = json['data'];
    Object? data = isi;
    Object? jumlah =
        json['belum_dibaca'] ??
        json['jumlah_belum_dibaca'] ??
        json['unread_count'];

    if (isi is Map) {
      final Map<String, dynamic> dataMap = Map<String, dynamic>.from(isi);
      data =
          dataMap['notifikasi'] ??
          dataMap['notifications'] ??
          dataMap['items'] ??
          dataMap['data'] ??
          dataMap['list'];
      jumlah =
          dataMap['belum_dibaca'] ??
          dataMap['jumlah_belum_dibaca'] ??
          dataMap['unread_count'] ??
          jumlah;
    } else if (isi is List) {
      data = isi;
    }

    if (data is! List) {
      throw const FormatException('Daftar notifikasi dari server tidak valid.');
    }

    final items = data
        .map((item) {
          if (item is! Map) {
            throw const FormatException(
              'Data notifikasi dari server tidak valid.',
            );
          }
          return Notifikasi.dariJson(Map<String, dynamic>.from(item));
        })
        .toList(growable: false);

    return DaftarNotifikasi(
      items: items,
      jumlahBelumDibaca:
          _jumlahBelumDibaca(jumlah) ??
          items.where((item) => !item.dibaca).length,
    );
  }
}

bool _statusSudahDibaca(Object? status) {
  if (status == null) return false;
  if (status is bool) return status;
  if (status is num) return status != 0;
  if (status is String) {
    final String nilai = status.toLowerCase().trim();
    if (nilai.isEmpty ||
        nilai == '0' ||
        nilai == 'false' ||
        nilai == 'belum_dibaca') {
      return false;
    }
    return nilai == '1' ||
        nilai == 'true' ||
        nilai == 'dibaca' ||
        nilai == 'dibaca_pada' ||
        status.isNotEmpty;
  }
  return true;
}

int? _jumlahBelumDibaca(Object? jumlah) {
  if (jumlah is int) return jumlah >= 0 ? jumlah : null;
  if (jumlah is num) {
    final int nilai = jumlah.toInt();
    return nilai >= 0 ? nilai : null;
  }
  if (jumlah is String) return int.tryParse(jumlah);
  return null;
}
