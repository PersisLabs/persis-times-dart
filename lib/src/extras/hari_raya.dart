// Port `_cjdnAwalBulan` / `_cjdnKeTanggal` / `hitungHariRayaIsolate` (aplikasi PERSIS TIMES,
// lib/pages/home_page/helpers/compute_helpers.dart) dan `RamadanHelper` (lib/utils/ramadan_helper.dart).
//
// TANGGAL: aslinya memakai `DateTime` lokal (bergantung zona waktu perangkat). Di sini hanya tahun/bulan/tanggal
// dari `DateTime` masukan yang dipakai dan semua aritmetika hari dikerjakan dengan `DateTime.utc`, sehingga hasil
// tidak bergantung zona waktu mesin (setara aplikasi yang berjalan di zona UTC).
import 'package:persis_times/persis_times.dart';

/// Kunci kalender Hijriah untuk [HariRaya] dan [RamadanHelper]. API menerima `String` (nilai lain diperlakukan
/// sebagai MABIMS); pakai [value].
enum KalenderKey {
  /// Kriteria MABIMS (bawaan).
  mabims('mabims'),

  /// Kalender Hijriah Global Tunggal (Turki/KHGT).
  turki('turki'),

  /// Kalender Ummul Qura.
  ummulqura('ummulqura');

  const KalenderKey(this.value);

  /// Nilai string yang diterima API.
  final String value;
}

/// Satu tanggal hari raya (tanggal sipil lokal pengguna).
class TanggalHariRaya {
  /// Membuat [TanggalHariRaya].
  const TanggalHariRaya({
    required this.tahun,
    required this.bulan,
    required this.tanggal,
    required this.cjdn,
    required this.iso,
  });

  /// Tahun Masehi.
  final int tahun;

  /// Bulan Masehi 1–12.
  final int bulan;

  /// Tanggal 1–31.
  final int tanggal;

  /// CJDN (Chronological Julian Day Number) tanggal itu.
  final int cjdn;

  /// Format `yyyy-MM-ddT00:00:00.000`, sama dengan `DateTime(y, m, d).toIso8601String()` di aplikasi.
  final String iso;

  /// Tanggal ini sebagai `DateTime` lokal tengah malam (seperti di aplikasi).
  DateTime get dateTime => DateTime(tahun, bulan, tanggal);

  /// Bentuk JSON.
  Map<String, Object?> toJson() => {'tahun': tahun, 'bulan': bulan, 'tanggal': tanggal, 'cjdn': cjdn, 'iso': iso};

  @override
  String toString() => 'TanggalHariRaya($iso, cjdn: $cjdn)';
}

/// Tanggal hari raya berikutnya (atau hari ini); `null` bila tidak ditemukan.
class HariRayaBerikutnya {
  /// Membuat [HariRayaBerikutnya].
  const HariRayaBerikutnya({this.ramadan, this.fitri, this.adha});

  /// 1 Ramadan.
  final TanggalHariRaya? ramadan;

  /// 1 Syawal (Idulfitri).
  final TanggalHariRaya? fitri;

  /// 10 Zulhijah (Iduladha).
  final TanggalHariRaya? adha;

  /// Bentuk JSON (kunci yang tidak ditemukan bernilai `null`).
  Map<String, Object?> toJson() => {'ramadan': ramadan?.toJson(), 'fitri': fitri?.toJson(), 'adha': adha?.toJson()};

  @override
  String toString() => 'HariRayaBerikutnya(ramadan: $ramadan, fitri: $fitri, adha: $adha)';
}

/// Hasil [RamadanHelper.rentang]: CJDN 1 Ramadan dan 1 Syawal.
class RentangRamadan {
  /// Membuat [RentangRamadan].
  const RentangRamadan(this.awal, this.akhir);

  /// CJDN 1 Ramadan.
  final int awal;

  /// CJDN 1 Syawal (eksklusif).
  final int akhir;

  /// Bentuk JSON.
  Map<String, Object?> toJson() => {'awal': awal, 'akhir': akhir};

  @override
  bool operator ==(Object other) => other is RentangRamadan && other.awal == awal && other.akhir == akhir;

  @override
  int get hashCode => Object.hash(awal, akhir);

  @override
  String toString() => 'RentangRamadan(awal: $awal, akhir: $akhir)';
}

/// CJDN 1 Januari 1970.
const int _cjdnEpoch = 2440588;
const int _msPerHari = 86400000;

/// Tanggal sipil (dinormalkan, mis. 32 Januari → 1 Februari) sebagai `DateTime.utc` tengah malam.
DateTime _utc(int tahun, int bulan, int tanggal) => DateTime.utc(tahun, bulan, tanggal);

/// `DateTime.utc` tengah malam → CJDN.
int _utcKeCjdn(DateTime d) => d.millisecondsSinceEpoch ~/ _msPerHari + _cjdnEpoch;

/// CJDN → `DateTime.utc` tengah malam (`_cjdnKeTanggal` aplikasi).
DateTime _cjdnKeUtc(int cjdn) => DateTime.utc(1970, 1, 1).add(Duration(days: cjdn - _cjdnEpoch));

String _pad(int n, int w) => n.toString().padLeft(w, '0');

/// Seperti `DateTime(y, m, d).toIso8601String()` Dart (tanpa akhiran zona).
String _iso(DateTime d) {
  final y = d.year;
  final ys = y >= 0 && y <= 9999 ? _pad(y, 4) : '${y < 0 ? '-' : '+'}${_pad(y.abs(), 6)}';
  return '$ys-${_pad(d.month, 2)}-${_pad(d.day, 2)}T00:00:00.000';
}

/// Tanggal hari raya berikutnya (1 Ramadan, 1 Syawal, 10 Zulhijah) menurut kalender pilihan: `'mabims'` |
/// `'turki'` | `'ummulqura'` (selain itu → MABIMS; lihat [KalenderKey.value]). Deteksi malam Ramadan ada di
/// [RamadanHelper].
abstract final class HariRaya {
  static final CalendarService _cal = CalendarService();

  static const _targets = [('ramadan', 9, 1), ('fitri', 10, 1), ('adha', 12, 10)];

  /// JD awal bulan Hijriah (abq) menurut kalender [key].
  static double abqKalender(String key, int blnH, int thnH) => switch (key) {
    'turki' => _cal.abqTurki(blnH, thnH),
    'ummulqura' => _cal.abqUmmulQura(blnH, thnH),
    _ => _cal.abqMabims(blnH, thnH),
  };

  /// CJDN tanggal 1 bulan Hijriah [blnH]/[thnH] menurut kalender [key] (`_cjdnAwalBulan`).
  static int cjdnAwalBulan(String key, int blnH, int thnH) => (abqKalender(key, blnH, thnH) + 0.5).floor();

  /// Cari tanggal Masehi berikutnya (≥ [hariIni]) untuk 1 Ramadan, 1 Syawal, dan 10 Zulhijah
  /// (`hitungHariRayaIsolate`). Dari [hariIni] hanya tahun/bulan/tanggal yang dipakai (tanggal sipil lokal
  /// pengguna); hasil tidak bergantung zona waktu mesin.
  static HariRayaBerikutnya hariRayaBerikutnya(String key, DateTime hariIni) {
    final today = _utc(hariIni.year, hariIni.month, hariIni.day);

    // Perkiraan tahun Hijriah saat ini (epoch Hijriah = CJDN 1948440)
    final cjdnToday = _utcKeCjdn(today);
    final hyEst = ((cjdnToday - 1948440) / 354.367).floor() + 1;

    final out = <String, TanggalHariRaya>{};
    for (final (nama, month, day) in _targets) {
      // Cari tahun Hijriah pertama yang tanggalnya >= hari ini
      for (var hy = hyEst - 1; hy <= hyEst + 2; hy++) {
        final cjdn = cjdnAwalBulan(key, month, hy) + (day - 1);
        final d = _cjdnKeUtc(cjdn);
        if (!d.isBefore(today)) {
          out[nama] = TanggalHariRaya(tahun: d.year, bulan: d.month, tanggal: d.day, cjdn: cjdn, iso: _iso(d));
          break;
        }
      }
    }
    return HariRayaBerikutnya(ramadan: out['ramadan'], fitri: out['fitri'], adha: out['adha']);
  }

  /// Bentuk keluaran persis `hitungHariRayaIsolate`: `{ramadan, fitri, adha}` → string ISO lokal (kunci yang
  /// tidak ditemukan tidak ada).
  static Map<String, String> hitungHariRaya(String key, DateTime hariIni) {
    final r = hariRayaBerikutnya(key, hariIni);
    return {
      if (r.ramadan != null) 'ramadan': r.ramadan!.iso,
      if (r.fitri != null) 'fitri': r.fitri!.iso,
      if (r.adha != null) 'adha': r.adha!.iso,
    };
  }
}

/// Deteksi Ramadan di sisi aplikasi.
///
/// Dipakai untuk Isya berbasis interval (Ummul Qura): 90 menit setelah Magrib, atau 120 menit pada bulan Ramadan.
/// Kalender mengikuti pilihan pengguna: `'mabims'` | `'turki'` | `'ummulqura'`.
///
/// Buat satu instance per proses hitung. Rentang Ramadan per tahun Hijriah disimpan di cache, jadi jadwal sebulan
/// tidak menghitung awal bulan berulang kali.
class RamadanHelper {
  final JulianDay _jd = JulianDay();
  final Map<String, RentangRamadan> _cache = {};

  /// CJDN tanggal 1 Ramadan (awal) dan 1 Syawal (akhir, eksklusif) tahun Hijriah [thnH] menurut kalender [key].
  RentangRamadan rentang(String key, int thnH) {
    final ck = '$key:$thnH';
    final cached = _cache[ck];
    if (cached != null) return cached;
    final awal = (HariRaya.abqKalender(key, 9, thnH) + 0.5).floor();
    final akhir = (HariRaya.abqKalender(key, 10, thnH) + 0.5).floor();
    return _cache[ck] = RentangRamadan(awal, akhir);
  }

  /// Apakah malam setelah Magrib pada tanggal Masehi ini sudah Ramadan? Hari Hijriah dimulai saat Magrib, jadi
  /// Isya pada sore tanggal D termasuk tanggal Hijriah D+1. Tanggal di luar rentang dinormalkan (mis. 32 Januari
  /// → 1 Februari).
  bool isRamadanMalam(int tgl, int bln, int thn, String key) {
    try {
      final besok = _utc(thn, bln, tgl).add(const Duration(days: 1));
      final jd = _jd.kmjd(besok.day, besok.month, besok.year);
      final cjdn = (jd + 0.5).floor();
      final thnH = int.parse(_jd.cjdnkh(cjdn, hCalE: 2, hCalL: 2, optResult: 'THNH').toString());
      final r = rentang(key, thnH);
      return cjdn >= r.awal && cjdn < r.akhir;
    } catch (_) {
      return false;
    }
  }
}
