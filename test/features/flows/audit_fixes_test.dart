import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qparkir/core/constants/app_strings.dart';
import 'package:qparkir/core/constants/user_role.dart';
import 'package:qparkir/core/theme/app_theme.dart';
import 'package:qparkir/features/admin/presentation/admin_screens.dart';
import 'package:qparkir/features/auth/data/auth_repository.dart';
import 'package:qparkir/features/auth/presentation/auth_controller.dart';
import 'package:qparkir/features/history/presentation/parking_history_page.dart';
import 'package:qparkir/features/logs/data/parking_log_repository.dart';
import 'package:qparkir/features/scan/presentation/officer_shell_page.dart';
import 'package:qparkir/features/scan/presentation/scan_screens.dart';

class _FakeAuthSessionNotifier extends AuthSessionNotifier {
  _FakeAuthSessionNotifier(this._initial);

  final AuthSessionState _initial;

  @override
  AuthSessionState build() => _initial;
}

void _setViewport(WidgetTester tester, Size size) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
}

void main() {
  group('Audit fixes', () {
    test('SignUpResult merepresentasikan status konfirmasi email dengan benar', () {
      const pending = SignUpResult(requiresEmailConfirmation: true);
      expect(pending.requiresEmailConfirmation, isTrue);
      expect(pending.profile, isNull);
    });

    test('AdminCsvPeriodOption.exportCsv memakai fullCsv bila tersedia', () {
      const withFull = AdminCsvPeriodOption(
        id: 'daily',
        title: 'Harian',
        subtitle: 'Sub',
        fileName: 'daily.csv',
        exitedCount: 2,
        totalRevenueIdr: 4000,
        anomalyCount: 0,
        estimatedSizeLabel: '1 KB',
        previewCsv: 'header\nrow1',
        fullCsv: 'header\nrow1\nrow2\nrow3',
      );
      const previewOnly = AdminCsvPeriodOption(
        id: 'weekly',
        title: 'Mingguan',
        subtitle: 'Sub',
        fileName: 'weekly.csv',
        exitedCount: 1,
        totalRevenueIdr: 2000,
        anomalyCount: 0,
        estimatedSizeLabel: '1 KB',
        previewCsv: 'header\nrow1',
      );

      expect(withFull.exportCsv, 'header\nrow1\nrow2\nrow3');
      expect(previewOnly.exportCsv, 'header\nrow1');
    });

    testWidgets(
      'AdminShellScreen menampilkan tombol keluar & menu akun di mobile/desktop',
      (tester) async {
        var signedOut = 0;
        var openedScan = 0;
        var openedHome = 0;

        for (final size in const <Size>[Size(390, 844), Size(1440, 1024)]) {
          _setViewport(tester, size);
          for (final theme in <ThemeData>[AppTheme.light, AppTheme.dark]) {
            await tester.pumpWidget(
              MaterialApp(
                theme: theme,
                home: AdminShellScreen(
                  data: AdminPanelViewData.demo(),
                  onOpenScan: () => openedScan++,
                  onOpenUserHome: () => openedHome++,
                  onSignOut: () => signedOut++,
                ),
              ),
            );
            expect(find.byKey(const Key('admin_account_menu')), findsOneWidget);
            expect(tester.takeException(), isNull);
          }
        }

        // Desktop sidebar sign-out
        _setViewport(tester, const Size(1440, 1024));
        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.light,
            home: AdminShellScreen(
              data: AdminPanelViewData.demo(),
              onOpenScan: () => openedScan++,
              onOpenUserHome: () => openedHome++,
              onSignOut: () => signedOut++,
            ),
          ),
        );

        await tester.tap(find.byKey(const Key('admin_sidebar_sign_out')));
        await tester.pump();
        expect(signedOut, 1);

        // Topbar popup menu actions
        await tester.tap(find.byKey(const Key('admin_account_menu')));
        await tester.pumpAndSettle();
        await tester.tap(find.text(AppStrings.adminSwitchToScan));
        await tester.pumpAndSettle();
        expect(openedScan, 1);

        await tester.tap(find.byKey(const Key('admin_account_menu')));
        await tester.pumpAndSettle();
        await tester.tap(find.text(AppStrings.adminSwitchToHome));
        await tester.pumpAndSettle();
        expect(openedHome, 1);

        await tester.tap(find.byKey(const Key('admin_account_menu')));
        await tester.pumpAndSettle();
        await tester.tap(find.text(AppStrings.profileSignOutCta));
        await tester.pumpAndSettle();
        expect(signedOut, 2);
      },
    );

    testWidgets(
      'AdminVehicleDetailDialog menangani foto dengan dan tanpa signedUrl',
      (tester) async {
        const vehicle = AdminVehicleRow(
          id: 'v-1',
          plateNumber: 'B 1234 XYZ',
          stnkName: 'Ahmad Fauzi',
          ownerEmail: 'ahmad@email.com',
          vehicleModel: 'Vario 160',
          chassisNumber: 'MH1JM2110NK123456',
          qrToken: 'QP-TOKEN',
          insideNow: true,
          qrActive: true,
          belongings: <AdminBelongingAttachment>[
            AdminBelongingAttachment(
              label: 'Foto 1',
              sizeNote: 'Bucket privat · Signed URL',
              signedUrl: 'https://example.invalid/foto1.jpg',
            ),
            AdminBelongingAttachment(
              label: 'Foto 2',
              sizeNote: 'Bucket privat · Signed URL',
            ),
          ],
        );

        await tester.pumpWidget(
          const MaterialApp(
            home: Scaffold(body: AdminVehicleDetailDialog(vehicle: vehicle)),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Foto 1'), findsOneWidget);
        expect(find.text('Foto 2'), findsOneWidget);
        expect(find.byType(Image), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'ScanResultScreen menampilkan thumbnail foto barang saat diizinkan',
      (tester) async {
        const result = ScanResultViewData(
          outcome: ScanOutcome.allowed,
          actionType: ScanActionType.entry,
          plateOrToken: 'B 1234 XYZ',
          stnkName: 'Nama Pemilik',
          timestampLabel: '29 Des 2026 · 08:30',
          belongingSummary: '2 foto barang terdaftar',
          belongingPhotoUrls: <String>[
            'https://example.invalid/helm.jpg',
            'https://example.invalid/tas.jpg',
          ],
          officerContext: ScanOfficerContext(
            officerName: 'Petugas Uji',
            officerInitials: 'PU',
            gateLabel: 'Gerbang Utama',
          ),
        );

        for (final size in const <Size>[Size(390, 844), Size(1280, 900)]) {
          _setViewport(tester, size);
          for (final theme in <ThemeData>[AppTheme.light, AppTheme.dark]) {
            await tester.pumpWidget(
              MaterialApp(
                theme: theme,
                home: const ScanResultScreen(result: result),
              ),
            );
            await tester.pumpAndSettle();
            expect(find.byType(Image), findsNWidgets(2));
            expect(tester.takeException(), isNull);
          }
        }
      },
    );

    testWidgets(
      'OfficerShellPage menampilkan 3 tab petugas dan profil tanpa Daftarkan Motor',
      (tester) async {
        const officerProfile = AppUserProfile(
          id: 'off-1',
          name: 'Rizky Petugas',
          email: 'petugas@gmail.com',
          phone: '081234567891',
          role: UserRole.officer,
        );

        for (final size in const <Size>[Size(390, 844), Size(1280, 900)]) {
          _setViewport(tester, size);
          await tester.pumpWidget(
            ProviderScope(
              key: ValueKey<Size>(size),
              overrides: [
                authSessionProvider.overrideWith(
                  () => _FakeAuthSessionNotifier(
                    const AuthSessionState(
                      isLoading: false,
                      profile: officerProfile,
                    ),
                  ),
                ),
                parkingLogsProvider.overrideWith(
                  (ref) async => const <ParkingLogRecord>[],
                ),
              ],
              child: const MaterialApp(
                home: OfficerShellPage(
                  scanTabOverride: Center(
                    child: Text('Stub Scan Tab'),
                  ),
                ),
              ),
            ),
          );
          await tester.pumpAndSettle();

          expect(find.text(AppStrings.navScanQr), findsOneWidget);
          expect(find.text(AppStrings.navHistory), findsOneWidget);
          expect(find.text(AppStrings.navProfile), findsOneWidget);
          expect(find.text('Stub Scan Tab'), findsOneWidget);
          expect(tester.takeException(), isNull);

          await tester.tap(find.text(AppStrings.navProfile));
          await tester.pumpAndSettle();

          expect(find.text('Petugas Gerbang Aktif'), findsOneWidget);
          expect(find.text(AppStrings.profileSignOutCta), findsOneWidget);
          expect(find.text(AppStrings.profileAddVehicleTitle), findsNothing);
          expect(tester.takeException(), isNull);
        }
      },
    );
  });
}
