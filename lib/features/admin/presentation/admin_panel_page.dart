import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/constants/user_role.dart';
import '../../../core/errors/app_failure.dart';
import '../../../core/utils/csv_exporter.dart';
import '../../../core/utils/file_saver.dart';
import '../../../core/widgets/widgets.dart';
import '../../auth/data/auth_repository.dart';
import '../../auth/presentation/auth_controller.dart';
import '../../auth/presentation/profile_page.dart';
import '../../logs/data/parking_log_repository.dart';
import '../../vehicles/data/vehicle_repository.dart';
import 'admin_screens.dart';

String _fmtDateTime(DateTime dt) {
  final l = dt.toLocal();
  final d = l.day.toString().padLeft(2, '0');
  final m = l.month.toString().padLeft(2, '0');
  final hh = l.hour.toString().padLeft(2, '0');
  final mm = l.minute.toString().padLeft(2, '0');
  return '$d/$m · $hh:$mm';
}

String _dayShort(int weekday) {
  return switch (weekday) {
    DateTime.monday => 'Sen',
    DateTime.tuesday => 'Sel',
    DateTime.wednesday => 'Rab',
    DateTime.thursday => 'Kam',
    DateTime.friday => 'Jum',
    DateTime.saturday => 'Sab',
    _ => 'Min',
  };
}

/// Menghitung ringkasan pendapatan fallback dari `parking_logs` bila RPC
/// `admin_revenue_summary` belum terpasang di proyek Supabase.
AdminRevenueSummaryRecord _buildFallbackRevenueSummary(
  List<ParkingLogRecord> logs,
  DateTime now,
) {
  final todayStart = DateTime(now.year, now.month, now.day);
  final weekStart = todayStart.subtract(const Duration(days: 6));
  final monthStart = DateTime(now.year, now.month, 1);
  const flatFee = 2000;

  var todayCount = 0;
  var todayTotal = 0;
  var weekCount = 0;
  var weekTotal = 0;
  var monthCount = 0;
  var monthTotal = 0;

  for (final l in logs) {
    if (l.type != 'out') continue;
    final fee = l.feeIdr > 0 ? l.feeIdr : flatFee;
    final local = l.createdAt.toLocal();
    if (!local.isBefore(todayStart)) {
      todayCount++;
      todayTotal += fee;
    }
    if (!local.isBefore(weekStart)) {
      weekCount++;
      weekTotal += fee;
    }
    if (!local.isBefore(monthStart)) {
      monthCount++;
      monthTotal += fee;
    }
  }

  return AdminRevenueSummaryRecord(
    flatFeeIdr: flatFee,
    todayCount: todayCount,
    todayRevenueIdr: todayTotal,
    weekCount: weekCount,
    weekRevenueIdr: weekTotal,
    monthCount: monthCount,
    monthRevenueIdr: monthTotal,
  );
}

/// Provider data lengkap Panel Admin Web langsung dari tabel & RPC Supabase.
final adminPanelDataProvider = FutureProvider<AdminPanelViewData>((ref) async {
  final uid = ref.watch(authSessionProvider.select((s) => s.profile?.id));
  if (uid == null) {
    return AdminPanelViewData.demo();
  }

  final vehicleRepo = ref.watch(vehicleRepositoryProvider);
  final authRepo = ref.watch(authRepositoryProvider);
  final logRepo = ref.watch(parkingLogRepositoryProvider);
  final currentProfile = ref.watch(authSessionProvider).profile;

  final results = await Future.wait<Object?>(<Future<Object?>>[
    vehicleRepo.fetchAllVehicles(),
    authRepo.fetchAllUsers(),
    logRepo.fetchLogs(limit: 500),
    logRepo
        .fetchAdminRevenueSummary()
        .then<AdminRevenueSummaryRecord?>((v) => v)
        .catchError((_) => null),
    logRepo
        .fetchAdminRevenueRecords(days: 30, limit: 500)
        .catchError((_) => const <AdminRevenueRowRecord>[]),
    vehicleRepo
        .fetchAllBelongingPhotosGrouped()
        .catchError((_) => const <String, List<BelongingPhotoRecord>>{}),
  ]);

  final vehicles = results[0] as List<VehicleRecord>;
  final users = results[1] as List<AppUserProfile>;
  final logs = results[2] as List<ParkingLogRecord>;
  final now = DateTime.now();
  final revSummary = (results[3] as AdminRevenueSummaryRecord?) ??
      _buildFallbackRevenueSummary(logs, now);
  final revRows30 = results[4] as List<AdminRevenueRowRecord>;
  final photosByVehicle = results[5] as Map<String, List<BelongingPhotoRecord>>;

  final userById = <String, AppUserProfile>{for (final u in users) u.id: u};
  final stnkByVehicleId = <String, String>{
    for (final v in vehicles) v.id: v.stnkName,
  };
  final vehicleCountByOwner = <String, int>{};
  for (final v in vehicles) {
    vehicleCountByOwner[v.ownerId] = (vehicleCountByOwner[v.ownerId] ?? 0) + 1;
  }

  final parkedNow = vehicles.where((v) => v.insideNow).length;
  final outsideCount = vehicles.length - parkedNow;

  // Hitung arus kendaraan 7 hari terakhir dari log nyata.
  final todayStart = DateTime(now.year, now.month, now.day);
  final weekStart = todayStart.subtract(const Duration(days: 6));
  final dayCounts = <DateTime, int>{};
  for (var i = 6; i >= 0; i--) {
    final day = todayStart.subtract(Duration(days: i));
    dayCounts[day] = 0;
  }
  final scanCountByOfficer = <String, int>{};
  for (final l in logs) {
    final local = l.createdAt.toLocal();
    final key = DateTime(local.year, local.month, local.day);
    if (dayCounts.containsKey(key)) dayCounts[key] = dayCounts[key]! + 1;
    if (!local.isBefore(todayStart) && l.officerId != null) {
      scanCountByOfficer[l.officerId!] =
          (scanCountByOfficer[l.officerId!] ?? 0) + 1;
    }
  }

  var maxDayCount = -1;
  DateTime? peakDate;
  dayCounts.forEach((date, count) {
    if (count > maxDayCount) {
      maxDayCount = count;
      peakDate = date;
    }
  });
  final trafficDays = dayCounts.entries.map((e) {
    return AdminTrafficDay(
      label: _dayShort(e.key.weekday),
      count: e.value,
      isPeak: peakDate != null && e.key == peakDate && e.value > 0,
    );
  }).toList();

  final logRows = logs.map((l) {
    final isExit = l.type == 'out';
    final officer = l.officerId != null ? userById[l.officerId!] : null;
    return AdminLogRow(
      id: l.id,
      timestampLabel: _fmtDateTime(l.createdAt),
      plateNumber: l.plateNumber,
      stnkName: stnkByVehicleId[l.vehicleId] ?? '-',
      typeLabel: isExit ? 'Keluar' : 'Masuk',
      gateLabel: 'Gerbang Parkir',
      officerName: (officer?.name.isNotEmpty ?? false) ? officer!.name : '-',
      status: QParkirStatus.allowed,
      statusLabel: isExit ? 'Selesai Keluar' : 'Diizinkan',
      feeIdr: l.feeIdr,
    );
  }).toList();

  final officerNamesById = <String, String>{
    for (final u in users) u.id: u.name.isNotEmpty ? u.name : (u.email ?? '-'),
  };

  final vehicleRows = vehicles.map((v) {
    final owner = userById[v.ownerId];
    final photos = photosByVehicle[v.id] ?? const <BelongingPhotoRecord>[];
    final belongings = List<AdminBelongingAttachment>.generate(
      photos.length,
      (idx) => AdminBelongingAttachment(
        label: 'Foto ${idx + 1}',
        sizeNote: 'Bucket privat · Signed URL',
        signedUrl: photos[idx].signedUrl,
      ),
    );
    return AdminVehicleRow(
      id: v.id,
      plateNumber: v.plateNumber,
      stnkName: v.stnkName,
      ownerEmail: owner?.email ?? '-',
      vehicleModel: 'Kendaraan Terdaftar',
      chassisNumber: v.chassisNumber,
      qrToken: v.qrToken,
      insideNow: v.insideNow,
      qrActive: v.qrActive,
      belongings: belongings,
    );
  }).toList();

  final ownerProfiles = users.where((u) => u.role == UserRole.user).toList();
  final userRows = ownerProfiles.map((u) {
    final created = u.createdAt?.toLocal();
    return AdminUserRow(
      id: u.id,
      initials: initialsFromName(u.name.isNotEmpty ? u.name : (u.email ?? 'U')),
      fullName: u.name.isNotEmpty ? u.name : '-',
      email: u.email ?? (u.phone ?? '-'),
      vehicleCount: vehicleCountByOwner[u.id] ?? 0,
      verified: true,
      registeredDate: created == null
          ? '-'
          : '${created.day.toString().padLeft(2, '0')}/${created.month.toString().padLeft(2, '0')}/${created.year}',
    );
  }).toList();

  final officerRows = users.where((u) => u.role == UserRole.officer).map((u) {
    final scans = scanCountByOfficer[u.id] ?? 0;
    return AdminOfficerRow(
      id: u.id,
      initials: initialsFromName(u.name.isNotEmpty ? u.name : (u.email ?? 'P')),
      fullName: u.name.isNotEmpty ? u.name : '-',
      email: u.email ?? (u.phone ?? '-'),
      shiftLabel: 'Shift Aktif',
      gateLabel: 'Gerbang Parkir',
      scansToday: scans,
      onDuty: scans > 0,
    );
  }).toList();

  final weekRevRows = revRows30
      .where((r) => !r.exitedAt.toLocal().isBefore(weekStart))
      .toList();

  final todayTx = weekRevRows
      .where((r) => !r.exitedAt.toLocal().isBefore(todayStart))
      .map(
        (r) => AdminRevenueTransaction(
          id: r.logId,
          exitedAtLabel: _fmtDateTime(r.exitedAt),
          plateNumber: r.plateNumber,
          stnkName: r.stnkName,
          durationLabel: '-',
          gateOfficerLabel: r.officerName,
          feeIdr: r.feeIdr,
        ),
      )
      .toList();

  final weekDayCounts = <DateTime, int>{};
  for (var i = 0; i < 7; i++) {
    final d = todayStart.subtract(Duration(days: i));
    weekDayCounts[d] = 0;
  }
  for (final r in weekRevRows) {
    final local = r.exitedAt.toLocal();
    final key = DateTime(local.year, local.month, local.day);
    if (weekDayCounts.containsKey(key)) {
      weekDayCounts[key] = weekDayCounts[key]! + 1;
    }
  }
  final weekSummaries = weekDayCounts.entries.map((e) {
    return AdminRevenueDaySummary(
      dateLabel:
          '${_dayShort(e.key.weekday)}, ${e.key.day.toString().padLeft(2, '0')}/${e.key.month.toString().padLeft(2, '0')}/${e.key.year}',
      completedCount: e.value,
      flatFeeIdr: revSummary.flatFeeIdr,
      isHighlight: e.value > 0 && e.key == todayStart,
    );
  }).toList();

  final todayLogs =
      logs.where((l) => !l.createdAt.toLocal().isBefore(todayStart)).toList();
  final dailyFullCsv = CsvExporter.buildParkingLogsCsv(
    logs: todayLogs,
    stnkByVehicleId: stnkByVehicleId,
    officerById: officerNamesById,
  );
  final dailyPreviewCsv = CsvExporter.buildParkingLogsCsv(
    logs: todayLogs.take(10).toList(),
    stnkByVehicleId: stnkByVehicleId,
    officerById: officerNamesById,
  );
  final weeklyFullCsv = CsvExporter.buildRevenueRecordsCsv(weekRevRows);
  final weeklyPreviewCsv =
      CsvExporter.buildRevenueRecordsCsv(weekRevRows.take(10).toList());
  final monthlyFullCsv = CsvExporter.buildRevenueRecordsCsv(revRows30);
  final monthlyPreviewCsv =
      CsvExporter.buildRevenueRecordsCsv(revRows30.take(10).toList());

  final todayPct =
      vehicles.isEmpty ? 0 : ((parkedNow / vehicles.length) * 100).round();

  return AdminPanelViewData(
    adminName: (currentProfile?.name.isNotEmpty ?? false)
        ? currentProfile!.name
        : AppStrings.adminFooterName,
    adminSubtitle: AppStrings.adminFooterSubtitle,
    adminInitials: initialsFromName(
      (currentProfile?.name.isNotEmpty ?? false)
          ? currentProfile!.name
          : 'AD',
    ),
    dashboard: AdminDashboardData(
      dateLabel:
          '${now.day.toString().padLeft(2, '0')}/${now.month.toString().padLeft(2, '0')}/${now.year}',
      totalVehicles: vehicles.length,
      totalVehiclesDelta: '${vehicles.where((v) => v.qrActive).length} QR aktif',
      parkedNow: parkedNow,
      parkedCapacityNote: '$todayPct% dari total motor',
      revenueTodayIdr: revSummary.todayRevenueIdr,
      revenueTodayNote:
          '${revSummary.todayCount} selesai × ${formatIdr(revSummary.flatFeeIdr)}',
      rejectedCount: 0,
      rejectedDelta: 'Dari RPC scan_vehicle',
      outsideCount: outsideCount,
      capacityTotal: vehicles.isEmpty ? 100 : (vehicles.length * 2),
      trafficDays: trafficDays,
      peakLabel: peakDate == null
          ? 'Puncak: -'
          : 'Puncak: ${_dayShort(peakDate!.weekday)} ($maxDayCount)',
      recentActivities: logRows.take(10).toList(),
    ),
    vehicles: vehicleRows,
    users: userRows,
    totalUsersCount: ownerProfiles.length,
    officers: officerRows,
    logs: logRows,
    revenue: AdminRevenueData(
      flatFeeIdr: revSummary.flatFeeIdr,
      todayCount: revSummary.todayCount,
      todayRevenueIdr: revSummary.todayRevenueIdr,
      weekCount: revSummary.weekCount,
      weekRevenueIdr: revSummary.weekRevenueIdr,
      monthCount: revSummary.monthCount,
      monthRevenueIdr: revSummary.monthRevenueIdr,
      todayTransactions: todayTx,
      weekSummaries: weekSummaries,
    ),
    csvOptions: <AdminCsvPeriodOption>[
      AdminCsvPeriodOption(
        id: 'daily',
        title: 'Laporan Harian',
        subtitle:
            '${revSummary.todayCount} motor selesai · ${formatIdr(revSummary.todayRevenueIdr)}',
        fileName: 'qparkir-pendapatan-harian.csv',
        exitedCount: revSummary.todayCount,
        totalRevenueIdr: revSummary.todayRevenueIdr,
        anomalyCount: 0,
        estimatedSizeLabel:
            'Ukuran: ${(dailyFullCsv.length / 1024).toStringAsFixed(1)} KB',
        previewCsv: dailyPreviewCsv,
        fullCsv: dailyFullCsv,
      ),
      AdminCsvPeriodOption(
        id: 'weekly',
        title: 'Laporan 7 Hari Terakhir',
        subtitle:
            '${revSummary.weekCount} motor selesai · ${formatIdr(revSummary.weekRevenueIdr)}',
        fileName: 'qparkir-pendapatan-7hari.csv',
        exitedCount: revSummary.weekCount,
        totalRevenueIdr: revSummary.weekRevenueIdr,
        anomalyCount: 0,
        estimatedSizeLabel:
            'Ukuran: ${(weeklyFullCsv.length / 1024).toStringAsFixed(1)} KB',
        previewCsv: weeklyPreviewCsv,
        fullCsv: weeklyFullCsv,
      ),
      AdminCsvPeriodOption(
        id: 'monthly',
        title: 'Rekap Bulanan',
        subtitle:
            '${revSummary.monthCount} motor selesai · ${formatIdr(revSummary.monthRevenueIdr)}',
        fileName: 'qparkir-pendapatan-bulanan.csv',
        exitedCount: revSummary.monthCount,
        totalRevenueIdr: revSummary.monthRevenueIdr,
        anomalyCount: 0,
        estimatedSizeLabel:
            'Ukuran: ${(monthlyFullCsv.length / 1024).toStringAsFixed(1)} KB',
        previewCsv: monthlyPreviewCsv,
        fullCsv: monthlyFullCsv,
      ),
    ],
  );
});

/// Halaman Panel Admin Web terhubung ke Supabase, RPC `admin_revenue_*`, & ekspor CSV nyata.
class AdminPanelPage extends ConsumerWidget {
  const AdminPanelPage({super.key});

  Future<void> _handleToggleQr(
    BuildContext context,
    WidgetRef ref,
    String vehicleId,
    bool nextActive,
  ) async {
    try {
      await ref
          .read(vehicleRepositoryProvider)
          .setQrActive(vehicleId: vehicleId, active: nextActive);
      ref.invalidate(adminPanelDataProvider);
    } on AppFailure catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(e.message)));
      }
    }
  }

  Future<void> _handleAddOfficer(
    BuildContext context,
    WidgetRef ref,
    NewOfficerFormData form,
  ) async {
    try {
      final users = await ref.read(authRepositoryProvider).fetchAllUsers();
      final match = users.where(
        (u) => (u.email ?? '').toLowerCase() == form.email.toLowerCase(),
      );
      if (match.isEmpty) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'Email ${form.email} belum terdaftar. Minta petugas mendaftar akun dulu.',
              ),
            ),
          );
        }
        return;
      }
      await ref.read(authRepositoryProvider).updateUserRole(
            userId: match.first.id,
            role: UserRole.officer,
          );
      ref.invalidate(adminPanelDataProvider);
    } on AppFailure catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(e.message)));
      }
    }
  }

  Future<void> _handleDownloadCsv(
    BuildContext context,
    AdminCsvPeriodOption opt,
  ) async {
    try {
      final bytes = Uint8List.fromList(utf8.encode(opt.exportCsv));
      await FileSaver.saveBytes(
        bytes: bytes,
        fileName: opt.fileName,
        mimeType: 'text/csv',
      );
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal mengunduh CSV: $e')),
        );
      }
    }
  }

  Future<void> _handleSignOut(BuildContext context, WidgetRef ref) async {
    await ref.read(authSessionProvider.notifier).signOut();
    if (context.mounted) context.go(AppRouter.login);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dataAsync = ref.watch(adminPanelDataProvider);

    return dataAsync.when(
      loading: () => const AdminShellScreen(isLoading: true),
      error: (err, _) => AdminShellScreen(
        errorMessage: err.toString(),
        onRetry: () => ref.invalidate(adminPanelDataProvider),
        onOpenScan: () => context.go(AppRouter.scan),
        onOpenUserHome: () => context.go(AppRouter.home),
        onSignOut: () => _handleSignOut(context, ref),
      ),
      data: (data) => AdminShellScreen(
        data: data,
        onToggleQrActive: (id, next) => _handleToggleQr(context, ref, id, next),
        onAddOfficer: (form) => _handleAddOfficer(context, ref, form),
        onDownloadCsv: (opt) => _handleDownloadCsv(context, opt),
        onOpenScan: () => context.go(AppRouter.scan),
        onOpenUserHome: () => context.go(AppRouter.home),
        onSignOut: () => _handleSignOut(context, ref),
      ),
    );
  }
}
