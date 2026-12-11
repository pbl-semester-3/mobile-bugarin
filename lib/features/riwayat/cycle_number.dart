import '../auth/models/progress_cycle.dart';

/// Memetakan `cycle.id` -> nomor urut siklus per-klien (`1..N`).
///
/// Menggunakan `nomorSiklus` dari backend bila tersedia; bila belum ada (mis.
/// backend belum deploy atau cache lama), dihitung kronologis berdasarkan
/// `tanggalMulai` ASC dengan tie-breaker `id` ASC dari seluruh siklus klien.
Map<int, int> buildCycleNumberMap(List<ProgressCycle> cycles) {
  final chronological = List<ProgressCycle>.from(cycles)
    ..sort((a, b) {
      final byDate = a.tanggalMulai.compareTo(b.tanggalMulai);
      return byDate != 0 ? byDate : a.id.compareTo(b.id);
    });

  final result = <int, int>{};
  for (var i = 0; i < chronological.length; i++) {
    final cycle = chronological[i];
    result[cycle.id] = cycle.nomorSiklus ?? (i + 1);
  }
  return result;
}
