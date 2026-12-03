# Changelog

Semua perubahan penting pada package `persislabs_persis_times` dicatat di sini.
Format mengikuti [Keep a Changelog](https://keepachangelog.com/id-ID/1.1.0/), versi mengikuti [SemVer](https://semver.org/lang/id/).

## [Unreleased]

## 0.1.0

Rilis pertama: pelengkap Dart/Flutter untuk [`persis_times`](https://pub.dev/packages/persis_times) 1.0.47.

### Ditambahkan

- Export ulang seluruh `persis_times`, termasuk tipe hasil yang tidak di-export package itu (`SalatDailyResult`,
  `QiblaResult`, `SunResult`, `MoonResult`, model gerhana, `WaktuSalat`, `ArahKiblat`, nutasi).
- **Rumus tingkat aplikasi PERSIS TIMES** (disalin verbatim dari aplikasi, API sama dengan port TS/Java/Go/Rust):
  `VisibilityEngine` (Odeh, Yallop, Maunder, Bruin, SAAO, MABIMS, Turki/KHGT, peta zona visibilitas), `Kastner`,
  `KurvaVisib`, `Vincenty`, `HariRaya` & `RamadanHelper`, `FaseBulan`, `GerhanaBulanPeta`.
- **API bertipe**: `Ihtiyath`, `SalatService.waktuSalatHarianIhtiyath` / `waktuSalatHarianTanggal(DateTime)` /
  `jadwalSalat(awal, akhir)` → `List<SalatHarian>`, `SalatDailyResult.asMap()` / `toJson()`,
  `JulianDay.jdKeHijriah` / `cjdnKeHijriah` → `TanggalHijriah`.
- Uji paritas 1.023 kasus `extras` dari persis-times-fixtures v1.0.47; contoh README dengan output identik port lain.
