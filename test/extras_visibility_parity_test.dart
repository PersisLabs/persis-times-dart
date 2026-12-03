// Uji paritas VisibilityEngine (kasus `ve.*` di fixture extras) terhadap salinan kode aplikasi PERSIS TIMES.
import 'package:persislabs_persis_times/persislabs_persis_times.dart';
import 'package:test/test.dart';

import 'support/parity.dart';

int _i(Object? v) => (v! as num).toInt();

SunLike _sn(Object? a) => a == 'meeus' ? SunLike.meeus() : SunLike.vsop87();

MoonLike _mo(Object? a) => a == 'meeus' ? MoonLike.meeus() : MoonLike.elpmpp02();

Object? _dispatch(String fn, List<Object?> a) {
  double d(int i) => toDouble(a[i]);
  switch (fn) {
    case 've.qOdeh':
      return VisibilityEngine.qOdeh(d(0), d(1));
    case 've.qYallop':
      return VisibilityEngine.qYallop(d(0), d(1));
    case 've.bruin':
      return VisibilityEngine.bruin(d(0), d(1));
    case 've.maunder':
      return VisibilityEngine.maunder(d(0), d(1));
    case 've.saao':
      return VisibilityEngine.saao(d(0), d(1));
    case 've.bisectLinear':
      final k = d(0), c = d(1), thr = d(2), lim = d(3);
      return VisibilityEngine.bisect((lon) => lon > lim ? double.negativeInfinity : lon * k + c, thr);
    case 've.calcSunset':
      return VisibilityEngine.calcSunset(_i(a[0]), _i(a[1]), _i(a[2]), d(3), d(4), _sn(a[5]));
    case 've.sunsetValues':
      return VisibilityEngine.sunsetValues(_i(a[0]), _i(a[1]), _i(a[2]), d(3), d(4), d(5), _sn(a[6]), _mo(a[6]));
    case 've.ghurub00UTCode':
      return VisibilityEngine.ghurub00UTCode(_i(a[0]), _i(a[1]), _i(a[2]), d(3), d(4), _sn(a[5]));
    case 've.bisectMoonAlt0':
      return VisibilityEngine.bisectMoonAlt0(_i(a[0]), _i(a[1]), _i(a[2]), d(3), _sn(a[4]), _mo(a[4]));
    case 've.bisectIjtimakTopo':
      return VisibilityEngine.bisectIjtimakTopo(
        _i(a[0]),
        _i(a[1]),
        _i(a[2]),
        d(3),
        _i(a[4]),
        _i(a[5]),
        _sn(a[6]),
        _mo(a[6]),
      );
    case 've.bisectAltLine':
      return VisibilityEngine.bisectAltLine(_i(a[0]), _i(a[1]), _i(a[2]), d(3), d(4), _sn(a[5]), _mo(a[5]));
    case 've.bisectSunset00UT':
      return VisibilityEngine.bisectSunset00UT(_i(a[0]), _i(a[1]), _i(a[2]), d(3), _sn(a[4]));
    case 've.calcFajarNZUTC':
      return VisibilityEngine.calcFajarNZUTC(d(0), d(1), _sn(a[2]));
    case 've.computeVisibility':
      return VisibilityEngine.computeVisibility(
        VisibilityComputeParams.fromJson((a[0]! as Map<Object?, Object?>).cast<String, Object?>()),
      );
  }
  throw UnimplementedError('fn tidak dikenal: $fn');
}

void main() {
  test('paritas extras: VisibilityEngine (ve.*)', () {
    final n = runParity('extras', _dispatch, only: (fn) => fn.startsWith('ve.'));
    expect(n, greaterThan(0));
    print('ve.*: $n kasus lolos');
  }, timeout: const Timeout(Duration(minutes: 10)));
}
