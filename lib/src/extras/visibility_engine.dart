// Port `visibility_engine.dart` v18 (aplikasi PERSIS TIMES, lib/pages/almanak_page/services/) — peta visibilitas
// hilal global. Rumus disalin verbatim dari aplikasi; hanya bentuk API yang disesuaikan dengan port Java
// (`io.github.persislabs.persistimes.extras.VisibilityEngine`).
import 'dart:math' as math;

import 'package:persis_times/persis_times.dart';

import 'gerhana_bulan_peta.dart' show TitikPeta;

// ───────────────────────────────────────────────────────────────────
// TIPE PENDUKUNG
// ───────────────────────────────────────────────────────────────────

/// Nama metode/kriteria yang dikenali [VisibilityEngine]. API menerima `String`; pakai [value].
enum VisibilityMethod {
  /// Odeh (2004), 3 zona.
  odeh('Odeh'),

  /// Yallop (1997), 4 zona.
  yallop('Yallop'),

  /// Maunder.
  maunder('Maunder'),

  /// SAAO: zona mata telanjang dan alat optik.
  saao('SAAO'),

  /// Bruin.
  bruin('Bruin'),

  /// Imkanur rukyat MABIMS: tinggi mar'i ≥ 3° DAN elongasi geosentris ≥ 6,4°.
  irMabims('IR MABIMS'),

  /// Imkanur rukyat Turki/KHGT: tinggi geosentris ≥ 5° DAN elongasi geosentris ≥ 8°.
  irTurkiKhgt('IR Turki/KHGT');

  const VisibilityMethod(this.value);

  /// Nilai string persis seperti di aplikasi.
  final String value;
}

/// Akurasi efemeris: `"Akurasi Sedang"` = Meeus (SunCalculator/MoonCalculator, cepat); lainnya = VSOP87D/ELPMPP02
/// (SunFunction/MoonFunction). API menerima `String`; pakai [value].
enum VisibilityAkurasi {
  /// Meeus — cepat.
  akurasiSedang('Akurasi Sedang'),

  /// VSOP87D/ELPMPP02 — lebih akurat, jauh lebih lambat.
  akurasiTinggi('Akurasi Tinggi');

  const VisibilityAkurasi(this.value);

  /// Nilai string persis seperti di aplikasi.
  final String value;
}

/// Kontrak minimum objek Matahari yang dipakai [VisibilityEngine]. Implementasi: [SunLike.meeus] (`SunCalculator`)
/// dan [SunLike.vsop87] (`SunFunction`).
abstract interface class SunLike {
  /// Adaptor `SunCalculator` (Meeus, "Akurasi Sedang"); [s] `null` → objek baru.
  factory SunLike.meeus([SunCalculator? s]) => _SunMeeus(s ?? SunCalculator());

  /// Adaptor `SunFunction` (VSOP87D, "Akurasi Tinggi"); [s] `null` → objek baru.
  factory SunLike.vsop87([SunFunction? s]) => _SunVsop(s ?? SunFunction());

  /// Deklinasi geosentris Matahari (derajat).
  double sunGeocentricDeclination(double jd, double deltaT);

  /// Semidiameter geosentris Matahari (derajat).
  double sunGeocentricSemidiameter(double jd, double deltaT);

  /// Perata waktu (jam).
  double equationOfTime(double jd, double deltaT);

  /// Tinggi geosentris Matahari (derajat).
  double sunGeocentricAltitude(double jd, double deltaT, double gLon, double gLat);

  /// Azimut toposentris Matahari (derajat).
  double sunTopocentricAzimuth(double jd, double deltaT, double gLon, double gLat, double elev);

  /// Tinggi toposentris Matahari (derajat); [opt] seperti `SunCalculator.sunTopocentricAltitude`.
  double sunTopocentricAltitude(
    double jd,
    double deltaT,
    double gLon,
    double gLat,
    double elev,
    double pres,
    double temp,
    String opt,
  );
}

/// Kontrak minimum objek Bulan yang dipakai [VisibilityEngine]. Implementasi: [MoonLike.meeus] (`MoonCalculator`)
/// dan [MoonLike.elpmpp02] (`MoonFunction`).
abstract interface class MoonLike {
  /// Adaptor `MoonCalculator` (Meeus, "Akurasi Sedang"); [m] `null` → objek baru.
  factory MoonLike.meeus([MoonCalculator? m]) => _MoonMeeus(m ?? MoonCalculator());

  /// Adaptor `MoonFunction` (ELPMPP02, "Akurasi Tinggi"); [m] `null` → objek baru.
  factory MoonLike.elpmpp02([MoonFunction? m]) => _MoonElp(m ?? MoonFunction());

  /// Tinggi toposentris Bulan (derajat); [opt] `"htc"` (pusat, tanpa refraksi) atau `"htoc"` (mar'i).
  double moonTopocentricAltitude(
    double jd,
    double deltaT,
    double gLon,
    double gLat,
    double elev,
    double pres,
    double temp,
    String opt,
  );

  /// Tinggi geosentris Bulan (derajat).
  double moonGeocentricAltitude(double jd, double deltaT, double gLon, double gLat);

  /// Azimut toposentris Bulan (derajat).
  double moonTopocentricAzimuth(double jd, double deltaT, double gLon, double gLat, double elev);

  /// Elongasi geosentris Bulan–Matahari (derajat).
  double moonSunGeocentricElongation(double jd, double deltaT);

  /// Elongasi toposentris Bulan–Matahari (derajat).
  double moonSunTopocentricElongation(double jd, double deltaT, double gLon, double gLat, double elev);

  /// Semidiameter toposentris Bulan (derajat).
  double moonTopocentricSemidiameter(double jd, double deltaT, double gLon, double gLat, double elev);

  /// JD ijtimak toposentris untuk bulan Hijriah [hijriMonth]/[hijriYear].
  double topocentricConjunction(
    int hijriMonth,
    int hijriYear,
    double deltaT,
    double gLon,
    double gLat,
    double elev,
    String optR,
  );
}

final class _SunMeeus implements SunLike {
  _SunMeeus(this._s);
  final SunCalculator _s;

  @override
  double sunGeocentricDeclination(double jd, double deltaT) => _s.sunGeocentricDeclination(jd, deltaT);
  @override
  double sunGeocentricSemidiameter(double jd, double deltaT) => _s.sunGeocentricSemidiameter(jd, deltaT);
  @override
  double equationOfTime(double jd, double deltaT) => _s.equationOfTime(jd, deltaT);
  @override
  double sunGeocentricAltitude(double jd, double deltaT, double gLon, double gLat) =>
      _s.sunGeocentricAltitude(jd, deltaT, gLon, gLat);
  @override
  double sunTopocentricAzimuth(double jd, double deltaT, double gLon, double gLat, double elev) =>
      _s.sunTopocentricAzimuth(jd, deltaT, gLon, gLat, elev);
  @override
  double sunTopocentricAltitude(
    double jd,
    double deltaT,
    double gLon,
    double gLat,
    double elev,
    double pres,
    double temp,
    String opt,
  ) => _s.sunTopocentricAltitude(jd, deltaT, gLon, gLat, elev, pres, temp, opt);
}

final class _SunVsop implements SunLike {
  _SunVsop(this._s);
  final SunFunction _s;

  @override
  double sunGeocentricDeclination(double jd, double deltaT) => _s.sunGeocentricDeclination(jd, deltaT);
  @override
  double sunGeocentricSemidiameter(double jd, double deltaT) => _s.sunGeocentricSemidiameter(jd, deltaT);
  @override
  double equationOfTime(double jd, double deltaT) => _s.equationOfTime(jd, deltaT);
  @override
  double sunGeocentricAltitude(double jd, double deltaT, double gLon, double gLat) =>
      _s.sunGeocentricAltitude(jd, deltaT, gLon, gLat);
  @override
  double sunTopocentricAzimuth(double jd, double deltaT, double gLon, double gLat, double elev) =>
      _s.sunTopocentricAzimuth(jd, deltaT, gLon, gLat, elev);
  @override
  double sunTopocentricAltitude(
    double jd,
    double deltaT,
    double gLon,
    double gLat,
    double elev,
    double pres,
    double temp,
    String opt,
  ) => _s.sunTopocentricAltitude(jd, deltaT, gLon, gLat, elev, pres, temp, opt);
}

final class _MoonMeeus implements MoonLike {
  _MoonMeeus(this._m);
  final MoonCalculator _m;

  @override
  double moonTopocentricAltitude(
    double jd,
    double deltaT,
    double gLon,
    double gLat,
    double elev,
    double pres,
    double temp,
    String opt,
  ) => _m.moonTopocentricAltitude(jd, deltaT, gLon, gLat, elev, pres, temp, opt);
  @override
  double moonGeocentricAltitude(double jd, double deltaT, double gLon, double gLat) =>
      _m.moonGeocentricAltitude(jd, deltaT, gLon, gLat);
  @override
  double moonTopocentricAzimuth(double jd, double deltaT, double gLon, double gLat, double elev) =>
      _m.moonTopocentricAzimuth(jd, deltaT, gLon, gLat, elev);
  @override
  double moonSunGeocentricElongation(double jd, double deltaT) => _m.moonSunGeocentricElongation(jd, deltaT);
  @override
  double moonSunTopocentricElongation(double jd, double deltaT, double gLon, double gLat, double elev) =>
      _m.moonSunTopocentricElongation(jd, deltaT, gLon, gLat, elev);
  @override
  double moonTopocentricSemidiameter(double jd, double deltaT, double gLon, double gLat, double elev) =>
      _m.moonTopocentricSemidiameter(jd, deltaT, gLon, gLat, elev);
  @override
  double topocentricConjunction(
    int hijriMonth,
    int hijriYear,
    double deltaT,
    double gLon,
    double gLat,
    double elev,
    String optR,
  ) => _m.topocentricConjunction(hijriMonth, hijriYear, deltaT, gLon, gLat, elev, optR);
}

final class _MoonElp implements MoonLike {
  _MoonElp(this._m);
  final MoonFunction _m;

  @override
  double moonTopocentricAltitude(
    double jd,
    double deltaT,
    double gLon,
    double gLat,
    double elev,
    double pres,
    double temp,
    String opt,
  ) => _m.moonTopocentricAltitude(jd, deltaT, gLon, gLat, elev, pres, temp, opt);
  @override
  double moonGeocentricAltitude(double jd, double deltaT, double gLon, double gLat) =>
      _m.moonGeocentricAltitude(jd, deltaT, gLon, gLat);
  @override
  double moonTopocentricAzimuth(double jd, double deltaT, double gLon, double gLat, double elev) =>
      _m.moonTopocentricAzimuth(jd, deltaT, gLon, gLat, elev);
  @override
  double moonSunGeocentricElongation(double jd, double deltaT) => _m.moonSunGeocentricElongation(jd, deltaT);
  @override
  double moonSunTopocentricElongation(double jd, double deltaT, double gLon, double gLat, double elev) =>
      _m.moonSunTopocentricElongation(jd, deltaT, gLon, gLat, elev);
  @override
  double moonTopocentricSemidiameter(double jd, double deltaT, double gLon, double gLat, double elev) =>
      _m.moonTopocentricSemidiameter(jd, deltaT, gLon, gLat, elev);
  @override
  double topocentricConjunction(
    int hijriMonth,
    int hijriYear,
    double deltaT,
    double gLon,
    double gLat,
    double elev,
    String optR,
  ) => _m.topocentricConjunction(hijriMonth, hijriYear, deltaT, gLon, gLat, elev, optR);
}

/// Pasangan objek Matahari/Bulan hasil [VisibilityEngine.astroUntukAkurasi].
final class VisibilityAstro {
  /// Buat pasangan [sn] dan [mo].
  const VisibilityAstro({required this.sn, required this.mo});

  /// Objek Matahari.
  final SunLike sn;

  /// Objek Bulan.
  final MoonLike mo;
}

/// Hasil [VisibilityEngine.calcSunset]: JD ghurub (UT) dan ΔT (detik) iterasi terakhir.
final class SunsetTime {
  /// Buat hasil ghurub.
  const SunsetTime({required this.jdSunset, required this.dltT});

  /// JD (UT) ghurub.
  final double jdSunset;

  /// ΔT (detik).
  final double dltT;

  /// Bentuk JSON (`jdSunset`, `dltT`).
  Map<String, Object?> toJson() => {'jdSunset': jdSunset, 'dltT': dltT};
}

/// Semua nilai astronomis saat ghurub yang dipakai kriteria ([VisibilityEngine.sunsetValues]).
final class SunsetValues {
  /// Buat nilai ghurub.
  const SunsetValues({
    required this.moonAltTopo,
    required this.moonAltMari,
    required this.moonAltGeo,
    required this.sunAltTopo,
    required this.arcv,
    required this.arcvGeo,
    required this.daz,
    required this.eloGeo,
    required this.w,
    required this.wYallop,
  });

  /// Tinggi toposentris pusat Bulan tanpa refraksi (htc).
  final double moonAltTopo;

  /// Tinggi mar'i (observed) Bulan (htoc).
  final double moonAltMari;

  /// Tinggi geosentris Bulan.
  final double moonAltGeo;

  /// Tinggi toposentris Matahari.
  final double sunAltTopo;

  /// ARCV Odeh (toposentris) = moonAltTopo + |sunAltTopo|.
  final double arcv;

  /// ARCV Yallop (geosentris) = moonAltGeo − sunAltGeo.
  final double arcvGeo;

  /// |Az Bulan − Az Matahari| toposentris.
  final double daz;

  /// Elongasi geosentris (ARCL Yallop).
  final double eloGeo;

  /// W Odeh (menit busur): SD_topo × (1 − cos ARCL_topo) × 60.
  final double w;

  /// W' Yallop: SD_topo × (1 − cos ARCL_geo) × 60.
  final double wYallop;

  /// Bentuk JSON (kunci = nama field).
  Map<String, Object?> toJson() => {
    'moonAltTopo': moonAltTopo,
    'moonAltMari': moonAltMari,
    'moonAltGeo': moonAltGeo,
    'sunAltTopo': sunAltTopo,
    'arcv': arcv,
    'arcvGeo': arcvGeo,
    'daz': daz,
    'eloGeo': eloGeo,
    'w': w,
    'wYallop': wYallop,
  };
}

/// Hasil [VisibilityEngine.saao]. Positif = memenuhi.
final class SaaoResult {
  /// Buat hasil SAAO.
  const SaaoResult({required this.v1, required this.v2});

  /// Alat optik.
  final double v1;

  /// Mata telanjang.
  final double v2;

  /// Bentuk JSON (`v1`, `v2`).
  Map<String, Object?> toJson() => {'v1': v1, 'v2': v2};
}

/// Hasil [VisibilityEngine.preHitungIjtimak].
final class IjtimakGeo {
  /// Buat hasil ijtimak geosentris.
  const IjtimakGeo({required this.jdIjtimak, required this.deltaT});

  /// JD ijtimak geosentris.
  final double jdIjtimak;

  /// ΔT (detik) yang dipakai.
  final double deltaT;

  /// Bentuk JSON (`jdIjtimak`, `deltaT`).
  Map<String, Object?> toJson() => {'jdIjtimak': jdIjtimak, 'deltaT': deltaT};
}

/// Argumen [VisibilityEngine.processLatBatch].
final class LatBatchArgs {
  /// Buat argumen batch lintang.
  const LatBatchArgs({
    required this.tglM,
    required this.blnM,
    required this.thnM,
    required this.blnH,
    required this.thnH,
    required this.jdIjtimakGeo,
    required this.method,
    this.akurasi = 'Akurasi Sedang',
    required this.latList,
  });

  /// Tanggal Masehi.
  final int tglM;

  /// Bulan Masehi.
  final int blnM;

  /// Tahun Masehi.
  final int thnM;

  /// Bulan Hijriah.
  final int blnH;

  /// Tahun Hijriah.
  final int thnH;

  /// JD ijtimak geosentris.
  final double jdIjtimakGeo;

  /// Metode (lihat [VisibilityMethod.value]; nilai lain → tanpa zona).
  final String method;

  /// Akurasi (lihat [VisibilityAkurasi.value]).
  final String akurasi;

  /// Daftar lintang.
  final List<double> latList;

  /// Bentuk JSON (kunci = nama field).
  Map<String, Object?> toJson() => {
    'tglM': tglM,
    'blnM': blnM,
    'thnM': thnM,
    'blnH': blnH,
    'thnH': thnH,
    'jdIjtimakGeo': jdIjtimakGeo,
    'method': method,
    'akurasi': akurasi,
    'latList': latList,
  };
}

/// Hasil satu baris lintang dari [VisibilityEngine.processLatBatch].
final class LatRowResult {
  /// Buat hasil baris lintang.
  const LatRowResult({
    required this.lat,
    required this.zones,
    required this.merah,
    required this.altLines,
    required this.sunset00UT,
  });

  /// Lintang.
  final double lat;

  /// Batas bujur per zona (urutan sesuai ambang metode); `180` = seluruh baris, `null` = kosong.
  final List<double?> zones;

  /// Batas kurva merah (zona tak mungkin terlihat, di sisi timur).
  final double? merah;

  /// Batas garis ketinggian 0–5°.
  final List<double?> altLines;

  /// Bujur ghurub = 00:00 UT (hanya IR Turki/KHGT, selain itu `null`).
  final double? sunset00UT;

  /// Bentuk JSON (kunci = nama field).
  Map<String, Object?> toJson() => {
    'lat': lat,
    'zones': zones,
    'merah': merah,
    'altLines': altLines,
    'sunset00UT': sunset00UT,
  };
}

/// Parameter [VisibilityEngine.computeVisibility] (default sama dengan aplikasi).
final class VisibilityComputeParams {
  /// Buat parameter peta visibilitas.
  const VisibilityComputeParams({
    required this.blnH,
    required this.thnH,
    required this.tbhHari,
    this.latStep = 3.0,
    this.method = 'Odeh',
    this.subuhAngle = -18.0,
    this.akurasi = 'Akurasi Sedang',
  });

  /// Dari map (mis. hasil [toJson] yang dikirim ke isolate); kunci opsional yang kosong memakai default.
  factory VisibilityComputeParams.fromJson(Map<String, Object?> m) => VisibilityComputeParams(
    blnH: m['blnH']! as int,
    thnH: m['thnH']! as int,
    tbhHari: m['tbhHari']! as int,
    latStep: (m['latStep'] as num?)?.toDouble() ?? 3.0,
    method: m['method'] as String? ?? 'Odeh',
    subuhAngle: (m['subuhAngle'] as num?)?.toDouble() ?? -18.0,
    akurasi: m['akurasi'] as String? ?? 'Akurasi Sedang',
  );

  /// Bulan Hijriah.
  final int blnH;

  /// Tahun Hijriah.
  final int thnH;

  /// Tambahan hari dari ijtimak geosentris (0 = hari ijtimak).
  final int tbhHari;

  /// Jarak antar baris lintang (derajat); lintang 65° s/d −65°.
  final double latStep;

  /// Metode/kriteria (lihat [VisibilityMethod.value]).
  final String method;

  /// Sudut tinggi Matahari saat fajar/subuh (negatif).
  final double subuhAngle;

  /// Akurasi (lihat [VisibilityAkurasi.value]).
  final String akurasi;

  /// Bentuk JSON (kunci = nama field).
  Map<String, Object?> toJson() => {
    'blnH': blnH,
    'thnH': thnH,
    'tbhHari': tbhHari,
    'latStep': latStep,
    'method': method,
    'subuhAngle': subuhAngle,
    'akurasi': akurasi,
  };
}

/// Bagian `info` dari [VisibilityResult].
final class VisibilityInfo {
  /// Buat info hasil.
  const VisibilityInfo({
    required this.jdIjtimak,
    required this.tglM,
    required this.blnM,
    required this.thnM,
    required this.jdFajarNZ,
    required this.ijtimakSebelumFajarNZ,
  });

  /// JD ijtimak geosentris.
  final double jdIjtimak;

  /// Tanggal Masehi hitung.
  final int tglM;

  /// Bulan Masehi hitung.
  final int blnM;

  /// Tahun Masehi hitung.
  final int thnM;

  /// JD (UT) fajar Selandia Baru (hanya IR Turki/KHGT, selain itu `null`).
  final double? jdFajarNZ;

  /// Ijtimak sebelum fajar NZ (hanya IR Turki/KHGT, selain itu `null`).
  final bool? ijtimakSebelumFajarNZ;

  /// Bentuk JSON (kunci = nama field).
  Map<String, Object?> toJson() => {
    'jdIjtimak': jdIjtimak,
    'tglM': tglM,
    'blnM': blnM,
    'thnM': thnM,
    'jdFajarNZ': jdFajarNZ,
    'ijtimakSebelumFajarNZ': ijtimakSebelumFajarNZ,
  };
}

/// Hasil [VisibilityEngine.computeVisibility]. Titik peta = `[lat, lon]` (`List<double>` dua elemen).
final class VisibilityResult {
  /// Buat hasil peta visibilitas.
  const VisibilityResult({
    required this.polygons,
    required this.altitudeLines,
    required this.sunset00UTLine,
    required this.firstVisibleCoord,
    required this.info,
  });

  /// Poligon zona: indeks 0..n−1 = zona kriteria (urutan ambang), indeks terakhir = zona merah; poligon kosong =
  /// zona tidak ada.
  final List<List<List<double>>> polygons;

  /// Garis ketinggian 0..5° (sudah dihaluskan); kosong bila < 2 titik.
  final List<List<List<double>>> altitudeLines;

  /// Garis ghurub = 00:00 UT (hanya IR Turki/KHGT).
  final List<List<double>> sunset00UTLine;

  /// Titik paling timur zona visibel (hanya IR Turki/KHGT), atau `null`.
  final TitikPeta? firstVisibleCoord;

  /// Info ijtimak, tanggal hitung, dan fajar NZ.
  final VisibilityInfo info;

  /// Bentuk JSON seperti map hasil `computeVisibilityIsolate` aplikasi.
  Map<String, Object?> toJson() => {
    'polygons': polygons,
    'altitudeLines': altitudeLines,
    'sunset00UTLine': sunset00UTLine,
    'firstVisibleCoord': firstVisibleCoord?.toJson(),
    'info': info.toJson(),
  };
}

// ───────────────────────────────────────────────────────────────────
// MESIN
// ───────────────────────────────────────────────────────────────────

final _dt = DynamicalTime();
final _mf = MathFunction();
final _jdCalc = JulianDay();

const _irTurki = 'IR Turki/KHGT';
const _sedang = 'Akurasi Sedang';

/// Peta visibilitas hilal global (port `visibility_engine.dart` v18 aplikasi PERSIS TIMES).
///
/// Kriteria: Odeh, Yallop, Maunder, SAAO, Bruin, IR MABIMS, IR Turki/KHGT + garis ketinggian 0–5° + kurva merah
/// (moonAltMari < 0 ATAU ijtimak toposentris setelah ghurub) + garis ghurub = 00:00 UT dan fajar Selandia Baru
/// (khusus IR Turki/KHGT).
abstract final class VisibilityEngine {
  /// Ambang q Odeh: zona A (≥ 5,65), B (≥ 2,00), C (≥ −0,96).
  static const List<double> kOdehThresholds = [5.65, 2.00, -0.96];

  /// Ambang q Yallop 4 zona: A > 0,216, B > −0,014, C > −0,160, D > −0,232 (zona E/F tidak dirender).
  static const List<double> kYallopThresholds = [0.216, -0.014, -0.160, -0.232];

  /// Garis ketinggian hilal (mar'i) yang digambar: 0–5°.
  static const List<double> kAltitudeLines = [0.0, 1.0, 2.0, 3.0, 4.0, 5.0];

  /// Pilih pasangan objek Matahari/Bulan sesuai [akurasi] (sama dengan aplikasi): `"Akurasi Sedang"` → Meeus,
  /// selain itu VSOP87D/ELPMPP02.
  static VisibilityAstro astroUntukAkurasi(String akurasi) {
    if (akurasi == _sedang) {
      return VisibilityAstro(sn: SunLike.meeus(), mo: MoonLike.meeus());
    }
    return VisibilityAstro(sn: SunLike.vsop87(), mo: MoonLike.elpmpp02());
  }

  // ───────────────────────────────────────────────────────────────────
  // SUNSET — 2 iterasi Meeus
  // ───────────────────────────────────────────────────────────────────

  /// Ghurub (UT) di ([lat], [lon]) pada tanggal Masehi; `null` bila Matahari tidak terbenam.
  static SunsetTime? calcSunset(int tglM, int blnM, int thnM, double lat, double lon, SunLike sn) {
    double jSS = 0.0, dltT = 0.0, cosHaS = 0.0;
    for (int itr = 0; itr < 2; itr++) {
      final jd = _jdCalc.kmjd(tglM, blnM, thnM, jSS, 0.0);
      dltT = _dt.deltaT(jd);
      final decS = sn.sunGeocentricDeclination(jd, dltT);
      final sdS = sn.sunGeocentricSemidiameter(jd, dltT);
      final eot = sn.equationOfTime(jd, dltT);
      final altS = -(sdS + 34.16 / 60.0 - 0.0024);
      cosHaS =
          (math.sin(_mf.rad(altS)) - math.sin(_mf.rad(lat)) * math.sin(_mf.rad(decS))) /
          (math.cos(_mf.rad(lat)) * math.cos(_mf.rad(decS)));
      if (cosHaS.abs() < 1) {
        jSS = _mf.deg(math.acos(cosHaS)) / 15.0 + 12.0 - eot - lon / 15.0;
      }
    }
    if (cosHaS.abs() >= 1) return null;
    return SunsetTime(jdSunset: _jdCalc.kmjd(tglM, blnM, thnM, jSS, 0.0), dltT: dltT);
  }

  /// Semua nilai astronomis saat ghurub; `null` bila tidak ada ghurub atau ghurub sebelum ijtimak geosentris
  /// [jdIjtGeo].
  static SunsetValues? sunsetValues(
    int tglM,
    int blnM,
    int thnM,
    double lat,
    double lon,
    double jdIjtGeo,
    SunLike sn,
    MoonLike mo,
  ) {
    final s = calcSunset(tglM, blnM, thnM, lat, lon, sn);
    if (s == null || s.jdSunset < jdIjtGeo) return null;

    final jd = s.jdSunset;
    final dT = s.dltT;

    // Toposentris
    final moonAltTopo = mo.moonTopocentricAltitude(jd, dT, lon, lat, 0.0, 1010.0, 10.0, 'htc');
    final moonAltMari = mo.moonTopocentricAltitude(jd, dT, lon, lat, 0.0, 1010.0, 10.0, 'htoc');
    final sunAltTopo = sn.sunTopocentricAltitude(jd, dT, lon, lat, 0.0, 1010.0, 10.0, 'htc');

    // Geosentris
    final moonAltGeo = mo.moonGeocentricAltitude(jd, dT, lon, lat);
    final sunAltGeo = sn.sunGeocentricAltitude(jd, dT, lon, lat);

    // ARCV Odeh: toposentris
    final arcv = moonAltTopo + sunAltTopo.abs();

    // ARCV Yallop: geosentris
    final arcvGeo = moonAltGeo - sunAltGeo;

    final moonAz = mo.moonTopocentricAzimuth(jd, dT, lon, lat, 0.0);
    final sunAz = sn.sunTopocentricAzimuth(jd, dT, lon, lat, 0.0);
    final daz = (moonAz - sunAz).abs();

    // Elongasi geosentris (ARCL di Yallop)
    final eloGeo = mo.moonSunGeocentricElongation(jd, dT);

    // W Odeh: SD_topo × (1 - cos ARCL_topo) × 60
    final eT = mo.moonSunTopocentricElongation(jd, dT, lon, lat, 0.0);
    final sd = mo.moonTopocentricSemidiameter(jd, dT, lon, lat, 0.0);
    final w = sd * (1.0 - math.cos(_mf.rad(eT))) * 60.0;

    // W' Yallop: SD_topo × (1 - cos ARCL_geo) × 60
    final wYallop = sd * (1.0 - math.cos(_mf.rad(eloGeo))) * 60.0;

    return SunsetValues(
      moonAltTopo: moonAltTopo,
      moonAltMari: moonAltMari,
      moonAltGeo: moonAltGeo,
      sunAltTopo: sunAltTopo,
      arcv: arcv,
      arcvGeo: arcvGeo,
      daz: daz,
      eloGeo: eloGeo,
      w: w,
      wYallop: wYallop,
    );
  }

  // ───────────────────────────────────────────────────────────────────
  // RUMUS KRITERIA
  // ───────────────────────────────────────────────────────────────────

  /// Odeh (2004): q = ARCV − (−0,1018 W³ + 0,7319 W² − 6,3226 W + 7,1651).
  static double qOdeh(double arcv, double w) =>
      arcv - (-0.1018 * math.pow(w, 3) + 0.7319 * math.pow(w, 2) - 6.3226 * w + 7.1651);

  /// Yallop (1997): q = (ARCV − (11,8371 − 6,3226 W' + 0,7319 W'² − 0,1018 W'³)) / 10.
  static double qYallop(double arcvGeo, double wYallop) =>
      (arcvGeo - (11.8371 - 6.3226 * wYallop + 0.7319 * math.pow(wYallop, 2) - 0.1018 * math.pow(wYallop, 3))) / 10.0;

  /// Maunder: ARCV − (11 − DAZ/9 − DAZ²/100). Positif = memenuhi.
  static double maunder(double arcv, double daz) => arcv - (11.0 - daz / 9.0 - daz * daz / 100.0);

  /// Bruin: ARCV − (12,4023 − 9,4878 W + 3,9512 W² − 0,5632 W³). Positif = memenuhi.
  static double bruin(double arcv, double w) =>
      arcv - (12.4023 - 9.4878 * w + 3.9512 * math.pow(w, 2) - 0.5632 * math.pow(w, 3));

  /// SAAO: v1 = alat optik, v2 = mata telanjang. Positif = memenuhi.
  static SaaoResult saao(double moonAltTopo, double daz) => SaaoResult(
    v1: moonAltTopo - (6.36 - 0.0928 * daz - 0.0048 * daz * daz),
    v2: moonAltTopo - (8.257 - 0.0928 * daz - 0.0048 * daz * daz),
  );

  /// IR MABIMS (AND): min(tinggi mar'i − 3°, elongasi geosentris − 6,4°). ≥ 0 = memenuhi.
  static double kriteriaMabims(double moonAltMari, double eloGeo) => math.min(moonAltMari - 3.0, eloGeo - 6.4);

  /// IR Turki/KHGT (AND): min(tinggi geosentris − 5°, elongasi geosentris − 8°). ≥ 0 = memenuhi.
  static double kriteriaTurki(double moonAltGeo, double eloGeo) => math.min(moonAltGeo - 5.0, eloGeo - 8.0);

  // ───────────────────────────────────────────────────────────────────
  // BISECTION
  // ───────────────────────────────────────────────────────────────────

  /// Bisection generik sepanjang bujur \[−180, 180\] sebanyak [iters] iterasi. [fVal] = −∞ berarti tidak valid
  /// (belum ijtimak / tidak ada ghurub) → dianggap TIDAK visibel. Hasil: `180` = seluruh baris visibel; `null` =
  /// tidak ada; selain itu = bujur batas (visibel di sisi barat).
  static double? bisect(double Function(double lon) fVal, double threshold, [int iters = 12]) {
    bool vis(double lon) {
      final v = fVal(lon);
      return v != double.negativeInfinity && v >= threshold;
    }

    final west = vis(-180.0);
    final east = vis(180.0);

    if (west && east) return 180.0;
    if (!west && !east) return null;

    // lonVis = titik visibel, lonInv = titik tidak visibel
    double lonVis = west ? -180.0 : 180.0;
    double lonInv = west ? 180.0 : -180.0;
    for (int i = 0; i < iters; i++) {
      final m = (lonVis + lonInv) / 2.0;
      if (vis(m)) {
        lonVis = m;
      } else {
        lonInv = m;
      }
    }
    final r = (lonVis + lonInv) / 2.0;
    return (r < -180.0 || r > 180.0) ? null : r;
  }

  /// Bisection kurva merah 1: bujur tempat tinggi mar'i Bulan (htoc) = 0.
  static double? bisectMoonAlt0(int tglM, int blnM, int thnM, double lat, SunLike sn, MoonLike mo) {
    final altAt = _moonAltMariAt(tglM, blnM, thnM, lat, sn, mo);

    final aW = altAt(-180.0);
    final aE = altAt(180.0);
    if (aW == null) return null;
    if (aW < 0.0) return -180.0;
    if (aE != null && aE >= 0.0) return null;
    double lonA = -180.0, lonB = 180.0, lonM = 0.0;
    double? alt = altAt(0.0);
    for (int i = 0; i <= 10; i++) {
      if (alt == null) return null;
      alt >= 0.0 ? lonA = lonM : lonB = lonM;
      lonM = (lonA + lonB) / 2.0;
      alt = altAt(lonM);
    }
    return (lonM < -180.0 || lonM > 180.0) ? null : lonM;
  }

  /// Bisection kurva merah 2: bujur tempat ijtimak toposentris = ghurub.
  static double? bisectIjtimakTopo(
    int tglM,
    int blnM,
    int thnM,
    double lat,
    int blnH,
    int thnH,
    SunLike sn,
    MoonLike mo,
  ) {
    double fAt(double lon) {
      final s = calcSunset(tglM, blnM, thnM, lat, lon, sn);
      if (s == null) return double.negativeInfinity;
      return s.jdSunset - mo.topocentricConjunction(blnH, thnH, s.dltT, lon, lat, 0.0, 'Ijtima');
    }

    final fW = fAt(-180.0);
    final fE = fAt(180.0);
    if (fW == double.negativeInfinity) return null;
    if (fW < 0.0) return -180.0;
    if (fE != double.negativeInfinity && fE >= 0.0) return null;
    double lonA = -180.0, lonB = 180.0, lonM = 0.0, fM = fAt(0.0);
    for (int i = 0; i <= 10; i++) {
      if (fM == double.negativeInfinity) return null;
      fM >= 0.0 ? lonA = lonM : lonB = lonM;
      lonM = (lonA + lonB) / 2.0;
      fM = fAt(lonM);
    }
    return (lonM < -180.0 || lonM > 180.0) ? null : lonM;
  }

  /// Bisection garis ketinggian: bujur tempat tinggi mar'i Bulan (htoc) = [altDeg].
  static double? bisectAltLine(int tglM, int blnM, int thnM, double lat, double altDeg, SunLike sn, MoonLike mo) {
    final altAt = _moonAltMariAt(tglM, blnM, thnM, lat, sn, mo);

    final aW = altAt(-180.0);
    final aE = altAt(180.0);
    if (aW == null) return null;
    if (aW >= altDeg && (aE == null || aE >= altDeg)) return -180.0;
    if (aW < altDeg && (aE == null || aE < altDeg)) return null;
    double lonA = aW >= altDeg ? -180.0 : 180.0;
    double lonB = aW >= altDeg ? 180.0 : -180.0;
    double lonM = (lonA + lonB) / 2.0;
    double? altM = altAt(lonM);
    for (int i = 0; i <= 12; i++) {
      if (altM == null) return null;
      altM >= altDeg ? lonA = lonM : lonB = lonM;
      lonM = (lonA + lonB) / 2.0;
      altM = altAt(lonM);
    }
    return (lonM < -180.0 || lonM > 180.0) ? null : lonM;
  }

  /// Kode ghurub terhadap 00:00 UT: 0 = tidak ada ghurub, 1 = jam ghurub UT < 24, 2 = ≥ 24.
  static int ghurub00UTCode(int tglM, int blnM, int thnM, double lat, double lon, SunLike sn) {
    double jSS = 0.0, cosHaS = 0.0;
    for (int itr = 0; itr < 2; itr++) {
      final jd = _jdCalc.kmjd(tglM, blnM, thnM, jSS, 0.0);
      final dltT = _dt.deltaT(jd);
      final decS = sn.sunGeocentricDeclination(jd, dltT);
      final sdS = sn.sunGeocentricSemidiameter(jd, dltT);
      final eot = sn.equationOfTime(jd, dltT);
      final altS = -(sdS + 34.16 / 60.0 - 0.0024);
      cosHaS =
          (math.sin(_mf.rad(altS)) - math.sin(_mf.rad(lat)) * math.sin(_mf.rad(decS))) /
          (math.cos(_mf.rad(lat)) * math.cos(_mf.rad(decS)));
      if (cosHaS.abs() < 1) {
        jSS = _mf.deg(math.acos(cosHaS)) / 15.0 + 12.0 - eot - lon / 15.0;
      }
    }
    if (cosHaS.abs() >= 1) return 0; // tidak ada sunset
    return jSS < 24.0 ? 1 : 2;
  }

  /// Bisection garis ghurub = 00:00 UT (Ghurub00UT).
  static double? bisectSunset00UT(int tglM, int blnM, int thnM, double lat, SunLike sn) {
    double lonA = 185.0;
    double lonB = -185.0;
    double lonM = (lonA + lonB) / 2.0;
    int code = ghurub00UTCode(tglM, blnM, thnM, lat, lonM, sn);

    for (int i = 0; i <= 10; i++) {
      if (code == 1) {
        lonA = lonM;
        lonM = (lonA + lonB) / 2.0;
        code = ghurub00UTCode(tglM, blnM, thnM, lat, lonM, sn);
      } else if (code == 2) {
        lonB = lonM;
        lonM = (lonA + lonB) / 2.0;
        code = ghurub00UTCode(tglM, blnM, thnM, lat, lonM, sn);
      } else {
        return null;
      }
    }
    return (lonM < -180.0 || lonM > 180.0) ? null : lonM;
  }

  // ───────────────────────────────────────────────────────────────────
  // PER BARIS LINTANG
  // ───────────────────────────────────────────────────────────────────

  /// Hitung semua batas (zona, kurva merah, garis ketinggian, ghurub 00 UT) untuk setiap lintang di
  /// [LatBatchArgs.latList].
  static List<LatRowResult> processLatBatch(LatBatchArgs args) {
    final tglM = args.tglM;
    final blnM = args.blnM;
    final thnM = args.thnM;
    final blnH = args.blnH;
    final thnH = args.thnH;
    final jdIjtGeo = args.jdIjtimakGeo;
    final method = args.method;
    final astro = astroUntukAkurasi(args.akurasi);
    final sn = astro.sn;
    final mo = astro.mo;

    return args.latList.map((lat) {
      // Kriteria dari nilai ghurub: −∞ bila tidak ada ghurub / belum ijtimak
      double Function(double) sv(double Function(SunsetValues v) k) => (lon) {
        final v = sunsetValues(tglM, blnM, thnM, lat, lon, jdIjtGeo, sn, mo);
        return v == null ? double.negativeInfinity : k(v);
      };

      // Kurva merah (semua metode)
      final lonMA0 = bisectMoonAlt0(tglM, blnM, thnM, lat, sn, mo);
      final lonIjtT = bisectIjtimakTopo(tglM, blnM, thnM, lat, blnH, thnH, sn, mo);
      double? lonMerah;
      if (lonMA0 != null && lonIjtT != null) {
        lonMerah = lonMA0 < lonIjtT ? lonMA0 : lonIjtT;
      } else {
        lonMerah = lonMA0 ?? lonIjtT;
      }

      // Garis ketinggian (semua metode)
      final altLines = kAltitudeLines.map((deg) => bisectAltLine(tglM, blnM, thnM, lat, deg, sn, mo)).toList();

      // Garis sunset = jam 00:00 UT (Ghurub00UT) — hanya untuk IR Turki/KHGT
      double? lonSunset00UT;
      if (method == _irTurki) {
        lonSunset00UT = bisectSunset00UT(tglM, blnM, thnM, lat, sn);
      }

      // Zona per metode
      final List<double?> zones;
      switch (method) {
        case 'Odeh':
          zones = kOdehThresholds.map((thr) => bisect(sv((v) => qOdeh(v.arcv, v.w)), thr)).toList();
        case 'Yallop':
          zones = kYallopThresholds.map((thr) => bisect(sv((v) => qYallop(v.arcvGeo, v.wYallop)), thr)).toList();
        case 'Maunder':
          zones = [bisect(sv((v) => maunder(v.arcv, v.daz)), 0.0)];
        case 'SAAO':
          // zona 0 = mata telanjang (DALT2), zona 1 = alat optik (DALT1)
          zones = [
            bisect(sv((v) => saao(v.moonAltTopo, v.daz).v2), 0.0),
            bisect(sv((v) => saao(v.moonAltTopo, v.daz).v1), 0.0),
          ];
        case 'Bruin':
          zones = [bisect(sv((v) => bruin(v.arcv, v.w)), 0.0)];
        case 'IR MABIMS':
          // AND: moonAltMari >= 3° AND eloGeo >= 6.4°
          zones = [bisect(sv((v) => kriteriaMabims(v.moonAltMari, v.eloGeo)), 0.0)];
        case _irTurki:
          // AND: moonAltGeo >= 5° AND eloGeo >= 8°
          zones = [bisect(sv((v) => kriteriaTurki(v.moonAltGeo, v.eloGeo)), 0.0)];
        default:
          zones = [null];
      }

      return LatRowResult(lat: lat, zones: zones, merah: lonMerah, altLines: altLines, sunset00UT: lonSunset00UT);
    }).toList();
  }

  // ───────────────────────────────────────────────────────────────────
  // FAJAR SELANDIA BARU (UT)
  // ───────────────────────────────────────────────────────────────────

  /// JD (UT) fajar di Wellington (174°48′ BT, 41°19′ LS, UTC+12) pada hari ijtimak [jdIjtGeo], dengan sudut tinggi
  /// Matahari [hmF] (mis. −18). Dipakai KHGT: ijtimak harus sebelum fajar NZ.
  static double calcFajarNZUTC(double jdIjtGeo, double hmF, SunLike sn) {
    const double lonNZ = 174.0 + 48.0 / 60.0;
    const double latNZ = -(41.0 + 19.0 / 60.0);
    const double tzNZ = 12.0;
    final double kwd = (lonNZ - (tzNZ * 15.0)) / 15.0;

    final double jdMidnight = (jdIjtGeo + 0.5).floorToDouble() - 0.5;
    final double jdfp = jdMidnight + 17 / 24.0;

    final dek = sn.sunGeocentricDeclination(jdfp, 0.0);
    final eqt = sn.equationOfTime(jdfp, 0.0);

    final cosHAm =
        (math.sin(_mf.rad(hmF)) - math.sin(_mf.rad(latNZ)) * math.sin(_mf.rad(dek))) /
        (math.cos(_mf.rad(latNZ)) * math.cos(_mf.rad(dek)));

    final ham = _mf.deg(math.acos(cosHAm.clamp(-1.0, 1.0)));
    final awf = 12.0 - eqt - ham / 15.0 - kwd;

    double awfUTC = (awf - 12.0) % 24.0;
    if (awfUTC < 0) awfUTC += 24.0;

    final double jdFajar1 = jdMidnight + awfUTC / 24.0;

    // Iterasi 2
    final dek2 = sn.sunGeocentricDeclination(jdFajar1, 0.0);
    final eqt2 = sn.equationOfTime(jdFajar1, 0.0);

    final cosHAm2 =
        (math.sin(_mf.rad(hmF)) - math.sin(_mf.rad(latNZ)) * math.sin(_mf.rad(dek2))) /
        (math.cos(_mf.rad(latNZ)) * math.cos(_mf.rad(dek2)));
    final ham2 = _mf.deg(math.acos(cosHAm2.clamp(-1.0, 1.0)));

    final awf2 = 12.0 - eqt2 - ham2 / 15.0 - kwd;
    double awfUTC2 = (awf2 - 12.0) % 24.0;
    if (awfUTC2 < 0) awfUTC2 += 24.0;

    return jdMidnight + awfUTC2 / 24.0;
  }

  // ───────────────────────────────────────────────────────────────────
  // GEOMETRI: spline & poligon
  // ───────────────────────────────────────────────────────────────────

  /// Spline Catmull-Rom dengan [sub] sub-langkah per segmen (hasil bujur di-clamp ke \[−180, 180\]). Kurang dari 4
  /// titik → [pts] dikembalikan apa adanya. Titik = `[lat, lon]`.
  static List<List<double>> smoothCatmullRom(List<List<double>> pts, [int sub = 8]) {
    if (pts.length < 4) return pts;
    final out = <List<double>>[];
    for (int i = 0; i < pts.length - 1; i++) {
      final p0 = pts[(i - 1).clamp(0, pts.length - 1)];
      final p1 = pts[i];
      final p2 = pts[i + 1];
      final p3 = pts[(i + 2).clamp(0, pts.length - 1)];
      for (int s = 0; s < sub; s++) {
        final t = s / sub, t2 = t * t, t3 = t2 * t;
        final lat =
            0.5 *
            ((2 * p1[0]) +
                (-p0[0] + p2[0]) * t +
                (2 * p0[0] - 5 * p1[0] + 4 * p2[0] - p3[0]) * t2 +
                (-p0[0] + 3 * p1[0] - 3 * p2[0] + p3[0]) * t3);
        final lon =
            0.5 *
            ((2 * p1[1]) +
                (-p0[1] + p2[1]) * t +
                (2 * p0[1] - 5 * p1[1] + 4 * p2[1] - p3[1]) * t2 +
                (-p0[1] + 3 * p1[1] - 3 * p2[1] + p3[1]) * t3);
        out.add([lat, lon.clamp(-180.0, 180.0).toDouble()]);
      }
    }
    out.add(pts.last);
    return out;
  }

  /// Poligon tertutup dari tepi [edge] (semua baris lintang, tanpa celah). [sideLon] = −180 (zona kriteria, diisi
  /// ke barat) atau +180 (zona merah, ke timur). Semua baris menempel di sisi → `[]` (zona kosong).
  static List<List<double>> buildPoly(List<List<double>> edge, double sideLon) {
    if (edge.isEmpty) return [];
    // Semua baris menempel di sisi → zona kosong
    if (edge.every((e) => (e[1] - sideLon).abs() < 1e-6)) return [];
    final sr = smoothCatmullRom(edge);
    final poly = <List<double>>[...sr];
    for (int i = edge.length - 1; i >= 0; i--) {
      poly.add([edge[i][0], sideLon]);
    }
    poly.add(poly.first);
    return poly;
  }

  /// Jumlah zona kriteria per metode (Odeh 3, Yallop 4, SAAO 2, lainnya 1).
  static int jumlahZona(String method) => switch (method) {
    'Odeh' => 3,
    'Yallop' => 4,
    'SAAO' => 2,
    _ => 1,
  };

  // ───────────────────────────────────────────────────────────────────
  // ENTRY POINT
  // ───────────────────────────────────────────────────────────────────

  /// JD ijtimak geosentris (2 iterasi ΔT) — memakai `PetaVisibilitasService.preHitung` seperti aplikasi.
  static IjtimakGeo preHitungIjtimak(int blnH, int thnH) {
    final r = PetaVisibilitasService().preHitung(blnH: blnH, thnH: thnH);
    return IjtimakGeo(jdIjtimak: r.jdIjtimak, deltaT: r.deltaT);
  }

  /// Hitung peta visibilitas hilal global — versi SINKRON `computeVisibilityIsolate` aplikasi.
  ///
  /// Perhitungannya berat (ribuan perhitungan ghurub dan posisi Bulan/Matahari; dengan akurasi selain
  /// "Akurasi Sedang" bisa puluhan detik). Library ini sengaja tidak bergantung pada Flutter maupun `dart:isolate`,
  /// jadi aplikasi Flutter sebaiknya menjalankannya di luar UI thread, mis.:
  ///
  /// ```dart
  /// final hasil = await Isolate.run(() => VisibilityEngine.computeVisibility(params));
  /// // atau (Flutter): await compute(VisibilityEngine.computeVisibility, params);
  /// ```
  ///
  /// Aplikasi membagi baris lintang ke 4 isolate; pembagian itu tidak memengaruhi hasil karena tiap baris dihitung
  /// independen lalu diurutkan menurut lintang.
  static VisibilityResult computeVisibility(VisibilityComputeParams params) {
    final p = params;

    final double jdIjtGeo = preHitungIjtimak(p.blnH, p.thnH).jdIjtimak;

    final double jdHitung = jdIjtGeo + p.tbhHari;
    final int tglM = int.parse(_jdCalc.jdkm(jdHitung, 0.0, 'TGL'));
    final int blnM = int.parse(_jdCalc.jdkm(jdHitung, 0.0, 'BLN'));
    final int thnM = int.parse(_jdCalc.jdkm(jdHitung, 0.0, 'THN'));

    final List<double> allLats = [];
    for (double lat = 65.0; lat >= -65.0; lat -= p.latStep) {
      allLats.add(lat);
    }

    final allResults = processLatBatch(
      LatBatchArgs(
        tglM: tglM,
        blnM: blnM,
        thnM: thnM,
        blnH: p.blnH,
        thnH: p.thnH,
        jdIjtimakGeo: jdIjtGeo,
        method: p.method,
        akurasi: p.akurasi,
        latList: allLats,
      ),
    )..sort((a, b) => b.lat.compareTo(a.lat));

    final nZones = jumlahZona(p.method);

    // Zona hijau/kriteria: baris tanpa zona → batas = -180 (kosong)
    final List<List<List<double>>> polygons = [];
    for (int zi = 0; zi < nZones; zi++) {
      final List<List<double>> edge = [];
      for (final row in allResults) {
        final lon = row.zones[zi];
        edge.add([row.lat, lon ?? -180.0]);
      }
      polygons.add(buildPoly(edge, -180.0));
    }

    // Zona merah (index terakhir): baris tanpa merah → batas = +180 (kosong)
    {
      final List<List<double>> edge = [];
      for (final row in allResults) {
        final lon = row.merah;
        edge.add([row.lat, lon ?? 180.0]);
      }
      polygons.add(buildPoly(edge, 180.0));
    }

    // Garis ketinggian
    final List<List<List<double>>> altitudeLines = [];
    for (int ai = 0; ai < kAltitudeLines.length; ai++) {
      final List<List<double>> pts = [];
      for (final row in allResults) {
        final lon = row.altLines[ai];
        if (lon != null && lon > -180.0) pts.add([row.lat, lon]);
      }
      altitudeLines.add(pts.length < 2 ? [] : smoothCatmullRom(pts, 6));
    }

    // Garis sunset = jam 00:00 UT (Ghurub00UT) — hanya untuk IR Turki/KHGT
    List<List<double>> sunset00UTLine = [];
    TitikPeta? firstVisibleCoord;

    if (p.method == _irTurki) {
      final List<List<double>> pts = [];
      for (final row in allResults) {
        final lon = row.sunset00UT;
        if (lon != null && lon >= -180.0 && lon <= 180.0) {
          pts.add([row.lat, lon]);
        }
      }
      sunset00UTLine = pts.length < 2 ? [] : smoothCatmullRom(pts, 6);

      double? maxLon;
      double? maxLat;
      for (final row in allResults) {
        final lon = row.zones[0];
        if (lon != null && lon > -180.0 && lon < 180.0) {
          if (maxLon == null || lon > maxLon) {
            maxLon = lon;
            maxLat = row.lat;
          }
        }
      }
      if (maxLon != null && maxLat != null) {
        firstVisibleCoord = TitikPeta(maxLat, maxLon);
      }
    }

    // Ijtimak Geosentris vs Fajar NZ — hanya untuk IR Turki/KHGT
    double? jdFajarNZ;
    bool? ijtimakSebelumFajarNZ;

    if (p.method == _irTurki) {
      final SunLike snNZ = p.akurasi == _sedang ? SunLike.meeus() : SunLike.vsop87();
      jdFajarNZ = calcFajarNZUTC(jdIjtGeo, p.subuhAngle, snNZ);
      ijtimakSebelumFajarNZ = jdIjtGeo < jdFajarNZ;
    }

    return VisibilityResult(
      polygons: polygons,
      altitudeLines: altitudeLines,
      sunset00UTLine: sunset00UTLine,
      firstVisibleCoord: firstVisibleCoord,
      info: VisibilityInfo(
        jdIjtimak: jdIjtGeo,
        tglM: tglM,
        blnM: blnM,
        thnM: thnM,
        jdFajarNZ: jdFajarNZ,
        ijtimakSebelumFajarNZ: ijtimakSebelumFajarNZ,
      ),
    );
  }

  /// Tinggi mar'i Bulan (htoc) saat ghurub di bujur `lon`; `null` bila tidak ada ghurub.
  static double? Function(double lon) _moonAltMariAt(
    int tglM,
    int blnM,
    int thnM,
    double lat,
    SunLike sn,
    MoonLike mo,
  ) => (lon) {
    final s = calcSunset(tglM, blnM, thnM, lat, lon, sn);
    if (s == null) return null;
    return mo.moonTopocentricAltitude(s.jdSunset, s.dltT, lon, lat, 0.0, 1010.0, 10.0, 'htoc');
  };
}
