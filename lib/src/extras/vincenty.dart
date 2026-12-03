// Port rumus jarak dari jarak_safar_page.dart (aplikasi PERSIS TIMES, lib/pages/lainnya_page/): Vincenty inverse
// pada ellipsoid WGS84 (pola `arahQiblaVincenty` persis_times dengan titik acuan = lokasi 1), jarak km, dan parser
// koordinat teks (DMS / desimal).
//
// Rumus disalin verbatim dari aplikasi (`_vincentyLokasi1`, `_hitungKm`, `_parseKoordinat`); urutan operasi dan
// konstanta tidak diubah. Bentuk API mengikuti port Java (io.github.persislabs.persistimes.extras.Vincenty).
import 'dart:math' as math;

import 'package:persis_times/persis_times.dart';

final _mf = MathFunction();

/// Hasil [Vincenty.vincentyDistance].
class VincentyResult {
  /// Jarak geodesik (meter).
  final double jarakMeter;

  /// Jarak geodesik (km).
  final double jarakKm;

  /// Azimut awal di titik 1 menuju titik 2 (derajat dari utara, searah jarum jam).
  final double azimutAwal;

  /// Azimut di titik 2 menuju titik 1 (derajat).
  final double azimutBalik;

  /// Hasil Vincenty inverse.
  const VincentyResult({
    required this.jarakMeter,
    required this.jarakKm,
    required this.azimutAwal,
    required this.azimutBalik,
  });

  /// Bentuk JSON.
  Map<String, Object?> toJson() => {
    'jarakMeter': jarakMeter,
    'jarakKm': jarakKm,
    'azimutAwal': azimutAwal,
    'azimutBalik': azimutBalik,
  };
}

/// Jarak safar: Vincenty inverse WGS84 dan parser koordinat teks.
abstract final class Vincenty {
  /// Port 1:1 `_vincentyLokasi1(gLon, gLat, lat1, lon1, optResult)`.
  ///
  /// (gLat, gLon) = lokasi 2 (tujuan), (lat1, lon1) = lokasi 1 (asal). [optResult]: `"Dist"` (default) = jarak
  /// meter; `"QtoP"` = azimut awal di lokasi 1 menuju lokasi 2; `"PtoQ"` = azimut di lokasi 2 menuju lokasi 1 (back
  /// azimuth); opsi lain = jarak meter. Titik identik → 0.
  static double vincentyLokasi1(double gLon, double gLat, double lat1, double lon1, [String optResult = 'Dist']) {
    final gLatLokasi1 = lat1;
    final gLonLokasi1 = lon1;

    const f = 1.0 / 298.257223563;
    const ae = 6378137.0;
    const be = 6356752.314245180;

    final u1 = math.atan((1 - f) * math.tan(_mf.rad(gLatLokasi1)));
    final u2 = math.atan((1 - f) * math.tan(_mf.rad(gLat)));
    final l0 = _mf.rad(gLon - gLonLokasi1);

    // Titik identik → jarak 0 (hindari NaN dari pembagian oleh sSigma = 0)
    if (gLat == gLatLokasi1 && gLon == gLonLokasi1) {
      return 0.0;
    }

    var lambda = l0;
    var lambda0 = 0.0;
    var sigma = 0.0;
    var sAlpha = 0.0;
    var c2Alpha = 0.0;
    var c2SigmaM = 0.0;
    var cSigma = 0.0;
    var sSigma = 0.0;
    var iterlimit = 0;

    do {
      iterlimit++;
      lambda0 = lambda;
      cSigma = math.sin(u1) * math.sin(u2) + math.cos(u1) * math.cos(u2) * math.cos(lambda);
      sSigma = math.sqrt(
        math.pow(math.cos(u2) * math.sin(lambda), 2.0) +
            math.pow(math.cos(u1) * math.sin(u2) - math.sin(u1) * math.cos(u2) * math.cos(lambda), 2.0),
      );
      sigma = math.atan2(sSigma, cSigma);
      sAlpha = math.cos(u1) * math.cos(u2) * math.sin(lambda) / sSigma;
      c2Alpha = 1.0 - math.pow(sAlpha, 2.0);
      c2SigmaM = cSigma - 2.0 * math.sin(u1) * math.sin(u2) / c2Alpha;
      final c = f / 16.0 * c2Alpha * (4.0 + f * (4.0 - 3.0 * c2Alpha));
      lambda =
          l0 +
          (1.0 - c) *
              f *
              sAlpha *
              (sigma + c * sSigma * (c2SigmaM + c * cSigma * (-1.0 + 2.0 * math.pow(c2SigmaM, 2.0))));
    } while ((lambda - lambda0).abs() > 1e-12 && iterlimit < 100);

    final alpha1 = math.atan2(
      math.cos(u2) * math.sin(lambda),
      math.cos(u1) * math.sin(u2) - math.sin(u1) * math.cos(u2) * math.cos(lambda),
    );
    final alpha2 = math.atan2(
      math.cos(u1) * math.sin(lambda),
      -math.sin(u1) * math.cos(u2) + math.cos(u1) * math.sin(u2) * math.cos(lambda),
    );

    final up2 = c2Alpha * (math.pow(ae, 2.0) - math.pow(be, 2.0)) / math.pow(be, 2.0);
    final a = 1 + up2 / 16384 * (4096 + up2 * (-768 + up2 * (320 - 175 * up2)));
    final b = up2 / 1024 * (256 + up2 * (-128 + up2 * (74 - 47 * up2)));

    final dSigma =
        b *
        sSigma *
        (c2SigmaM +
            0.25 *
                b *
                (cSigma * (-1 + 2 * math.pow(c2SigmaM, 2.0)) -
                    1 / 6 * b * c2SigmaM * (-3 + 4 * math.pow(sSigma, 2.0)) * (-3 + 4 * math.pow(c2SigmaM, 2.0))));
    final s = be * a * (sigma - dSigma);

    switch (optResult) {
      case 'PtoQ':
        return _mf.mod(180 + _mf.deg(alpha2), 360.0);
      case 'QtoP':
        return _mf.mod(_mf.deg(alpha1), 360.0);
      case 'Dist':
        return s;
      default:
        return s;
    }
  }

  /// Vincenty inverse WGS84 dari titik 1 ([lat1], [lon1]) ke titik 2 ([lat2], [lon2]).
  ///
  /// Nilai identik dengan `_vincentyLokasi1` aplikasi (opsi `"Dist"`, `"QtoP"`, `"PtoQ"`).
  static VincentyResult vincentyDistance(double lat1, double lon1, double lat2, double lon2) {
    final jarakMeter = vincentyLokasi1(lon2, lat2, lat1, lon1, 'Dist');
    return VincentyResult(
      jarakMeter: jarakMeter,
      jarakKm: jarakMeter / 1000.0,
      azimutAwal: vincentyLokasi1(lon2, lat2, lat1, lon1, 'QtoP'),
      azimutBalik: vincentyLokasi1(lon2, lat2, lat1, lon1, 'PtoQ'),
    );
  }

  /// Jarak lokasi 1 → lokasi 2 dalam km (`_hitungKm`); `null` bila hasil NaN/∞ (mis. titik antipodal tak
  /// konvergen).
  static double? hitungJarakKm(double lat1, double lon1, double lat2, double lon2) {
    final meter = vincentyLokasi1(lon2, lat2, lat1, lon1, 'Dist');
    if (meter.isNaN || meter.isInfinite) return null;
    return meter / 1000.0;
  }

  /// Baca koordinat dari teks (`_parseKoordinat`).
  ///
  /// Format DMS (`6° 58′ 15.87″ LS | 107° 31′ 2.77″ BT`, juga N/S/E/W) atau desimal (`-6.971087, 107.517437`).
  /// Hasil `[lintang, bujur]` atau `null`. Rentang tidak divalidasi (aplikasi memeriksa |lat| ≤ 90, |lon| ≤ 180
  /// terpisah).
  static List<double>? parseKoordinat(String teks) {
    final dms = RegExp(
      r"""(\d+(?:\.\d+)?)\s*°\s*(?:(\d+(?:\.\d+)?)\s*['′]\s*)?(?:(\d+(?:\.\d+)?)\s*["″]\s*)?(LU|LS|BT|BB|N|S|E|W)""",
      caseSensitive: false,
    ).allMatches(teks).toList();

    if (dms.length >= 2) {
      double? lat;
      double? lon;
      for (final m in dms) {
        final d = double.parse(m.group(1)!);
        final mn = m.group(2) == null ? 0.0 : double.parse(m.group(2)!);
        final sc = m.group(3) == null ? 0.0 : double.parse(m.group(3)!);
        final h = m.group(4)!.toUpperCase();
        var v = d + mn / 60 + sc / 3600;
        if (h == 'S' || h == 'LS' || h == 'W' || h == 'BB') v = -v;
        final isLat = h == 'N' || h == 'S' || h == 'LU' || h == 'LS';
        if (isLat && lat == null) {
          lat = v;
        } else if (!isLat && lon == null) {
          lon = v;
        }
      }
      if (lat != null && lon != null) return [lat, lon];
    }

    final angka = RegExp(r'-?\d+(?:\.\d+)?').allMatches(teks).map((m) => double.parse(m.group(0)!)).toList();
    if (angka.length < 2) return null;
    return [angka[0], angka[1]];
  }
}
