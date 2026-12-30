import 'package:flutter_test/flutter_test.dart';
import 'package:qparkir/app/router.dart';
import 'package:qparkir/core/constants/user_role.dart';
import 'package:qparkir/features/logs/data/parking_log_repository.dart';

void main() {
  group('RoleRouteGuard matriks lengkap', () {
    test('pengguna belum login diarahkan ke /login dari route terlindungi', () {
      for (final path in const <String>[
        AppRouter.home,
        AppRouter.registerVehicle,
        AppRouter.scan,
        AppRouter.history,
        AppRouter.admin,
      ]) {
        expect(
          RoleRouteGuard.evaluate(location: path, isAuthenticated: false),
          AppRouter.login,
        );
      }
      expect(
        RoleRouteGuard.evaluate(
          location: AppRouter.login,
          isAuthenticated: false,
        ),
        isNull,
      );
      expect(
        RoleRouteGuard.evaluate(
          location: AppRouter.register,
          isAuthenticated: false,
        ),
        isNull,
      );
    });

    test('user diarahkan ke /home saat membuka /login, /scan, atau /admin', () {
      for (final path in const <String>[
        AppRouter.splash,
        AppRouter.login,
        AppRouter.register,
        AppRouter.scan,
        AppRouter.admin,
      ]) {
        expect(
          RoleRouteGuard.evaluate(
            location: path,
            isAuthenticated: true,
            role: UserRole.user,
          ),
          AppRouter.home,
        );
      }
      expect(
        RoleRouteGuard.evaluate(
          location: AppRouter.home,
          isAuthenticated: true,
          role: UserRole.user,
        ),
        isNull,
      );
      expect(
        RoleRouteGuard.evaluate(
          location: AppRouter.history,
          isAuthenticated: true,
          role: UserRole.user,
        ),
        isNull,
      );
    });

    test('officer boleh /scan & /history namun diarahkan dari /admin dan /home/*', () {
      expect(
        RoleRouteGuard.evaluate(
          location: AppRouter.scan,
          isAuthenticated: true,
          role: UserRole.officer,
        ),
        isNull,
      );
      expect(
        RoleRouteGuard.evaluate(
          location: AppRouter.history,
          isAuthenticated: true,
          role: UserRole.officer,
        ),
        isNull,
      );
      for (final blocked in const <String>[
        AppRouter.admin,
        AppRouter.home,
        AppRouter.registerVehicle,
        '/home/vehicle/v-1',
      ]) {
        expect(
          RoleRouteGuard.evaluate(
            location: blocked,
            isAuthenticated: true,
            role: UserRole.officer,
          ),
          AppRouter.scan,
        );
      }
    });

    test('admin boleh mengakses /admin, /scan, /home, dan /history', () {
      for (final path in const <String>[
        AppRouter.admin,
        AppRouter.scan,
        AppRouter.home,
        AppRouter.history,
      ]) {
        expect(
          RoleRouteGuard.evaluate(
            location: path,
            isAuthenticated: true,
            role: UserRole.admin,
          ),
          isNull,
        );
      }
      expect(
        RoleRouteGuard.evaluate(
          location: AppRouter.splash,
          isAuthenticated: true,
          role: UserRole.admin,
        ),
        AppRouter.admin,
      );
    });
  });

  group('Model parsing fee_idr & admin revenue', () {
    test('ParkingLogRecord.fromJson membaca fee_idr dengan default 0', () {
      final entry = ParkingLogRecord.fromJson(<String, dynamic>{
        'id': 'log-1',
        'vehicle_id': 'v-1',
        'plate_number': 'B 1234 XYZ',
        'type': 'in',
        'officer_id': null,
        'created_at': '2026-12-12T09:12:00Z',
      });
      final exit = ParkingLogRecord.fromJson(<String, dynamic>{
        'id': 'log-2',
        'vehicle_id': 'v-1',
        'plate_number': 'B 1234 XYZ',
        'type': 'out',
        'officer_id': 'off-1',
        'fee_idr': 2000,
        'created_at': '2026-12-12T12:00:00Z',
      });
      expect(entry.feeIdr, 0);
      expect(exit.feeIdr, 2000);
    });

    test('AdminRevenueSummaryRecord.fromJson membaca seluruh rekap', () {
      final summary = AdminRevenueSummaryRecord.fromJson(<String, dynamic>{
        'flat_fee_idr': 2000,
        'today_count': 84,
        'today_revenue_idr': 168000,
        'week_count': 756,
        'week_revenue_idr': 1512000,
        'month_count': 2410,
        'month_revenue_idr': 4820000,
      });
      expect(summary.flatFeeIdr, 2000);
      expect(summary.todayCount, 84);
      expect(summary.todayRevenueIdr, 168000);
      expect(summary.weekCount, 756);
      expect(summary.weekRevenueIdr, 1512000);
      expect(summary.monthCount, 2410);
      expect(summary.monthRevenueIdr, 4820000);
    });
  });
}
