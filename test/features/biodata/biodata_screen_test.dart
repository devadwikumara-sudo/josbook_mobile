import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:josbook_mobile/features/biodata/biodata_model.dart';
import 'package:josbook_mobile/features/biodata/biodata_screen.dart';
import 'package:josbook_mobile/features/biodata/biodata_service.dart';

void main() {
  testWidgets('shows complete populated biodata from the service', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(home: BiodataScreen(service: _BiodataService(_biodataApi))),
    );
    await tester.pumpAndSettle();

    expect(find.text('Siswa dari API'), findsOneWidget);
    expect(find.text('0012345678'), findsOneWidget);
    expect(find.text('A. Keterangan Peserta Didik'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('D. Keterangan Pendidikan'),
      500,
      scrollable: find.byType(Scrollable),
    );
    await tester.pumpAndSettle();
    expect(find.text('D. Keterangan Pendidikan'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('E. Keterangan Orang Tua Kandung'),
      500,
      scrollable: find.byType(Scrollable),
    );
    await tester.pumpAndSettle();

    expect(find.text('E. Keterangan Orang Tua Kandung'), findsOneWidget);
    expect(find.text('Nama ayah'), findsOneWidget);
    expect(find.text('Bapak API'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Tahun lulus'),
      500,
      scrollable: find.byType(Scrollable),
    );
    await tester.pumpAndSettle();

    expect(find.text('Tahun lulus'), findsOneWidget);
    expect(find.text('2027'), findsOneWidget);
    expect(find.text('Pekerjaan ibu'), findsNothing);
    expect(find.text('Indra Kusuma'), findsNothing);
  });
}

final BiodataData _biodataApi = BiodataData.dariJson({
  'nama': 'Siswa dari API',
  'nisn': '0012345678',
  'nama_panggilan': 'Ayu',
  'jenis_kelamin': 'P',
  'kewarganegaraan': 'Indonesia',
  'alamat_jalan': 'Jalan Melati',
  'golongan_darah': 'O',
  'sekolah_asal': 'SMP Negeri 1',
  'jenis_registrasi': 'Siswa Baru',
  'kelas_diterima': 'X',
  'rombel_diterima': '2',
  'tanggal_diterima': '2024-07-15',
  'nama_ayah': 'Bapak API',
  'tahun_lulus': '2027',
});

class _BiodataService extends BiodataService {
  _BiodataService(this.data);

  final BiodataData data;

  @override
  Future<BiodataData> ambil() async => data;
}
