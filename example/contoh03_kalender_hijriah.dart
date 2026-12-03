// Kalender Hijriah: konversi Masehi ↔ Hijriah dengan 4 kriteria + kalender aritmetik.
import 'package:persislabs_persis_times/persislabs_persis_times.dart';

void main() {
  final cal = CalendarService();
  final jd = JulianDay();

  // 1) Masehi → Hijriah (tanggal sipil, Hijriah berganti saat ghurub tidak diperhitungkan di sini).
  print('2 Desember 2026 menurut tiap kriteria:');
  print('  MABIMS         ${cal.serviceKalenderHijriahMABIMS(2, 12, 2026)}');
  print('  Wujudul Hilal  ${cal.serviceKalenderHijriahWH(2, 12, 2026)}');
  print('  Ummul Qura     ${cal.serviceKalenderHijriahUQ(2, 12, 2026)}');
  print('  Turki / KHGT   ${cal.serviceKalenderHijriahTURKI(2, 12, 2026)}');

  // 2) Hijriah → Masehi: abq*(bulan, tahun) = JD tanggal 1 bulan Hijriah tersebut.
  print('\nAwal bulan penting 1448 H:');
  final kriteria = <(String, double Function(int, int))>[
    ('MABIMS', cal.abqMabims),
    ('Wujudul Hilal', cal.abqWujudulHilal),
    ('Ummul Qura', cal.abqUmmulQura),
    ('Turki/KHGT', cal.abqTurki),
  ];
  for (final (nama, bulan) in [('1 Ramadhan', 9), ('1 Syawal', 10), ('1 Zulhijjah', 12)]) {
    print('  $nama');
    for (final (k, abq) in kriteria) {
      print('    ${k.padRight(14)} ${jd.jdkm(abq(bulan, 1448), 7)}');
    }
  }

  // 3) Julian Day & kalender aritmetik (urfi).
  final jdNow = jd.kmjd(2, 12, 2026, 19.5, 7); // 2 Des 2026 pukul 19.30 WIB
  print('\nJD 2 Des 2026 19:30 WIB = $jdNow');
  print('Kembali ke Masehi       = ${jd.jdkm(jdNow, 7)} (jam ${jd.jdkm(jdNow, 7, 'JAMDES')})');
  final h = jd.jdKeHijriah(jdNow, 7); // TanggalHijriah(tanggal, bulan, tahun, namaBulan, namaHari, pasaran)
  print('Hijriah aritmetik       = $h');
  print('Hari pasaran            = ${h.namaHari} ${h.pasaran}');
}
