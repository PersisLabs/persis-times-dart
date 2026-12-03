// API bertipe (Ihtiyath, SalatHarian, TanggalHijriah) harus identik dengan API asli persis_times.
import 'package:persislabs_persis_times/persislabs_persis_times.dart';
import 'package:test/test.dart';

const jakartaLon = 106.8456;
const jakartaLat = -6.2088;

/// `SalatValue` → bentuk `getSalatRange` (jam desimal, atau nama status bila tidak normal).
Object? rangeValue(SalatValue v) => v.isNormal ? v.time : v.status.name;

void expectSama(SalatDailyResult a, SalatDailyResult b, String label) {
  expect(a.toJson(), equals(b.toJson()), reason: label);
}

void main() {
  final jd = JulianDay();

  test('jdKeHijriah sama dengan jdkh', () {
    var n = 0;
    for (var j = 1948000.3; j < 2600000; j += 97.37) {
      for (final tz in [-11.0, 0.0, 3.5, 7.0, 14.0]) {
        for (var e = 1; e <= 2; e++) {
          for (var l = 1; l <= 4; l++) {
            final h = jd.jdKeHijriah(j, tz, hCalE: e, hCalL: l);
            final label = 'jd $j tz $tz e $e l $l';
            expect(h.tanggal, jd.jdkh(j, tz, e, l, 'TGLH'), reason: label);
            expect(h.bulan, jd.jdkh(j, tz, e, l, 'BLNH'), reason: label);
            expect(h.tahun, jd.jdkh(j, tz, e, l, 'THNH'), reason: label);
            expect(h.namaBulan, jd.jdkh(j, tz, e, l, 'NMBLNH'), reason: label);
            expect(h.namaHari, jd.jdkh(j, tz, e, l, 'HRH'), reason: label);
            expect(h.format(), jd.jdkh(j, tz, e, l), reason: label);
            n++;
          }
        }
      }
    }
    expect(n, greaterThan(100000));
    expect(jd.jdKeHijriah(2461377.5, 7).format(), jd.jdkh(2461377.5, 7, 2, 2));
  });

  test('cjdnKeHijriah sama dengan cjdnkh, pasaran konsisten dengan jdKeHijriah', () {
    for (var c = 1948440; c < 2600000; c += 61) {
      for (var e = 1; e <= 2; e++) {
        for (var l = 1; l <= 4; l++) {
          final h = jd.cjdnKeHijriah(c, hCalE: e, hCalL: l);
          String s(String opt) => jd.cjdnkh(c, hCalE: e, hCalL: l, optResult: opt) as String;
          final label = 'cjdn $c e $e l $l';
          expect(
            h.tanggal,
            jd.cjdnkh(c, hCalE: e, hCalL: l, optResult: 'TGLH'),
            reason: label,
          );
          expect(
            h.bulan,
            jd.cjdnkh(c, hCalE: e, hCalL: l, optResult: 'BLNH'),
            reason: label,
          );
          expect(
            h.tahun,
            jd.cjdnkh(c, hCalE: e, hCalL: l, optResult: 'THNH'),
            reason: label,
          );
          expect(h.namaBulan, s('NMBLNH'), reason: label);
          expect(h.namaHari, s('NMHRH'), reason: label);
          expect(h.pasaran, s('PASARAN'), reason: label);
          // CJDN c = JD (c - 0.5) pada UT.
          expect(
            jd.jdKeHijriah(c - 0.5, 0, hCalE: e, hCalL: l),
            h,
            reason: label,
          );
        }
      }
    }
  });

  test('waktuSalatHarianIhtiyath / Tanggal sama dengan waktuSalatHarian', () {
    final service = SalatService();
    final ihtiyaths = [Ihtiyath.none, const Ihtiyath(subuh: 2, syuruk: -3, zuhur: 4, asar: 1, magrib: 2, isya: 7)];
    final tanggal = [
      DateTime(2026, 12, 2),
      DateTime(2027, 2, 7), // sore menjelang 1 Ramadan 1448
      DateTime(2027, 2, 8),
      DateTime(2027, 3, 9),
      DateTime(2027, 6, 21),
    ];
    final lokasi = [
      (jakartaLon, jakartaLat, 8.0, 7.0),
      (39.8262, 21.4225, 277.0, 3.0),
      (10.75, 59.91, 0.0, 2.0), // lintang tinggi: status bukan normal
    ];
    var n = 0;
    for (final m in PrayerMethod.predefined) {
      for (final iht in ihtiyaths) {
        for (final t in tanggal) {
          for (final (lon, lat, elev, tz) in lokasi) {
            final asli = service.waktuSalatHarian(
              tglM: t.day,
              blnM: t.month,
              thnM: t.year,
              gLon: lon,
              gLat: lat,
              elev: elev,
              tmZn: tz,
              prayerMethod: m,
              ihtySubuh: iht.subuh,
              ihtySyuruk: iht.syuruk,
              ihtyZuhur: iht.zuhur,
              ihtyAsar: iht.asar,
              ihtyMagrib: iht.magrib,
              ihtyIsya: iht.isya,
            );
            final label = '${m.name} $iht $t ($lat, $lon)';
            expectSama(
              service.waktuSalatHarianTanggal(
                t,
                gLon: lon,
                gLat: lat,
                elev: elev,
                tmZn: tz,
                prayerMethod: m,
                ihtiyath: iht,
              ),
              asli,
              label,
            );
            for (final ramadan in [true, false]) {
              expectSama(
                service.waktuSalatHarianIhtiyath(
                  tglM: t.day,
                  blnM: t.month,
                  thnM: t.year,
                  gLon: lon,
                  gLat: lat,
                  elev: elev,
                  tmZn: tz,
                  prayerMethod: m,
                  ihtiyath: iht,
                  isRamadan: ramadan,
                ),
                service.waktuSalatHarian(
                  tglM: t.day,
                  blnM: t.month,
                  thnM: t.year,
                  gLon: lon,
                  gLat: lat,
                  elev: elev,
                  tmZn: tz,
                  prayerMethod: m,
                  ihtySubuh: iht.subuh,
                  ihtySyuruk: iht.syuruk,
                  ihtyZuhur: iht.zuhur,
                  ihtyAsar: iht.asar,
                  ihtyMagrib: iht.magrib,
                  ihtyIsya: iht.isya,
                  isRamadan: ramadan,
                ),
                '$label ramadan $ramadan',
              );
            }
            n++;
          }
        }
      }
    }
    expect(n, PrayerMethod.predefined.length * ihtiyaths.length * tanggal.length * lokasi.length);
  });

  test('jadwalSalat sama dengan getSalatRange', () {
    final service = SalatService();
    for (final (awal, akhir, tz) in [
      (DateTime(2027, 2, 1), DateTime(2027, 3, 15), 7.0), // melewati Ramadan 1448
      (DateTime(2026, 12, 28), DateTime(2027, 1, 3), -5.0), // pergantian tahun
      (DateTime(2028, 2, 27), DateTime(2028, 3, 2), 9.0), // 29 Februari
      (DateTime(2026, 5, 5), DateTime(2026, 5, 5), 7.0), // satu hari
      (DateTime(2026, 5, 6), DateTime(2026, 5, 5), 7.0), // rentang terbalik → kosong
    ]) {
      for (final m in [PrayerMethod.persatuanIslam, PrayerMethod.ummulQura]) {
        const iht = Ihtiyath(subuh: 2, magrib: 3, isya: 1);
        final rows = service.jadwalSalat(
          awal,
          akhir,
          gLon: jakartaLon,
          gLat: jakartaLat,
          elev: 8,
          tmZn: tz,
          prayerMethod: m,
          ihtiyath: iht,
        );
        final asli = service.getSalatRange(
          tglAwal: awal.day,
          blnAwal: awal.month,
          thnAwal: awal.year,
          tglAkhir: akhir.day,
          blnAkhir: akhir.month,
          thnAkhir: akhir.year,
          gLon: jakartaLon,
          gLat: jakartaLat,
          elev: 8,
          tmZn: tz,
          prayerMethod: m,
          ihtySubuh: iht.subuh,
          ihtyMagrib: iht.magrib,
          ihtyIsya: iht.isya,
        );
        expect(rows.length, asli.length, reason: '$awal–$akhir ${m.name}');
        for (var i = 0; i < rows.length; i++) {
          final r = rows[i];
          expect(r.jd, asli[i]['jd']);
          expect(
            {for (final MapEntry(:key, :value) in r.waktu.asMap().entries) key: rangeValue(value)},
            {for (final k in r.waktu.asMap().keys) k: asli[i][k]},
          );
          expect(r.tanggalMasehi, DateTime(r.tahun, r.bulan, r.tanggal));
        }
        if (rows.isNotEmpty) {
          expect((rows.first.tahun, rows.first.bulan, rows.first.tanggal), (awal.year, awal.month, awal.day));
          expect((rows.last.tahun, rows.last.bulan, rows.last.tanggal), (akhir.year, akhir.month, akhir.day));
        }
      }
    }
  });

  test('Ihtiyath: semua, copyWith, JSON, kesetaraan', () {
    final a = Ihtiyath.semua(2).copyWith(isya: 7);
    expect(a, const Ihtiyath(subuh: 2, syuruk: 2, zuhur: 2, asar: 2, magrib: 2, isya: 7));
    expect(Ihtiyath.fromJson(a.toJson()), a);
    expect(Ihtiyath.fromJson(const {'subuh': 3}), const Ihtiyath(subuh: 3));
    expect(a.hashCode, Ihtiyath.fromJson(a.toJson()).hashCode);
    expect(Ihtiyath.none, const Ihtiyath());
  });

  test('asMap berurutan dan toJson', () {
    final r = SalatService().waktuSalatHarianTanggal(
      DateTime(2026, 12, 2),
      gLon: jakartaLon,
      gLat: jakartaLat,
      elev: 8,
      tmZn: 7,
      prayerMethod: PrayerMethod.persatuanIslam,
    );
    expect(r.asMap().keys, ['subuh', 'syuruk', 'duha', 'zuhur', 'asar', 'magrib', 'isya', 'nisfuLail']);
    expect(r.toJson()['subuh'], {'time': r.subuh.time, 'status': 'normal'});
  });
}
