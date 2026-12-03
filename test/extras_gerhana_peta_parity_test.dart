// Paritas lingkaran kontak gerhana Bulan (fixture `extras`, prefix `le.`) dengan kode aplikasi PERSIS TIMES.
import 'package:persislabs_persis_times/src/extras/gerhana_bulan_peta.dart';
import 'package:test/test.dart';

import 'support/parity.dart';

void main() {
  Object? dispatch(String fn, List<Object?> a) {
    switch (fn) {
      case 'le.buildContactCircles':
        final contacts = (a[0]! as Map<String, Object?>);
        return [
          for (final c in GerhanaBulanPeta.buildContactCircles((k) => toDoubleN(contacts[k])))
            {
              'key': c.key,
              'n': c.points.length,
              'points': [for (var i = 0; i < c.points.length; i += 45) c.points[i]],
              'segments': [for (final s in GerhanaBulanPeta.splitAtAntimeridian(c.points)) s.length],
            },
        ];
      default:
        throw ArgumentError('fn tidak dikenal: $fn');
    }
  }

  test('paritas extras le.* (lingkaran kontak gerhana Bulan)', () {
    expect(runParity('extras', dispatch, only: (fn) => fn.startsWith('le.')), 1);
  });
}
