import '../../features/logs/data/parking_log_repository.dart';

/// Utilitas ekspor CSV sesuai RFC-4180 dengan kolom wajib `fee_idr`.
class CsvExporter {
  const CsvExporter._();

  /// Bungkus sel CSV bila memuat koma, tanda kutip ganda, atau baris baru.
  static String escapeCell(Object? raw) {
    final value = (raw ?? '').toString();
    final needsQuote =
        value.contains(',') || value.contains('"') || value.contains('\n') || value.contains('\r');
    if (!needsQuote) return value;
    return '"${value.replaceAll('"', '""')}"';
  }

  static String _row(List<Object?> cells) => cells.map(escapeCell).join(',');

  /// Susun CSV riwayat log parkir (`fee_idr` bernilai 2000 saat `out`, 0 saat `in`).
  static String buildParkingLogsCsv({
    required List<ParkingLogRecord> logs,
    Map<String, String> stnkByVehicleId = const <String, String>{},
    Map<String, String> officerById = const <String, String>{},
  }) {
    final lines = <String>[
      _row(<String>[
        'timestamp',
        'plate_number',
        'stnk_name',
        'type',
        'fee_idr',
        'officer_name',
      ]),
      for (final log in logs)
        _row(<Object?>[
          log.createdAt.toIso8601String(),
          log.plateNumber,
          stnkByVehicleId[log.vehicleId] ?? '-',
          log.type,
          log.feeIdr,
          log.officerId != null ? (officerById[log.officerId!] ?? '-') : '-',
        ]),
    ];
    return lines.join('\n');
  }

  /// Susun CSV khusus rekap pendapatan selesai parkir Admin (`admin_revenue_records`).
  static String buildRevenueRecordsCsv(List<AdminRevenueRowRecord> rows) {
    final lines = <String>[
      _row(<String>[
        'exited_at',
        'plate_number',
        'stnk_name',
        'officer_name',
        'fee_idr',
      ]),
      for (final r in rows)
        _row(<Object?>[
          r.exitedAt.toIso8601String(),
          r.plateNumber,
          r.stnkName,
          r.officerName,
          r.feeIdr,
        ]),
    ];
    return lines.join('\n');
  }
}
