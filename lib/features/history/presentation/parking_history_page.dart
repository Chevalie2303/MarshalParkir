import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/user_role.dart';
import '../../../core/widgets/widgets.dart';
import '../../auth/presentation/auth_controller.dart';
import '../../logs/data/parking_log_repository.dart';
import 'history_screens.dart';

/// Provider log parkir terbaru sesuai RLS role pengguna aktif.
final parkingLogsProvider = FutureProvider<List<ParkingLogRecord>>((ref) {
  final uid = ref.watch(authSessionProvider.select((s) => s.profile?.id));
  if (uid == null) return const <ParkingLogRecord>[];
  return ref.watch(parkingLogRepositoryProvider).fetchLogs(limit: 200);
});

String _two(int n) => n.toString().padLeft(2, '0');

String _groupLabelFor(DateTime dt) {
  final local = dt.toLocal();
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final day = DateTime(local.year, local.month, local.day);
  final diff = today.difference(day).inDays;
  if (diff == 0) return 'Hari ini';
  if (diff == 1) return 'Kemarin';
  return '${_two(local.day)}/${_two(local.month)}/${local.year}';
}

/// Halaman Riwayat Parkir terhubung ke `parkingLogsProvider`.
class ParkingHistoryPage extends ConsumerWidget {
  const ParkingHistoryPage({this.onBack, super.key});

  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final logsAsync = ref.watch(parkingLogsProvider);
    final role = ref.watch(authSessionProvider).role ?? UserRole.user;

    return logsAsync.when(
      loading: () => ParkingHistoryScreen(
        entries: const <ParkingHistoryEntry>[],
        isLoading: true,
        showSearch: role.canScan,
        onBack: onBack,
      ),
      error: (err, _) => ParkingHistoryScreen(
        entries: const <ParkingHistoryEntry>[],
        errorMessage: err.toString(),
        showSearch: role.canScan,
        onRetry: () => ref.invalidate(parkingLogsProvider),
        onBack: onBack,
      ),
      data: (rows) {
        final entries = rows.map((log) {
          final local = log.createdAt.toLocal();
          final isEntry = log.type == 'in';
          return ParkingHistoryEntry(
            id: log.id,
            plateNumber: log.plateNumber,
            type: isEntry ? ParkingLogType.entry : ParkingLogType.exit,
            status: QParkirStatus.allowed,
            groupLabel: _groupLabelFor(log.createdAt),
            timeLabel: '${_two(local.hour)}:${_two(local.minute)}',
            gateLabel: 'Gerbang Parkir',
            note: log.feeIdr > 0 && role.canManage
                ? 'Tarif Rp ${log.feeIdr}'
                : log.notes,
          );
        }).toList();

        return ParkingHistoryScreen(
          entries: entries,
          showSearch: role.canScan,
          onBack: onBack,
        );
      },
    );
  }
}
