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
