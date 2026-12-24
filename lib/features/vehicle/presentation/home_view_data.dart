import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/widgets.dart';

/// Ringkasan satu motor pada layar `Pengguna/Beranda`.
@immutable
class HomeVehicleItem {
  const HomeVehicleItem({
    required this.id,
    required this.plateNumber,
    required this.subtitle,
    required this.statusNote,
    this.insideNow = false,
  });

  final String id;
  final String plateNumber;
  final String subtitle;
  final String statusNote;
  final bool insideNow;
}

/// Ringkasan aktivitas parkir terbaru pada `Pengguna/Beranda`.
@immutable
class HomeLastActivity {
  const HomeLastActivity({
    required this.title,
    required this.subtitle,
    required this.status,
    this.isEntry = true,
  });

  final String title;
  final String subtitle;
  final QParkirStatus status;
  final bool isEntry;
}

/// Data tampilan lengkap untuk `UserHomeScreen`.
@immutable
class UserHomeViewData {
  const UserHomeViewData({
    required this.userName,
    required this.userInitials,
    this.vehicles = const <HomeVehicleItem>[],
    this.lastActivity,
    this.greetingLabel,
  });

  final String userName;
  final String userInitials;
  final List<HomeVehicleItem> vehicles;
  final HomeLastActivity? lastActivity;
  final String? greetingLabel;

  int get insideCount => vehicles.where((v) => v.insideNow).length;
}
