// Posisi Matahari & Bulan: ringkasan efemeris, fungsi tingkat rendah, Meeus, dan format sudut/jam.
import 'package:persislabs_persis_times/persislabs_persis_times.dart';

void main() {
  final mf = MathFunction();
  final jdc = JulianDay();
  final (gLon, gLat, elev) = (106.8456, -6.2088, 8.0);

  // 1) Ringkasan efemeris siap pakai (geosentris & toposentris), 2 Des 2026 06:00 WIB.
  //    deltaTOverride null = otomatis.
  final SunResult sun = SunService().calculate(
    tglM: 2,
    blnM: 12,
    thnM: 2026,
    jam: 6,
    menit: 0,
    detik: 0,
    gLon: gLon,
    gLat: gLat,
    elev: elev,
    tmZn: 7,
    temp: 27,
    pres: 1010,
  );
  final MoonResult moon = MoonService().calculate(
    tglM: 2,
    blnM: 12,
    thnM: 2026,
    jam: 6,
    menit: 0,
    detik: 0,
    gLon: gLon,
    gLat: gLat,
    elev: elev,
    tmZn: 7,
    temp: 27,
    pres: 1010,
  );
  print('2 Des 2026 06:00 WIB, Jakarta (JD ${sun.jd}, ΔT ${mf.roundDouble(sun.deltaT, 2)} s)');
  print(
    '  Matahari: deklinasi ${mf.dddms(sun.geoDeclinationApparent, sdp: 1)}, '
    'jarak ${mf.roundDouble(sun.geoDistanceAu, 6)} AU',
  );
  print(
    '  Bulan   : RA ${mf.dhhms(moon.geoRightAscensionApparent / 15, secDecPlaces: 1)}, '
    'deklinasi ${mf.dddms(moon.geoDeclinationApparent, sdp: 1)}',
  );
  print(
    '            jarak ${mf.roundDouble(moon.geoDistanceKm, 0)} km, '
    'iluminasi ${mf.roundDouble(moon.geoIlluminatedFraction, 1)}%',
  );
  print(
    '            tinggi ${mf.roundDouble(moon.topoAltitudeCenterObserved, 2)}°, '
    'azimut ${mf.roundDouble(moon.topoAzimuthApparent, 2)}°',
  );
  String jamLokal(double? x) {
    if (x == null || x == 0) return '-';
    return mf.dhhm(double.parse(jdc.jdkm(x, 7, 'JAMDES')), optResult: 'HH:MM');
  }

  print(
    '            terbit ${jamLokal(moon.jdMoonRise)}, transit ${jamLokal(moon.jdMoonTransit)}, '
    'terbenam ${jamLokal(moon.jdMoonSet)} WIB',
  );

  // 2) Fungsi tingkat rendah: argumen (jd UT, deltaT, bujur, lintang, elevasi, ...).
  final jd = jdc.kmjd(2, 12, 2026, 6, 7);
  final dT = DynamicalTime().deltaT(jd);
  final sf = SunFunction();
  final mo = MoonFunction();
  print('\nFungsi tingkat rendah:');
  print('  bujur ekliptika Matahari (apparent) ${mf.roundDouble(sf.sunGeocentricLongitude(jd, dT, 'Appa'), 6)}°');
  print(
    '  equation of time                   ${mf.dhhms(sf.equationOfTime(jd, dT), optResult: 'MMSS', secDecPlaces: 1, posNegSign: '+-')}',
  );
  print(
    '  tinggi Bulan toposentris (htc)     '
    '${mf.roundDouble(mo.moonTopocentricAltitude(jd, dT, gLon, gLat, elev, 1010, 27, 'htc'), 4)}°',
  );
  print('  elongasi Bulan–Matahari (geo)      ${mf.roundDouble(mo.moonSunGeocentricElongation(jd, dT), 4)}°');

  // 3) Algoritma Meeus (lebih ringan, presisi sedikit di bawah VSOP87/ELP).
  final sc = SunCalculator();
  print(
    '  deklinasi Matahari Meeus vs VSOP   ${mf.roundDouble(sc.sunGeocentricDeclination(jd, dT), 6)}° vs '
    '${mf.roundDouble(sf.sunGeocentricDeclination(jd, dT), 6)}°',
  );

  // 4) Format sudut & jam.
  print('\nFormat:');
  print('  dddms(-6.2088, LINTANG)  ${mf.dddms(-6.2088, sdp: 2, posNegSign: 'L')}');
  print('  dddms(106.8456, BUJUR)   ${mf.dddms(106.8456, sdp: 2, posNegSign: 'B')}');
  print('  dhhms(17.9333)           ${mf.dhhms(17.9333)}');
  print('  dhhm(17.9333)            ${mf.dhhm(17.9333)}');
}
