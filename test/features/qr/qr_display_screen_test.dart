import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qparkir/core/constants/app_strings.dart';
import 'package:qparkir/core/errors/app_failure.dart';
import 'package:qparkir/features/qr/domain/qr_repository.dart';
import 'package:qparkir/features/qr/domain/qr_token.dart';
import 'package:qparkir/features/qr/presentation/qr_display_controller.dart';
import 'package:qparkir/features/qr/presentation/qr_display_screen.dart';

class _StubQrRepository implements QrRepository {
  _StubQrRepository({required VehicleQrInfo info, this.error}) : _info = info;

  VehicleQrInfo _info;
  AppFailure? error;
  int regenerateCount = 0;

  @override
  Future<VehicleQrInfo> getVehicleQr(String vehicleId) async {
    if (error != null) throw error!;
    return _info;
  }

  @override
  Future<VehicleQrInfo> setQrActive({
    required String vehicleId,
    required bool active,
  }) async {
    if (error != null) throw error!;
    _info = _info.copyWith(qrActive: active);
    return _info;
  }

  @override
  Future<String> regenerateQrToken(String vehicleId) async {
    if (error != null) throw error!;
    regenerateCount++;
    final newToken = 'deadbeef' * 8;
    _info = _info.copyWith(qrToken: newToken, qrActive: true, insideNow: false);
    return newToken;
  }
}

VehicleQrInfo _sampleQr({bool qrActive = true}) {
  return VehicleQrInfo(
    vehicleId: 'veh-1',
    plateNumber: 'B 1234 XYZ',
    stnkName: 'Zakia',
    qrToken: 'a1b2c3d4' * 8,
    qrActive: qrActive,
  );
}

Widget _wrapQrScreen(QrRepository repository) {
  return ProviderScope(
    overrides: [qrRepositoryProvider.overrideWithValue(repository)],
    child: const MaterialApp(home: QrDisplayScreen(vehicleId: 'veh-1')),
  );
}

void main() {
  testWidgets('menampilkan QR aktif, plat nomor, dan catatan privasi', (
    tester,
  ) async {
    await tester.pumpWidget(
      _wrapQrScreen(_StubQrRepository(info: _sampleQr())),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('qr_image_view')), findsOneWidget);
    expect(find.text('B 1234 XYZ'), findsOneWidget);
    expect(find.text(AppStrings.vehicleQrActive), findsOneWidget);
    expect(find.text(AppStrings.qrPrivacyNote), findsOneWidget);
    expect(find.byKey(const Key('qr_inactive_warning')), findsNothing);
  });

  testWidgets('menampilkan peringatan saat QR nonaktif', (tester) async {
    await tester.pumpWidget(
      _wrapQrScreen(_StubQrRepository(info: _sampleQr(qrActive: false))),
    );
    await tester.pumpAndSettle();

    expect(find.text(AppStrings.vehicleQrInactive), findsOneWidget);
    expect(find.byKey(const Key('qr_inactive_warning')), findsOneWidget);
  });

  testWidgets('menampilkan error state dan berhasil retry', (tester) async {
    final repo = _StubQrRepository(
      info: _sampleQr(),
      error: const NetworkFailure(),
    );

    await tester.pumpWidget(_wrapQrScreen(repo));
    await tester.pumpAndSettle();

    expect(find.text(const NetworkFailure().message), findsOneWidget);

    repo.error = null;
    await tester.tap(find.byKey(const Key('qr_retry_button')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('qr_image_view')), findsOneWidget);
  });

  testWidgets('menonaktifkan lalu mengaktifkan kembali QR', (tester) async {
    await tester.pumpWidget(
      _wrapQrScreen(_StubQrRepository(info: _sampleQr())),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('qr_save_button')), findsOneWidget);

    final toggleBtn = find.byKey(const Key('qr_toggle_active_button'));
    await tester.ensureVisible(toggleBtn);
    await tester.tap(toggleBtn);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('qr_confirm_dialog_button')));
    await tester.pumpAndSettle();

    expect(find.text(AppStrings.vehicleQrInactive), findsOneWidget);
    expect(find.text(AppStrings.qrDeactivateSuccess), findsOneWidget);

    await tester.ensureVisible(toggleBtn);
    await tester.tap(toggleBtn);
    await tester.pumpAndSettle();

    expect(find.text(AppStrings.vehicleQrActive), findsOneWidget);
    expect(find.text(AppStrings.qrActivateSuccess), findsOneWidget);
  });

  testWidgets('membuat ulang token QR setelah konfirmasi', (tester) async {
    final repo = _StubQrRepository(info: _sampleQr(qrActive: false));

    await tester.pumpWidget(_wrapQrScreen(repo));
    await tester.pumpAndSettle();

    final regenBtn = find.byKey(const Key('qr_regenerate_button'));
    await tester.ensureVisible(regenBtn);
    await tester.tap(regenBtn);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('qr_confirm_dialog_button')));
    await tester.pumpAndSettle();

    expect(repo.regenerateCount, 1);
    expect(find.text(AppStrings.vehicleQrActive), findsOneWidget);
    expect(find.text(AppStrings.qrRegenerateSuccess), findsOneWidget);
  });
}
