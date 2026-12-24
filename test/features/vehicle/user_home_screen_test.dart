import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qparkir/core/constants/app_strings.dart';
import 'package:qparkir/core/theme/app_theme.dart';
import 'package:qparkir/core/widgets/widgets.dart';
import 'package:qparkir/features/vehicle/presentation/vehicle_screens.dart';

void _setViewport(WidgetTester tester, Size size) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
}

const _sampleHome = UserHomeViewData(
  userName: 'Ahmad Fauzi',
  userInitials: 'AF',
  greetingLabel: 'Selamat pagi,',
  vehicles: <HomeVehicleItem>[
    HomeVehicleItem(
      id: 'v-1',
      plateNumber: 'B 1234 XYZ',
      subtitle: 'Honda Vario 160 · Hitam · 2 Foto Barang',
      statusNote: 'Masuk 09:12 · Durasi 2 jam 14 mnt',
      insideNow: true,
    ),
    HomeVehicleItem(
      id: 'v-2',
      plateNumber: 'B 9876 ABC',
      subtitle: 'Yamaha NMAX 155 · Putih · 1 Foto',
      statusNote: 'Terakhir keluar kemarin, 18:40',
      insideNow: false,
    ),
  ],
  lastActivity: HomeLastActivity(
    title: 'Masuk · B 1234 XYZ',
    subtitle: 'Hari ini, 09:12 · Gerbang Utama',
    status: QParkirStatus.allowed,
    isEntry: true,
  ),
);

void main() {
  group('UserHomeScreen', () {
    testWidgets('menangani state loading, error, dan kosong', (tester) async {
      var retried = false;

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: const UserHomeScreen(isLoading: true),
        ),
      );
      expect(find.text(AppStrings.loadingDefault), findsOneWidget);

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: UserHomeScreen(
            errorMessage: 'Gagal memuat beranda',
            onRetry: () => retried = true,
          ),
        ),
      );
      expect(find.text('Gagal memuat beranda'), findsOneWidget);
      await tester.tap(find.text(AppStrings.retryButton));
      await tester.pump();
      expect(retried, isTrue);

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: const UserHomeScreen(),
        ),
      );
      expect(find.text(AppStrings.homeEmptyVehiclesTitle), findsOneWidget);
    });

    testWidgets('responsif di mobile, tablet, desktop (terang & gelap)',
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
              home: UserHomeScreen(
                data: _sampleHome,
                onOpenQrBanner: () {},
                onAddVehicle: () {},
                onOpenQuickQr: () {},
                onOpenOfficerMode: () {},
                onVehicleTap: (_) {},
                onActivityTap: () {},
              ),
            ),
          );
          expect(find.text('Ahmad Fauzi'), findsOneWidget);
          expect(find.text('B 1234 XYZ'), findsOneWidget);
          expect(find.text('B 9876 ABC'), findsOneWidget);
          expect(find.text('1 ${AppStrings.homeInsideCountSuffix}'), findsOneWidget);
          expect(tester.takeException(), isNull);
        }
      }
    });

    testWidgets('menjalankan callback pintasan cepat, motor, dan aktivitas',
        (tester) async {
      _setViewport(tester, const Size(390, 844));
      var added = 0;
      var openedQr = 0;
      var openedOfficer = 0;
      var openedActivity = 0;
      String? tappedVehicleId;

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: UserHomeScreen(
            data: _sampleHome,
            onOpenQrBanner: () => openedQr++,
            onAddVehicle: () => added++,
            onOpenQuickQr: () => openedQr++,
            onOpenOfficerMode: () => openedOfficer++,
            onVehicleTap: (v) => tappedVehicleId = v.id,
            onActivityTap: () => openedActivity++,
          ),
        ),
      );

      await tester.tap(find.text(AppStrings.homeBannerTitle));
      await tester.tap(find.text(AppStrings.homeQuickRegister));
      await tester.tap(find.text(AppStrings.homeQuickQr));
      await tester.tap(find.text(AppStrings.homeQuickOfficer));
      await tester.ensureVisible(find.text('B 9876 ABC'));
      await tester.tap(find.text('B 9876 ABC'));
      await tester.ensureVisible(find.text('Masuk · B 1234 XYZ'));
      await tester.tap(find.text('Masuk · B 1234 XYZ'));
      await tester.pump();

      expect(added, 1);
      expect(openedQr, 2);
      expect(openedOfficer, 1);
      expect(tappedVehicleId, 'v-2');
      expect(openedActivity, 1);
    });
  });
}
