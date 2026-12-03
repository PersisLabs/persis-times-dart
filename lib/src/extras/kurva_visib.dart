// Port bagian komputasi kurva_visib_tab.dart (aplikasi PERSIS TIMES, lib/pages/almanak_page/tabs/) — diagram
// "Kurva Visibilitas" gaya RHI: posisi hilal saat ghurub di beberapa lokasi (beda azimut vs tinggi mar'i) beserta
// kurva kriteria (Odeh, MABIMS, Turki, Danjon, QRNU).
//
// Rumus disalin verbatim dari aplikasi (konstanta, `_CityPoint`, `_refsFor`, `_toMari`, `_odehQ`,
// `computeKurvaVisibIsolate`, dan method painter `_dazAt`/`_fromMari`/`_odeh` dengan field dijadikan parameter);
// urutan operasi dan konstanta tidak diubah. Widget/painter tidak diport. Bentuk API mengikuti port Java
// (io.github.persislabs.persistimes.extras.KurvaVisib).
import 'dart:math' as math;

import 'package:persis_times/persis_times.dart';

double _rad(double d) => d * math.pi / 180.0;
double _deg(double r) => r * 180.0 / math.pi;

final SunFunction _sunRef = SunFunction();

/// Zona Odeh lokasi.
enum ZonaOdeh {
  /// q ≥ 5,65.
  a('A'),

  /// q ≥ 2.
  b('B'),

  /// q ≥ −0,96.
  c('C'),

  /// Lainnya.
  d('D');

  /// Huruf zona (`"A"`..`"D"`), sama dengan nilai aplikasi.
  final String value;

  const ZonaOdeh(this.value);

  /// Bentuk JSON: huruf zona.
  String toJson() => value;
}

/// Lokasi input [KurvaVisib.computeKurvaVisib].
class KurvaCity {
  /// Kunci lokasi.
  final String key;

  /// Nama lokasi.
  final String name;

  /// Provinsi/negara.
  final String prov;

  /// Lintang (derajat, utara positif).
  final double lat;

  /// Bujur (derajat, timur positif).
  final double lon;

  /// Ketinggian (m); `null` = 0.
  final double? elev;

  /// Zona waktu (jam); `null` = 7 (WIB).
  final double? tz;

  /// Lokasi input.
  const KurvaCity({
    required this.key,
    required this.name,
    required this.prov,
    required this.lat,
    required this.lon,
    this.elev,
    this.tz,
  });

  /// Bentuk JSON (`elev`/`tz` hanya bila tidak `null`).
  Map<String, Object?> toJson() => {
    'key': key,
    'name': name,
    'prov': prov,
    'lat': lat,
    'lon': lon,
    if (elev != null) 'elev': elev,
    if (tz != null) 'tz': tz,
  };
}

/// Parameter [KurvaVisib.computeKurvaVisib].
class KurvaVisibParams {
  /// Bulan Hijriah.
  final int blnH;

  /// Tahun Hijriah.
  final int thnH;

  /// Tambahan hari dari ijtimak.
  final int tbhHari;

  /// Daftar lokasi.
  final List<KurvaCity> cities;

  /// Parameter komputasi kurva visibilitas.
  const KurvaVisibParams({required this.blnH, required this.thnH, required this.tbhHari, required this.cities});
}

/// Posisi hilal saat ghurub di satu lokasi (`_CityPoint` aplikasi).
class KurvaPoint {
  /// Kunci lokasi.
  final String key;

  /// Nama lokasi.
  final String name;

  /// Provinsi/negara.
  final String prov;

  /// Beda azimut Bulan − Matahari (toposentris), dinormalkan ke \[−180, 180\].
  final double daz;

  /// Tinggi hakiki (toposentris, tanpa refraksi) pusat Bulan.
  final double altTopo;

  /// Tinggi mar'i pusat Bulan.
  final double altMari;

  /// Elongasi geosentris.
  final double eloGeo;

  /// Elongasi toposentris.
  final double eloTopo;

  /// Tinggi hakiki pusat Matahari.
  final double sunAlt;

  /// Tinggi mar'i pusat Matahari.
  final double sunMari;

  /// Semidiameter Bulan (derajat).
  final double moonSd;

  /// Semidiameter Matahari (derajat).
  final double sunSd;

  /// Paralaks tinggi Bulan (derajat).
  final double par;

  /// `true` bila ghurub terjadi sebelum ijtimak geosentris.
  final bool belum;

  /// Posisi hilal di satu lokasi.
  const KurvaPoint({
    required this.key,
    required this.name,
    required this.prov,
    required this.daz,
    required this.altTopo,
    required this.altMari,
    required this.eloGeo,
    required this.eloTopo,
    required this.sunAlt,
    required this.sunMari,
    required this.moonSd,
    required this.sunSd,
    required this.par,
    required this.belum,
  });

  /// Bentuk JSON (kunci sama dengan peta hasil isolate aplikasi).
  Map<String, Object?> toJson() => {
    'key': key,
    'name': name,
    'prov': prov,
    'daz': daz,
    'altTopo': altTopo,
    'altMari': altMari,
    'eloGeo': eloGeo,
    'eloTopo': eloTopo,
    'sunAlt': sunAlt,
    'sunMari': sunMari,
    'moonSd': moonSd,
    'sunSd': sunSd,
    'par': par,
    'belum': belum,
  };
}

/// Metadata judul diagram.
class KurvaMeta {
  /// Nama bulan Hijriah + tahun, mis. `"Ramadhan 1447 H"`.
  final String bulan;

  /// Tanggal ijtimak (WIB).
  final String ijtimakDate;

  /// Jam ijtimak (WIB), `HH:MM:SS`.
  final String ijtimakTime;

  /// Tanggal hitung (WIB).
  final String hitungDate;

  /// Metadata judul diagram.
  const KurvaMeta({
    required this.bulan,
    required this.ijtimakDate,
    required this.ijtimakTime,
    required this.hitungDate,
  });

  /// Bentuk JSON.
  Map<String, Object?> toJson() => {
    'bulan': bulan,
    'ijtimakDate': ijtimakDate,
    'ijtimakTime': ijtimakTime,
    'hitungDate': hitungDate,
  };
}

/// Hasil [KurvaVisib.computeKurvaVisib].
class KurvaVisibResult {
  /// Posisi hilal per lokasi (lokasi yang gagal dihitung dilewati).
  final List<KurvaPoint> points;

  /// Metadata judul, atau `null` bila tidak ada lokasi yang berhasil.
  final KurvaMeta? meta;

  /// Hasil komputasi kurva visibilitas.
  const KurvaVisibResult({required this.points, required this.meta});

  /// Bentuk JSON.
  Map<String, Object?> toJson() => {
    'points': [for (final p in points) p.toJson()],
    'meta': meta?.toJson(),
  };
}

/// Nilai acuan diagram (rata-rata lokasi, `_Refs` aplikasi).
class KurvaRefs {
  /// Tinggi hakiki Matahari.
  final double sunAlt;

  /// Tinggi mar'i Matahari.
  final double sunMari;

  /// Paralaks tinggi Bulan.
  final double delta;

  /// Semidiameter Bulan.
  final double moonSd;

  /// Semidiameter Matahari.
  final double sunSd;

  /// Nilai acuan diagram.
  const KurvaRefs(this.sunAlt, this.sunMari, this.delta, this.moonSd, this.sunSd);

  /// Bentuk JSON.
  Map<String, Object?> toJson() => {
    'sunAlt': sunAlt,
    'sunMari': sunMari,
    'delta': delta,
    'moonSd': moonSd,
    'sunSd': sunSd,
  };
}

/// Definisi kurva kriteria (`_Crit` aplikasi, tanpa atribut warna/gaya).
class KurvaKriteria {
  /// Id kriteria.
  final String id;

  /// Label.
  final String label;

  /// Label pendek.
  final String shortLabel;

  /// Syarat tinggi (pada sumbu tinggi mar'i); `null` = tanpa syarat tinggi.
  final double? altMari;

  /// Syarat elongasi.
  final double elong;

  /// `true`: elongasi geosentris; `false`: toposentris.
  final bool geoElong;

  /// Definisi kurva kriteria.
  const KurvaKriteria(this.id, this.label, this.shortLabel, this.altMari, this.elong, this.geoElong);

  /// Bentuk JSON.
  Map<String, Object?> toJson() => {
    'id': id,
    'label': label,
    'shortLabel': shortLabel,
    'altMari': altMari,
    'elong': elong,
    'geoElong': geoElong,
  };
}

/// Diagram "Kurva Visibilitas" gaya RHI: komputasi posisi hilal per lokasi dan fungsi bantu kurva kriteria.
abstract final class KurvaVisib {
  // ═══════════════════════════════════════════════════════════════════
  // PARAMETER KRITERIA
  // ═══════════════════════════════════════════════════════════════════

  /// MABIMS-238T: tinggi mar'i 2°.
  static const double kMabims238AltMari = 2.0;

  /// MABIMS-238T: elongasi toposentris 3°.
  static const double kMabims238Elong = 3.0;

  /// MABIMS-364: tinggi mar'i 3°.
  static const double kMabims364AltMari = 3.0;

  /// MABIMS-364: elongasi 6,4° (T / G).
  static const double kMabims364Elong = 6.4;

  /// TURKI-58G: tinggi 5° (sumbu tinggi mar'i).
  static const double kIstanbulAlt = 5.0;

  /// TURKI-58G: elongasi geosentris 8°.
  static const double kIstanbulElong = 8.0;

  /// DANJON-7T: elongasi toposentris 7°.
  static const double kDanjonElong = 7.0;

  /// QRNU-99G: elongasi geosentris 9,9°.
  static const double kQrnuElong = 9.9;

  /// Refraksi ufuk baku (34′): ufuk hakiki berada +0,5667° di atas ufuk mar'i. Sumbu Y diagram = tinggi mar'i
  /// (htoc), 0° = ufuk mar'i.
  static const double kRefraksiUfuk = 0.5667;

  /// Nilai bawaan diagram bila belum dihitung / data tidak cukup: sunAlt −0,8333, sunMari (tinggi mar'i pusat
  /// Matahari saat ghurub) −0,27, delta (paralaks tinggi Bulan) 0,9, moonSd 0,259, sunSd 0,267.
  static const KurvaRefs kurvaDefault = KurvaRefs(-0.8333, -0.27, 0.9, 0.259, 0.267);

  /// Nama bulan Hijriah versi tab Kurva Visib.
  static const List<String> kKurvaMonths = [
    'al-Muharram',
    'Shafar',
    'Rabiul Awwal',
    'Rabiul Akhir',
    'Jumadal Ula',
    'Jumadal Akhirah',
    'Rajab',
    'Syaban',
    'Ramadhan',
    'Syawwal',
    'Zulqadah',
    'Zulhijjah',
  ];

  /// Daftar kriteria yang digambar diagram (`_kCrits`).
  static const List<KurvaKriteria> kKurvaKriteria = [
    KurvaKriteria('qrnu', 'QRNU-99G (2022)', 'QRNU-99G', null, kQrnuElong, true),
    KurvaKriteria('danjon', 'DANJON-7T (1932)', 'DANJON-7T', null, kDanjonElong, false),
    KurvaKriteria('istanbul', 'TURKI-58G (2016)', 'TURKI-58G', kIstanbulAlt, kIstanbulElong, true),
    KurvaKriteria('m364t', 'MABIMS-364T (2021)', 'MABIMS-364T', kMabims364AltMari, kMabims364Elong, false),
    KurvaKriteria(
      'm364g',
      'MABIMS/PERSIS/IRNU-364G (2023)',
      'MABIMS/PERSIS/IRNU-364G',
      kMabims364AltMari,
      kMabims364Elong,
      true,
    ),
    KurvaKriteria('m238', 'MABIMS-238T (1992)', 'MABIMS-238T', kMabims238AltMari, kMabims238Elong, false),
  ];

  // ═══════════════════════════════════════════════════════════════════
  // RUMUS
  // ═══════════════════════════════════════════════════════════════════

  /// Tinggi hakiki → tinggi mar'i memakai refraksi library PERSIS TIMES (P = 1010, T = 10 °C).
  ///
  /// Di bawah −1° formula refraksi tidak berlaku → nilai refraksi pada −1° dipakai konstan (tetap kontinu).
  static double toMari(double h) => h + _sunRef.atmosphericRefractionFromAirlessAltitude(math.max(h, -1.0), 1010, 10);

  /// q Odeh dari tinggi hakiki Bulan [h], beda azimut [daz], tinggi Matahari [sunAlt] (semua derajat) dan
  /// semidiameter Bulan [moonSd] (derajat). Elongasi dihitung dari segitiga bola.
  static double odehQ(double h, double daz, double sunAlt, double moonSd) {
    final cosE =
        math.sin(_rad(h)) * math.sin(_rad(sunAlt)) + math.cos(_rad(h)) * math.cos(_rad(sunAlt)) * math.cos(_rad(daz));
    final w = moonSd * (1.0 - cosE) * 60.0;
    final f = -0.1018 * w * w * w + 0.7319 * w * w - 6.3226 * w + 7.1651;
    return (h - sunAlt) - f;
  }

  /// Kebalikan [toMari] (bisection 40 langkah di \[−3, 60\]): tinggi mar'i → tinggi hakiki.
  static double fromMari(double m) {
    double lo = -3.0, hi = 60.0;
    for (int i = 0; i < 40; i++) {
      final mid = (lo + hi) / 2.0;
      if (toMari(mid) < m) {
        lo = mid;
      } else {
        hi = mid;
      }
    }
    return (lo + hi) / 2.0;
  }

  /// Beda azimut pada tinggi hakiki [h] untuk lingkaran elongasi [elong] yang berpusat di Matahari (tinggi hakiki
  /// [sunAlt]). Semua dalam bingkai tinggi hakiki (`_dazAt` aplikasi).
  static double dazPadaTinggi(double h, double elong, double sunAlt) {
    final v =
        (math.cos(_rad(elong)) - math.sin(_rad(h)) * math.sin(_rad(sunAlt))) /
        (math.cos(_rad(h)) * math.cos(_rad(sunAlt)));
    return _deg(math.acos(v.clamp(-1.0, 1.0)));
  }

  /// Batas zona Odeh (tinggi hakiki) pada beda azimut [daz] untuk ambang q = [thr] (`_odeh` aplikasi).
  ///
  /// `null` = tidak ada (di atas 40°).
  static double? batasZonaOdeh(double daz, double thr, double sunAlt, double moonSd) {
    double q(double h) => odehQ(h, daz, sunAlt, moonSd);
    double lo = -6.0, hi = 40.0;
    if (q(lo) >= thr) return lo;
    if (q(hi) < thr) return null;
    for (int i = 0; i < 40; i++) {
      final m = (lo + hi) / 2.0;
      if (q(m) >= thr) {
        hi = m;
      } else {
        lo = m;
      }
    }
    return (lo + hi) / 2.0;
  }

  // ═══════════════════════════════════════════════════════════════════
  // HASIL PER LOKASI
  // ═══════════════════════════════════════════════════════════════════

  /// Memenuhi MABIMS-364G (sudah ijtimak, tinggi mar'i ≥ 3° dan elongasi geosentris ≥ 6,4°).
  static bool memenuhiMabims364G(KurvaPoint p) =>
      !p.belum && p.altMari >= kMabims364AltMari && p.eloGeo >= kMabims364Elong;

  /// Zona Odeh dari nilai q: A (≥ 5,65), B (≥ 2), C (≥ −0,96), D.
  static ZonaOdeh zonaOdehDariQ(double q) {
    if (q >= 5.65) return ZonaOdeh.a;
    if (q >= 2.0) return ZonaOdeh.b;
    if (q >= -0.96) return ZonaOdeh.c;
    return ZonaOdeh.d;
  }

  /// Zona Odeh lokasi (A–D) atau `null` bila belum ijtimak.
  static ZonaOdeh? zonaOdeh(KurvaPoint p) {
    if (p.belum) return null;
    return zonaOdehDariQ(odehQ(p.altTopo, p.daz, p.sunAlt, p.moonSd));
  }

  /// Nilai acuan diagram (`_refsFor`): rata-rata tinggi Matahari hakiki & mar'i, semidiameter, dan paralaks Bulan
  /// (hanya lokasi yang sudah ijtimak).
  static KurvaRefs refsFor(List<KurvaPoint> pts) {
    if (pts.isEmpty) {
      return kurvaDefault;
    }
    double s = 0, sm = 0, sd = 0, ssd = 0;
    for (final p in pts) {
      s += p.sunAlt;
      sm += p.sunMari;
      sd += p.moonSd;
      ssd += p.sunSd;
    }
    final ok = pts.where((p) => !p.belum).toList();
    double dl = 0;
    for (final p in ok) {
      dl += p.par;
    }
    return KurvaRefs(
      s / pts.length,
      sm / pts.length,
      ok.isEmpty ? kurvaDefault.delta : dl / ok.length,
      sd / pts.length,
      ssd / pts.length,
    );
  }

  // ═══════════════════════════════════════════════════════════════════
  // KOMPUTASI (versi sinkron computeKurvaVisibIsolate)
  // ═══════════════════════════════════════════════════════════════════

  /// Hitung posisi hilal saat ghurub untuk tiap lokasi — semua angka dari library PERSIS TIMES.
  ///
  /// Tanggal acuan = tanggal sipil WIB (ijtimak geosentris + tbhHari); tbhHari tiap lokasi disesuaikan agar tanggal
  /// sipil lokalnya sama. Lokasi yang melempar galat dilewati.
  static KurvaVisibResult computeKurvaVisib(KurvaVisibParams p) {
    final blnH = p.blnH;
    final thnH = p.thnH;
    final tbhHari = p.tbhHari;
    final cityList = p.cities;

    const double tz = 7.0; // tanggal sipil WIB, seperti gambar RHI
    final jdCalc = JulianDay();
    final mf = MathFunction();
    final dt = DynamicalTime();
    final svc = HisabAwalBulanService();
    final moonFn = MoonFunction();
    final sunFn = SunFunction();

    // Tanggal acuan (tanggal sipil WIB) dari ijtimak geosentris + tbhHari.
    final approxIjt = moonFn.geocentricConjunction(blnH, thnH, 0.0, 'Ijtima');
    final dT0 = dt.deltaT(approxIjt.floorToDouble() + 0.5);
    final jdIjtRef = moonFn.geocentricConjunction(blnH, thnH, dT0, 'Ijtima');
    int civilDay(double jd, double zone) => (jd + tbhHari + zone / 24.0 + 0.5).floor();
    final int refDay = civilDay(jdIjtRef, tz);

    final points = <KurvaPoint>[];
    KurvaMeta? meta;

    for (final c in cityList) {
      try {
        final lat = c.lat;
        final lon = c.lon;

        final double elev = c.elev ?? 0.0;
        final double ctz = c.tz ?? tz;
        // sesuaikan agar tanggal sipil LOKAL lokasi = tanggal acuan
        final int tbhKota = tbhHari + (refDay - civilDay(jdIjtRef, ctz));

        final rs = svc.hitung(
          blnH: blnH,
          thnH: thnH,
          gLon: lon,
          gLat: lat,
          tmZn: ctz,
          elev: elev, // lokasi daftar = 0 (permukaan laut); manual = input
          pres: 1010,
          temp: 10,
          tbhHari: tbhKota,
          optKriteria: 1,
        );

        final double jdSunset = rs.sunsetJD;
        final double jdIjt = rs.geojdIjtimak;

        // ── Posisi Matahari & Bulan langsung dari library PERSIS TIMES ──
        final double dT = dt.deltaT(jdSunset);
        const double pres = 1010, temp = 10;

        // tinggi toposentris pusat: airless (htc) dan mar'i/observed (htoc)
        final double mTopo = moonFn.moonTopocentricAltitude(jdSunset, dT, lon, lat, elev, pres, temp, 'htc');
        double mMari = moonFn.moonTopocentricAltitude(jdSunset, dT, lon, lat, elev, pres, temp, 'htoc');
        final double sTopo = sunFn.sunTopocentricAltitude(jdSunset, dT, lon, lat, elev, pres, temp, 'htc');
        double sMari = sunFn.sunTopocentricAltitude(jdSunset, dT, lon, lat, elev, pres, temp, 'htoc');
        // rumus refraksi tidak berlaku jauh di bawah ufuk → pakai airless
        if (!mMari.isFinite || mTopo < -1.0) mMari = mTopo;
        if (!sMari.isFinite) sMari = sTopo;

        // elongasi geosentris & toposentris (pusat)
        final double eloGeo = moonFn.moonSunGeocentricElongation(jdSunset, dT);
        final double eloTopo = moonFn.moonSunTopocentricElongation(jdSunset, dT, lon, lat, elev);

        // paralaks tinggi Bulan: jarak turun lingkaran elongasi geosentris
        final double par = moonFn.parallaxInTheMoonAltitude(jdSunset, dT, lon, lat, elev);

        double daz =
            moonFn.moonTopocentricAzimuth(jdSunset, dT, lon, lat, elev) -
            sunFn.sunTopocentricAzimuth(jdSunset, dT, lon, lat, elev);
        while (daz > 180) {
          daz -= 360;
        }
        while (daz < -180) {
          daz += 360;
        }

        double sd = kurvaDefault.moonSd;
        try {
          sd = moonFn.moonTopocentricSemidiameter(jdSunset, dT, lon, lat, elev);
        } catch (_) {}

        double sunSd = kurvaDefault.sunSd;
        try {
          sunSd = sunFn.sunTopocentricSemidiameter(jdSunset, dT, lon, lat, elev);
        } catch (_) {}

        points.add(
          KurvaPoint(
            key: c.key,
            name: c.name,
            prov: c.prov,
            daz: daz,
            altTopo: mTopo,
            altMari: mMari,
            eloGeo: eloGeo,
            eloTopo: eloTopo,
            sunAlt: sTopo,
            sunMari: sMari,
            moonSd: sd,
            sunSd: sunSd,
            par: par,
            belum: jdSunset < jdIjt,
          ),
        );

        meta ??= () {
          final jdHitung = jdIjt + tbhHari;
          return KurvaMeta(
            bulan: '${kKurvaMonths[blnH - 1]} $thnH H',
            ijtimakDate: jdCalc.jdkm(jdIjt, tz, 'THNMHYNS'),
            ijtimakTime: mf.dhhms(
              double.parse(jdCalc.jdkm(jdIjt, tz, 'JAMDES')),
              optResult: 'HH:MM:SS',
              secDecPlaces: 0,
              posNegSign: '',
            ),
            hitungDate: jdCalc.jdkm(jdHitung, tz, 'THNMHYNS'),
          );
        }();
      } catch (_) {
        // lokasi yang gagal dihitung dilewati
      }
    }

    return KurvaVisibResult(points: points, meta: meta);
  }
}
