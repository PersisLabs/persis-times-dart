// Contoh singkat; contoh lengkap ada di example/contohNN_*.dart (lihat README).
import 'package:persislabs_persis_times/persislabs_persis_times.dart';

void main() {
  final mf = MathFunction();

  // Waktu salat hari ini di Jakarta (metode Persatuan Islam, ihtiyath 2 menit).
  final hasil = SalatService().waktuSalatHarianTanggal(
    DateTime.now(),
    gLon: 106.8456,
    gLat: -6.2088,
    elev: 8,
    tmZn: 7,
    prayerMethod: PrayerMethod.persatuanIslam,
    ihtiyath: const Ihtiyath.semua(2),
  );
  for (final MapEntry(key: nama, value: v) in hasil.asMap().entries) {
    print('${nama.padRight(9)} ${v.isNormal ? mf.dhhm(v.time!) : v.status.name}');
  }

  // Tanggal Hijriah aritmetik & kriteria visibilitas hilal Odeh.
  final jd = JulianDay();
  print(jd.jdKeHijriah(jd.kmjd(2, 12, 2026, 12, 7), 7));
  print('q Odeh (ARCV 7.25°, W 0.27′) = ${mf.roundDouble(VisibilityEngine.qOdeh(7.25, 0.27), 3)}');
}
