import 'package:flutter_test/flutter_test.dart';
import 'package:qparkir/features/logs/data/parking_log_repository.dart';
import 'package:qparkir/features/vehicles/data/vehicle_repository.dart';

void main() {
  group('Backend model serialization', () {
    test('VehicleRecord.fromJson memetakan seluruh field kendaraan', () {
      final json = {
        'id': 'veh-1',
        'owner_id': 'usr-1',
        'plate_number': 'B 1234 XYZ',
        'stnk_name': 'Ahmad Fauzi',
        'chassis_number': 'MH1JM2110NK123456',
        'qr_token': 'a1b2c3d4',
        'qr_active': true,
        'inside_now': true,
        'created_at': '2026-12-20T09:00:00Z',
      };

      final v = VehicleRecord.fromJson(json);
      expect(v.id, 'veh-1');
      expect(v.plateNumber, 'B 1234 XYZ');
      expect(v.qrActive, isTrue);
      expect(v.insideNow, isTrue);
    });

    test('BelongingPhotoRecord.fromJson menyimpan path & signedUrl', () {
      final json = {
        'id': 'ph-1',
        'vehicle_id': 'veh-1',
        'storage_path': 'veh-1/helm.jpg',
        'created_at': '2026-12-20T09:05:00Z',
      };

      final p = BelongingPhotoRecord.fromJson(
        json,
        signedUrl: 'https://example.supabase.co/storage/v1/object/sign/belongings/veh-1/helm.jpg',
      );
      expect(p.storagePath, 'veh-1/helm.jpg');
      expect(p.signedUrl, contains('sign/belongings'));
    });

    test('ParkingLogRecord.fromJson memetakan log masuk/keluar', () {
      final json = {
        'id': 'log-1',
        'vehicle_id': 'veh-1',
        'plate_number': 'B 1234 XYZ',
        'type': 'out',
        'officer_id': 'off-1',
        'created_at': '2026-12-20T12:15:00Z',
        'notes': 'Keluar normal',
      };

      final log = ParkingLogRecord.fromJson(json);
      expect(log.id, 'log-1');
      expect(log.type, 'out');
      expect(log.officerId, 'off-1');
      expect(log.notes, 'Keluar normal');
    });
  });
}
