// Hisab awal bulan: ijtimak, ghurub, data hilal, dan status kriteria (awal Ramadhan 1448 H, Jakarta).
import 'package:persislabs_persis_times/persislabs_persis_times.dart';

void main() {
  final mf = MathFunction();
  final jd = JulianDay();
  const tmZn = 7.0;
  String waktu(double x) {
    final j = double.parse(jd.jdkm(x, tmZn, 'JAMDES'));
    return '${jd.jdkm(x, tmZn)} ${mf.dhhms(j, secDecPlaces: 0)} WIB';
  }

  String status(num s) => s == 1 ? 'memenuhi' : 'tidak memenuhi';

  for (final tbhHari in [0, 1]) {
    final h = HisabAwalBulanService().hitung(
      blnH: 9, // bulan & tahun Hijriah yang dicari awalnya
      thnH: 1448,
      gLon: 106.8456,
      gLat: -6.2088,
      tmZn: tmZn,
      elev: 8,
      pres: 1010, // mbar
      temp: 27, // °C
      tbhHari: tbhHari, // 0 = ghurub hari ijtimak, 1 = sehari sesudahnya
      optKriteria: 1,
    );

    final terbenam = h.moonsetJD == null ? '-' : waktu(h.moonsetJD!);
    print('Hilal awal Ramadhan 1448 H, Jakarta (tbhHari = $tbhHari)');
    print('  Ijtimak (geosentris)   ${waktu(h.geojdIjtimak)}');
    print('  Ghurub Matahari        ${waktu(h.sunsetJD)}');
    print('  Terbenam Bulan         $terbenam');
    print('  Umur hilal             ${mf.dhhm((h.sunsetJD - h.geojdIjtimak) * 24, optResult: 'HHMM')}');
    print(
      '  Tinggi hilal hakiki    ${mf.dddms(h.moonTopo.altitudeAirlessCenter, sdp: 0)} (toposentris, pusat piringan)',
    );
    print('  Tinggi hilal mar\'i     ${mf.dddms(h.moonTopo.altitudeObservedUpper, sdp: 0)} (+refraksi, piringan atas)');
    print(
      '  Elongasi (geo / topo)  ${mf.roundDouble(h.hilal.elongationGeo, 2)}° / '
      '${mf.roundDouble(h.hilal.elongationTopo, 2)}°',
    );
    print('  q Odeh                 ${mf.roundDouble(h.hilal.qOdeh, 3)}');
    print('  Kriteria MABIMS        ${status(h.imkanMabimsStatus)}');
    print('  Kriteria Turki/KHGT    ${status(h.imkanTurkiStatus)}');
    print('  Wujudul hilal          ${status(h.wujudHilalStatus)}\n');
  }
}
