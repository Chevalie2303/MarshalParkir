// Verifikasi koneksi & schema Supabase pada proyek QParkir.
//
// Jalankan:
//   dart run tool/verify_supabase.dart
//
// Membaca SUPABASE_URL & SUPABASE_PUBLISHABLE_KEY dari variabel environment,
// lalu memanggil endpoint REST/Auth Supabase secara langsung.
//
// Tidak memakai `supabase_flutter` karena paket itu butuh plugin native
// (shared_preferences) yang tidak tersedia di runner Dart biasa.
import 'dart:convert';
import 'dart:io';

Future<void> main() async {
  final url = Platform.environment['SUPABASE_URL'] ?? '';
  final key = Platform.environment['SUPABASE_PUBLISHABLE_KEY'] ?? '';

  if (url.isEmpty || key.isEmpty) {
    stderr.writeln('❌ SUPABASE_URL / SUPABASE_PUBLISHABLE_KEY kosong.');
    stderr.writeln('   Jalankan: dart run tool/verify_supabase.dart '
        '(dengan .env dimuat)');
    exit(1);
  }

  final client = HttpClient();
  var failures = 0;

  Future<({int status, String body})> call(
    String path, {
    String method = 'GET',
    Object? payload,
  }) async {
    final req = await client.openUrl(method, Uri.parse('$url$path'));
    req.headers.set('apikey', key);
    req.headers.set('Authorization', 'Bearer $key');
    req.headers.set('Content-Type', 'application/json');
    if (payload != null) req.write(jsonEncode(payload));
    final res = await req.close();
    return (status: res.statusCode, body: await res.transform(utf8.decoder).join());
  }

  void check(String label, bool ok, String detail) {
    stdout.writeln('${ok ? '✅' : '❌'} $label — $detail');
    if (!ok) failures++;
  }

  stdout.writeln('🔌 Supabase: $url\n');

  // 1. Auth sehat
  final health = await call('/auth/v1/health');
  check('Auth (GoTrue) hidup', health.status == 200,
      health.status == 200 ? 'HTTP 200' : 'HTTP ${health.status}');

  // 2. Tabel harus ada; RLS menolak akses anon (42501 / 401) = benar.
  const tables = ['users', 'vehicles', 'belonging_photos', 'parking_logs'];
  for (final t in tables) {
    final r = await call('/rest/v1/$t?select=*&limit=1');
    final deniedByRls = r.body.contains('42501') ||
        r.body.contains('permission denied') ||
        r.status == 401 ||
        r.status == 403;
    check('Tabel "$t" ada & dilindungi RLS', deniedByRls,
        deniedByRls ? 'akses anon ditolak (sesuai harapan)' : 'HTTP ${r.status}: ${r.body}');
  }

  // 3. Tabel yang tidak ada harus 404 (membuktikan uji di atas valid)
  final ghost = await call('/rest/v1/tabel_tidak_ada?select=*');
  check('Kontrol negatif (tabel fiktif)', ghost.status == 404 || ghost.body.contains('Could not find'),
      'HTTP ${ghost.status}');

  // 4. RPC scan_vehicle → forbidden (belum login)
  final scan = await call('/rest/v1/rpc/scan_vehicle',
      method: 'POST', payload: {'p_qr_token': 'tes'});
  check('RPC scan_vehicle menolak tanpa sesi',
      scan.status == 200 && scan.body.contains('forbidden'),
      '${scan.status} ${scan.body.trim()}');

  // 5. RPC scan_by_plate → rejected/not_found
  final byPlate = await call('/rest/v1/rpc/scan_by_plate',
      method: 'POST', payload: {'p_plate': 'B 1234 XYZ'});
  check('RPC scan_by_plate menolak token asing',
      byPlate.status == 200 && byPlate.body.contains('not_found'),
      '${byPlate.status} ${byPlate.body.trim()}');

  // 6. Storage bucket privat (dibuat manual lewat dashboard / SQL Editor)
  final bucket = await call('/storage/v1/bucket/belongings');
  final bucketMissing = bucket.status == 404 || bucket.body.contains('NoSuchBucket');
  check(
    'Bucket "belongings" terdaftar',
    !bucketMissing,
    bucketMissing
        ? 'BELUM ADA — buat manual: Storage → New bucket → nama "belongings", Public OFF'
        : 'siap (HTTP ${bucket.status})',
  );

  client.close();

  stdout.writeln('');
  if (failures == 0) {
    stdout.writeln('🎉 SEMUA OK — proyek Supabase siap dipakai.');
  } else {
    stdout.writeln('⚠️  $failures pemeriksaan gagal.');
    exit(1);
  }
}
