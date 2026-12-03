// Port `MoonPhaseEvent` + `_computeYearEvents` (aplikasi PERSIS TIMES, lib/pages/lainnya_page/moon_phase_page.dart):
// daftar fase utama Bulan (Bulan Baru, Kuartir Pertama, Purnama, Kuartir Akhir) dalam satu tahun Masehi.
import 'package:persis_times/persis_times.dart';

/// Satu fase utama Bulan. Tanggal dan jam dalam waktu lokal zona `tmZn` yang diminta.
class MoonPhaseEvent {
  /// Membuat [MoonPhaseEvent].
  const MoonPhaseEvent({
    required this.tahun,
    required this.bulan,
    required this.tanggal,
    required this.hour,
    required this.kind,
    required this.jdUT,
  });

  /// Tahun Masehi.
  final int tahun;

  /// Bulan Masehi 1–12.
  final int bulan;

  /// Tanggal 1–31.
  final int tanggal;

  /// Jam desimal lokal.
  final double hour;

  /// Jenis fase: 1 = Bulan Baru, 2 = Kuartir Pertama, 3 = Purnama, 4 = Kuartir Akhir (indeks
  /// [FaseBulan.namaFaseBulan]).
  final int kind;

  /// JD (UT) peristiwa.
  final double jdUT;

  /// Tanggal sebagai `DateTime` lokal tengah malam (field `date` di aplikasi).
  DateTime get date => DateTime(tahun, bulan, tanggal);

  /// Bentuk JSON.
  Map<String, Object?> toJson() => {
    'tahun': tahun,
    'bulan': bulan,
    'tanggal': tanggal,
    'hour': hour,
    'kind': kind,
    'jdUT': jdUT,
  };

  @override
  String toString() => 'MoonPhaseEvent($tahun-$bulan-$tanggal, hour: $hour, kind: $kind)';
}

/// Fase utama Bulan dalam satu tahun Masehi.
abstract final class FaseBulan {
  /// Bulan sinodis rata-rata (hari).
  static const double synodicMonth = 29.530588861;

  /// JDE Bulan Baru acuan (k = 0, 6 Jan 2000).
  static const double jde2000NewMoon = 2451550.09766;

  /// Nama fase (indeks = [MoonPhaseEvent.kind]; indeks 0 kosong).
  static const List<String> namaFaseBulan = [
    '',
    'Bulan Baru (New Moon)',
    'Kuartir Pertama',
    'Bulan Purnama (Full Moon)',
    'Kuartir Akhir',
  ];

  static final MoonFunction _mf = MoonFunction();
  static final JulianDay _jd = JulianDay();
  static final DynamicalTime _dt = DynamicalTime();

  /// Semua fase utama Bulan pada tahun Masehi [year] (zona waktu [tmZn] jam), terurut menurut waktu. Waktu fase
  /// dari `MoonFunction.moonPhasesModified` (JDE) dikurangi ΔT.
  static List<MoonPhaseEvent> faseBulanSetahun(int year, double tmZn) {
    final events = <MoonPhaseEvent>[];

    final jdYearStart = _jd.kmjd(1, 1, year, 0, tmZn);
    final kApprox = (jdYearStart - jde2000NewMoon) / synodicMonth;
    final kStart = kApprox.floor() - 1;

    // ~15 lunasi cukup untuk menutupi 1 tahun penuh + buffer
    for (int i = 0; i <= 14; i++) {
      final k = kStart + i;
      for (int kind = 1; kind <= 4; kind++) {
        final jde = _mf.moonPhasesModified(k + 17050, 0, kind);
        final deltaTApprox = _dt.deltaT(jde);
        final jdUT = jde - deltaTApprox / 86400.0;

        final thn = int.tryParse(_jd.jdkm(jdUT, tmZn, 'THN'));
        if (thn == null || thn != year) continue;

        final bln = int.tryParse(_jd.jdkm(jdUT, tmZn, 'BLN')) ?? 1;
        final tgl = int.tryParse(_jd.jdkm(jdUT, tmZn, 'TGL')) ?? 1;
        final jam = double.tryParse(_jd.jdkm(jdUT, tmZn, 'JAMDES')) ?? 0;

        events.add(MoonPhaseEvent(tahun: thn, bulan: bln, tanggal: tgl, hour: jam, kind: kind, jdUT: jdUT));
      }
    }

    events.sort((a, b) {
      var cmp = a.tahun.compareTo(b.tahun);
      if (cmp == 0) cmp = a.bulan.compareTo(b.bulan);
      if (cmp == 0) cmp = a.tanggal.compareTo(b.tanggal);
      if (cmp != 0) return cmp;
      return a.hour.compareTo(b.hour);
    });

    return events;
  }
}
