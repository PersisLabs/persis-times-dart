// Uji paritas Vincenty / jarak safar (prefix `vc.`) terhadap fixture extras.
import 'package:persislabs_persis_times/persislabs_persis_times.dart';
import 'package:test/test.dart';

import 'support/parity.dart';

Object? _dispatch(String fn, List<Object?> a) {
  double d(int i) => toDouble(a[i]);
  switch (fn) {
    case 'vc.vincentyLokasi1':
      return Vincenty.vincentyLokasi1(d(0), d(1), d(2), d(3), a[4]! as String);
    case 'vc.hitungKm':
      return Vincenty.hitungJarakKm(d(0), d(1), d(2), d(3));
    case 'vc.parseKoordinat':
      return Vincenty.parseKoordinat(a[0]! as String);
  }
  throw ArgumentError('fn tidak dikenal: $fn');
}

void main() {
  test('paritas extras vc.*', () {
    final n = runParity('extras', _dispatch, only: (fn) => fn.startsWith('vc.'));
    expect(n, 49);
  });

  test('vincentyDistance konsisten dengan vincentyLokasi1', () {
    final r = Vincenty.vincentyDistance(-6.917464, 107.619123, -6.971087, 107.517437);
    expect(r.jarakKm, Vincenty.hitungJarakKm(-6.917464, 107.619123, -6.971087, 107.517437));
    expect(r.jarakMeter, Vincenty.vincentyLokasi1(107.517437, -6.971087, -6.917464, 107.619123));
    expect(r.azimutAwal, Vincenty.vincentyLokasi1(107.517437, -6.971087, -6.917464, 107.619123, 'QtoP'));
    expect(r.azimutBalik, Vincenty.vincentyLokasi1(107.517437, -6.971087, -6.917464, 107.619123, 'PtoQ'));
  });
}
