import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qparkir/core/constants/app_strings.dart';
import 'package:qparkir/core/theme/app_theme.dart';
import 'package:qparkir/features/vehicle/presentation/vehicle_screens.dart';

void _setViewport(WidgetTester tester, Size size) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
}

void main() {
  group('VehicleRegistrationScreen', () {
    testWidgets('responsif di mobile, tablet, dan desktop (terang & gelap)',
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
              home: VehicleRegistrationScreen(onSubmit: (_) {}),
            ),
          );
          expect(find.text(AppStrings.vehicleRegTitle), findsOneWidget);
          expect(find.text(AppStrings.vehiclePlatePreviewEmpty), findsOneWidget);
          expect(tester.takeException(), isNull);
        }
      }
    });

    testWidgets(
        'pratinjau plat normalisasi langsung, validasi wajib, dan submit 0 foto',
        (tester) async {
      _setViewport(tester, const Size(390, 844));
      VehicleRegistrationFormData? submitted;

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: VehicleRegistrationScreen(onSubmit: (data) => submitted = data),
        ),
      );

      // Submit kosong memicu error wajib tanpa memanggil onSubmit.
      await tester.ensureVisible(find.text(AppStrings.vehicleRegSubmitCta));
      await tester.tap(find.text(AppStrings.vehicleRegSubmitCta));
      await tester.pump();
      expect(find.text(AppStrings.vehicleErrPlateRequired), findsOneWidget);
      expect(find.text(AppStrings.vehicleErrStnkRequired), findsOneWidget);
      expect(find.text(AppStrings.vehicleErrChassisRequired), findsOneWidget);
      expect(submitted, isNull);

      final fields = find.byType(TextFormField);
      await tester.enterText(fields.at(0), '  b 1234   xyz ');
      await tester.pump();
      expect(find.text('B 1234 XYZ'), findsOneWidget);
      expect(find.text(AppStrings.vehiclePlateFormatValid), findsOneWidget);

      await tester.enterText(fields.at(1), '  Nama Pemilik STNK ');
      await tester.enterText(fields.at(2), ' mh1jm-2110nk123456 ');
      await tester.ensureVisible(find.text(AppStrings.vehicleRegSubmitCta));
      await tester.tap(find.text(AppStrings.vehicleRegSubmitCta));
      await tester.pump();

      expect(submitted, isNotNull);
      expect(submitted!.plateNumber, 'B 1234 XYZ');
      expect(submitted!.stnkName, 'Nama Pemilik STNK');
      expect(submitted!.chassisNumber, 'MH1JM2110NK123456');
      expect(submitted!.photos, isEmpty);
    });

    testWidgets('tambah/hapus foto opsional dibatasi maksimal 5 foto',
        (tester) async {
      _setViewport(tester, const Size(390, 844));
      var counter = 0;

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: VehicleRegistrationScreen(
            onSubmit: (_) {},
            onPickPhoto: () async {
              counter++;
              return BelongingPhotoDraft(
                id: 'p-$counter',
                label: 'Barang $counter',
                sizeLabel: '400 KB',
              );
            },
          ),
        ),
      );

      expect(find.text('Opsional · 0/5'), findsOneWidget);

      for (var i = 1; i <= 5; i++) {
        await tester.ensureVisible(find.text(AppStrings.vehiclePhotosAddTitle));
        await tester.tap(find.text(AppStrings.vehiclePhotosAddTitle));
        await tester.pumpAndSettle();
      }

      expect(find.text('Terlampir · 5/5'), findsOneWidget);
      expect(find.text(AppStrings.vehiclePhotosLimitReached), findsOneWidget);

      // Hapus 1 foto mengembalikan hitungan ke 4/5 dan membuka kembali tombol tambah.
      await tester.ensureVisible(
        find.byTooltip(AppStrings.vehiclePhotosRemoveTooltip).first,
      );
      await tester.tap(
        find.byTooltip(AppStrings.vehiclePhotosRemoveTooltip).first,
      );
      await tester.pumpAndSettle();

      expect(find.text('Terlampir · 4/5'), findsOneWidget);
      expect(find.text(AppStrings.vehiclePhotosAddTitle), findsOneWidget);
    });

    testWidgets('menampilkan error server/duplikat dan dialog sukses',
        (tester) async {
      _setViewport(tester, const Size(390, 844));
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: VehicleRegistrationScreen(
            isLoading: true,
            errorMessage: 'Gagal menyimpan data kendaraan',
            plateErrorText: 'Nomor polisi sudah terdaftar',
            chassisErrorText: 'Nomor rangka sudah terdaftar',
            onSubmit: (_) {},
          ),
        ),
      );

      expect(find.text('Gagal menyimpan data kendaraan'), findsOneWidget);
      expect(find.text('Nomor polisi sudah terdaftar'), findsOneWidget);
      expect(find.text('Nomor rangka sudah terdaftar'), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      var viewedQr = false;
      var wentHome = false;
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: Scaffold(
            body: RegistrationSuccessDialog(
              plateNumber: 'B 1234 XYZ',
              onViewQr: () => viewedQr = true,
              onGoHome: () => wentHome = true,
            ),
          ),
        ),
      );

      expect(find.text(AppStrings.vehicleRegSuccessTitle), findsOneWidget);
      expect(find.textContaining('B 1234 XYZ'), findsOneWidget);
      await tester.tap(find.text(AppStrings.vehicleRegSuccessCtaQr));
      await tester.tap(find.text(AppStrings.vehicleRegSuccessCtaHome));
      await tester.pump();
      expect(viewedQr, isTrue);
      expect(wentHome, isTrue);
    });
  });
}
