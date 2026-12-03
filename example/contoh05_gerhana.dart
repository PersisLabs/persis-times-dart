// Gerhana Matahari (global & lokal) dan daftar gerhana Bulan/Matahari per rentang tahun Hijriah.
import 'package:persislabs_persis_times/persislabs_persis_times.dart';

void main() {
  final mf = MathFunction();
  final jd = JulianDay();
  String jam(double? x, double tz) {
    if (x == null) return '-';
    return mf.dhhms(double.parse(jd.jdkm(x, tz, 'JAMDES')), secDecPlaces: 0);
  }

  // 1) Gerhana Matahari global. blnH/thnH = bulan Hijriah tempat gerhana terjadi (akhir bulan).
  final solar = SolarEclipseService();
  final g = solar.solarEclipseGlobal(blnH: 9, thnH: 1445)!;
  print('Gerhana Matahari Ramadhan 1445 H (global):');
  print('  jenis       ${g.jenis}');
  print('  puncak      ${jd.jdkm(g.mxUT!, 0)} ${jam(g.mxUT, 0)} UT');
  print(
    '  di          ${mf.dddms(g.latMx!, sdp: 0, posNegSign: 'LAT')}, ${mf.dddms(g.lonMx!, sdp: 0, posNegSign: 'LON')}',
  );
  print('  magnitudo   ${mf.roundDouble(g.magnitude!, 4)}');
  print('  totalitas   ${mf.dhhms(g.durasiTotalitas!, optResult: 'MMSS', secDecPlaces: 0)} (di titik puncak)');
  print('  lebar jalur ${mf.roundDouble(g.lebar!, 0)} km');

  // 2) Gerhana Matahari lokal: 20 April 2023 dilihat dari Jakarta.
  final lokal = solar.solarEclipseLocal(
    blnH: 9,
    thnH: 1444,
    gLon: 106.8456,
    gLat: -6.2088,
    elev: 8,
    pres: 1010,
    temp: 27,
    tmZn: 7,
  )!;
  print('\nGerhana Matahari 20 April 2023 dari Jakarta:');
  print('  jenis       ${lokal.jenis}');
  print('  mulai       ${jam(lokal.u1UT, 7)} WIB');
  print('  puncak      ${jam(lokal.mxUT, 7)} WIB (tinggi Matahari ${mf.roundDouble(lokal.altMx!, 1)}°)');
  print('  selesai     ${jam(lokal.u4UT, 7)} WIB');
  print('  magnitudo   ${mf.roundDouble(lokal.magnitude!, 3)}, tertutup ${mf.roundDouble(lokal.obscuration!, 1)}%');

  // 3) Daftar gerhana Bulan 1447–1448 H (waktu dalam UT; tampilkan dalam WIB).
  print('\nGerhana Bulan 1447–1448 H (WIB):');
  for (final e in LunarEclipseService().lunarEclipseGlobalRangeHijri(tahunAwalH: 1447, tahunAkhirH: 1448)) {
    final d = e.durasiTotal;
    final total = d != null && d != 0 ? ', total ${mf.dhhm(d, optResult: 'HHMM')}' : '';
    print('  ${jd.jdkm(e.mx!, 7).padRight(26)} puncak ${jam(e.mx, 7)}  ${e.jenis}$total');
  }

  // 4) Daftar gerhana Matahari global 1447–1450 H.
  print('\nGerhana Matahari 1447–1450 H:');
  for (final e in solar.solarEclipseGlobalRangeHijri(tahunAwalH: 1447, tahunAkhirH: 1450, timeScale: TimeScale.jdUT)) {
    print('  ${jd.jdkm(e.mxUT!, 0).padRight(26)} ${e.jenis}');
  }
}
