// Paritas fase Bulan setahun (fixture `extras`, prefix `mp.`) dengan kode aplikasi PERSIS TIMES.
import 'package:persislabs_persis_times/src/extras/fase_bulan.dart';
import 'package:test/test.dart';

import 'support/parity.dart';

void main() {
  Object? dispatch(String fn, List<Object?> a) => switch (fn) {
    'mp.computeYearEvents' => FaseBulan.faseBulanSetahun(a[0]! as int, toDouble(a[1])),
    _ => throw ArgumentError('fn tidak dikenal: $fn'),
  };

  test('paritas extras mp.* (fase Bulan setahun)', () {
    expect(runParity('extras', dispatch, only: (fn) => fn.startsWith('mp.')), 3);
  });
}
