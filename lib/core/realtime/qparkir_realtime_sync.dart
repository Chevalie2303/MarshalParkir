import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../features/admin/presentation/admin_panel_page.dart';
import '../../features/auth/presentation/auth_controller.dart';
import '../../features/history/presentation/parking_history_page.dart';
import '../../features/vehicle/presentation/vehicle_providers.dart';
import '../config/supabase_service.dart';
import '../constants/user_role.dart';

/// Topik data QParkir yang perlu di-refresh ketika event Realtime masuk.
enum RealtimeRefreshTopic {
  vehicles,
  logs,
  photos,
  admin,
  profile,
}

/// Koordinator murni untuk menggabungkan (*debounce*) burst event Realtime
/// (mis. `UPDATE vehicles` + `INSERT parking_logs` dari satu transaksi scan)
/// agar setiap provider hanya di-refresh sekali tanpa memicu kedipan UI.
class RealtimeRefreshCoordinator {
  RealtimeRefreshCoordinator({
    required this.role,
    required this.currentUserId,
    required this.onFlush,
    this.debounce = const Duration(milliseconds: 250),
  });

  final UserRole role;
  final String currentUserId;
  final void Function(Set<RealtimeRefreshTopic> topics) onFlush;
  final Duration debounce;

  final Set<RealtimeRefreshTopic> _pending = <RealtimeRefreshTopic>{};
  Timer? _timer;
  bool _disposed = false;

  void handleTableEvent({
    required String table,
    String? recordId,
  }) {
    if (_disposed) return;

    var changed = false;
    switch (table) {
      case 'vehicles':
        _pending.add(RealtimeRefreshTopic.vehicles);
        if (role == UserRole.admin) {
          _pending.add(RealtimeRefreshTopic.admin);
        }
        changed = true;
      case 'parking_logs':
        _pending.add(RealtimeRefreshTopic.logs);
        _pending.add(RealtimeRefreshTopic.vehicles);
        if (role == UserRole.admin) {
          _pending.add(RealtimeRefreshTopic.admin);
        }
        changed = true;
      case 'belonging_photos':
        _pending.add(RealtimeRefreshTopic.photos);
        if (role == UserRole.admin) {
          _pending.add(RealtimeRefreshTopic.admin);
        }
        changed = true;
      case 'users':
        if (recordId != null && recordId == currentUserId) {
          _pending.add(RealtimeRefreshTopic.profile);
          changed = true;
        }
        if (role == UserRole.admin) {
          _pending.add(RealtimeRefreshTopic.admin);
          changed = true;
        }
    }

    if (changed) {
      _scheduleFlush();
    }
  }

  /// Menjadwalkan sinkronisasi ulang seluruh data aktif (dipakai saat
  /// WebSocket reconnect, app resume, atau timer fallback).
  void scheduleAll() {
    if (_disposed) return;
    _pending.add(RealtimeRefreshTopic.vehicles);
    _pending.add(RealtimeRefreshTopic.logs);
    _pending.add(RealtimeRefreshTopic.photos);
    if (role == UserRole.admin) {
      _pending.add(RealtimeRefreshTopic.admin);
    }
    _scheduleFlush();
  }

  void _scheduleFlush() {
    _timer?.cancel();
    _timer = Timer(debounce, () {
      if (_disposed || _pending.isEmpty) return;
      final snapshot = Set<RealtimeRefreshTopic>.from(_pending);
      _pending.clear();
      onFlush(snapshot);
    });
  }

  void dispose() {
    _disposed = true;
    _timer?.cancel();
    _timer = null;
    _pending.clear();
  }
}

/// Menyegarkan seluruh provider data aktif QParkir sesuai role sesi saat ini.
void refreshActiveQParkirData(WidgetRef ref) {
  final role = ref.read(authSessionProvider).role;
  ref.invalidate(myVehiclesProvider);
  ref.invalidate(vehicleByIdProvider);
  ref.invalidate(parkingLogsProvider);
  ref.invalidate(belongingPhotosProvider);
  if (role == UserRole.admin) {
    ref.invalidate(adminPanelDataProvider);
  }
}

/// Provider global yang menjaga langganan Supabase Realtime selama pengguna
/// terautentikasi, lengkap dengan sinkronisasi ulang saat reconnect & fallback
/// polling ringan bila koneksi WebSocket terputus.
final qparkirRealtimeSyncProvider = Provider<void>((ref) {
  final uid = ref.watch(authSessionProvider.select((s) => s.profile?.id));
  final role = ref.watch(authSessionProvider.select((s) => s.profile?.role));
  if (uid == null || role == null) return;

  final client = SupabaseService.supabaseClient;
  var hasSubscribedOnce = false;
  var disposed = false;
  Timer? fallbackTimer;

  final coordinator = RealtimeRefreshCoordinator(
    role: role,
    currentUserId: uid,
    onFlush: (topics) {
      if (topics.contains(RealtimeRefreshTopic.vehicles)) {
        ref.invalidate(myVehiclesProvider);
        ref.invalidate(vehicleByIdProvider);
      }
      if (topics.contains(RealtimeRefreshTopic.logs)) {
        ref.invalidate(parkingLogsProvider);
      }
      if (topics.contains(RealtimeRefreshTopic.photos)) {
        ref.invalidate(belongingPhotosProvider);
      }
      if (topics.contains(RealtimeRefreshTopic.admin)) {
        ref.invalidate(adminPanelDataProvider);
      }
      if (topics.contains(RealtimeRefreshTopic.profile)) {
        unawaited(ref.read(authSessionProvider.notifier).refreshProfile());
      }
    },
  );

  void startFallbackPolling() {
    if (fallbackTimer != null) return;
    fallbackTimer = Timer.periodic(
      const Duration(seconds: 10),
      (_) => coordinator.scheduleAll(),
    );
  }

  void stopFallbackPolling() {
    fallbackTimer?.cancel();
    fallbackTimer = null;
  }

  String? extractId(PostgresChangePayload payload) {
    return (payload.newRecord['id'] ?? payload.oldRecord['id'])?.toString();
  }

  final channel = client.channel('qparkir:sync:$uid');
  for (final table in const <String>[
    'vehicles',
    'parking_logs',
    'belonging_photos',
    'users',
  ]) {
    channel.onPostgresChanges(
      event: PostgresChangeEvent.all,
      schema: 'public',
      table: table,
      callback: (payload) => coordinator.handleTableEvent(
        table: table,
        recordId: extractId(payload),
      ),
    );
  }

  // Pastikan JWT sesi aktif sudah dikirim ke RealtimeClient sebelum subscribe
  // agar tidak balapan dengan listener async internal di supabase_flutter.
  unawaited(() async {
    final accessToken = client.auth.currentSession?.accessToken;
    if (accessToken != null && accessToken.isNotEmpty) {
      try {
        await client.realtime.setAuth(accessToken);
      } catch (_) {
        // Bila gagal, lanjut subscribe; fallback polling 10 detik tetap menjaga sinkronisasi.
      }
    }
    if (disposed) return;
    channel.subscribe((status, [error]) {
      if (disposed) return;
      switch (status) {
        case RealtimeSubscribeStatus.subscribed:
          stopFallbackPolling();
          if (hasSubscribedOnce) {
            coordinator.scheduleAll();
          }
          hasSubscribedOnce = true;
        case RealtimeSubscribeStatus.channelError:
        case RealtimeSubscribeStatus.timedOut:
        case RealtimeSubscribeStatus.closed:
          startFallbackPolling();
      }
    });
  }());

  ref.onDispose(() {
    disposed = true;
    stopFallbackPolling();
    coordinator.dispose();
    unawaited(client.removeChannel(channel));
  });
});
