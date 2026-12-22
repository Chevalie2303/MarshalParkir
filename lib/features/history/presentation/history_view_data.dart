import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/widgets.dart';

/// Jenis aktivitas pada log riwayat parkir.
enum ParkingLogType { entry, exit, rejected }

/// Filter status yang tersedia pada layar riwayat parkir.
enum ParkingHistoryFilter { all, entry, exit, rejected }

/// Data satu baris riwayat keluar-masuk kendaraan.
@immutable
class ParkingHistoryEntry {
  const ParkingHistoryEntry({
    required this.id,
    required this.plateNumber,
    required this.type,
    required this.status,
    required this.groupLabel,
    required this.timeLabel,
    required this.gateLabel,
    this.durationLabel,
    this.note,
  });

  final String id;
  final String plateNumber;
  final ParkingLogType type;
  final QParkirStatus status;
  final String groupLabel;
  final String timeLabel;
  final String gateLabel;
  final String? durationLabel;
  final String? note;
}
