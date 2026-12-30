import 'package:flutter_test/flutter_test.dart';
import 'package:qparkir/core/constants/user_role.dart';
import 'package:qparkir/core/realtime/qparkir_realtime_sync.dart';

void main() {
  group('RealtimeRefreshCoordinator', () {
    test('menggabungkan burst vehicles + parking_logs menjadi 1 flush untuk user',
        () async {
      final flushes = <Set<RealtimeRefreshTopic>>[];
      final coordinator = RealtimeRefreshCoordinator(
        role: UserRole.user,
        currentUserId: 'user-1',
        debounce: const Duration(milliseconds: 20),
        onFlush: flushes.add,
      );
      addTearDown(coordinator.dispose);

      coordinator.handleTableEvent(table: 'vehicles', recordId: 'v-1');
      coordinator.handleTableEvent(table: 'parking_logs', recordId: 'l-1');

      await Future<void>.delayed(const Duration(milliseconds: 60));

      expect(flushes, hasLength(1));
      expect(
        flushes.single,
        <RealtimeRefreshTopic>{
          RealtimeRefreshTopic.vehicles,
          RealtimeRefreshTopic.logs,
        },
      );
    });

    test('menambahkan topik admin pada event vehicles/logs/photos untuk admin',
        () async {
      final flushes = <Set<RealtimeRefreshTopic>>[];
      final coordinator = RealtimeRefreshCoordinator(
        role: UserRole.admin,
        currentUserId: 'admin-1',
        debounce: const Duration(milliseconds: 20),
        onFlush: flushes.add,
      );
      addTearDown(coordinator.dispose);

      coordinator.handleTableEvent(table: 'vehicles', recordId: 'v-1');
      coordinator.handleTableEvent(table: 'parking_logs', recordId: 'l-1');
      await Future<void>.delayed(const Duration(milliseconds: 60));

      expect(flushes, hasLength(1));
      expect(
        flushes.single,
        <RealtimeRefreshTopic>{
          RealtimeRefreshTopic.vehicles,
          RealtimeRefreshTopic.logs,
          RealtimeRefreshTopic.admin,
        },
      );

      coordinator.handleTableEvent(table: 'belonging_photos', recordId: 'p-1');
      await Future<void>.delayed(const Duration(milliseconds: 60));

      expect(flushes, hasLength(2));
      expect(
        flushes.last,
        <RealtimeRefreshTopic>{
          RealtimeRefreshTopic.photos,
          RealtimeRefreshTopic.admin,
        },
      );
    });

    test('belonging_photos menandai photos saja untuk user biasa', () async {
      final flushes = <Set<RealtimeRefreshTopic>>[];
      final coordinator = RealtimeRefreshCoordinator(
        role: UserRole.user,
        currentUserId: 'user-1',
        debounce: const Duration(milliseconds: 20),
        onFlush: flushes.add,
      );
      addTearDown(coordinator.dispose);

      coordinator.handleTableEvent(table: 'belonging_photos', recordId: 'p-1');
      await Future<void>.delayed(const Duration(milliseconds: 60));

      expect(flushes, hasLength(1));
      expect(
        flushes.single,
        <RealtimeRefreshTopic>{RealtimeRefreshTopic.photos},
      );
    });

    test('users hanya menandai profile untuk currentUserId dan admin untuk admin',
        () async {
      final userFlushes = <Set<RealtimeRefreshTopic>>[];
      final userCoord = RealtimeRefreshCoordinator(
        role: UserRole.user,
        currentUserId: 'user-1',
        debounce: const Duration(milliseconds: 20),
        onFlush: userFlushes.add,
      );
      addTearDown(userCoord.dispose);

      userCoord.handleTableEvent(table: 'users', recordId: 'user-lain');
      await Future<void>.delayed(const Duration(milliseconds: 60));
      expect(userFlushes, isEmpty);

      userCoord.handleTableEvent(table: 'users', recordId: 'user-1');
      await Future<void>.delayed(const Duration(milliseconds: 60));
      expect(userFlushes, hasLength(1));
      expect(
        userFlushes.single,
        <RealtimeRefreshTopic>{RealtimeRefreshTopic.profile},
      );

      final adminFlushes = <Set<RealtimeRefreshTopic>>[];
      final adminCoord = RealtimeRefreshCoordinator(
        role: UserRole.admin,
        currentUserId: 'admin-1',
        debounce: const Duration(milliseconds: 20),
        onFlush: adminFlushes.add,
      );
      addTearDown(adminCoord.dispose);

      adminCoord.handleTableEvent(table: 'users', recordId: 'user-lain');
      await Future<void>.delayed(const Duration(milliseconds: 60));
      expect(adminFlushes, hasLength(1));
      expect(
        adminFlushes.single,
        <RealtimeRefreshTopic>{RealtimeRefreshTopic.admin},
      );
    });

    test('scheduleAll menyegarkan topik sesuai role dan dispose membatalkan flush',
        () async {
      final adminFlushes = <Set<RealtimeRefreshTopic>>[];
      final adminCoord = RealtimeRefreshCoordinator(
        role: UserRole.admin,
        currentUserId: 'admin-1',
        debounce: const Duration(milliseconds: 20),
        onFlush: adminFlushes.add,
      );
      addTearDown(adminCoord.dispose);

      adminCoord.scheduleAll();
      await Future<void>.delayed(const Duration(milliseconds: 60));
      expect(adminFlushes, hasLength(1));
      expect(
        adminFlushes.single,
        <RealtimeRefreshTopic>{
          RealtimeRefreshTopic.vehicles,
          RealtimeRefreshTopic.logs,
          RealtimeRefreshTopic.photos,
          RealtimeRefreshTopic.admin,
        },
      );

      final disposedFlushes = <Set<RealtimeRefreshTopic>>[];
      final disposedCoord = RealtimeRefreshCoordinator(
        role: UserRole.officer,
        currentUserId: 'off-1',
        debounce: const Duration(milliseconds: 30),
        onFlush: disposedFlushes.add,
      );
      disposedCoord.handleTableEvent(table: 'vehicles', recordId: 'v-1');
      disposedCoord.dispose();
      await Future<void>.delayed(const Duration(milliseconds: 60));
      expect(disposedFlushes, isEmpty);
    });
  });
}
