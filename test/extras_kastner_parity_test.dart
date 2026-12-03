// Uji paritas Kastner (prefix `ks.`) terhadap fixture extras.
import 'package:persislabs_persis_times/persislabs_persis_times.dart';
import 'package:test/test.dart';

import 'support/parity.dart';

double _d(Map<String, Object?> o, String k, double def) => o[k] == null ? def : toDouble(o[k]);

int _i(Map<String, Object?> o, String k) => toDouble(o[k]).toInt();

Map<String, Object?> _m(Object? o) => (o! as Map<Object?, Object?>).cast<String, Object?>();

/// `KastnerOptics(o)`: field yang tidak ada memakai default.
KastnerOptics _optics(Map<String, Object?> o) {
  const def = KastnerOptics();
  return KastnerOptics(
    n: _d(o, 'n', def.n),
    t: _d(o, 't', def.t),
    dsD: _d(o, 'dsD', def.dsD),
    usia: _d(o, 'usia', def.usia),
    d: _d(o, 'd', def.d),
    m: _d(o, 'm', def.m),
    thetaS: _d(o, 'thetaS', def.thetaS),
  );
}

Object? _dispatch(String fn, List<Object?> args) {
  switch (fn) {
    case 'ks.hitung':
      final p = _m(args[0]);
      final o = _m(p['obs']);
      final obs = KastnerObserver(
        name: o['name']! as String,
        lat: _d(o, 'lat', 0),
        lon: _d(o, 'lon', 0),
        elev: _d(o, 'elev', 0),
        tz: _d(o, 'tz', 7),
        temp: _d(o, 'temp', 10),
        pres: _d(o, 'pres', 1010),
      );
      final r = KastnerCalculator.hitung(
        KastnerInput(
          blnH: _i(p, 'blnH'),
          thnH: _i(p, 'thnH'),
          tambahHari: _i(p, 'tambahHari'),
          jumlahMenit: _i(p, 'jumlahMenit'),
          mode: KastnerMode.values.byName(p['mode']! as String),
          obs: obs,
          sky: _optics(_m(p['sky'])),
          hilal: _optics(_m(p['hilal'])),
        ),
      );
      return {...r.toJson(), 'csv': r.toCsv()};
    case 'ks.optics':
      final o = _optics(_m(args[0]));
      return {'ft': o.ft, 'de': o.de, 'dm': o.dm, 'fp': o.fp, 'fa': o.fa, 'fm': o.fm, 'fr': o.fr};
    case 'ks.gabungkanKata':
      return Kastner.gabungkanKata(args[0]! as String);
    case 'ks.lokasiUntukJudul':
      return Kastner.lokasiUntukJudul(args[0]! as String);
  }
  throw ArgumentError('fn tidak dikenal: $fn');
}

void main() {
  test('paritas extras ks.*', () {
    final n = runParity('extras', _dispatch, only: (fn) => fn.startsWith('ks.'));
    expect(n, 38);
  });

  test('Matahari tidak terbenam melempar StateError', () {
    expect(
      () => KastnerCalculator.hitung(
        const KastnerInput(
          blnH: 1,
          thnH: 1448,
          tambahHari: 0,
          jumlahMenit: 10,
          mode: KastnerMode.kasatMata,
          obs: KastnerObserver(name: 'X Kutub', lat: 80, lon: 15, tz: 1),
          sky: KastnerOptics(),
          hilal: KastnerOptics(),
        ),
      ),
      throwsStateError,
    );
  });
}
