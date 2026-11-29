import 'package:supabase_flutter/supabase_flutter.dart';

import '../config/app_config.dart';

/// Inisialisasi Supabase (Auth, Postgres, Storage).
///
/// Dipanggil sekali di `main()` sebelum `runApp`.
/// Repository mengakses klien lewat [supabaseClient], bukan langsung
/// membuat instance baru.
class SupabaseService {
  const SupabaseService._();

  static SupabaseClient get supabaseClient => Supabase.instance.client;

  static Future<void> initialize() async {
    AppConfig.ensureSupabaseConfigured();

    await Supabase.initialize(
      url: AppConfig.supabaseUrl,
      publishableKey: AppConfig.supabasePublishableKey,
    );
  }
}
