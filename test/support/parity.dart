// Harness paritas: menjalankan fixture dari PersisLabs/persis-times-fixtures (dihasilkan dari package Dart
// persis_times + salinan kode aplikasi PERSIS TIMES) dan membandingkan hasil package ini.
//
// Angka: toleransi relatif 1e-9; string/bool/null: persis; objek: setiap kunci fixture harus ada di hasil.
// Kasus yang di fixture melempar (`{"error": ...}`) lolos bila dispatch melempar apa pun.
import 'dart:convert';
import 'dart:io';

import 'package:test/test.dart';

/// Toleransi relatif default.
const relTol = 1e-9;

/// Direktori fixture: env `PERSIS_TIMES_FIXTURES` atau `testdata/fixtures`.
String fixtureDir() => Platform.environment['PERSIS_TIMES_FIXTURES'] ?? 'testdata/fixtures';

/// Muat semua kasus fixture `area`.
List<Map<String, Object?>> loadFixture(String area) {
  final f = File('${fixtureDir()}/$area.json');
  if (!f.existsSync()) {
    fail('fixture ${f.path} tidak ada. Jalankan: ./scripts/fetch-fixtures.sh');
  }
  final cases = (jsonDecode(f.readAsStringSync()) as List<Object?>).cast<Map<String, Object?>>();
  if (cases.isEmpty) fail('fixture $area kosong');
  return cases;
}

/// Nilai Dart → bentuk JSON polos seperti normalisasi fixture: NaN/±Infinity → string, enum → `name`,
/// objek → `toJson()` (atau `toMap()`).
Object? norm(Object? v) {
  if (v == null || v is bool || v is String || v is int) return v;
  if (v is double) {
    if (v.isNaN) return 'NaN';
    if (v.isInfinite) return v > 0 ? 'Infinity' : '-Infinity';
    return v;
  }
  if (v is Enum) return v.name;
  if (v is List) return v.map(norm).toList();
  if (v is Map) return v.map((k, val) => MapEntry('$k', norm(val)));
  final dynamic d = v;
  try {
    return norm(d.toJson());
  } on NoSuchMethodError catch (_) {}
  try {
    return norm(d.toMap());
  } on NoSuchMethodError catch (_) {}
  throw ArgumentError('tidak bisa dinormalisasi: ${v.runtimeType}');
}

/// Angka JSON atau string "NaN"/"Infinity"/"-Infinity" → double.
double toDouble(Object? v) => switch (v) {
  final num n => n.toDouble(),
  'NaN' => double.nan,
  'Infinity' => double.infinity,
  '-Infinity' => double.negativeInfinity,
  _ => throw ArgumentError('bukan angka: $v'),
};

/// Seperti [toDouble], `null` tetap `null`.
double? toDoubleN(Object? v) => v == null ? null : toDouble(v);

/// Bandingkan [actual] (sudah dinormalisasi) dengan [expected] secara mendalam; `null` bila cocok.
String? compare(Object? actual, Object? expected, String path, [double tol = relTol]) {
  if (expected is num) {
    if (actual is! num) return '$path: ${jsonEncode(actual)} ≠ $expected';
    final scale = expected.abs() > 1 ? expected.abs() : 1;
    final d = (actual - expected).abs();
    return d <= tol * scale ? null : '$path: $actual ≠ $expected (selisih $d)';
  }
  if (expected is List) {
    if (actual is! List || actual.length != expected.length) {
      final n = actual is List ? '${actual.length}' : jsonEncode(actual);
      return '$path: panjang array beda ($n vs ${expected.length})';
    }
    for (var i = 0; i < expected.length; i++) {
      final e = compare(actual[i], expected[i], '$path[$i]', tol);
      if (e != null) return e;
    }
    return null;
  }
  if (expected is Map) {
    if (actual is! Map) return '$path: ${jsonEncode(actual)} bukan objek';
    final keys = expected.keys.map((k) => '$k').toList()..sort();
    for (final k in keys) {
      if (!actual.containsKey(k)) return '$path.$k: kunci tidak ada di hasil';
      final e = compare(actual[k], expected[k], '$path.$k', tol);
      if (e != null) return e;
    }
    return null;
  }
  return actual == expected ? null : '$path: ${jsonEncode(actual)} ≠ ${jsonEncode(expected)}';
}

/// Dispatch satu kasus: nama fungsi fixture + argumen → hasil Dart (belum dinormalisasi).
typedef Dispatch = Object? Function(String fn, List<Object?> args);

/// Jalankan kasus fixture [area] yang `fn`-nya lolos [only] dan gagal dengan daftar semua selisih (maks. 25).
/// Mengembalikan jumlah kasus yang dijalankan.
int runParity(String area, Dispatch dispatch, {bool Function(String fn)? only, double tol = relTol}) {
  final cases = loadFixture(area).where((c) => only == null || only(c['fn']! as String)).toList();
  if (cases.isEmpty) fail('tidak ada kasus $area yang cocok dengan filter');
  final failures = <String>[];
  for (final c in cases) {
    final fn = c['fn']! as String;
    final args = (c['args'] as List<Object?>?) ?? const [];
    final label = '$fn(${jsonEncode(args)})';
    final expected = c['result'];
    final expectsError = expected is Map && expected.containsKey('error');
    Object? actual;
    try {
      actual = norm(dispatch(fn, args));
    } catch (e) {
      if (!expectsError) failures.add('$label: melempar $e');
      continue;
    }
    if (expectsError) {
      failures.add('$label: seharusnya melempar ${expected['error']}, hasil ${jsonEncode(actual)}');
      continue;
    }
    final e = compare(actual, expected, label, tol);
    if (e != null) failures.add(e);
  }
  if (failures.isNotEmpty) {
    fail('${failures.length} dari ${cases.length} kasus $area gagal:\n${failures.take(25).join('\n')}');
  }
  return cases.length;
}
