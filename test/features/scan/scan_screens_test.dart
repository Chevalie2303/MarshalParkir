import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qparkir/core/constants/app_strings.dart';
import 'package:qparkir/core/theme/app_theme.dart';
import 'package:qparkir/features/scan/presentation/scan_screens.dart';

void _setViewport(WidgetTester tester, Size size) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
}

const _sampleOfficer = ScanOfficerContext(
  officerName: 'Petugas Gerbang',
  officerInitials: 'PG',
  gateLabel: 'Gerbang Utama',
  shiftLabel: 'Shift Pagi',
);

void main() {
  group('ScanQrScreen', () {
    testWidgets('responsif, fallback kamera, flash toggle, dan input manual',
        (tester) async {
      var flashToggled = false;
      String? manualSubmitted;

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
              home: ScanQrScreen(
                officer: _sampleOfficer,
                cameraUnavailable: true,
                onSubmitManual: (code) async => manualSubmitted = code,
              ),
            ),
          );
          expect(find.text(AppStrings.scanCameraFallbackTitle), findsOneWidget);
          expect(tester.takeException(), isNull);
        }
      }

      _setViewport(tester, const Size(390, 844));
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: ScanQrScreen(
            officer: _sampleOfficer,
            cameraView: const SizedBox(key: ValueKey<String>('cam')),
            onToggleFlash: () => flashToggled = true,
            onSubmitManual: (code) async => manualSubmitted = code,
          ),
        ),
      );
      expect(find.byKey(const ValueKey<String>('cam')), findsOneWidget);
      await tester.tap(find.byTooltip(AppStrings.scanFlashOff));
      await tester.pump();
      expect(flashToggled, isTrue);

      await tester.ensureVisible(find.text(AppStrings.scanManualButton));
      await tester.tap(find.text(AppStrings.scanManualButton));
      await tester.pumpAndSettle();

      await tester.tap(find.text(AppStrings.scanManualSubmitCta));
      await tester.pump();
      expect(find.text(AppStrings.scanManualErrRequired), findsOneWidget);

      await tester.enterText(
        find.descendant(
          of: find.byType(ManualScanSheet),
          matching: find.byType(TextFormField),
        ),
        '  b 1234  xyz ',
      );
      await tester.tap(find.text(AppStrings.scanManualSubmitCta));
      await tester.pumpAndSettle();
      expect(manualSubmitted, 'B 1234 XYZ');

      // Tanpa onBack, tombol X (Icons.close) tidak ditampilkan.
      expect(find.byIcon(Icons.close), findsNothing);

      // Token hex QR 64 karakter dipertahankan dalam huruf kecil.
      final upperHexToken = 'A1B2C3D4' * 8;
      await tester.ensureVisible(find.text(AppStrings.scanManualButton));
      await tester.tap(find.text(AppStrings.scanManualButton));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.descendant(
          of: find.byType(ManualScanSheet),
          matching: find.byType(TextFormField),
        ),
        upperHexToken,
      );
      await tester.tap(find.text(AppStrings.scanManualSubmitCta));
      await tester.pumpAndSettle();
      expect(manualSubmitted, upperHexToken.toLowerCase());
    });
  });

  group('ScanResultScreen', () {
    testWidgets('menampilkan 3 hasil validasi dengan aksi tepat di terang/gelap',
        (tester) async {
      _setViewport(tester, const Size(390, 844));
      var nextTapped = false;
      var reported = false;
      var processedExit = false;

      const allowed = ScanResultViewData(
        outcome: ScanOutcome.allowed,
        actionType: ScanActionType.entry,
        plateOrToken: 'B 1234 XYZ',
        stnkName: 'Nama Pemilik STNK',
        timestampLabel: '12 Des 2026 · 09:12',
        belongingSummary: 'Helm (2 foto)',
        officerContext: _sampleOfficer,
      );
      const rejected = ScanResultViewData(
        outcome: ScanOutcome.rejected,
        actionType: ScanActionType.entry,
        plateOrToken: 'QP-XXXX-9910',
        reasonLabel: 'Token tidak dikenali',
        timestampLabel: '12 Des 2026 · 09:14',
        officerContext: _sampleOfficer,
      );
      const inside = ScanResultViewData(
        outcome: ScanOutcome.alreadyInside,
        actionType: ScanActionType.entry,
        plateOrToken: 'B 1234 XYZ',
        stnkName: 'Nama Pemilik STNK',
        timestampLabel: '12 Des 2026 · 09:12',
        durationLabel: '2 jam 14 menit',
        officerContext: _sampleOfficer,
      );

      for (final theme in <ThemeData>[AppTheme.light, AppTheme.dark]) {
        await tester.pumpWidget(
          MaterialApp(
            theme: theme,
            home: ScanResultScreen(
              result: allowed,
              onScanNext: () => nextTapped = true,
            ),
          ),
        );
        expect(find.text(AppStrings.scanResAllowedEntryTitle), findsOneWidget);
        expect(find.text('Nama Pemilik STNK'), findsOneWidget);
        expect(tester.takeException(), isNull);
      }
      await tester.ensureVisible(find.text(AppStrings.scanResNextCta));
      await tester.tap(find.text(AppStrings.scanResNextCta));
      await tester.pump();
      expect(nextTapped, isTrue);

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: ScanResultScreen(
            result: rejected,
            onReportIncident: () => reported = true,
          ),
        ),
      );
      expect(find.text(AppStrings.scanResRejectedTitle), findsOneWidget);
      await tester.ensureVisible(find.text(AppStrings.scanResReportCta));
      await tester.tap(find.text(AppStrings.scanResReportCta));
      await tester.pump();
      expect(reported, isTrue);

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: ScanResultScreen(
            result: inside,
            onProcessExit: () => processedExit = true,
          ),
        ),
      );
      expect(find.text(AppStrings.scanResInsideTitle), findsOneWidget);
      expect(find.text('2 jam 14 menit'), findsOneWidget);
      await tester.ensureVisible(find.text(AppStrings.scanResProcessExitCta));
      await tester.tap(find.text(AppStrings.scanResProcessExitCta));
      await tester.pump();
      expect(processedExit, isTrue);

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: const Scaffold(
            body: IncidentReportedDialog(plateOrToken: 'QP-XXXX-9910'),
          ),
        ),
      );
      expect(find.text(AppStrings.scanIncidentTitle), findsOneWidget);
    });
  });
}
