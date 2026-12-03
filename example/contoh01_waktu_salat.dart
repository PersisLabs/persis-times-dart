// Waktu salat harian & bulanan (Jakarta, metode Persatuan Islam).
import 'package:persislabs_persis_times/persislabs_persis_times.dart';

void main() {
  final mf = MathFunction();
  final salat = SalatService();
  final (gLon, gLat, elev, tmZn) = (106.8456, -6.2088, 8.0, 7.0);
  String jam(SalatValue v) => mf.dhhm(v.time!, optResult: 'HH:MM');

  // 1) Jadwal satu hari. Setiap waktu berupa SalatValue(time: jam desimal | null, status).
  final hari = salat.waktuSalatHarianTanggal(
    DateTime(2026, 12, 2),
    gLon: gLon,
    gLat: gLat,
    elev: elev,
    tmZn: tmZn,
    prayerMethod: PrayerMethod.persatuanIslam,
  );
  print('Jakarta, 2 Desember 2026 (Persatuan Islam):');
  for (final MapEntry(key: nama, value: v) in hari.asMap().entries) {
    print('  ${nama.padRight(9)} ${v.isNormal ? jam(v) : v.status.name}');
  }

  // 2) Bandingkan metode: sudut Subuh/Isya berbeda.
  print('\nSubuh & Isya per metode:');
  for (final m in [
    PrayerMethod.kemenagRI,
    PrayerMethod.muhammadiyah,
    PrayerMethod.muslimWorldLeague,
    PrayerMethod.ummulQura,
  ]) {
    final r = salat.waktuSalatHarian(
      tglM: 2,
      blnM: 12,
      thnM: 2026,
      gLon: gLon,
      gLat: gLat,
      elev: elev,
      tmZn: tmZn,
      prayerMethod: m,
    );
    print('  ${m.name.padRight(20)} subuh ${jam(r.subuh)}  isya ${jam(r.isya)}');
  }

  // 3) Metode kustom + ihtiyath (menit pengaman) per waktu; waktu yang tidak diisi = 0 menit.
  final kustom = salat.waktuSalatHarianTanggal(
    DateTime(2026, 12, 2),
    gLon: gLon,
    gLat: gLat,
    elev: elev,
    tmZn: tmZn,
    prayerMethod: PrayerMethod.custom('Kustom -19/-17', -19, -17),
    ihtiyath: const Ihtiyath(subuh: 3, magrib: 3),
  );
  print('\nKustom -19/-17 (+3 menit): subuh ${jam(kustom.subuh)}, magrib ${jam(kustom.magrib)}');

  // 4) Jadwal rentang tanggal (mis. awal Ramadhan 1448 H), satu SalatHarian per hari.
  final rentang = salat.jadwalSalat(
    DateTime(2027, 2, 8),
    DateTime(2027, 2, 12),
    gLon: gLon,
    gLat: gLat,
    elev: elev,
    tmZn: tmZn,
    prayerMethod: PrayerMethod.persatuanIslam,
  );
  print('\nTanggal      Subuh  Magrib Isya');
  String dd(int x) => '$x'.padLeft(2, '0');
  for (final h in rentang) {
    print(
      '  ${dd(h.tanggal)}-${dd(h.bulan)}-${h.tahun} ${jam(h.waktu.subuh)}  ${jam(h.waktu.magrib)}  '
      '${jam(h.waktu.isya)}',
    );
  }

  // 5) Lintang tinggi: status bukan "normal" ketika Matahari tidak cukup turun.
  final oslo = salat.waktuSalatHarian(
    tglM: 21,
    blnM: 6,
    thnM: 2027,
    gLon: 10.75,
    gLat: 59.91,
    elev: 0,
    tmZn: 2,
    prayerMethod: PrayerMethod.muslimWorldLeague,
  );
  print('\nOslo, 21 Juni 2027: subuh = ${oslo.subuh.status.name}, isya = ${oslo.isya.status.name}');
}
