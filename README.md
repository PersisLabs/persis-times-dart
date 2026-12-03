# persislabs_persis_times (Dart/Flutter)

[![pub.dev](https://img.shields.io/pub/v/persislabs_persis_times.svg)](https://pub.dev/packages/persislabs_persis_times)
[![CI](https://github.com/PersisLabs/persis-times-dart/actions/workflows/ci.yml/badge.svg)](https://github.com/PersisLabs/persis-times-dart/actions/workflows/ci.yml)

Pelengkap Dart/Flutter untuk [`persis_times`](https://pub.dev/packages/persis_times), mesin hisab aplikasi
**PERSIS TIMES** (Dewan Hisab dan Rukyat PP Persatuan Islam). Dengan **satu import**, app Flutter (Android, iOS, web,
desktop) atau program Dart mendapat:

- **Seluruh API `persis_times`** (di-export ulang): posisi Matahari VSOP87D & Bulan ELPMPP02, waktu salat, kiblat,
  kalender Hijriah (MABIMS, Wujudul Hilal, Ummul Qura, Turki/KHGT), hisab awal bulan, peta visibilitas, gerhana.
  Tipe hasil yang tidak di-export `persis_times` (`SalatDailyResult`, `QiblaResult`, `SunResult`, `MoonResult`,
  model gerhana, `WaktuSalat`, `ArahKiblat`, ...) ikut di-export, jadi bisa ditulis sebagai tipe.
- **Rumus tingkat aplikasi PERSIS TIMES** yang di aplikasinya tersebar di halaman-halaman UI, kini sebagai API murni
  tanpa Flutter: kriteria **Odeh, Yallop, Maunder, Bruin, SAAO, MABIMS, Turki/KHGT**, **peta zona visibilitas
  hilal**, **model Kastner**, **kurva visibilitas**, **jarak Vincenty** (jarak safar), **hari raya & Ramadan**,
  **fase Bulan setahun**, dan **lingkaran kontak gerhana Bulan** untuk peta.
- **API bertipe**: `Ihtiyath`, `waktuSalatHarianTanggal(DateTime)`, `jadwalSalat(awal, akhir)` →
  `List<SalatHarian>`, `asMap()`, `jdKeHijriah` → `TanggalHijriah`, dan `toJson()` di model hasil.

Rumus tingkat aplikasi disalin **verbatim** dari kode aplikasi PERSIS TIMES dan diuji paritas. Nama class dan method
sama dengan port bahasa lain:

- JavaScript/TypeScript [`@persislabs/persis-times`](https://github.com/PersisLabs/falak-libs/tree/main/packages/persis-times)
- PHP [`persislabs/persis-times`](https://github.com/PersisLabs/persis-times-php)
- Java/Kotlin [`io.github.persislabs:persis-times`](https://github.com/PersisLabs/persis-times-java)
- Go [`github.com/PersisLabs/persis-times-go`](https://github.com/PersisLabs/persis-times-go)
- Rust [`persis-times`](https://github.com/PersisLabs/persis-times-rust)

## Instalasi

```bash
flutter pub add persislabs_persis_times   # app Flutter
dart pub add persislabs_persis_times      # program Dart
```

```dart
import 'package:persislabs_persis_times/persislabs_persis_times.dart';
```

Ganti import `package:persis_times/persis_times.dart` dengan import di atas: semua nama `persis_times` tetap ada.
Butuh **Dart 3.8.1** atau lebih baru (Flutter 3.32+). Tanpa dependency Flutter, jadi jalan juga di server Dart.

## Akurasi

Rumus tingkat aplikasi diuji terhadap area `extras` di
[persis-times-fixtures](https://github.com/PersisLabs/persis-times-fixtures) (**1.023 kasus**, dihasilkan dari
`persis_times` 1.0.47 + salinan kode aplikasi), toleransi relatif 1e-9, dipakai bersama semua port. API bertipe diuji
identik dengan API asli `persis_times` (`waktuSalatHarian`, `getSalatRange`, `jdkh`, `cjdnkh`). CI menjalankan
uji di **Dart 3.8.1 dan stable** pada **Linux amd64, Linux arm64, dan macOS**, juga di beberapa zona waktu mesin
(hasil tidak bergantung zona waktu perangkat). Contoh di bawah menghasilkan output yang sama persis, baris per baris,
dengan contoh di port TypeScript, PHP, Java, Go, dan Rust.

| Kelompok | Isi | Kasus |
|---|---|---|
| `ve.*` | `VisibilityEngine`: kriteria, ghurub, bisection, peta zona | 729 |
| `ks.*` | `Kastner` | 38 |
| `vc.*` | `Vincenty` | 49 |
| `kv.*` | `KurvaVisib` | 119 |
| `hr.*` | `HariRaya`, `RamadanHelper` | 84 |
| `mp.*` | `FaseBulan` | 3 |
| `le.*` | `GerhanaBulanPeta` | 1 |

## Konvensi

- Bujur **timur positif**, lintang **utara positif**, dalam derajat desimal. `tmZn` = zona waktu dalam jam (WIB = 7,
  WITA = 8, WIT = 9). `elev` meter, `pres` mbar, `temp` °C. `jd` = Julian Day (UT).
- Waktu dikembalikan sebagai **jam desimal** lokal. Format dengan `mf.dhhm(jam)` → `"11:41"`,
  `mf.dhhms(jam, secDecPlaces: 0)` → `"11:41:07"`, sudut dengan `mf.dddms(derajat, sdp: 2)`.
- Parameter `DateTime` hanya dibaca tahun/bulan/tanggalnya; zona waktu `DateTime` dan zona perangkat **tidak**
  memengaruhi hasil. Zona lokasi selalu dari `tmZn`.
- Rumus tingkat aplikasi berupa method static (`VisibilityEngine.qOdeh(...)`, `HariRaya.hariRayaBerikutnya(...)`),
  kecuali `RamadanHelper` yang menyimpan cache. Model hasil immutable dengan `toJson()`.

### Di app Flutter

Hisab berat (peta visibilitas `VisibilityEngine.computeVisibility`, `KurvaVisib.computeKurvaVisib`,
`Kastner.hitungKastner`, daftar gerhana, kalender `CalendarService`) bisa memakan puluhan sampai ratusan milidetik.
Jalankan di luar UI thread:

```dart
final peta = await Isolate.run(() => VisibilityEngine.computeVisibility(params)); // atau compute(...) Flutter
```

## Cara pakai

Semua contoh di bawah dijalankan sungguhan (`example/contohNN_*.dart`, `dart run example/...`). Blok **Hasil** adalah
output aslinya, diperbarui dengan `./scripts/readme-examples.py` dan dicek di CI dengan `--check`.

### Waktu salat

<!-- contoh:contoh01_waktu_salat -->
```dart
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
```

Hasil:

```text
Jakarta, 2 Desember 2026 (Persatuan Islam):
  subuh     04:03
  syuruk    05:27
  duha      05:42
  zuhur     11:41
  asar      15:07
  magrib    17:56
  isya      19:11
  nisfuLail 22:59

Subuh & Isya per metode:
  Kemenag RI           subuh 04:03  isya 19:11
  Muhammadiyah         subuh 04:12  isya 19:11
  Muslim World League  subuh 04:12  isya 19:06
  Ummul Qura           subuh 04:10  isya 19:26

Kustom -19/-17 (+3 menit): subuh 04:11, magrib 17:59

Tanggal      Subuh  Magrib Isya
  08-02-2027 04:35  18:17  19:28
  09-02-2027 04:36  18:17  19:28
  10-02-2027 04:36  18:17  19:28
  11-02-2027 04:36  18:16  19:28
  12-02-2027 04:37  18:16  19:27

Oslo, 21 Juni 2027: subuh = bright, isya = bright
```
<!-- /contoh -->

### Arah kiblat & rashdul kiblat

<!-- contoh:contoh02_kiblat -->
```dart
// Arah kiblat, jarak ke Ka'bah, bayangan kiblat, dan rashdul kiblat.
import 'package:persislabs_persis_times/persislabs_persis_times.dart';

void main() {
  final mf = MathFunction();
  final jd = JulianDay();

  final QiblaResult q = QiblaService().getQibla(tglM: 2, blnM: 12, thnM: 2026, gLon: 106.8456, gLat: -6.2088, tmZn: 7);
  print('Kiblat dari Jakarta:');
  print('  arah (bola)      ${mf.dddms(q.arahSpherical, sdp: 2)}');
  print('  arah (ellipsoid) ${mf.dddms(q.arahEllipsoid, sdp: 2)}');
  print('  arah (Vincenty)  ${mf.dddms(q.arahVincenty, sdp: 2)}  = ${mf.roundDouble(q.arahVincenty, 4)}° dari utara');
  print('  jarak (Vincenty) ${mf.roundDouble(q.jarakVincentyKm, 1)} km');
  final b = q.bayangan1;
  print('  bayangan kiblat 2 Des 2026: ${b == null ? '-' : mf.dhhms(b, secDecPlaces: 0)} WIB');

  // Rashdul kiblat: Matahari tepat di atas Ka'bah (bayangan benda tegak mengarah kiblat).
  // jdkm(..., "JAMDES") mengembalikan String, jadi diurai dulu ke double.
  String waktu(QiblaEventResult e) {
    final j = double.parse(jd.jdkm(e.jd, 7, 'JAMDES'));
    return '${jd.jdkm(e.jd, 7)} pukul ${mf.dhhms(j, secDecPlaces: 0)} WIB';
  }

  print('\nRashdul kiblat 2026 (tahun dari thnM):');
  print('  ${waktu(q.rashdul1)}');
  print('  ${waktu(q.rashdul2)}');

  // Kota lain, langsung lewat ArahKiblat.
  final ak = ArahKiblat();
  print('\nArah kiblat (Vincenty) & jarak:');
  for (final (nama, lon, lat) in [
    ('London', -0.1276, 51.5072),
    ('New York', -74.006, 40.7128),
    ('Tokyo', 139.6917, 35.6895),
  ]) {
    final arah = ak.arahQiblaVincenty(lon, lat, 'PtoQ');
    final jarak = ak.arahQiblaVincenty(lon, lat, 'Dist') / 1000;
    print('  ${nama.padRight(9)} ${mf.roundDouble(arah, 2).padLeft(6)}°  ${mf.roundDouble(jarak, 0)} km');
  }
}
```

Hasil:

```text
Kiblat dari Jakarta:
  arah (bola)      295° 09’ 06.26”
  arah (ellipsoid) 295° 00’ 20.56”
  arah (Vincenty)  295° 01’ 28.85”  = 295.0247° dari utara
  jarak (Vincenty) 7922.2 km
  bayangan kiblat 2 Des 2026: 08:49:02 WIB

Rashdul kiblat 2026 (tahun dari thnM):
  Kamis, 28 Mei 2026 pukul 16:17:58 WIB
  Rabu, 15 Juli 2026 pukul 16:26:42 WIB

Arah kiblat (Vincenty) & jarak:
  London    118.87°  4795 km
  New York   58.40°  10324 km
  Tokyo     293.09°  9491 km
```
<!-- /contoh -->

### Kalender Hijriah

<!-- contoh:contoh03_kalender_hijriah -->
```dart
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
```

Hasil:

```text
2 Desember 2026 menurut tiap kriteria:
  MABIMS         Rabu, 2 Desember 2026 M | 22 Jumadal Akhirah 1448 H
  Wujudul Hilal  Rabu, 2 Desember 2026 M | 22 Jumadal Akhirah 1448 H
  Ummul Qura     Rabu, 2 Desember 2026 M | 22 Jumadal Akhirah 1448 H
  Turki / KHGT   Rabu, 2 Desember 2026 M | 23 Jumadal Akhirah 1448 H

Awal bulan penting 1448 H:
  1 Ramadhan
    MABIMS         Senin, 8 Februari 2027
    Wujudul Hilal  Senin, 8 Februari 2027
    Ummul Qura     Senin, 8 Februari 2027
    Turki/KHGT     Senin, 8 Februari 2027
  1 Syawal
    MABIMS         Rabu, 10 Maret 2027
    Wujudul Hilal  Rabu, 10 Maret 2027
    Ummul Qura     Selasa, 9 Maret 2027
    Turki/KHGT     Selasa, 9 Maret 2027
  1 Zulhijjah
    MABIMS         Sabtu, 8 Mei 2027
    Wujudul Hilal  Sabtu, 8 Mei 2027
    Ummul Qura     Jum'at, 7 Mei 2027
    Turki/KHGT     Jum'at, 7 Mei 2027

JD 2 Des 2026 19:30 WIB = 2461377.0208333335
Kembali ke Masehi       = Rabu, 2 Desember 2026 (jam 19.5)
Hijriah aritmetik       = Rabu, 21 Jumadal Akhirah 1448
Hari pasaran            = Rabu Pon
```
<!-- /contoh -->

### Hisab awal bulan (data hilal)

<!-- contoh:contoh04_hisab_awal_bulan -->
```dart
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
```

Hasil:

```text
Hilal awal Ramadhan 1448 H, Jakarta (tbhHari = 0)
  Ijtimak (geosentris)   Sabtu, 6 Februari 2027 22:56:04 WIB
  Ghurub Matahari        Sabtu, 6 Februari 2027 18:17:31 WIB
  Terbenam Bulan         Sabtu, 6 Februari 2027 18:06:00 WIB
  Umur hilal             -04h 39m
  Tinggi hilal hakiki    -3° 34’ 28” (toposentris, pusat piringan)
  Tinggi hilal mar'i     -2° 52’ 14” (+refraksi, piringan atas)
  Elongasi (geo / topo)  2.18° / 2.95°
  q Odeh                 -9.678
  Kriteria MABIMS        tidak memenuhi
  Kriteria Turki/KHGT    tidak memenuhi
  Wujudul hilal          tidak memenuhi

Hilal awal Ramadhan 1448 H, Jakarta (tbhHari = 1)
  Ijtimak (geosentris)   Sabtu, 6 Februari 2027 22:56:04 WIB
  Ghurub Matahari        Ahad, 7 Februari 2027 18:17:25 WIB
  Terbenam Bulan         Ahad, 7 Februari 2027 18:46:33 WIB
  Umur hilal             19h 21m
  Tinggi hilal hakiki    5° 59’ 02” (toposentris, pusat piringan)
  Tinggi hilal mar'i     6° 26’ 36” (+refraksi, piringan atas)
  Elongasi (geo / topo)  8.93° / 8.15°
  q Odeh                 0.694
  Kriteria MABIMS        memenuhi
  Kriteria Turki/KHGT    memenuhi
  Wujudul hilal          memenuhi
```
<!-- /contoh -->

### Gerhana

<!-- contoh:contoh05_gerhana -->
```dart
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
```

Hasil:

```text
Gerhana Matahari Ramadhan 1445 H (global):
  jenis       Sentral Total
  puncak      Senin, 8 April 2024 18:17:18 UT
  di          25° 17’ 24”N, 104° 08’ 21”W
  magnitudo   1.0566
  totalitas   04m 29s (di titik puncak)
  lebar jalur 198 km

Gerhana Matahari 20 April 2023 dari Jakarta:
  jenis       GERHANA MATAHARI SEBAGIAN
  mulai       09:29:22 WIB
  puncak      10:45:18 WIB (tinggi Matahari 65.9°)
  selesai     12:06:37 WIB
  magnitudo   0.498, tertutup 39.0%

Gerhana Bulan 1447–1448 H (WIB):
  Senin, 8 September 2025    puncak 01:11:46  GERHANA BULAN TOTAL, total 01h 22m
  Selasa, 3 Maret 2026       puncak 18:33:40  GERHANA BULAN TOTAL, total 00h 58m
  Jum'at, 28 Agustus 2026    puncak 11:12:52  GERHANA BULAN SEBAGIAN
  Ahad, 21 Februari 2027     puncak 06:12:52  GERHANA BULAN PENUMBRAL

Gerhana Matahari 1447–1450 H:
  Ahad, 21 September 2025    Non Sentral Sebagian
  Selasa, 17 Februari 2026   Sentral Cincin
  Rabu, 12 Agustus 2026      Sentral Total
  Sabtu, 6 Februari 2027     Sentral Cincin
  Senin, 2 Agustus 2027      Sentral Total
  Rabu, 26 Januari 2028      Sentral Cincin
  Sabtu, 22 Juli 2028        Sentral Total
  Ahad, 14 Januari 2029      Non Sentral Sebagian
```
<!-- /contoh -->

### Posisi Matahari & Bulan, format sudut

<!-- contoh:contoh06_posisi_matahari_bulan -->
```dart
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
```

Hasil:

```text
2 Des 2026 06:00 WIB, Jakarta (JD 2461376.4583333335, ΔT 72.48 s)
  Matahari: deklinasi -21° 54’ 47.1”, jarak 0.986039 AU
  Bulan   : RA 11:14:15.6, deklinasi 2° 37’ 24.4”
            jarak 381275 km, iluminasi 42.6%
            tinggi 79.29°, azimut 33.90°
            terbit 00:15, transit 06:24, terbenam 12:35 WIB

Fungsi tingkat rendah:
  bujur ekliptika Matahari (apparent) 249.763035°
  equation of time                   +10m 49.4s
  tinggi Bulan toposentris (htc)     79.2012°
  elongasi Bulan–Matahari (geo)      81.3087°
  deklinasi Matahari Meeus vs VSOP   -21.912953° vs -21.913073°

Format:
  dddms(-6.2088, LINTANG)  6° 12’ 31.68” LS
  dddms(106.8456, BUJUR)   106° 50’ 44.16” BT
  dhhms(17.9333)           17:55:59.88
  dhhm(17.9333)            17:56
```
<!-- /contoh -->

### Rumus tingkat aplikasi (visibilitas, Kastner, hari raya, fase Bulan)

<!-- contoh:contoh07_extras -->
```dart
// Rumus tingkat aplikasi: kriteria visibilitas, peta zona, Kastner, Vincenty, hari raya, dan fase Bulan.
import 'dart:math' as math;

import 'package:persislabs_persis_times/persislabs_persis_times.dart';

void main() {
  final mf = MathFunction();
  String f(double x, int n) => mf.roundDouble(x, n); // = toStringAsFixed
  String ya(double x) => x >= 0 ? 'ya' : 'tidak';

  // 1) Kriteria visibilitas hilal di satu titik (ghurub 7 Feb 2027, Jakarta).
  // "Akurasi Sedang" = Meeus; "Akurasi Tinggi" = VSOP87D/ELPMPP02.
  final astro = VisibilityEngine.astroUntukAkurasi('Akurasi Sedang');
  final ijt = VisibilityEngine.preHitungIjtimak(9, 1448); // ijtimak menjelang Ramadhan 1448 H
  final v = VisibilityEngine.sunsetValues(7, 2, 2027, -6.2088, 106.8456, ijt.jdIjtimak, astro.sn, astro.mo)!;
  print('Visibilitas hilal, ghurub 7 Feb 2027, Jakarta:');
  print(
    '  tinggi topo ${f(v.moonAltTopo, 2)}°, mar\'i ${f(v.moonAltMari, 2)}°, ARCV ${f(v.arcv, 2)}°, '
    'DAZ ${f(v.daz, 2)}°, W ${f(v.w, 3)}\'',
  );
  print('  Odeh   q = ${f(VisibilityEngine.qOdeh(v.arcv, v.w), 3)}   (≥ 5.65 mata telanjang, ≥ 2.00 alat bantu optik)');
  print('  Yallop q = ${f(VisibilityEngine.qYallop(v.arcvGeo, v.wYallop), 3)}   (> 0.216 mudah terlihat)');
  final maunder = VisibilityEngine.maunder(v.arcv, v.daz);
  print('  Maunder  = ${f(maunder, 3)}   terpenuhi: ${ya(maunder)}');
  final bruin = VisibilityEngine.bruin(v.arcv, v.w);
  print('  Bruin    = ${f(bruin, 3)}   terpenuhi: ${ya(bruin)}');
  final s = VisibilityEngine.saao(v.moonAltTopo, v.daz);
  print('  SAAO     = optik ${f(s.v1, 3)}, mata ${f(s.v2, 3)}');
  final mabims = VisibilityEngine.kriteriaMabims(v.moonAltMari, v.eloGeo);
  print('  MABIMS   = ${f(mabims, 3)}   terpenuhi: ${ya(mabims)}');
  final turki = VisibilityEngine.kriteriaTurki(v.moonAltGeo, v.eloGeo);
  print('  Turki    = ${f(turki, 3)}   terpenuhi: ${ya(turki)}');

  // 2) Peta zona visibilitas global (poligon [lat, lon] siap digambar di flutter_map/Google Maps).
  // Di app Flutter, jalankan lewat Isolate.run/compute karena cukup berat.
  final peta = VisibilityEngine.computeVisibility(
    const VisibilityComputeParams(blnH: 9, thnH: 1448, tbhHari: 1, latStep: 5, method: 'Odeh'),
  );
  print('\nPeta Odeh 1 Ramadhan 1448 H (ghurub ${peta.info.tglM}-${peta.info.blnM}-${peta.info.thnM}):');
  const zona = ['A: mata telanjang', 'B: alat optik, bisa mata', 'C: alat optik saja', 'merah: tidak mungkin'];
  for (var i = 0; i < zona.length; i++) {
    print('  zona ${zona[i].padRight(26)} poligon ${peta.polygons[i].length} titik');
  }
  final garis = peta.altitudeLines.where((l) => l.isNotEmpty).length;
  print('  garis ketinggian 0°–5°: $garis garis');

  // 3) Model Kastner: kecerahan hilal relatif terhadap langit senja (Dm ≥ 1 = berpeluang terlihat).
  final k = Kastner.hitungKastner(
    const KastnerInput(
      blnH: 9,
      thnH: 1448,
      tambahHari: 1,
      jumlahMenit: 40,
      mode: KastnerMode.kasatMata,
      obs: KastnerObserver(name: 'INDONESIA Jakarta', lat: -6.2088, lon: 106.8456, elev: 8),
      sky: KastnerOptics(),
      hilal: KastnerOptics(),
    ),
  );
  print('\nKastner ${k.namaBulan} ${k.thnH} H, ${k.lokasi}, ${k.masehi}, ghurub ${k.sunsetStr}:');
  const langit = ['bersih (k=0.2)', 'moderat (k=0.4)', 'kotor (k=0.6)'];
  for (var i = 0; i < langit.length; i++) {
    final dmMaks = k.dm[i].fold(double.negativeInfinity, math.max);
    print('  langit ${langit[i].padRight(16)} Dm maks ${f(dmMaks, 2)}, pertama terlihat ${k.firstStr[i]}');
  }

  // 4) Jarak geodesik Vincenty (WGS84).
  final d = Vincenty.vincentyDistance(-6.2088, 106.8456, -6.9175, 107.6191); // Jakarta → Bandung
  print('\nJakarta → Bandung: ${f(d.jarakKm, 2)} km, azimut ${f(d.azimutAwal, 2)}°');

  // 5) Hari raya berikutnya & malam Ramadhan (kalender "mabims" | "turki" | "ummulqura").
  String iso(TanggalHariRaya? t) => t == null ? '-' : t.iso.substring(0, 10);
  for (final key in ['mabims', 'turki']) {
    final h = HariRaya.hariRayaBerikutnya(key, DateTime(2026, 12, 2));
    print(
      'Hari raya (${key.padRight(6)}): 1 Ramadhan ${iso(h.ramadan)}, Idulfitri ${iso(h.fitri)}, '
      'Iduladha ${iso(h.adha)}',
    );
  }
  final rh = RamadanHelper();
  print(
    'Malam 7 Feb 2027 sudah Ramadhan? ${rh.isRamadanMalam(7, 2, 2027, 'mabims')}; '
    'malam 6 Feb? ${rh.isRamadanMalam(6, 2, 2027, 'mabims')}',
  );

  // 6) Fase Bulan setahun (waktu lokal).
  print('\nFase Bulan Januari–Februari 2027 (WIB):');
  String dd(int x) => '$x'.padLeft(2, '0');
  for (final e in FaseBulan.faseBulanSetahun(2027, 7).where((e) => e.bulan <= 2)) {
    print('  ${dd(e.tanggal)}-${dd(e.bulan)}-${e.tahun} ${mf.dhhm(e.hour)}  ${FaseBulan.namaFaseBulan[e.kind]}');
  }
}
```

Hasil:

```text
Visibilitas hilal, ghurub 7 Feb 2027, Jakarta:
  tinggi topo 6.07°, mar'i 6.21°, ARCV 6.91°, DAZ 4.30°, W 0.150'
  Odeh   q = 0.682   (≥ 5.65 mata telanjang, ≥ 2.00 alat bantu optik)
  Yallop q = -0.290   (> 0.216 mudah terlihat)
  Maunder  = -3.424   terpenuhi: tidak
  Bruin    = -4.150   terpenuhi: tidak
  SAAO     = optik 0.202, mata -1.695
  MABIMS   = 2.518   terpenuhi: ya
  Turki    = 0.918   terpenuhi: ya

Peta Odeh 1 Ramadhan 1448 H (ghurub 7-2-2027):
  zona A: mata telanjang          poligon 237 titik
  zona B: alat optik, bisa mata   poligon 237 titik
  zona C: alat optik saja         poligon 237 titik
  zona merah: tidak mungkin       poligon 237 titik
  garis ketinggian 0°–5°: 5 garis

Kastner Ramadhan 1448 H, JAKARTA, INDONESIA, Ahad, 7 Februari 2027 M, ghurub 18:17:25:
  langit bersih (k=0.2)   Dm maks 0.64, pertama terlihat -
  langit moderat (k=0.4)  Dm maks -2.95, pertama terlihat -
  langit kotor (k=0.6)    Dm maks -5.85, pertama terlihat -

Jakarta → Bandung: 116.02 km, azimut 132.54°
Hari raya (mabims): 1 Ramadhan 2027-02-08, Idulfitri 2027-03-10, Iduladha 2027-05-17
Hari raya (turki ): 1 Ramadhan 2027-02-08, Idulfitri 2027-03-09, Iduladha 2027-05-16
Malam 7 Feb 2027 sudah Ramadhan? true; malam 6 Feb? false

Fase Bulan Januari–Februari 2027 (WIB):
  08-01-2027 03:24  Bulan Baru (New Moon)
  16-01-2027 03:34  Kuartir Pertama
  22-01-2027 19:17  Bulan Purnama (Full Moon)
  29-01-2027 17:56  Kuartir Akhir
  06-02-2027 22:56  Bulan Baru (New Moon)
  14-02-2027 14:58  Kuartir Pertama
  21-02-2027 06:24  Bulan Purnama (Full Moon)
  28-02-2027 12:16  Kuartir Akhir
```
<!-- /contoh -->

## Pengembangan

```bash
dart pub get
./scripts/fetch-fixtures.sh              # unduh fixture paritas ke testdata/fixtures (versi + sha256 dipin)
dart test                                # uji paritas + API bertipe
./scripts/readme-examples.py             # jalankan example/ & perbarui blok "Hasil" di README
./scripts/readme-examples.py --check     # gagal bila README tidak sinkron (dipakai CI)
```

Untuk menguji dengan fixture lokal, set `PERSIS_TIMES_FIXTURES=<folder>`.

## Lisensi

MIT. Lihat [LICENSE](LICENSE). Rumus inti dan data berasal dari package Dart `persis_times` (Abu Sabda: Dewan Hisab
dan Rukyat PP PERSIS); rumus tingkat aplikasi dari aplikasi PERSIS TIMES.
