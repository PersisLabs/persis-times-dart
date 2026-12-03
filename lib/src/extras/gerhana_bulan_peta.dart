// Port `LunarEclipseMapService` (aplikasi PERSIS TIMES, lib/pages/gerhana_page/services/
// lunar_eclipse_map_service.dart): lingkaran kontak gerhana Bulan pada peta, yaitu batas wilayah tempat Bulan
// berada di atas ufuk pada saat tiap kontak (P1, U1, U2, Mx, U3, U4, P4). `LatLng` (latlong2) diganti [TitikPeta].
import 'dart:math';

import 'package:persis_times/persis_times.dart';

/// Titik peta (derajat): lintang utara positif, bujur timur positif.
class TitikPeta {
  /// Membuat [TitikPeta].
  const TitikPeta(this.lat, this.lon);

  /// Lintang (derajat).
  final double lat;

  /// Bujur (derajat).
  final double lon;

  /// Bentuk JSON: `{lat, lon}`.
  Map<String, double> toJson() => {'lat': lat, 'lon': lon};

  @override
  bool operator ==(Object other) => other is TitikPeta && other.lat == lat && other.lon == lon;

  @override
  int get hashCode => Object.hash(lat, lon);

  @override
  String toString() => 'TitikPeta($lat, $lon)';
}

/// Satu lingkaran kontak gerhana Bulan, siap dirender.
class ContactCircle {
  /// Membuat [ContactCircle].
  const ContactCircle(this.key, this.points);

  /// Kunci kontak: `p1`, `u1`, `u2`, `mx`, `u3`, `u4`, `p4`.
  final String key;

  /// Titik lingkaran (titik pertama = terakhir).
  final List<TitikPeta> points;

  /// Bentuk JSON: `{key, points}`.
  Map<String, Object?> toJson() => {
    'key': key,
    'points': [for (final p in points) p.toJson()],
  };

  @override
  String toString() => 'ContactCircle($key, ${points.length} titik)';
}

/// Lingkaran kontak gerhana Bulan untuk peta.
abstract final class GerhanaBulanPeta {
  /// Urutan kunci kontak.
  static const List<String> kContactKeys = ['p1', 'u1', 'u2', 'mx', 'u3', 'u4', 'p4'];

  static final MoonCalculator _mc = MoonCalculator();
  static final DynamicalTime _dtCalc = DynamicalTime();

  /// Lingkaran kecil berpusat ([latDeg], [lonDeg]) dengan jari-jari sudut [rhoDeg], `steps + 1` titik (titik
  /// pertama = terakhir). Bujur dinormalkan ke [−180, 180).
  static List<TitikPeta> generateSphericalCircle(double latDeg, double lonDeg, double rhoDeg, {int steps = 360}) {
    final lat0 = latDeg * pi / 180;
    final lon0 = lonDeg * pi / 180;
    final rho = rhoDeg * pi / 180;
    final pts = <TitikPeta>[];

    for (int i = 0; i <= steps; i++) {
      final bearing = (i * 360 / steps) * pi / 180;
      final lat = asin(sin(lat0) * cos(rho) + cos(lat0) * sin(rho) * cos(bearing));
      final lon = lon0 + atan2(sin(bearing) * sin(rho) * cos(lat0), cos(rho) - sin(lat0) * sin(lat));
      double lonOut = lon * 180 / pi;
      lonOut = ((lonOut + 540) % 360) - 180;
      pts.add(TitikPeta(lat * 180 / pi, lonOut));
    }
    return pts;
  }

  /// Lingkaran kontak pada JD (UT) [jdUT]: pusat = titik sub-Bulan, jari-jari = 90° − h0 dengan
  /// h0 = −34′ + 0,7275·HP (tinggi baku Bulan). Memakai `MoonCalculator` (Meeus). Bawaan 720 titik (tiap 0,5°).
  static List<TitikPeta> contactCircle(double jdUT, {int steps = 720}) {
    final deltaT = _dtCalc.deltaT(jdUT);
    final jde = jdUT + deltaT / 86400.0;

    final ra = _mc.moonGeocentricRightAscension(jde, deltaT);
    final dec = _mc.moonGeocentricDeclination(jde, deltaT);
    final hp = _mc.moonEquatorialHorizontalParallax(jde, deltaT);
    final gast = _mc.sn.greenwichApparentSiderialTime(jde, deltaT);

    final subLat = dec;
    double subLon = ra - gast;
    subLon = ((subLon + 180) % 360 + 360) % 360 - 180;

    // Standard altitude bulan (sama formulanya dg moonTransitRiseSet)
    final h0 = -(34 / 60) + 0.7275 * hp;
    final rho = 90 - h0; // jari-jari sudut lingkaran kontak

    return generateSphericalCircle(subLat, subLon, rho, steps: steps);
  }

  /// Bangun lingkaran untuk semua kontak dalam urutan [kContactKeys]. [getJdUT] mengembalikan JD (UT) kontak itu,
  /// atau `null`/NaN/tak hingga bila tidak ada (mis. U2/U3 pada gerhana sebagian) sehingga kontak dilewati.
  static List<ContactCircle> buildContactCircles(double? Function(String key) getJdUT) {
    final result = <ContactCircle>[];
    for (final key in kContactKeys) {
      final jdUT = getJdUT(key);
      if (jdUT == null || jdUT.isNaN || jdUT.isInfinite) continue;
      result.add(ContactCircle(key, contactCircle(jdUT)));
    }
    return result;
  }

  /// Pecah polyline di garis 180° BT/BB (lompatan bujur > 180°) agar tidak ada garis horizontal yang salah
  /// melintasi peta. [circle] tidak boleh kosong.
  static List<List<TitikPeta>> splitAtAntimeridian(List<TitikPeta> circle) {
    final segments = <List<TitikPeta>>[];
    var current = <TitikPeta>[circle.first];
    for (int i = 1; i < circle.length; i++) {
      if ((circle[i].lon - circle[i - 1].lon).abs() > 180) {
        segments.add(current);
        current = <TitikPeta>[];
      }
      current.add(circle[i]);
    }
    segments.add(current);
    return segments;
  }
}
