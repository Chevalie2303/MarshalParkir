import 'package:material_ui/material_ui.dart';

/// Hasil validasi pemindaian QR pada gerbang parkir.
enum ScanOutcome { allowed, rejected, alreadyInside }

/// Jenis pergerakan kendaraan pada sesi scan.
enum ScanActionType { entry, exit }

/// Informasi petugas dan gerbang yang sedang bertugas.
@immutable
class ScanOfficerContext {
  const ScanOfficerContext({
    required this.officerName,
    required this.officerInitials,
    required this.gateLabel,
    this.shiftLabel,
  });

  final String officerName;
  final String officerInitials;
  final String gateLabel;
  final String? shiftLabel;
}

/// Data lengkap tampilan hasil validasi scan untuk petugas gerbang.
@immutable
class ScanResultViewData {
  const ScanResultViewData({
    required this.outcome,
    required this.actionType,
    required this.plateOrToken,
    required this.timestampLabel,
    required this.officerContext,
    this.stnkName,
    this.durationLabel,
    this.belongingSummary,
    this.belongingPhotoUrls = const <String>[],
    this.reasonLabel,
  });

  final ScanOutcome outcome;
  final ScanActionType actionType;
  final String plateOrToken;
  final String timestampLabel;
  final ScanOfficerContext officerContext;
  final String? stnkName;
  final String? durationLabel;
  final String? belongingSummary;
  final List<String> belongingPhotoUrls;
  final String? reasonLabel;
}
