import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_strings.dart';
import '../../../core/widgets/widgets.dart';

/// Tujuh menu utama pada sidebar `Panel Admin Web`.
enum AdminSection {
  dashboard,
  vehicles,
  users,
  officers,
  logs,
  revenue,
  reports,
}

/// Format angka rupiah sederhana tanpa bergantung pada locale runtime.
String formatIdr(int amount) {
  final raw = amount.abs().toString();
  final buf = StringBuffer();
  for (var i = 0; i < raw.length; i++) {
    if (i > 0 && (raw.length - i) % 3 == 0) buf.write('.');
    buf.write(raw[i]);
  }
  return '${amount < 0 ? '-' : ''}Rp $buf';
}

/// Satu batang grafik arus kendaraan 7 hari pada `Admin/Dashboard`.
@immutable
class AdminTrafficDay {
  const AdminTrafficDay({
    required this.label,
    required this.count,
    this.isPeak = false,
  });

  final String label;
  final int count;
  final bool isPeak;
}

/// Data ringkasan halaman `Admin/Dashboard`.
@immutable
class AdminDashboardData {
  const AdminDashboardData({
    required this.dateLabel,
    required this.totalVehicles,
    required this.totalVehiclesDelta,
    required this.parkedNow,
    required this.parkedCapacityNote,
    required this.revenueTodayIdr,
    required this.revenueTodayNote,
    required this.rejectedCount,
    required this.rejectedDelta,
    required this.outsideCount,
    required this.capacityTotal,
    required this.trafficDays,
    required this.peakLabel,
    required this.recentActivities,
  });

  final String dateLabel;
  final int totalVehicles;
  final String totalVehiclesDelta;
  final int parkedNow;
  final String parkedCapacityNote;
  final int revenueTodayIdr;
  final String revenueTodayNote;
  final int rejectedCount;
  final String rejectedDelta;
  final int outsideCount;
  final int capacityTotal;
  final List<AdminTrafficDay> trafficDays;
  final String peakLabel;
  final List<AdminLogRow> recentActivities;
}

/// Lampiran foto barang bawaan yang ditampilkan di modal detail motor admin.
@immutable
class AdminBelongingAttachment {
  const AdminBelongingAttachment({
    required this.label,
    required this.sizeNote,
    this.signedUrl,
  });

  final String label;
  final String sizeNote;
  final String? signedUrl;
}

/// Satu baris pada tabel `Admin/Data Motor`.
@immutable
class AdminVehicleRow {
  const AdminVehicleRow({
    required this.id,
    required this.plateNumber,
    required this.stnkName,
    required this.ownerEmail,
    required this.vehicleModel,
    required this.chassisNumber,
    required this.qrToken,
    required this.insideNow,
    required this.qrActive,
    this.belongings = const <AdminBelongingAttachment>[],
  });

  final String id;
  final String plateNumber;
  final String stnkName;
  final String ownerEmail;
  final String vehicleModel;
  final String chassisNumber;
  final String qrToken;
  final bool insideNow;
  final bool qrActive;
  final List<AdminBelongingAttachment> belongings;

  AdminVehicleRow copyWith({bool? qrActive}) => AdminVehicleRow(
        id: id,
        plateNumber: plateNumber,
        stnkName: stnkName,
        ownerEmail: ownerEmail,
        vehicleModel: vehicleModel,
        chassisNumber: chassisNumber,
        qrToken: qrToken,
        insideNow: insideNow,
        qrActive: qrActive ?? this.qrActive,
        belongings: belongings,
      );
}

/// Satu baris pada tabel `Admin/Pengguna`.
@immutable
class AdminUserRow {
  const AdminUserRow({
    required this.id,
    required this.initials,
    required this.fullName,
    required this.email,
    required this.vehicleCount,
    required this.verified,
    required this.registeredDate,
  });

  final String id;
  final String initials;
  final String fullName;
  final String email;
  final int vehicleCount;
  final bool verified;
  final String registeredDate;
}

/// Data form penambahan petugas gerbang baru.
@immutable
class NewOfficerFormData {
  const NewOfficerFormData({
    required this.fullName,
    required this.email,
    required this.shiftLabel,
    required this.gateLabel,
  });

  final String fullName;
  final String email;
  final String shiftLabel;
  final String gateLabel;
}

/// Satu baris pada tabel `Admin/Petugas`.
@immutable
class AdminOfficerRow {
  const AdminOfficerRow({
    required this.id,
    required this.initials,
    required this.fullName,
    required this.email,
    required this.shiftLabel,
    required this.gateLabel,
    required this.scansToday,
    required this.onDuty,
  });

  final String id;
  final String initials;
  final String fullName;
  final String email;
  final String shiftLabel;
  final String gateLabel;
  final int scansToday;
  final bool onDuty;
}

/// Satu baris audit pada `Admin/Riwayat Log` dan tabel aktivitas dashboard.
@immutable
class AdminLogRow {
  const AdminLogRow({
    required this.id,
    required this.timestampLabel,
    required this.plateNumber,
    required this.stnkName,
    required this.typeLabel,
    required this.gateLabel,
    required this.officerName,
    required this.status,
    required this.statusLabel,
    required this.feeIdr,
  });

  final String id;
  final String timestampLabel;
  final String plateNumber;
  final String stnkName;
  final String typeLabel;
  final String gateLabel;
  final String officerName;
  final QParkirStatus status;
  final String statusLabel;
  final int feeIdr;
}

/// Satu baris transaksi keluar pada `Admin/Pendapatan` (Hari Ini).
@immutable
class AdminRevenueTransaction {
  const AdminRevenueTransaction({
    required this.id,
    required this.exitedAtLabel,
    required this.plateNumber,
    required this.stnkName,
    required this.durationLabel,
    required this.gateOfficerLabel,
    required this.feeIdr,
  });

  final String id;
  final String exitedAtLabel;
  final String plateNumber;
  final String stnkName;
  final String durationLabel;
  final String gateOfficerLabel;
  final int feeIdr;
}

/// Satu baris rekap harian pada `Admin/Pendapatan - 7 Hari`.
@immutable
class AdminRevenueDaySummary {
  const AdminRevenueDaySummary({
    required this.dateLabel,
    required this.completedCount,
    required this.flatFeeIdr,
    this.isHighlight = false,
  });

  final String dateLabel;
  final int completedCount;
  final int flatFeeIdr;
  final bool isHighlight;

  int get subtotalIdr => completedCount * flatFeeIdr;
}

/// Data lengkap untuk `Admin/Pendapatan`.
@immutable
class AdminRevenueData {
  const AdminRevenueData({
    required this.flatFeeIdr,
    required this.todayCount,
    required this.todayRevenueIdr,
    required this.weekCount,
    required this.weekRevenueIdr,
    required this.monthCount,
    required this.monthRevenueIdr,
    required this.todayTransactions,
    required this.weekSummaries,
  });

  final int flatFeeIdr;
  final int todayCount;
  final int todayRevenueIdr;
  final int weekCount;
  final int weekRevenueIdr;
  final int monthCount;
  final int monthRevenueIdr;
  final List<AdminRevenueTransaction> todayTransactions;
  final List<AdminRevenueDaySummary> weekSummaries;
}

/// Opsi periode ekspor pada `Admin/Laporan CSV`.
@immutable
class AdminCsvPeriodOption {
  const AdminCsvPeriodOption({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.fileName,
    required this.exitedCount,
    required this.totalRevenueIdr,
    required this.anomalyCount,
    required this.estimatedSizeLabel,
    required this.previewCsv,
    this.fullCsv,
  });

  final String id;
  final String title;
  final String subtitle;
  final String fileName;
  final int exitedCount;
  final int totalRevenueIdr;
  final int anomalyCount;
  final String estimatedSizeLabel;
  final String previewCsv;
  final String? fullCsv;

  /// Isi CSV lengkap untuk diunduh (fallback ke `previewCsv` bila tidak disetel).
  String get exportCsv => fullCsv ?? previewCsv;
}

/// Payload data lengkap seluruh layar `Panel Admin Web`.
@immutable
class AdminPanelViewData {
  const AdminPanelViewData({
    required this.dashboard,
    required this.vehicles,
    required this.users,
    required this.totalUsersCount,
    required this.officers,
    required this.logs,
    required this.revenue,
    required this.csvOptions,
    this.adminName = AppStrings.adminFooterName,
    this.adminSubtitle = AppStrings.adminFooterSubtitle,
    this.adminInitials = 'AD',
  });

  final AdminDashboardData dashboard;
  final List<AdminVehicleRow> vehicles;
  final List<AdminUserRow> users;
  final int totalUsersCount;
  final List<AdminOfficerRow> officers;
  final List<AdminLogRow> logs;
  final AdminRevenueData revenue;
  final List<AdminCsvPeriodOption> csvOptions;
  final String adminName;
  final String adminSubtitle;
  final String adminInitials;

  /// Data contoh sesuai angka pada `designs/exports/10..18*.png`.
  factory AdminPanelViewData.demo() {
    const recent = <AdminLogRow>[
      AdminLogRow(
        id: 'l-1',
        timestampLabel: '12 Des · 09:12',
        plateNumber: 'B 1234 XYZ',
        stnkName: 'Ahmad Fauzi',
        typeLabel: 'Masuk',
        gateLabel: 'Gerbang Utama',
        officerName: 'Rizky',
        status: QParkirStatus.allowed,
        statusLabel: 'Diizinkan',
        feeIdr: 0,
      ),
      AdminLogRow(
        id: 'l-2',
        timestampLabel: '12 Des · 09:05',
        plateNumber: 'B 1122 TUV',
        stnkName: 'Dewi Lestari',
        typeLabel: 'Keluar',
        gateLabel: 'Gerbang Utama',
        officerName: 'Rizky',
        status: QParkirStatus.allowed,
        statusLabel: 'Selesai Keluar',
        feeIdr: 2000,
      ),
      AdminLogRow(
        id: 'l-3',
        timestampLabel: '12 Des · 08:58',
        plateNumber: 'B 9999 ZZZ',
        stnkName: 'Tidak dikenal',
        typeLabel: 'Scan',
        gateLabel: 'Gerbang Utama',
        officerName: 'Rizky',
        status: QParkirStatus.rejected,
        statusLabel: 'Ditolak',
        feeIdr: 0,
      ),
      AdminLogRow(
        id: 'l-4',
        timestampLabel: '12 Des · 08:47',
        plateNumber: 'B 4455 QRS',
        stnkName: 'Budi Santoso',
        typeLabel: 'Scan',
        gateLabel: 'Gerbang Belakang',
        officerName: 'Andi',
        status: QParkirStatus.alreadyInside,
        statusLabel: 'Sudah di dalam',
        feeIdr: 0,
      ),
      AdminLogRow(
        id: 'l-5',
        timestampLabel: '12 Des · 08:31',
        plateNumber: 'B 9876 ABC',
        stnkName: 'Siti Rahma',
        typeLabel: 'Keluar',
        gateLabel: 'Gerbang Utama',
        officerName: 'Rizky',
        status: QParkirStatus.allowed,
        statusLabel: 'Selesai Keluar',
        feeIdr: 2000,
      ),
      AdminLogRow(
        id: 'l-6',
        timestampLabel: '11 Des · 19:20',
        plateNumber: 'B 7711 KLM',
        stnkName: 'Token Nonaktif',
        typeLabel: 'Scan',
        gateLabel: 'Gerbang Belakang',
        officerName: 'Andi',
        status: QParkirStatus.rejected,
        statusLabel: 'Ditolak',
        feeIdr: 0,
      ),
      AdminLogRow(
        id: 'l-7',
        timestampLabel: '11 Des · 18:10',
        plateNumber: 'B 5502 PQR',
        stnkName: 'Tidak dikenal',
        typeLabel: 'Scan',
        gateLabel: 'Gerbang Utama',
        officerName: 'Hendra',
        status: QParkirStatus.rejected,
        statusLabel: 'Ditolak',
        feeIdr: 0,
      ),
    ];

    return const AdminPanelViewData(
      dashboard: AdminDashboardData(
        dateLabel: '12 Desember 2026',
        totalVehicles: 128,
        totalVehiclesDelta: '+6 hari ini',
        parkedNow: 82,
        parkedCapacityNote: '64% kapasitas',
        revenueTodayIdr: 168000,
        revenueTodayNote: '84 selesai × Rp 2.000',
        rejectedCount: 7,
        rejectedDelta: '-3 vs kemarin',
        outsideCount: 46,
        capacityTotal: 192,
        peakLabel: 'Puncak: Jumat (142)',
        trafficDays: <AdminTrafficDay>[
          AdminTrafficDay(label: 'Sen', count: 74),
          AdminTrafficDay(label: 'Sel', count: 98),
          AdminTrafficDay(label: 'Rab', count: 122),
          AdminTrafficDay(label: 'Kam', count: 108),
          AdminTrafficDay(label: 'Jum', count: 142, isPeak: true),
          AdminTrafficDay(label: 'Sab', count: 96),
          AdminTrafficDay(label: 'Min', count: 128),
        ],
        recentActivities: recent,
      ),
      vehicles: <AdminVehicleRow>[
        AdminVehicleRow(
          id: 'v-1',
          plateNumber: 'B 1234 XYZ',
          stnkName: 'Ahmad Fauzi',
          ownerEmail: 'ahmad@email.com',
          vehicleModel: 'Honda Vario 160 (Hitam Matte)',
          chassisNumber: 'MH1JM2110NK123456',
          qrToken: 'QP-7F2A-91C3',
          insideNow: true,
          qrActive: true,
          belongings: <AdminBelongingAttachment>[
            AdminBelongingAttachment(
              label: 'Helm Fullface',
              sizeNote: '420 KB · Terverifikasi',
            ),
            AdminBelongingAttachment(
              label: 'Jaket Riding',
              sizeNote: '380 KB · Terverifikasi',
            ),
          ],
        ),
        AdminVehicleRow(
          id: 'v-2',
          plateNumber: 'B 9876 ABC',
          stnkName: 'Siti Rahma',
          ownerEmail: 'siti.rahma@email.com',
          vehicleModel: 'Yamaha NMAX 155 (Putih)',
          chassisNumber: 'MH3SG5620PK882104',
          qrToken: 'QP-3C8B-40E9',
          insideNow: false,
          qrActive: true,
        ),
        AdminVehicleRow(
          id: 'v-3',
          plateNumber: 'B 4455 QRS',
          stnkName: 'Budi Santoso',
          ownerEmail: 'budi.santoso@email.com',
          vehicleModel: 'Honda Beat Street',
          chassisNumber: 'MH1KF4119MK330912',
          qrToken: 'QP-8A1D-55B2',
          insideNow: true,
          qrActive: true,
        ),
        AdminVehicleRow(
          id: 'v-4',
          plateNumber: 'B 1122 TUV',
          stnkName: 'Dewi Lestari',
          ownerEmail: 'dewi.lestari@email.com',
          vehicleModel: 'Yamaha Aerox 155',
          chassisNumber: 'MH3SE8810NK441209',
          qrToken: 'QP-2K9F-77C1',
          insideNow: true,
          qrActive: true,
        ),
        AdminVehicleRow(
          id: 'v-5',
          plateNumber: 'B 9999 ZZZ',
          stnkName: 'Rendra Wijaya',
          ownerEmail: 'rendra@email.com',
          vehicleModel: 'Honda PCX 160',
          chassisNumber: 'MH1JM1002LK772310',
          qrToken: 'QP-6L4P-11A8',
          insideNow: false,
          qrActive: false,
        ),
        AdminVehicleRow(
          id: 'v-6',
          plateNumber: 'B 7711 KLM',
          stnkName: 'Farhan Hakim',
          ownerEmail: 'farhan@email.com',
          vehicleModel: 'Yamaha Fazzio',
          chassisNumber: 'MH3SG1109MK991021',
          qrToken: 'QP-5D3N-80E4',
          insideNow: false,
          qrActive: false,
        ),
        AdminVehicleRow(
          id: 'v-7',
          plateNumber: 'B 5502 PQR',
          stnkName: 'Nadia Putri',
          ownerEmail: 'nadia@email.com',
          vehicleModel: 'Honda Scoopy',
          chassisNumber: 'MH1KF9920PK120944',
          qrToken: 'QP-9M2R-64B7',
          insideNow: false,
          qrActive: false,
        ),
      ],
      totalUsersCount: 94,
      users: <AdminUserRow>[
        AdminUserRow(
          id: 'u-1',
          initials: 'AF',
          fullName: 'Ahmad Fauzi',
          email: 'ahmad@email.com',
          vehicleCount: 2,
          verified: true,
          registeredDate: '12 Nov 2026',
        ),
        AdminUserRow(
          id: 'u-2',
          initials: 'SR',
          fullName: 'Siti Rahma',
          email: 'siti.rahma@email.com',
          vehicleCount: 1,
          verified: true,
          registeredDate: '14 Nov 2026',
        ),
        AdminUserRow(
          id: 'u-3',
          initials: 'BS',
          fullName: 'Budi Santoso',
          email: 'budi.santoso@email.com',
          vehicleCount: 1,
          verified: true,
          registeredDate: '19 Nov 2026',
        ),
        AdminUserRow(
          id: 'u-4',
          initials: 'DL',
          fullName: 'Dewi Lestari',
          email: 'dewi.lestari@email.com',
          vehicleCount: 1,
          verified: true,
          registeredDate: '24 Nov 2026',
        ),
        AdminUserRow(
          id: 'u-5',
          initials: 'RW',
          fullName: 'Rendra Wijaya',
          email: 'rendra@email.com',
          vehicleCount: 1,
          verified: true,
          registeredDate: '02 Des 2026',
        ),
        AdminUserRow(
          id: 'u-6',
          initials: 'FH',
          fullName: 'Farhan Hakim',
          email: 'farhan@email.com',
          vehicleCount: 1,
          verified: true,
          registeredDate: '05 Des 2026',
        ),
      ],
      officers: <AdminOfficerRow>[
        AdminOfficerRow(
          id: 'o-1',
          initials: 'RP',
          fullName: 'Rizky Pratama',
          email: 'rizky.petugas@qparkir.id',
          shiftLabel: 'Shift Pagi (07:00–15:00)',
          gateLabel: 'Gerbang Utama',
          scansToday: 64,
          onDuty: true,
        ),
        AdminOfficerRow(
          id: 'o-2',
          initials: 'AD',
          fullName: 'Andi Darmawan',
          email: 'andi.petugas@qparkir.id',
          shiftLabel: 'Shift Pagi (07:00–15:00)',
          gateLabel: 'Gerbang Belakang',
          scansToday: 32,
          onDuty: true,
        ),
        AdminOfficerRow(
          id: 'o-3',
          initials: 'HN',
          fullName: 'Hendra Nugroho',
          email: 'hendra.p@qparkir.id',
          shiftLabel: 'Shift Sore (15:00–23:00)',
          gateLabel: 'Gerbang Utama',
          scansToday: 0,
          onDuty: false,
        ),
        AdminOfficerRow(
          id: 'o-4',
          initials: 'MR',
          fullName: 'M. Ridwan',
          email: 'ridwan.p@qparkir.id',
          shiftLabel: 'Shift Sore (15:00–23:00)',
          gateLabel: 'Gerbang Belakang',
          scansToday: 0,
          onDuty: false,
        ),
      ],
      logs: recent,
      revenue: AdminRevenueData(
        flatFeeIdr: 2000,
        todayCount: 84,
        todayRevenueIdr: 168000,
        weekCount: 756,
        weekRevenueIdr: 1512000,
        monthCount: 2410,
        monthRevenueIdr: 4820000,
        todayTransactions: <AdminRevenueTransaction>[
          AdminRevenueTransaction(
            id: 'r-1',
            exitedAtLabel: '12 Des · 17:40',
            plateNumber: 'B 9876 ABC',
            stnkName: 'Siti Rahma',
            durationLabel: '4 jam 05 mnt',
            gateOfficerLabel: 'Gerbang Utama · Rizky',
            feeIdr: 2000,
          ),
          AdminRevenueTransaction(
            id: 'r-2',
            exitedAtLabel: '12 Des · 16:52',
            plateNumber: 'B 1122 TUV',
            stnkName: 'Dewi Lestari',
            durationLabel: '3 jam 18 mnt',
            gateOfficerLabel: 'Gerbang Utama · Rizky',
            feeIdr: 2000,
          ),
          AdminRevenueTransaction(
            id: 'r-3',
            exitedAtLabel: '12 Des · 15:20',
            plateNumber: 'B 4455 QRS',
            stnkName: 'Budi Santoso',
            durationLabel: '2 jam 40 mnt',
            gateOfficerLabel: 'Gerbang Belakang · Andi',
            feeIdr: 2000,
          ),
          AdminRevenueTransaction(
            id: 'r-4',
            exitedAtLabel: '12 Des · 14:15',
            plateNumber: 'B 1234 XYZ',
            stnkName: 'Ahmad Fauzi',
            durationLabel: '5 jam 03 mnt',
            gateOfficerLabel: 'Gerbang Utama · Rizky',
            feeIdr: 2000,
          ),
        ],
        weekSummaries: <AdminRevenueDaySummary>[
          AdminRevenueDaySummary(
            dateLabel: 'Sabtu, 12 Des 2026 (Hari Ini)',
            completedCount: 84,
            flatFeeIdr: 2000,
          ),
          AdminRevenueDaySummary(
            dateLabel: 'Jumat, 11 Des 2026',
            completedCount: 142,
            flatFeeIdr: 2000,
            isHighlight: true,
          ),
          AdminRevenueDaySummary(
            dateLabel: 'Kamis, 10 Des 2026',
            completedCount: 108,
            flatFeeIdr: 2000,
          ),
          AdminRevenueDaySummary(
            dateLabel: 'Rabu, 09 Des 2026',
            completedCount: 122,
            flatFeeIdr: 2000,
          ),
          AdminRevenueDaySummary(
            dateLabel: 'Selasa, 08 Des 2026',
            completedCount: 98,
            flatFeeIdr: 2000,
          ),
          AdminRevenueDaySummary(
            dateLabel: 'Senin, 07 Des 2026',
            completedCount: 74,
            flatFeeIdr: 2000,
          ),
          AdminRevenueDaySummary(
            dateLabel: 'Minggu, 06 Des 2026',
            completedCount: 128,
            flatFeeIdr: 2000,
          ),
        ],
      ),
      csvOptions: <AdminCsvPeriodOption>[
        AdminCsvPeriodOption(
          id: 'daily',
          title: 'Laporan Harian',
          subtitle: '84 motor selesai · Rp 168.000',
          fileName: 'qparkir-pendapatan-harian-2026-12-12.csv',
          exitedCount: 84,
          totalRevenueIdr: 168000,
          anomalyCount: 2,
          estimatedSizeLabel: 'Estimasi ukuran file: 24 KB',
          previewCsv: 'timestamp,plate_number,stnk_name,gate,type,fee_idr,officer_name\n'
              '2026-12-12T09:12:04+07:00,B 1234 XYZ,Ahmad Fauzi,Gerbang Utama,in,0,Rizky Pratama\n'
              '2026-12-12T09:05:19+07:00,B 1122 TUV,Dewi Lestari,Gerbang Utama,out,2000,Rizky Pratama',
        ),
        AdminCsvPeriodOption(
          id: 'weekly',
          title: 'Laporan 7 Hari Terakhir',
          subtitle: '756 motor selesai · Rp 1.512.000',
          fileName: 'qparkir-pendapatan-2026-12-12.csv',
          exitedCount: 756,
          totalRevenueIdr: 1512000,
          anomalyCount: 12,
          estimatedSizeLabel: 'Estimasi ukuran file: 148 KB',
          previewCsv: 'timestamp,plate_number,stnk_name,gate,type,fee_idr,officer_name\n'
              '2026-12-12T09:12:04+07:00,B 1234 XYZ,Ahmad Fauzi,Gerbang Utama,in,0,Rizky Pratama\n'
              '2026-12-12T09:05:19+07:00,B 1122 TUV,Dewi Lestari,Gerbang Utama,out,2000,Rizky Pratama\n'
              '2026-12-12T08:47:11+07:00,B 4455 QRS,Budi Santoso,Gerbang Belakang,out,2000,Andi Darmawan\n'
              '2026-12-12T08:31:55+07:00,B 9876 ABC,Siti Rahma,Gerbang Utama,out,2000,Rizky Pratama\n'
              '2026-12-12T08:15:10+07:00,B 3310 DFG,Rian Saputra,Gerbang Belakang,out,2000,Andi Darmawan',
        ),
        AdminCsvPeriodOption(
          id: 'monthly',
          title: 'Rekap Bulanan',
          subtitle: '2.410 motor selesai · Rp 4.820.000',
          fileName: 'qparkir-pendapatan-bulanan-2026-12.csv',
          exitedCount: 2410,
          totalRevenueIdr: 4820000,
          anomalyCount: 29,
          estimatedSizeLabel: 'Estimasi ukuran file: 492 KB',
          previewCsv: 'timestamp,plate_number,stnk_name,gate,type,fee_idr,officer_name\n'
              '2026-12-12T09:05:19+07:00,B 1122 TUV,Dewi Lestari,Gerbang Utama,out,2000,Rizky Pratama\n'
              '2026-12-11T17:40:00+07:00,B 9876 ABC,Siti Rahma,Gerbang Utama,out,2000,Rizky Pratama',
        ),
      ],
    );
  }
}
