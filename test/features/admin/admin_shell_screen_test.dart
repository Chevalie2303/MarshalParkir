import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qparkir/core/constants/app_strings.dart';
import 'package:qparkir/core/theme/app_theme.dart';
import 'package:qparkir/features/admin/presentation/admin_screens.dart';

void _setViewport(WidgetTester tester, Size size) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
}

void main() {
  group('AdminShellScreen', () {
    testWidgets('responsif di mobile, tablet, dan desktop (terang & gelap)',
        (tester) async {
      for (final size in const <Size>[
        Size(390, 844),
        Size(768, 1024),
        Size(1440, 1024),
      ]) {
        _setViewport(tester, size);
        for (final theme in <ThemeData>[AppTheme.light, AppTheme.dark]) {
          await tester.pumpWidget(
            MaterialApp(
              theme: theme,
              home: AdminShellScreen(data: AdminPanelViewData.demo()),
            ),
          );
          expect(find.text('128'), findsAtLeastNWidgets(1));
          expect(find.text('Rp 168.000'), findsAtLeastNWidgets(1));
          expect(tester.takeException(), isNull);
        }
      }
    });

    testWidgets(
        'berpindah antar 7 menu sidebar dan menjalankan filter & 3 modal',
        (tester) async {
      _setViewport(tester, const Size(1440, 1024));
      String? toggledVehicleId;
      NewOfficerFormData? addedOfficer;
      AdminCsvPeriodOption? downloadedOption;

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: AdminShellScreen(
            data: AdminPanelViewData.demo(),
            onToggleQrActive: (id, _) => toggledVehicleId = id,
            onAddOfficer: (data) => addedOfficer = data,
            onDownloadCsv: (opt) => downloadedOption = opt,
          ),
        ),
      );

      // 1. Data Motor + Filter QR Nonaktif + Modal Detail Motor
      await tester.tap(find.text(AppStrings.navVehicles));
      await tester.pumpAndSettle();
      expect(find.text('B 1234 XYZ'), findsOneWidget);
      await tester.tap(find.text('${AppStrings.adminFilterInactiveQr} (3)'));
      await tester.pump();
      expect(find.text(AppStrings.adminInactiveQrWarning), findsOneWidget);
      await tester.tap(find.text(AppStrings.adminViewDetailCta).first);
      await tester.pumpAndSettle();
      expect(find.text(AppStrings.adminModalVehicleTitle), findsOneWidget);
      await tester.tap(find.text(AppStrings.adminModalActivateQr));
      await tester.pumpAndSettle();
      expect(toggledVehicleId, isNotNull);

      // 2. Pengguna
      await tester.tap(find.text(AppStrings.navUsers));
      await tester.pumpAndSettle();
      expect(find.text('Ahmad Fauzi'), findsOneWidget);

      // 3. Petugas + Modal Tambah Petugas
      await tester.tap(find.text(AppStrings.navOfficers));
      await tester.pumpAndSettle();
      await tester.tap(find.text(AppStrings.adminAddOfficerCta));
      await tester.pumpAndSettle();
      expect(find.text(AppStrings.adminModalAddOfficerTitle), findsOneWidget);
      final dialogFields = find.descendant(
        of: find.byType(AdminAddOfficerDialog),
        matching: find.byType(TextFormField),
      );
      await tester.enterText(dialogFields.at(0), 'Dimas Pratama');
      await tester.enterText(dialogFields.at(1), 'dimas.petugas@qparkir.id');
      await tester.tap(find.text(AppStrings.adminModalSaveOfficer));
      await tester.pumpAndSettle();
      expect(addedOfficer?.fullName, 'Dimas Pratama');

      // 4. Riwayat Log + Filter Akses Ditolak
      await tester.tap(find.text(AppStrings.navLogs));
      await tester.pumpAndSettle();
      await tester.tap(find.text('${AppStrings.adminFilterRejectedLogs} (3)'));
      await tester.pump();
      expect(find.text('B 9999 ZZZ'), findsOneWidget);

      // 5. Pendapatan + Switch Rekap 7 Hari
      await tester.tap(find.text(AppStrings.navRevenue));
      await tester.pumpAndSettle();
      expect(find.text(AppStrings.adminRevenueTitle), findsOneWidget);
      await tester.tap(find.textContaining(AppStrings.adminRevenueTabWeek));
      await tester.pump();
      expect(find.text('Jumat, 11 Des 2026'), findsOneWidget);

      // 6. Laporan CSV + Modal CSV Siap Diunduh
      await tester.tap(find.text(AppStrings.navCsvReport));
      await tester.pumpAndSettle();
      expect(find.text(AppStrings.adminCsvPreviewTitle), findsOneWidget);
      await tester.tap(find.text(AppStrings.adminCsvDownloadCta));
      await tester.pumpAndSettle();
      expect(find.text(AppStrings.adminModalCsvReadyTitle), findsOneWidget);
      expect(downloadedOption?.id, 'weekly');
      await tester.tap(find.text(AppStrings.adminModalCsvDone));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  });
}
