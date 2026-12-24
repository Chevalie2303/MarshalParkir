import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:qparkir/core/constants/app_strings.dart';
import 'package:qparkir/core/theme/app_theme.dart';
import 'package:qparkir/features/qr/presentation/qr_screens.dart';

void _setViewport(WidgetTester tester, Size size) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
}

const _sampleVehicle = VehicleQrViewData(
  vehicleId: 'v-1',
  plateNumber: 'B 1234 XYZ',
  stnkName: 'Nama Pemilik Uji',
  chassisNumber: 'MH1JM2110NK123456',
  qrToken: 'QP-7F2A-91C3',
  qrActive: true,
  insideNow: true,
  vehicleSubtitle: 'Motor Matic',
  registeredSinceLabel: '12 November 2026',
  belongingLabels: <String>['Helm Fullface', 'Jaket'],
);

void main() {
  group('VehicleQrScreen', () {
    testWidgets('menangani state loading, error, dan kosong', (tester) async {
      var retried = false;

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: const VehicleQrScreen(isLoading: true),
        ),
      );
      expect(find.text(AppStrings.loadingDefault), findsOneWidget);

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: VehicleQrScreen(
            errorMessage: 'Gagal memuat QR',
            onRetry: () => retried = true,
          ),
        ),
      );
      expect(find.text('Gagal memuat QR'), findsOneWidget);
      await tester.tap(find.text(AppStrings.retryButton));
      await tester.pump();
      expect(retried, isTrue);

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: const VehicleQrScreen(),
        ),
      );
      expect(find.text(AppStrings.qrEmptyTitle), findsOneWidget);
    });

    testWidgets(
        'responsif, QR hanya berisi token acak, dan sensor ikon mata bekerja',
        (tester) async {
      for (final size in const <Size>[
        Size(390, 844),
        Size(768, 1024),
        Size(1280, 900),
      ]) {
        _setViewport(tester, size);
        for (final theme in <ThemeData>[AppTheme.light, AppTheme.dark]) {
          await tester.pumpWidget(
            MaterialApp(
              theme: theme,
              home: VehicleQrScreen(
                data: _sampleVehicle,
                onSaveQr: () {},
                onOpenHistory: () {},
                onRegenerateToken: () async {},
              ),
            ),
          );
          expect(find.byType(QrImageView), findsOneWidget);
          expect(find.text('**********'), findsOneWidget);
          expect(find.text('*****************'), findsOneWidget);
          expect(find.text('Nama Pemilik Uji'), findsNothing);
          expect(find.text('MH1JM2110NK123456'), findsNothing);
          expect(tester.takeException(), isNull);
        }
      }

      // Toggle ikon mata membuka data STNK dan nomor rangka.
      await tester.ensureVisible(find.byTooltip(AppStrings.showSensitiveData));
      await tester.tap(find.byTooltip(AppStrings.showSensitiveData));
      await tester.pump();
      expect(find.text('Nama Pemilik Uji'), findsOneWidget);
      expect(find.text('MH1JM2110NK123456'), findsOneWidget);
    });

    testWidgets('dialog buat ulang token, tombol aksi, dan dialog tersimpan',
        (tester) async {
      _setViewport(tester, const Size(390, 844));
      var saved = false;
      var openedHistory = false;
      var regenerated = false;

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: VehicleQrScreen(
            data: _sampleVehicle,
            onSaveQr: () => saved = true,
            onOpenHistory: () => openedHistory = true,
            onRegenerateToken: () async => regenerated = true,
          ),
        ),
      );

      await tester.ensureVisible(find.text(AppStrings.qrSaveButton));
      await tester.tap(find.text(AppStrings.qrSaveButton));
      await tester.tap(find.text(AppStrings.qrHistoryButton));
      await tester.pump();
      expect(saved, isTrue);
      expect(openedHistory, isTrue);

      await tester.ensureVisible(find.text(AppStrings.qrRegenerateLink));
      await tester.tap(find.text(AppStrings.qrRegenerateLink));
      await tester.pumpAndSettle();
      expect(find.text(AppStrings.qrRegenDialogTitle), findsOneWidget);
      await tester.tap(find.text(AppStrings.qrRegenConfirmCta));
      await tester.pumpAndSettle();
      expect(regenerated, isTrue);
      expect(find.text(AppStrings.qrRegenDialogTitle), findsNothing);

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: const Scaffold(body: QrSavedDialog()),
        ),
      );
      expect(find.text(AppStrings.qrSavedDialogTitle), findsOneWidget);
    });
  });
}
