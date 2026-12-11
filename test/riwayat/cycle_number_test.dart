import 'package:bugarin_mobile/features/auth/models/progress_cycle.dart';
import 'package:bugarin_mobile/features/riwayat/cycle_number.dart';
import 'package:flutter_test/flutter_test.dart';

ProgressCycle _cycle({
  required int id,
  required String tanggalMulai,
  String status = 'selesai',
  int? nomorSiklus,
}) {
  return ProgressCycle(
    id: id,
    klienId: 10,
    nomorSiklus: nomorSiklus,
    bbAwalKg: 80,
    bbTujuanKg: 75,
    tujuan: 'turun_bb',
    durasiHari: 30,
    targetKaloriPerHari: 2000,
    streak: 1,
    status: status,
    tanggalMulai: tanggalMulai,
  );
}

void main() {
  group('ProgressCycle.fromJson', () {
    test('membaca nomorSiklus ketika disediakan backend', () {
      final cycle = ProgressCycle.fromJson({
        'id': 115,
        'klienId': 10,
        'nomorSiklus': 1,
        'bbAwalKg': 82,
        'bbTujuanKg': 77,
        'tujuan': 'turun_bb',
        'durasiHari': 90,
        'targetKaloriPerHari': 2011,
        'streak': 1,
        'status': 'aktif',
        'tanggalMulai': '2026-12-10',
      });

      expect(cycle.id, 115);
      expect(cycle.nomorSiklus, 1);
    });

    test('nomorSiklus bernilai null bila backend belum mengirimkannya', () {
      final cycle = ProgressCycle.fromJson({
        'id': 115,
        'klienId': 10,
        'bbAwalKg': 82,
        'bbTujuanKg': 77,
        'tujuan': 'turun_bb',
        'durasiHari': 90,
        'targetKaloriPerHari': 2011,
        'streak': 1,
        'status': 'aktif',
        'tanggalMulai': '2026-12-10',
      });

      expect(cycle.id, 115);
      expect(cycle.nomorSiklus, isNull);
    });
  });

  group('buildCycleNumberMap', () {
    test('klien baru dengan 1 siklus id=115 tanpa nomorSiklus -> Siklus #1', () {
      final cycles = [_cycle(id: 115, tanggalMulai: '2026-12-10', status: 'aktif')];
      final map = buildCycleNumberMap(cycles);

      expect(map[115], 1);
    });

    test('memprioritaskan nomorSiklus dari backend', () {
      final cycles = [
        _cycle(id: 115, tanggalMulai: '2026-12-10', status: 'aktif', nomorSiklus: 3),
        _cycle(id: 105, tanggalMulai: '2026-11-10', nomorSiklus: 2),
        _cycle(id: 88, tanggalMulai: '2026-10-01', nomorSiklus: 1),
      ];
      final map = buildCycleNumberMap(cycles);

      expect(map[88], 1);
      expect(map[105], 2);
      expect(map[115], 3);
    });

    test('fallback kronologis 1..N dan konsisten saat daftar difilter', () {
      final allCycles = [
        _cycle(id: 115, tanggalMulai: '2026-12-10', status: 'aktif'),
        _cycle(id: 105, tanggalMulai: '2026-11-10', status: 'selesai'),
        _cycle(id: 88, tanggalMulai: '2026-10-01', status: 'selesai'),
      ];
      final map = buildCycleNumberMap(allCycles);

      final onlyActive = allCycles.where((c) => c.isActive).toList();
      expect(onlyActive.length, 1);
      expect(map[onlyActive.first.id], 3);

      final onlyFinished = allCycles.where((c) => !c.isActive).toList();
      expect(onlyFinished.map((c) => map[c.id]).toList(), [2, 1]);
    });

    test('tie-breaker tanggalMulai sama menggunakan id ASC', () {
      final cycles = [
        _cycle(id: 118, tanggalMulai: '2026-12-10', status: 'aktif'),
        _cycle(id: 115, tanggalMulai: '2026-12-10', status: 'selesai'),
      ];
      final map = buildCycleNumberMap(cycles);

      expect(map[115], 1);
      expect(map[118], 2);
    });
  });
}
