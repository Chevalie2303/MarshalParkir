import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qparkir/core/constants/app_strings.dart';
import 'package:qparkir/core/errors/app_failure.dart';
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
  insideNow: false,
  registeredSinceLabel: '12/11/2026',
  belongingPhotos: <BelongingPhotoViewItem>[
    BelongingPhotoViewItem(
      id: 'p-1',
      storagePath: 'v-1/helm.jpg',
    ),
    BelongingPhotoViewItem(
      id: 'p-2',
      storagePath: 'v-1/jaket.jpg',
    ),
  ],
);

void main() {
  group('VehicleEditDialog', () {
    testWidgets('pre-fill data, validasi input tidak valid, dan normalisasi submit',
        (tester) async {
      _setViewport(tester, const Size(480, 900));
      String? submittedPlate;
      String? submittedStnk;
      String? submittedChassis;

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: Scaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () => showVehicleEditDialog(
                  context,
                  vehicle: _sampleVehicle,
                  onSubmit: ({
                    required plateNumber,
                    required stnkName,
                    required chassisNumber,
                  }) async {
                    submittedPlate = plateNumber;
                    submittedStnk = stnkName;
                    submittedChassis = chassisNumber;
                  },
                ),
                child: const Text('Buka Edit'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Buka Edit'));
      await tester.pumpAndSettle();

      expect(find.text('B 1234 XYZ'), findsOneWidget);
      expect(find.text('Nama Pemilik Uji'), findsOneWidget);
      expect(find.text('MH1JM2110NK123456'), findsOneWidget);

      await tester.enterText(
        find.byKey(const Key('vehicle_edit_plate_field')),
        'INVALID PLATE!!!',
      );
      await tester.enterText(
        find.byKey(const Key('vehicle_edit_stnk_field')),
        'AB',
      );
      await tester.enterText(
        find.byKey(const Key('vehicle_edit_chassis_field')),
        'IOQ',
      );
      await tester.tap(find.byKey(const Key('vehicle_edit_save_button')));
      await tester.pump();

      expect(find.text(AppStrings.vehicleErrPlateInvalid), findsOneWidget);
      expect(find.text(AppStrings.vehicleErrStnkTooShort), findsOneWidget);
      expect(find.text(AppStrings.vehicleErrChassisInvalid), findsOneWidget);
      expect(submittedPlate, isNull);

      await tester.enterText(
        find.byKey(const Key('vehicle_edit_plate_field')),
        '  d  4321   abc ',
      );
      await tester.enterText(
        find.byKey(const Key('vehicle_edit_stnk_field')),
        '  Zakia Test  ',
      );
      await tester.enterText(
        find.byKey(const Key('vehicle_edit_chassis_field')),
        'mh1ab-123456789',
      );
      await tester.tap(find.byKey(const Key('vehicle_edit_save_button')));
      await tester.pumpAndSettle();

      expect(submittedPlate, 'D 4321 ABC');
      expect(submittedStnk, 'Zakia Test');
      expect(submittedChassis, 'MH1AB123456789');
      expect(find.text(AppStrings.vehicleEditTitle), findsNothing);
    });

    testWidgets('menampilkan DuplicateFailure inline untuk no polisi dan rangka',
        (tester) async {
      _setViewport(tester, const Size(480, 900));
      var attempt = 0;

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: Scaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () => showVehicleEditDialog(
                  context,
                  vehicle: _sampleVehicle,
                  onSubmit: ({
                    required plateNumber,
                    required stnkName,
                    required chassisNumber,
                  }) async {
                    attempt++;
                    if (attempt == 1) {
                      throw const DuplicateFailure(
                        'Nomor polisi sudah terdaftar.',
                      );
                    }
                    throw const DuplicateFailure(
                      'Nomor rangka sudah terdaftar.',
                    );
                  },
                ),
                child: const Text('Buka Edit'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Buka Edit'));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('vehicle_edit_save_button')));
      await tester.pumpAndSettle();
      expect(find.text('Nomor polisi sudah terdaftar.'), findsOneWidget);

      await tester.tap(find.byKey(const Key('vehicle_edit_save_button')));
      await tester.pumpAndSettle();
      expect(find.text('Nomor rangka sudah terdaftar.'), findsOneWidget);
    });
  });

  group('VehicleDeleteDialog & QrToggleActiveDialog', () {
    testWidgets('batal hapus tidak memanggil callback, konfirmasi memanggil hapus',
        (tester) async {
      var deleted = false;

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: Scaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () => showVehicleDeleteDialog(
                  context,
                  vehicle: _sampleVehicle,
                  onConfirm: () async => deleted = true,
                ),
                child: const Text('Hapus'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Hapus'));
      await tester.pumpAndSettle();
      expect(find.text('B 1234 XYZ'), findsOneWidget);

      await tester.tap(find.byKey(const Key('vehicle_delete_cancel_button')));
      await tester.pumpAndSettle();
      expect(deleted, isFalse);

      await tester.tap(find.text('Hapus'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('vehicle_delete_confirm_button')));
      await tester.pumpAndSettle();
      expect(deleted, isTrue);
    });

    testWidgets('QrToggleActiveDialog mendukung nonaktifkan dan aktifkan kembali',
        (tester) async {
      var toggles = 0;

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: Scaffold(
            body: Column(
              children: <Widget>[
                Builder(
                  builder: (context) => ElevatedButton(
                    onPressed: () => showQrToggleActiveDialog(
                      context,
                      currentlyActive: true,
                      onConfirm: () async => toggles++,
                    ),
                    child: const Text('Uji Nonaktifkan'),
                  ),
                ),
                Builder(
                  builder: (context) => ElevatedButton(
                    onPressed: () => showQrToggleActiveDialog(
                      context,
                      currentlyActive: false,
                      onConfirm: () async => toggles++,
                    ),
                    child: const Text('Uji Aktifkan'),
                  ),
                ),
              ],
            ),
          ),
        ),
      );

      await tester.tap(find.text('Uji Nonaktifkan'));
      await tester.pumpAndSettle();
      expect(find.text(AppStrings.qrDeactivateDialogTitle), findsOneWidget);
      await tester.tap(find.text(AppStrings.qrDeactivateConfirmCta));
      await tester.pumpAndSettle();
      expect(toggles, 1);

      await tester.tap(find.text('Uji Aktifkan'));
      await tester.pumpAndSettle();
      expect(find.text(AppStrings.qrActivateDialogTitle), findsOneWidget);
      await tester.tap(find.text(AppStrings.qrActivateConfirmCta));
      await tester.pumpAndSettle();
      expect(toggles, 2);
    });
  });

  group('BelongingPhotosCard', () {
    testWidgets('menampilkan jumlah 2/5, tambah galeri, konfirmasi hapus, dan batas 5/5',
        (tester) async {
      BelongingPhotoPickSource? pickedSource;
      BelongingPhotoViewItem? deletedPhoto;

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: Scaffold(
            body: SingleChildScrollView(
              child: BelongingPhotosCard(
                photos: _sampleVehicle.belongingPhotos,
                onAddPhoto: (source) async => pickedSource = source,
                onDeletePhoto: (photo) async => deletedPhoto = photo,
              ),
            ),
          ),
        ),
      );

      expect(find.text('2/5'), findsOneWidget);
      await tester.tap(find.byKey(const Key('belongings_add_gallery_button')));
      await tester.pump();
      expect(pickedSource, BelongingPhotoPickSource.gallery);

      await tester.tap(find.byKey(const Key('belonging_photo_delete_p-1')));
      await tester.pumpAndSettle();
      expect(find.text(AppStrings.belongingsDeleteDialogTitle), findsOneWidget);
      await tester.tap(find.text(AppStrings.belongingsDeleteConfirmCta));
      await tester.pumpAndSettle();
      expect(deletedPhoto?.id, 'p-1');

      final fullPhotos = List<BelongingPhotoViewItem>.generate(
        5,
        (i) => BelongingPhotoViewItem(
          id: 'p-$i',
          storagePath: 'v-1/item-$i.jpg',
        ),
      );
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: Scaffold(
            body: SingleChildScrollView(
              child: BelongingPhotosCard(
                photos: fullPhotos,
                onAddPhoto: (_) async {},
              ),
            ),
          ),
        ),
      );

      expect(find.text('5/5'), findsOneWidget);
      expect(find.text(AppStrings.vehiclePhotosLimitReached), findsOneWidget);
      expect(
        find.byKey(const Key('belongings_add_gallery_button')),
        findsNothing,
      );
    });
  });

  group('VehicleQrScreen dengan fitur integrasi Zakia', () {
    testWidgets('responsif tanpa overflow di 390, 768, dan 1280 (light & dark)',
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
                onToggleQrActive: (_) async {},
                onEditVehicle: ({
                  required plateNumber,
                  required stnkName,
                  required chassisNumber,
                }) async {},
                onDeleteVehicle: () async {},
                onAddBelongingPhoto: (_) async {},
                onDeleteBelongingPhoto: (_) async {},
              ),
            ),
          );
          expect(find.text(AppStrings.belongingsCardTitle), findsOneWidget);
          expect(find.text(AppStrings.qrManageSectionTitle), findsOneWidget);
          expect(find.byKey(const Key('vehicle_edit_button')), findsOneWidget);
          expect(
            find.byKey(const Key('qr_toggle_active_button')),
            findsOneWidget,
          );
          expect(
            find.byKey(const Key('vehicle_delete_button')),
            findsOneWidget,
          );
          expect(tester.takeException(), isNull);
        }
      }
    });
  });
}
