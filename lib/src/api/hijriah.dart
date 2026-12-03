import 'package:persis_times/persis_times.dart';

/// Tanggal Hijriah aritmetik (urfi), hasil [JulianDayHijriah.jdKeHijriah] / [JulianDayHijriah.cjdnKeHijriah].
///
/// Untuk kalender berbasis rukyat/hisab (MABIMS, Wujudul Hilal, Ummul Qura, KHGT) pakai `CalendarService`.
final class TanggalHijriah {
  /// Tanggal (1–30).
  final int tanggal;

  /// Bulan (1–12).
  final int bulan;

  /// Tahun Hijriah.
  final int tahun;

  /// Nama bulan, mis. `"Jumadal Akhirah"`.
  final String namaBulan;

  /// Nama hari, Senin … Ahad.
  final String namaHari;

  /// Hari pasaran: Legi, Pahing, Pon, Wage, Kliwon.
  final String pasaran;

  /// Tanggal Hijriah.
  const TanggalHijriah({
    required this.tanggal,
    required this.bulan,
    required this.tahun,
    required this.namaBulan,
    required this.namaHari,
    required this.pasaran,
  });

  /// Mis. `"Rabu, 21 Jumadal Akhirah 1448"`, sama dengan `JulianDay.jdkh` tanpa `optResult`.
  String format() => '$namaHari, $tanggal $namaBulan $tahun';

  /// `{tanggal, bulan, tahun, namaBulan, namaHari, pasaran}`.
  Map<String, Object?> toJson() => {
    'tanggal': tanggal,
    'bulan': bulan,
    'tahun': tahun,
    'namaBulan': namaBulan,
    'namaHari': namaHari,
    'pasaran': pasaran,
  };

  @override
  bool operator ==(Object other) =>
      other is TanggalHijriah &&
      other.tanggal == tanggal &&
      other.bulan == bulan &&
      other.tahun == tahun &&
      other.namaBulan == namaBulan &&
      other.namaHari == namaHari &&
      other.pasaran == pasaran;

  @override
  int get hashCode => Object.hash(tanggal, bulan, tahun, namaBulan, namaHari, pasaran);

  @override
  String toString() => format();
}

/// Konversi kalender Hijriah aritmetik bertipe, pengganti `jdkh`/`cjdnkh` yang mengembalikan `dynamic`.
extension JulianDayHijriah on JulianDay {
  /// Julian Day → [TanggalHijriah] pada zona [timeZone] (jam). [hCalE] epoch: 1 = Kamis 15 Juli 622 M, 2 = Jumat
  /// 16 Juli 622 M. [hCalL] pola tahun kabisat 1–4. Nilainya sama dengan `jdkh(jd, timeZone, hCalE, hCalL, ...)`.
  TanggalHijriah jdKeHijriah(double jd, double timeZone, {int hCalE = 2, int hCalL = 2}) {
    final cjdn = (jd + 0.5 + timeZone / 24).floor();
    return TanggalHijriah(
      tanggal: jdkh(jd, timeZone, hCalE, hCalL, 'TGLH') as int,
      bulan: jdkh(jd, timeZone, hCalE, hCalL, 'BLNH') as int,
      tahun: jdkh(jd, timeZone, hCalE, hCalL, 'THNH') as int,
      namaBulan: jdkh(jd, timeZone, hCalE, hCalL, 'NMBLNH') as String,
      namaHari: jdkh(jd, timeZone, hCalE, hCalL, 'HRH') as String,
      pasaran: cjdnkh(cjdn, optResult: 'PASARAN') as String,
    );
  }

  /// Chronological Julian Day Number → [TanggalHijriah]. Nilainya sama dengan `cjdnkh(cjdn, ...)`.
  TanggalHijriah cjdnKeHijriah(int cjdn, {int hCalE = 2, int hCalL = 2}) {
    Object h(String opt) => cjdnkh(cjdn, hCalE: hCalE, hCalL: hCalL, optResult: opt) as Object;
    return TanggalHijriah(
      tanggal: h('TGLH') as int,
      bulan: h('BLNH') as int,
      tahun: h('THNH') as int,
      namaBulan: h('NMBLNH') as String,
      namaHari: h('NMHRH') as String,
      pasaran: h('PASARAN') as String,
    );
  }
}
