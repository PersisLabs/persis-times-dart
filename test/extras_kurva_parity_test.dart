// Uji paritas Kurva Visibilitas (prefix `kv.`) terhadap fixture extras.
import 'package:persislabs_persis_times/persislabs_persis_times.dart';
import 'package:test/test.dart';

import 'support/parity.dart';

Map<String, Object?> _m(Object? o) => (o! as Map<Object?, Object?>).cast<String, Object?>();

Object? _dispatch(String fn, List<Object?> a) {
  double d(int i) => toDouble(a[i]);
  switch (fn) {
    case 'kv.toMari':
      return KurvaVisib.toMari(d(0));
    case 'kv.fromMari':
      return KurvaVisib.fromMari(d(0));
    case 'kv.odehQ':
      return KurvaVisib.odehQ(d(0), d(1), d(2), d(3));
    case 'kv.dazAt':
      return KurvaVisib.dazPadaTinggi(d(0), d(1), d(2));
    case 'kv.odeh':
      return KurvaVisib.batasZonaOdeh(d(0), d(1), d(2), d(3));
    case 'kv.compute':
      final p = _m(a[0]);
      final cities = [
        for (final co in p['cities']! as List<Object?>)
          () {
            final c = _m(co);
            return KurvaCity(
              key: c['key']! as String,
              name: c['name']! as String,
              prov: c['prov']! as String,
              lat: toDouble(c['lat']),
              lon: toDouble(c['lon']),
              elev: toDoubleN(c['elev']),
              tz: toDoubleN(c['tz']),
            );
          }(),
      ];
      final r = KurvaVisib.computeKurvaVisib(
        KurvaVisibParams(
          blnH: toDouble(p['blnH']).toInt(),
          thnH: toDouble(p['thnH']).toInt(),
          tbhHari: toDouble(p['tbhHari']).toInt(),
          cities: cities,
        ),
      );
      return {
        ...r.toJson(),
        'zones': [for (final pt in r.points) KurvaVisib.zonaOdeh(pt)?.value],
        'mabims364G': [for (final pt in r.points) KurvaVisib.memenuhiMabims364G(pt)],
        'refs': KurvaVisib.refsFor(r.points),
      };
  }
  throw ArgumentError('fn tidak dikenal: $fn');
}

void main() {
  test('paritas extras kv.*', () {
    final n = runParity('extras', _dispatch, only: (fn) => fn.startsWith('kv.'));
    expect(n, 119);
  });
}
