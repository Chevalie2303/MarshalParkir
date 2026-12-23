import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qparkir/core/constants/app_strings.dart';
import 'package:qparkir/core/errors/app_failure.dart';
import 'package:qparkir/features/vehicle/domain/vehicle.dart';
import 'package:qparkir/features/vehicle/domain/vehicle_registration_input.dart';
import 'package:qparkir/features/vehicle/domain/vehicle_repository.dart';
import 'package:qparkir/features/vehicle/presentation/vehicle_list_screen.dart';
import 'package:qparkir/features/vehicle/presentation/vehicle_registration_controller.dart';

class _StubListVehicleRepository implements VehicleRepository {
  _StubListVehicleRepository({
    List<Vehicle>? initial,
    this.fetchError,
    this.updateError,
  }) : items = List<Vehicle>.from(initial ?? const <Vehicle>[]);

  final List<Vehicle> items;
  AppFailure? fetchError;
  AppFailure? updateError;

  @override
  Future<Vehicle> registerVehicle(VehicleRegistrationInput input) async {
    throw UnimplementedError();
  }

  @override
  Future<List<Vehicle>> getMyVehicles() async {
    if (fetchError != null) throw fetchError!;
    return List<Vehicle>.of(items);
  }

  @override
  Future<Vehicle> updateVehicle({
    required String id,
    required VehicleRegistrationInput input,
  }) async {
    if (updateError != null) throw updateError!;
    final index = items.indexWhere((item) => item.id == id);
    final updated = items[index].copyWith(
      plateNumber: input.plateNumber,
      stnkName: input.stnkName,
      chassisNumber: input.chassisNumber,
    );
    items[index] = updated;
    return updated;
  }

  @override
  Future<void> deleteVehicle(String id) async {
    items.removeWhere((item) => item.id == id);
  }
}

Vehicle _sampleVehicle({
  String id = 'veh-1',
  String plate = 'B 1234 XYZ',
  String stnkName = 'Zakia',
  bool insideNow = false,
  bool qrActive = true,
}) {
  return Vehicle(
    id: id,
    ownerId: 'user-1',
    plateNumber: plate,
    stnkName: stnkName,
    chassisNumber: 'MH1JFZ110KK123456',
    qrToken: 'tok-$id',
    insideNow: insideNow,
    qrActive: qrActive,
    createdAt: DateTime.utc(2026, 12, 23),
  );
}

Widget _wrapListScreen(VehicleRepository repository) {
  return ProviderScope(
    overrides: [vehicleRepositoryProvider.overrideWithValue(repository)],
    child: const MaterialApp(home: VehicleListScreen()),
  );
}

void main() {
  testWidgets('menampilkan state kosong saat belum ada motor', (tester) async {
    await tester.pumpWidget(_wrapListScreen(_StubListVehicleRepository()));
    await tester.pumpAndSettle();

    expect(find.text(AppStrings.vehicleListEmptyTitle), findsOneWidget);
  });

  testWidgets('menampilkan error state dan berhasil retry', (tester) async {
    final repo = _StubListVehicleRepository(
      initial: <Vehicle>[_sampleVehicle()],
      fetchError: const NetworkFailure(),
    );

    await tester.pumpWidget(_wrapListScreen(repo));
    await tester.pumpAndSettle();

    expect(find.text(const NetworkFailure().message), findsOneWidget);

    repo.fetchError = null;
    await tester.tap(find.byKey(const Key('vehicle_list_retry_button')));
    await tester.pumpAndSettle();

    expect(find.text('B 1234 XYZ'), findsOneWidget);
  });

  testWidgets('mengedit motor dengan normalisasi dan menutup dialog', (
    tester,
  ) async {
    final repo = _StubListVehicleRepository(
      initial: <Vehicle>[_sampleVehicle(insideNow: true)],
    );

    await tester.pumpWidget(_wrapListScreen(repo));
    await tester.pumpAndSettle();

    expect(find.text(AppStrings.vehicleStatusInside), findsOneWidget);
    expect(find.text(AppStrings.vehicleQrActive), findsOneWidget);

    await tester.tap(find.byKey(const Key('vehicle_edit_veh-1')));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const Key('vehicle_edit_plate_field')),
      '  d  9876  ab ',
    );
    await tester.tap(find.byKey(const Key('vehicle_edit_save_button')));
    await tester.pumpAndSettle();

    expect(find.text('D 9876 AB'), findsOneWidget);
    expect(find.text(AppStrings.vehicleUpdateSuccess), findsOneWidget);
  });

  testWidgets('menampilkan error duplikat saat edit tanpa menutup dialog', (
    tester,
  ) async {
    final repo = _StubListVehicleRepository(
      initial: <Vehicle>[_sampleVehicle()],
      updateError: const DuplicateFailure(AppStrings.vehicleErrDuplicatePlate),
    );

    await tester.pumpWidget(_wrapListScreen(repo));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('vehicle_edit_veh-1')));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('vehicle_edit_save_button')));
    await tester.pumpAndSettle();

    expect(find.text(AppStrings.vehicleErrDuplicatePlate), findsOneWidget);
    expect(find.text(AppStrings.vehicleEditDialogTitle), findsOneWidget);
  });

  testWidgets('menghapus motor setelah konfirmasi', (tester) async {
    final repo = _StubListVehicleRepository(
      initial: <Vehicle>[_sampleVehicle()],
    );

    await tester.pumpWidget(_wrapListScreen(repo));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('vehicle_delete_veh-1')));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('vehicle_delete_confirm_button')));
    await tester.pumpAndSettle();

    expect(find.text(AppStrings.vehicleListEmptyTitle), findsOneWidget);
    expect(find.text(AppStrings.vehicleDeleteSuccess), findsOneWidget);
  });
}
