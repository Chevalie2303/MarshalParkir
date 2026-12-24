import 'package:flutter_test/flutter_test.dart';
import 'package:qparkir/core/utils/csv_exporter.dart';
import 'package:qparkir/features/logs/data/parking_log_repository.dart';

void main() {
  group('CsvExporter', () {
    test('escapeCell membungkus koma, kutip ganda, dan baris baru sesuai RFC-4180',
        () {
      expect(CsvExporter.escapeCell('B 1234 XYZ'), 'B 1234 XYZ');
      expect(CsvExporter.escapeCell('Budi, Santoso'), '"Budi, Santoso"');
      expect(CsvExporter.escapeCell('Helm "Full"'), '"Helm ""Full"""');
      expect(CsvExporter.escapeCell('Baris 1\nBaris 2'), '"Baris 1\nBaris 2"');
    });

    test('buildParkingLogsCsv menyertakan kolom fee_idr (0 masuk, 2000 keluar)',
        () {
      final logs = <ParkingLogRecord>[
        ParkingLogRecord(
          id: 'l-1',
          vehicleId: 'v-1',
          plateNumber: 'B 1234 XYZ',
          type: 'in',
          officerId: 'o-1',
          createdAt: DateTime.utc(2026, 12, 12, 9, 12),
          feeIdr: 0,
        ),
        ParkingLogRecord(
          id: 'l-2',
          vehicleId: 'v-1',
          plateNumber: 'B 1234 XYZ',
          type: 'out',
          officerId: 'o-1',
          createdAt: DateTime.utc(2026, 12, 12, 12, 0),
          feeIdr: 2000,
        ),
      ];

      final csv = CsvExporter.buildParkingLogsCsv(
        logs: logs,
        stnkByVehicleId: const <String, String>{'v-1': 'Ahmad, Fauzi'},
        officerById: const <String, String>{'o-1': 'Rizky Pratama'},
      );
      final lines = csv.split('\n');

      expect(
        lines.first,
        'timestamp,plate_number,stnk_name,type,fee_idr,officer_name',
      );
      expect(lines[1], contains(',"Ahmad, Fauzi",in,0,Rizky Pratama'));
      expect(lines[2], contains(',"Ahmad, Fauzi",out,2000,Rizky Pratama'));
    });

    test('buildRevenueRecordsCsv memformat baris admin_revenue_records', () {
      final rows = <AdminRevenueRowRecord>[
        AdminRevenueRowRecord(
          logId: 'r-1',
          exitedAt: DateTime.utc(2026, 12, 12, 10, 30),
          plateNumber: 'B 9876 ABC',
          stnkName: 'Siti Rahma',
          officerName: 'Andi Darmawan',
          feeIdr: 2000,
        ),
      ];

      final csv = CsvExporter.buildRevenueRecordsCsv(rows);
      final lines = csv.split('\n');
      expect(lines.first, 'exited_at,plate_number,stnk_name,officer_name,fee_idr');
      expect(lines[1], endsWith(',B 9876 ABC,Siti Rahma,Andi Darmawan,2000'));
    });
  });
}
