import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router.dart';
import '../../../core/constants/user_role.dart';
import '../../../core/widgets/widgets.dart';
import '../../auth/presentation/auth_controller.dart';
import '../../auth/presentation/profile_page.dart';
import '../../history/presentation/parking_history_page.dart';
import 'officer_scan_page.dart';

/// Shell 3-tab adaptif untuk Petugas Gerbang (Scan QR, Riwayat, Profil).
///
/// Jika dibuka oleh Admin (`role.canManage`), menampilkan layar scan langsung
/// dengan tombol kembali menuju Panel Admin (`/admin`).
class OfficerShellPage extends ConsumerStatefulWidget {
  const OfficerShellPage({
    this.initialIndex = 0,
    this.scanTabOverride,
    super.key,
  });

  final int initialIndex;
  final Widget? scanTabOverride;

  @override
  ConsumerState<OfficerShellPage> createState() => _OfficerShellPageState();
}

class _OfficerShellPageState extends ConsumerState<OfficerShellPage> {
  late int _selectedIndex;

  @override
  void initState() {
    super.initState();
    _selectedIndex = widget.initialIndex.clamp(0, 2);
  }

  @override
  Widget build(BuildContext context) {
    final role = ref.watch(authSessionProvider).role ?? UserRole.officer;

    if (role.canManage) {
      return OfficerScanPage(
        showBackButton: true,
        onBack: () =>
            context.canPop() ? context.pop() : context.go(AppRouter.admin),
      );
    }

    // Tidak memakai IndexedStack agar kamera MobileScanner dilepas bersih saat
    // petugas berpindah ke tab Riwayat atau Profil.
    final Widget body = switch (_selectedIndex) {
      0 => widget.scanTabOverride ??
          const OfficerScanPage(showBackButton: false),
      1 => const ParkingHistoryPage(),
      2 => ProfilePage(
          onOpenOfficerMode: () => setState(() => _selectedIndex = 0),
        ),
      _ => widget.scanTabOverride ??
          const OfficerScanPage(showBackButton: false),
    };

    return AdaptiveScaffold(
      destinations: AppNavPresets.forRole(UserRole.officer),
      selectedIndex: _selectedIndex,
      onDestinationSelected: (index) => setState(() => _selectedIndex = index),
      roleLabel: AppNavPresets.roleLabel(UserRole.officer),
      showMobileAppBar: false,
      body: body,
    );
  }
}
