import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qparkir/core/constants/app_strings.dart';
import 'package:qparkir/core/errors/app_failure.dart';
import 'package:qparkir/features/vehicle/domain/vehicle.dart';
import 'package:qparkir/features/vehicle/domain/vehicle_registration_input.dart';
import 'package:qparkir/features/vehicle/domain/vehicle_repository.dart';
import 'package:qparkir/features/vehicle/presentation/vehicle_registration_controller.dart';
import 'package:qparkir/features/vehicle/presentation/vehicle_registration_screen.dart';

class _StubVehicleRepository implements VehicleRepository {
  _StubVehicleRepository({this.errorToThrow});

  final AppFailure? errorToThrow;
  VehicleRegistrationInput? submitted;

  @override
  Future<Vehicle> registerVehicle(VehicleRegistrationInput input) async {
    submitted = input;
    if (errorToThrow != null) throw errorToThrow!;

    return Vehicle(
      id: 'veh-1',
      ownerId: 'user-1',
      plateNumber: input.plateNumber,
      stnkName: input.stnkName,
      chassisNumber: input.chassisNumber,
      qrToken: 'tok-acak-abc',
      createdAt: DateTime.utc(2026, 12, 23),
    );
  }

  @override
  Future<List<Vehicle>> getMyVehicles() async => const <Vehicle>[];

  @override
  Future<Vehicle> updateVehicle({
    required String id,
    required VehicleRegistrationInput input,
  }) async {
    throw UnimplementedError();
  }

  @override
  Future<void> deleteVehicle(String id) async {}
}

Widget _wrapScreen({
  required VehicleRepository repository,
  ValueChanged<Vehicle>? onRegistered,
}) {
  return ProviderScope(
    overrides: [vehicleRepositoryProvider.overrideWithValue(repository)],
    child: MaterialApp(
      home: VehicleRegistrationScreen(onRegistered: onRegistered),
    ),
  );
}

void main() {
  testWidgets('menampilkan error validasi saat form kosong disubmit', (
    tester,
  ) async {
    await tester.pumpWidget(_wrapScreen(repository: _StubVehicleRepository()));

    await tester.tap(find.byKey(const Key('vehicle_submit_button')));
    await tester.pump();

    expect(find.text(AppStrings.vehicleErrPlateRequired), findsOneWidget);
    expect(find.text(AppStrings.vehicleErrStnkRequired), findsOneWidget);
    expect(find.text(AppStrings.vehicleErrChassisRequired), findsOneWidget);
  });

  testWidgets('menampilkan preview normalisasi dan menyimpan motor', (
    tester,
  ) async {
    final repo = _StubVehicleRepository();
    Vehicle? callbackResult;

    await tester.pumpWidget(
      _wrapScreen(
        repository: repo,
        onRegistered: (vehicle) => callbackResult = vehicle,
      ),
    );

    await tester.enterText(
      find.byKey(const Key('vehicle_plate_field')),
      '  b  1234   xyz ',
    );
    await tester.pump();

    expect(
      find.text('${AppStrings.vehiclePlateNormalizedPrefix}B 1234 XYZ'),
      findsOneWidget,
    );

    await tester.enterText(
      find.byKey(const Key('vehicle_stnk_name_field')),
      '  Zakia Mustafidah ',
    );
    await tester.enterText(
      find.byKey(const Key('vehicle_chassis_field')),
      'mh1-jfz 110kk123456',
    );

    await tester.tap(find.byKey(const Key('vehicle_submit_button')));
    await tester.pumpAndSettle();

    expect(repo.submitted?.plateNumber, 'B 1234 XYZ');
    expect(repo.submitted?.stnkName, 'Zakia Mustafidah');
    expect(repo.submitted?.chassisNumber, 'MH1JFZ110KK123456');
    expect(callbackResult?.plateNumber, 'B 1234 XYZ');
    expect(find.text(AppStrings.vehicleRegisterSuccessTitle), findsOneWidget);
    expect(find.text('B 1234 XYZ'), findsOneWidget);
  });

  testWidgets('menampilkan pesan error saat nomor polisi sudah terdaftar', (
    tester,
  ) async {
    final repo = _StubVehicleRepository(
      errorToThrow: const DuplicateFailure(AppStrings.vehicleErrDuplicatePlate),
    );

    await tester.pumpWidget(_wrapScreen(repository: repo));

    await tester.enterText(
      find.byKey(const Key('vehicle_plate_field')),
      'B 1234 XYZ',
    );
    await tester.enterText(
      find.byKey(const Key('vehicle_stnk_name_field')),
      'Zakia',
    );
    await tester.enterText(
      find.byKey(const Key('vehicle_chassis_field')),
      'MH1JFZ110KK123456',
    );

    await tester.tap(find.byKey(const Key('vehicle_submit_button')));
    await tester.pumpAndSettle();

    expect(find.text(AppStrings.vehicleErrDuplicatePlate), findsOneWidget);
    expect(find.text(AppStrings.vehicleRegisterSuccessTitle), findsNothing);
  });
}
