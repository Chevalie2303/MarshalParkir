import 'package:flutter_test/flutter_test.dart';
import 'package:qparkir/app/router.dart';
import 'package:qparkir/core/constants/user_role.dart';
import 'package:qparkir/core/errors/app_failure.dart';
import 'package:qparkir/core/errors/supabase_error_mapper.dart';
import 'package:qparkir/features/vehicles/data/vehicle_repository.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() {
  group('SupabaseErrorMapper', () {
    test('memetakan 23505 vehicles_plate_unique menjadi DuplicateFailure', () {
      const err = PostgrestException(
        message: 'duplicate key value violates unique constraint "vehicles_plate_unique"',
        code: '23505',
      );
      final mapped = SupabaseErrorMapper.map(err);
      expect(mapped, isA<DuplicateFailure>());
      expect(mapped.message, contains('Nomor polisi'));
    });

    test('memetakan 23505 vehicles_chassis_unique menjadi DuplicateFailure', () {
      const err = PostgrestException(
        message: 'duplicate key value violates unique constraint "vehicles_chassis_unique"',
        code: '23505',
      );
      final mapped = SupabaseErrorMapper.map(err);
      expect(mapped, isA<DuplicateFailure>());
      expect(mapped.message, contains('Nomor rangka'));
    });

    test('memetakan 42501 menjadi ForbiddenFailure', () {
      const err = PostgrestException(message: 'permission denied', code: '42501');
      expect(SupabaseErrorMapper.map(err), isA<ForbiddenFailure>());
    });
  });

  group('VehicleRepository normalization', () {
    test('normalisasi plat & nomor rangka', () {
      expect(VehicleRepository.normalizePlate('  b   1234  xyz '), 'B 1234 XYZ');
      expect(
        VehicleRepository.normalizeChassis('mh1-jm2110-nk123456'),
        'MH1JM2110NK123456',
      );
    });
  });

  group('RoleRouteGuard', () {
    test('mengalihkan user belum login ke /login', () {
      final redirect = RoleRouteGuard.evaluate(
        location: AppRouter.home,
        isAuthenticated: false,
      );
      expect(redirect, AppRouter.login);
    });

    test('melarang user biasa mengakses /admin dan /scan', () {
      expect(
        RoleRouteGuard.evaluate(
          location: AppRouter.admin,
          isAuthenticated: true,
          role: UserRole.user,
        ),
        AppRouter.home,
      );
      expect(
        RoleRouteGuard.evaluate(
          location: AppRouter.scan,
          isAuthenticated: true,
          role: UserRole.user,
        ),
        AppRouter.home,
      );
    });

    test('mengizinkan officer mengakses /scan namun tidak /admin atau /home/*', () {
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
          location: AppRouter.admin,
          isAuthenticated: true,
          role: UserRole.officer,
        ),
        AppRouter.scan,
      );
      expect(
        RoleRouteGuard.evaluate(
          location: AppRouter.home,
          isAuthenticated: true,
          role: UserRole.officer,
        ),
        AppRouter.scan,
      );
      expect(
        RoleRouteGuard.evaluate(
          location: AppRouter.registerVehicle,
          isAuthenticated: true,
          role: UserRole.officer,
        ),
        AppRouter.scan,
      );
    });

    test('mengizinkan admin mengakses /admin, /scan, dan /home', () {
      expect(
        RoleRouteGuard.evaluate(
          location: AppRouter.admin,
          isAuthenticated: true,
          role: UserRole.admin,
        ),
        isNull,
      );
      expect(
        RoleRouteGuard.evaluate(
          location: AppRouter.scan,
          isAuthenticated: true,
          role: UserRole.admin,
        ),
        isNull,
      );
      expect(
        RoleRouteGuard.evaluate(
          location: AppRouter.home,
          isAuthenticated: true,
          role: UserRole.admin,
        ),
        isNull,
      );
    });
  });
}
