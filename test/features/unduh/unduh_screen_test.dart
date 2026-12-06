import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:josbook_mobile/features/nilai/nilai_model.dart';
import 'package:josbook_mobile/features/nilai/nilai_service.dart';
import 'package:josbook_mobile/features/unduh/unduh_screen.dart';
import 'package:josbook_mobile/features/unduh/unduh_service.dart';

void main() {
  testWidgets('uses only completed API periods for download selections', (
    tester,
  ) async {
    final periodeService = _FakeNilaiService([
      const NilaiPeriode(tahunAjaran: '2025/2026', semester: 'Ganjil'),
      const NilaiPeriode(tahunAjaran: '2024/2025', semester: 'Genap'),
    ]);
    final unduhService = _FakeUnduhService();

    await tester.pumpWidget(_app(periodeService, unduhService));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Nilai').first);
    await tester.pumpAndSettle();
    expect(find.text('2025/2026'), findsOneWidget);
    expect(find.text('Ganjil'), findsOneWidget);
    expect(find.text('Genap'), findsNothing);

    await tester.tap(find.byType(DropdownButton<String>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('2024/2025').last);
    await tester.pumpAndSettle();

    expect(find.text('Genap'), findsOneWidget);
    expect(find.text('Ganjil'), findsNothing);
    await tester.tap(find.text('Unduh PDF'));
    await tester.pumpAndSettle();

    expect(unduhService.jenis, JenisUnduhan.nilai);
    expect(unduhService.tahunAjaran, '2024/2025');
    expect(unduhService.semester, 'Genap');
  });

  testWidgets('Biodata downloads without period selections or parameters', (
    tester,
  ) async {
    final unduhService = _FakeUnduhService();

    await tester.pumpWidget(_app(_FakeNilaiService(const []), unduhService));
    await tester.pumpAndSettle();

    expect(find.text('2025/2026'), findsNothing);
    expect(find.text('Ganjil'), findsNothing);
    expect(find.text('Genap'), findsNothing);

    await tester.tap(find.text('Unduh PDF'));
    await tester.pumpAndSettle();

    expect(unduhService.jenis, JenisUnduhan.biodata);
    expect(unduhService.tahunAjaran, isNull);
    expect(unduhService.semester, isNull);
  });

  testWidgets('Semua exposes and sends the web PDF filters', (tester) async {
    final periodeService = _FakeNilaiService([
      const NilaiPeriode(
        tahunAjaran: '2024/2025',
        semester: 'Ganjil',
        kelas: 'X-2',
      ),
      const NilaiPeriode(
        tahunAjaran: '2025/2026',
        semester: 'Ganjil',
        kelas: 'XI-1',
      ),
    ]);
    final unduhService = _FakeUnduhService();

    await tester.pumpWidget(_app(periodeService, unduhService));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Semua'));
    await tester.pumpAndSettle();

    expect(find.text('Slot akademik'), findsOneWidget);
    expect(find.text('Kokurikuler & ketidakhadiran'), findsOneWidget);
    expect(find.text('Sembunyikan slot kosong'), findsOneWidget);

    tester
        .widget<DropdownButton<String>>(
          find.byKey(const ValueKey('filter-semester')),
        )
        .onChanged!('Ganjil');
    await tester.pump();
    tester
        .widget<DropdownButton<String>>(
          find.byKey(const ValueKey('filter-kelas')),
        )
        .onChanged!('X-2');
    await tester.pump();
    tester
        .widget<DropdownButton<String>>(
          find.byKey(const ValueKey('filter-tahun-ajaran')),
        )
        .onChanged!('2024/2025');
    await tester.pump();
    tester
        .widget<FilterChip>(find.widgetWithText(FilterChip, 'Biodata'))
        .onSelected!(false);
    await tester.pump();

    tester
        .widget<FilledButton>(find.widgetWithText(FilledButton, 'Unduh PDF'))
        .onPressed!();
    await tester.pumpAndSettle();

    expect(unduhService.jenis, JenisUnduhan.semua);
    expect(unduhService.tahunAjaran, isNull);
    expect(unduhService.semester, isNull);
    expect(unduhService.filterSemua?.biodata, isFalse);
    expect(unduhService.filterSemua?.semester, 'Ganjil');
    expect(unduhService.filterSemua?.kelas, 'X-2');
    expect(unduhService.filterSemua?.tahunAjaran, '2024/2025');
    final query = unduhService.filterSemua!.toQuery();
    expect(query['bio'], 0);
    expect(query.containsKey('slots_present'), isFalse);
  });

  testWidgets('Semua shows the inferred three-year school range', (
    tester,
  ) async {
    final periodeService = _FakeNilaiService(
      [
        const NilaiPeriode(
          tahunAjaran: '2026/2027',
          semester: 'Ganjil',
          kelas: 'XII-1',
        ),
      ],
      tahunAjaranUnduhan: const ['2024/2025', '2025/2026', '2026/2027'],
    );

    await tester.pumpWidget(_app(periodeService, _FakeUnduhService()));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Semua'));
    await tester.pumpAndSettle();

    final dropdown = tester.widget<DropdownButton<String>>(
      find.byKey(const ValueKey('filter-tahun-ajaran')),
    );
    expect(dropdown.items!.map((item) => item.value), [
      'Semua',
      '2024/2025',
      '2025/2026',
      '2026/2027',
    ]);
  });

  testWidgets('Semua remains available when only inferred years are returned', (
    tester,
  ) async {
    final periodeService = _FakeNilaiService(
      const [],
      tahunAjaranUnduhan: const ['2024/2025'],
    );

    await tester.pumpWidget(_app(periodeService, _FakeUnduhService()));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Semua'));
    await tester.pumpAndSettle();

    final dropdown = tester.widget<DropdownButton<String>>(
      find.byKey(const ValueKey('filter-tahun-ajaran')),
    );
    expect(dropdown.items!.map((item) => item.value), ['Semua', '2024/2025']);
  });

  test(
    'semester Semua includes the selected grade slots in the API filter',
    () {
      const filter = FilterUnduhanSemua(
        biodata: true,
        nilai: true,
        hadir: true,
        ekskul: true,
        kenaikanKelas: true,
        tingkat: ['X', 'XII'],
        semester: 'Semua',
        kelas: 'Semua',
        tahunAjaran: 'Semua',
        sembunyikanSlotKosong: false,
      );

      expect(filter.toQuery()['slots[0]'], 'X');
      expect(filter.toQuery()['slots[1]'], 'XII');
      expect(filter.toQuery()['slots_present'], 1);
    },
  );
}

Widget _app(NilaiService periodeService, UnduhService unduhService) {
  return MaterialApp(
    home: UnduhScreen(periodeService: periodeService, service: unduhService),
  );
}

class _FakeNilaiService implements NilaiService {
  const _FakeNilaiService(this.periode, {this.tahunAjaranUnduhan});

  final List<NilaiPeriode> periode;
  final List<String>? tahunAjaranUnduhan;

  @override
  Future<List<NilaiPeriode>> ambilPeriode() async => periode;

  @override
  Future<List<String>> ambilTahunAjaranUnduhan() async =>
      tahunAjaranUnduhan ??
      (periode.map((item) => item.tahunAjaran).toSet().toList()..sort());

  @override
  Future<NilaiData> ambilNilai(NilaiPeriode periode) {
    throw UnimplementedError();
  }
}

class _FakeUnduhService extends UnduhService {
  JenisUnduhan? jenis;
  String? tahunAjaran;
  String? semester;
  FilterUnduhanSemua? filterSemua;

  @override
  Future<void> unduh({
    required JenisUnduhan jenis,
    String? tahunAjaran,
    int? tahunAjaranId,
    String? semester,
    FilterUnduhanSemua? filterSemua,
  }) async {
    this.jenis = jenis;
    this.tahunAjaran = tahunAjaran;
    this.semester = semester;
    this.filterSemua = filterSemua;
  }
}
