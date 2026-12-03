// Paritas hari raya & Ramadan (fixture `extras`, prefix `hr.`) dengan kode aplikasi PERSIS TIMES.
import 'package:persislabs_persis_times/src/extras/hari_raya.dart';
import 'package:test/test.dart';

import 'support/parity.dart';

void main() {
  // Satu RamadanHelper per kunci kalender (helper menyimpan cache), sama seperti uji TS dan Java.
  final ramadan = <String, RamadanHelper>{};

  Object? dispatch(String fn, List<Object?> a) => switch (fn) {
    'hr.hitungHariRaya' => HariRaya.hitungHariRaya(a[0]! as String, DateTime(a[1]! as int, a[2]! as int, a[3]! as int)),
    'hr.cjdnAwalBulan' => HariRaya.cjdnAwalBulan(a[0]! as String, a[1]! as int, a[2]! as int),
    'hr.isRamadanMalam' =>
      ramadan
          .putIfAbsent(a[3]! as String, RamadanHelper.new)
          .isRamadanMalam(a[0]! as int, a[1]! as int, a[2]! as int, a[3]! as String),
    _ => throw ArgumentError('fn tidak dikenal: $fn'),
  };

  test('paritas extras hr.* (hari raya & Ramadan)', () {
    expect(runParity('extras', dispatch, only: (fn) => fn.startsWith('hr.')), 84);
  });
}
