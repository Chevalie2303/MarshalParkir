import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router.dart';
import '../../../core/constants/user_role.dart';
import '../../../core/widgets/widgets.dart';
import '../../auth/presentation/auth_controller.dart';
import '../../auth/presentation/profile_page.dart';
import '../../history/presentation/parking_history_page.dart';
import '../../vehicles/data/vehicle_repository.dart';
import 'vehicle_providers.dart';
import 'vehicle_screens.dart';

/// Halaman Beranda Pengguna terhubung ke profil, daftar motor, dan log terakhir.
class UserHomePage extends ConsumerWidget {
  const UserHomePage({
    this.onNavigateTab,
    super.key,
  });

  final ValueChanged<int>? onNavigateTab;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(authSessionProvider);
    final vehiclesAsync = ref.watch(myVehiclesProvider);
    final logsAsync = ref.watch(parkingLogsProvider);
    final profile = session.profile;
    final role = profile?.role ?? UserRole.user;

    final userName = (profile?.name.isNotEmpty ?? false)
        ? profile!.name
        : (profile?.email ?? 'Pemilik Motor');

    return vehiclesAsync.when(
      loading: () => const UserHomeScreen(isLoading: true),
      error: (err, _) => UserHomeScreen(
        errorMessage: err.toString(),
        onRetry: () {
          ref.invalidate(myVehiclesProvider);
          ref.invalidate(parkingLogsProvider);
        },
      ),
      data: (List<VehicleRecord> vehicles) {
        final items = vehicles.map((v) {
          return HomeVehicleItem(
            id: v.id,
            plateNumber: v.plateNumber,
            subtitle: v.stnkName,
            statusNote: v.insideNow
                ? 'Sedang berada di dalam area parkir'
                : 'Siap dipindai di gerbang',
            insideNow: v.insideNow,
          );
        }).toList();

        final latestLog = logsAsync.asData?.value.firstOrNull;
        final lastActivity = latestLog == null
            ? null
            : HomeLastActivity(
                title:
                    '${latestLog.type == 'in' ? 'Masuk' : 'Keluar'} · ${latestLog.plateNumber}',
                subtitle:
                    '${latestLog.createdAt.toLocal().hour.toString().padLeft(2, '0')}:${latestLog.createdAt.toLocal().minute.toString().padLeft(2, '0')} · Gerbang Parkir',
                status: QParkirStatus.allowed,
                isEntry: latestLog.type == 'in',
              );

        return UserHomeScreen(
          data: UserHomeViewData(
            userName: userName,
            userInitials: initialsFromName(userName),
            vehicles: items,
            lastActivity: lastActivity,
          ),
          onAvatarTap: () => onNavigateTab?.call(3),
          onOpenQrBanner: () {
            if (vehicles.isNotEmpty) {
              context.push('/home/vehicle/${vehicles.first.id}');
            } else {
              context.push(AppRouter.registerVehicle);
            }
          },
          onAddVehicle: () => context.push(AppRouter.registerVehicle),
          onOpenQuickQr: () {
            if (vehicles.isNotEmpty) {
              onNavigateTab?.call(2);
            } else {
              context.push(AppRouter.registerVehicle);
            }
          },
          onOpenOfficerMode:
              role.canScan ? () => context.go(AppRouter.scan) : null,
          onVehicleTap: (v) => context.push('/home/vehicle/${v.id}'),
          onActivityTap: () => onNavigateTab?.call(1),
        );
      },
    );
  }
}
