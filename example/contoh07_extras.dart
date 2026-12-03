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
