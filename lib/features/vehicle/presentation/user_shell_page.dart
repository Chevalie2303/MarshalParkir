import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/user_role.dart';
import '../../../core/widgets/widgets.dart';
import '../../auth/presentation/profile_page.dart';
import '../../history/presentation/parking_history_page.dart';
import '../../qr/presentation/vehicle_qr_page.dart';
import '../../qr/presentation/vehicle_qr_screen.dart';
import 'user_home_page.dart';
import 'vehicle_providers.dart';

/// Shell 4-tab adaptif untuk Pemilik Motor (Beranda, Riwayat, QR, Profil).
class UserShellPage extends ConsumerStatefulWidget {
  const UserShellPage({super.key});

  @override
  ConsumerState<UserShellPage> createState() => _UserShellPageState();
}

class _UserShellPageState extends ConsumerState<UserShellPage> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final vehicles = ref.watch(myVehiclesProvider).asData?.value ?? const [];
    final Widget qrTab = vehicles.isNotEmpty
        ? VehicleQrPage(
            key: ValueKey<String>(vehicles.first.id),
            vehicleId: vehicles.first.id,
            showBackButton: false,
          )
        : const VehicleQrScreen();

    final pages = <Widget>[
      UserHomePage(
        onNavigateTab: (index) => setState(() => _selectedIndex = index),
      ),
      const ParkingHistoryPage(),
      qrTab,
      const ProfilePage(),
    ];

    return AdaptiveScaffold(
      destinations: AppNavPresets.forRole(UserRole.user),
      selectedIndex: _selectedIndex,
      onDestinationSelected: (index) => setState(() => _selectedIndex = index),
      roleLabel: AppNavPresets.roleLabel(UserRole.user),
      showMobileAppBar: false,
      body: IndexedStack(index: _selectedIndex, children: pages),
    );
  }
}
