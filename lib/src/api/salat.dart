import 'package:persis_times/persis_times.dart';
// `SalatDailyResult` dipakai di API publik persis_times tetapi tidak di-export barrel-nya; di-export ulang di sini
// agar pengguna bisa menuliskan tipenya.
// ignore: implementation_imports
import 'package:persis_times/src/model/salat/salat_daily_result.dart';

/// Ihtiyath (menit pengaman) per waktu salat. Ditambahkan ke waktu hasil hisab, lalu dibulatkan ke menit.
///
/// ```dart
/// const iht = Ihtiyath(subuh: 2, magrib: 2, isya: 2);
/// final semua = Ihtiyath.semua(2).copyWith(isya: 7);
/// ```
///
/// Seperti `SalatService.waktuSalatHarian`, Duha memakai ihtiyath Syuruk dan Nisfu Lail memakai ihtiyath Magrib,
/// jadi keduanya tidak punya isian sendiri. Nilai ini cocok disimpan sebagai preferensi pengguna ([toJson] /
/// [Ihtiyath.fromJson]).
final class Ihtiyath {
  /// Menit untuk Subuh.
  final int subuh;

  /// Menit untuk Syuruk (juga Duha).
  final int syuruk;

  /// Menit untuk Zuhur.
  final int zuhur;

  /// Menit untuk Asar.
  final int asar;

  /// Menit untuk Magrib (juga Nisfu Lail).
  final int magrib;

  /// Menit untuk Isya.
  final int isya;

  /// Ihtiyath per waktu; waktu yang tidak diisi = 0 menit.
  const Ihtiyath({this.subuh = 0, this.syuruk = 0, this.zuhur = 0, this.asar = 0, this.magrib = 0, this.isya = 0});

  /// Ihtiyath yang sama untuk semua waktu.
  const Ihtiyath.semua(int menit)
    : subuh = menit,
      syuruk = menit,
      zuhur = menit,
      asar = menit,
      magrib = menit,
      isya = menit;

  /// Tanpa ihtiyath (semua 0 menit).
  static const none = Ihtiyath();

  /// Dari map hasil [toJson]; kunci yang tidak ada = 0.
  factory Ihtiyath.fromJson(Map<String, Object?> json) {
    int v(String k) => (json[k] as num?)?.toInt() ?? 0;
    return Ihtiyath(
      subuh: v('subuh'),
      syuruk: v('syuruk'),
      zuhur: v('zuhur'),
      asar: v('asar'),
      magrib: v('magrib'),
      isya: v('isya'),
    );
  }

  /// Salinan dengan sebagian nilai diganti.
  Ihtiyath copyWith({int? subuh, int? syuruk, int? zuhur, int? asar, int? magrib, int? isya}) => Ihtiyath(
    subuh: subuh ?? this.subuh,
    syuruk: syuruk ?? this.syuruk,
    zuhur: zuhur ?? this.zuhur,
    asar: asar ?? this.asar,
    magrib: magrib ?? this.magrib,
    isya: isya ?? this.isya,
  );

  /// `{subuh, syuruk, zuhur, asar, magrib, isya}` dalam menit.
  Map<String, int> toJson() => {
    'subuh': subuh,
    'syuruk': syuruk,
    'zuhur': zuhur,
    'asar': asar,
    'magrib': magrib,
    'isya': isya,
  };

  @override
  bool operator ==(Object other) =>
      other is Ihtiyath &&
      other.subuh == subuh &&
      other.syuruk == syuruk &&
      other.zuhur == zuhur &&
      other.asar == asar &&
      other.magrib == magrib &&
      other.isya == isya;

  @override
  int get hashCode => Object.hash(subuh, syuruk, zuhur, asar, magrib, isya);

  @override
  String toString() => 'Ihtiyath${toJson()}';
}

/// Satu baris jadwal salat dari [SalatServiceNyaman.jadwalSalat].
///
/// Tanggal mengikuti kalender Masehi `persis_times`: Gregorian sejak 15 Oktober 1582, Julian sebelumnya.
final class SalatHarian {
  /// Tanggal (1–31).
  final int tanggal;

  /// Bulan (1–12).
  final int bulan;

  /// Tahun Masehi.
  final int tahun;

  /// Julian Day tengah hari lokal tanggal tersebut.
  final double jd;

  /// Waktu salat hari itu.
  final SalatDailyResult waktu;

  /// Baris jadwal.
  const SalatHarian({
    required this.tanggal,
    required this.bulan,
    required this.tahun,
    required this.jd,
    required this.waktu,
  });

  /// Tanggal baris ini sebagai `DateTime` lokal tengah malam (hanya tahun/bulan/tanggal yang bermakna).
  DateTime get tanggalMasehi => DateTime(tahun, bulan, tanggal);

  /// `{tanggal, bulan, tahun, jd, waktu}`; `waktu` berisi `{subuh: {time, status}, ...}`.
  Map<String, Object?> toJson() => {
    'tanggal': tanggal,
    'bulan': bulan,
    'tahun': tahun,
    'jd': jd,
    'waktu': waktu.toJson(),
  };
}

/// Bentuk bertipe dan serialisasi untuk `SalatDailyResult`.
extension SalatDailyResultNyaman on SalatDailyResult {
  /// Semua waktu berurutan (subuh, syuruk, duha, zuhur, asar, magrib, isya, nisfuLail). Map baru setiap
  /// pemanggilan, urutan iterasi tetap.
  ///
  /// ```dart
  /// for (final MapEntry(key: nama, value: v) in hasil.asMap().entries) { ... }
  /// ```
  Map<String, SalatValue> asMap() => {
    'subuh': subuh,
    'syuruk': syuruk,
    'duha': duha,
    'zuhur': zuhur,
    'asar': asar,
    'magrib': magrib,
    'isya': isya,
    'nisfuLail': nisfuLail,
  };

  /// `{subuh: {time, status}, ...}`; `time` = jam desimal atau `null`, `status` = nama `SalatStatus`.
  Map<String, Object?> toJson() => asMap().map((k, v) => MapEntry(k, v.toJson()));
}

/// Serialisasi `SalatValue`.
extension SalatValueNyaman on SalatValue {
  /// `{time, status}`; `time` = jam desimal atau `null`, `status` = nama `SalatStatus` (mis. `"normal"`).
  Map<String, Object?> toJson() => {'time': time, 'status': status.name};
}

/// API bertipe untuk `SalatService`: `Ihtiyath`, tanggal `DateTime`, dan jadwal rentang bertipe.
extension SalatServiceNyaman on SalatService {
  /// `waktuSalatHarian` dengan [Ihtiyath]. [isRamadan] `null` = deteksi otomatis; hanya berpengaruh untuk metode
  /// yang Isya-nya berbasis interval setelah Magrib (mis. Ummul Qura: 90 menit, 120 menit saat Ramadan).
  SalatDailyResult waktuSalatHarianIhtiyath({
    required int tglM,
    required int blnM,
    required int thnM,
    required double gLon,
    required double gLat,
    required double elev,
    required double tmZn,
    required PrayerMethod prayerMethod,
    Ihtiyath ihtiyath = Ihtiyath.none,
    bool? isRamadan,
  }) => waktuSalatHarian(
    tglM: tglM,
    blnM: blnM,
    thnM: thnM,
    gLon: gLon,
    gLat: gLat,
    elev: elev,
    tmZn: tmZn,
    prayerMethod: prayerMethod,
    ihtySubuh: ihtiyath.subuh,
    ihtySyuruk: ihtiyath.syuruk,
    ihtyZuhur: ihtiyath.zuhur,
    ihtyAsar: ihtiyath.asar,
    ihtyMagrib: ihtiyath.magrib,
    ihtyIsya: ihtiyath.isya,
    isRamadan: isRamadan,
  );

  /// Waktu salat untuk [tanggal] (hanya tahun/bulan/tanggal yang dipakai, zona `DateTime` diabaikan; zona lokasi
  /// = [tmZn]). Ramadan dideteksi otomatis.
  SalatDailyResult waktuSalatHarianTanggal(
    DateTime tanggal, {
    required double gLon,
    required double gLat,
    required double elev,
    required double tmZn,
    required PrayerMethod prayerMethod,
    Ihtiyath ihtiyath = Ihtiyath.none,
  }) => waktuSalatHarianIhtiyath(
    tglM: tanggal.day,
    blnM: tanggal.month,
    thnM: tanggal.year,
    gLon: gLon,
    gLat: gLat,
    elev: elev,
    tmZn: tmZn,
    prayerMethod: prayerMethod,
    ihtiyath: ihtiyath,
  );

  /// Jadwal salat dari [awal] sampai [akhir] (inklusif), satu [SalatHarian] per hari; Ramadan dideteksi otomatis
  /// per hari. Pengganti bertipe untuk `getSalatRange` (nilai dan urutan sama persis).
  List<SalatHarian> jadwalSalat(
    DateTime awal,
    DateTime akhir, {
    required double gLon,
    required double gLat,
    required double elev,
    required double tmZn,
    required PrayerMethod prayerMethod,
    Ihtiyath ihtiyath = Ihtiyath.none,
  }) {
    final jdc = JulianDay();
    final results = <SalatHarian>[];
    final jdStart = jdc.kmjd(awal.day, awal.month, awal.year, 12.0, tmZn);
    final jdEnd = jdc.kmjd(akhir.day, akhir.month, akhir.year, 12.0, tmZn);
    // Langkah dan pembacaan tanggal sama dengan getSalatRange.
    for (double jd = jdStart; jd <= jdEnd; jd += 1.0) {
      final tgl = int.parse(jdc.jdkm(jd, tmZn, 'TGL'));
      final bln = int.parse(jdc.jdkm(jd, tmZn, 'BLN'));
      final thn = int.parse(jdc.jdkm(jd, tmZn, 'THN'));
      final waktu = waktuSalatHarianIhtiyath(
        tglM: tgl,
        blnM: bln,
        thnM: thn,
        gLon: gLon,
        gLat: gLat,
        elev: elev,
        tmZn: tmZn,
        prayerMethod: prayerMethod,
        ihtiyath: ihtiyath,
      );
      results.add(SalatHarian(tanggal: tgl, bulan: bln, tahun: thn, jd: jd, waktu: waktu));
    }
    return results;
  }
}
